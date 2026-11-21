SYSREAD    = 0
SYSWRITE   = 1
SYSOPEN    = 2
SYSEXIT    = 60

STDIN      = 0
STDOUT     = 1
STDERR     = 2

.section .text
	.global _start
	.intel_syntax noprefix

.section .bss
buffer: 
	.skip 8192
bytes_to_read:
	.skip 2
fd:
	.skip 4
hpos:
	.skip 4
depth:
	.skip 4
aim:
	.skip 4
print_size:
	.skip 4
digit:
	.skip 1



.section .text
_start:

	cmp qword ptr [rsp], 2
	jl no_file

	mov dword ptr [hpos], 0
	mov dword ptr [depth], 0

	mov rax, SYSOPEN
	mov rdi, [rsp+16]
	mov rsi, 0
	mov rdx, 0
	syscall

	mov fd, rax

read_loop:

	lea r15, buffer

	mov rdi, fd
	mov rax, SYSREAD
	mov rsi, r15
	mov rdx, 8192
	syscall

	mov bytes_to_read, rax

new_line:
	
	cmp word ptr [bytes_to_read], 0
	je read_done

	mov al, byte ptr [r15]
	inc r15
	dec word ptr [bytes_to_read]

	cmp al, 10
	je new_line

	cmp al, 'u'
	je cmd_up

	cmp al, 'd'
	je cmd_down

	cmp al, 'f'
	je cmd_forward

	jmp read_loop

read_done:
	call print_answer
	jmp exit


exit:
	// Exit with exit code
	mov rax, SYSEXIT
	mov rdi, 0
	syscall

no_file:
	mov rax, SYSWRITE
	mov rdi, STDOUT
	mov rdx, 36
	lea rsi, [no_file_err]
	syscall
	jmp exit
	
cmd_up:
	add r15, 2
	sub word ptr [bytes_to_read], 2
	xor rax, rax
	call parse_number_and_add_to_eax
	sub dword ptr [aim], eax
	jmp new_line
	
cmd_down:
	add r15, 4
	sub word ptr [bytes_to_read], 4
	xor rax, rax
	call parse_number_and_add_to_eax
	add dword ptr [aim], eax
	jmp new_line

cmd_forward:
	add r15, 7
	sub word ptr [bytes_to_read], 7
	xor rax, rax
	call parse_number_and_add_to_eax
	add dword ptr[hpos], eax
	mov ecx, dword ptr [aim]
	imul eax, ecx
	add dword ptr[depth], eax
	jmp new_line


parse_number_and_add_to_eax:
	sub rsp, 4
	mov dword ptr [rsp], 0

parse_loop:
	cmp word ptr [bytes_to_read], 0
	je return

	mov al, byte ptr [r15]
	inc r15
	dec word ptr [bytes_to_read]

	// Technically dont need, rsi would still be 0 and non-number read returns
	cmp al, '\n' 
	je return

	xor rsi, rsi 

	mov rcx, 0
	cmp al, '0'
	cmove rsi, rcx
	je found

	mov rcx, 1
	cmp al, '1'
	cmove rsi, rcx
	je found

	mov rcx, 2
	cmp al, '2'
	cmove rsi, rcx
	je found

	mov rcx, 3
	cmp al, '3'
	cmove rsi, rcx
	je found

	mov rcx, 4
	cmp al, '4'
	cmove rsi, rcx
	je found

	mov rcx, 5
	cmp al, '5'
	cmove rsi, rcx
	je found

	mov rcx, 6
	cmp al, '6'
	cmove rsi, rcx
	je found

	mov rcx, 7
	cmp al, '7'
	cmove rsi, rcx
	je found

	mov rcx, 8
	cmp al, '8'
	cmove rsi, rcx
	je found

	mov rcx, 9
	cmp al, '9'
	cmove rsi, rcx
	je found

	// not found, non-number
	jmp return

found:

	mov eax, dword ptr [rsp]
	mov ecx, 10
	imul eax, ecx
	add eax, esi
	mov dword ptr [rsp], eax
	xor rax, rax
	jmp parse_loop

return:
	mov eax, dword ptr [rsp]
	add rsp, 4
	ret
	
print_number:
	mov dword ptr [print_size], 0
print_loop:
	sub rsp, 1
	inc dword ptr [print_size]
	mov rax, rbx
	xor rdx, rdx
	mov rcx, 10
	div rcx

	add dl, '0'
	mov byte ptr [rsp], dl

	mov rbx, rax

	xor rax, rax
	cmp rbx, rax
	jne print_loop

print_done:
	lea rsi, [rsp]
	mov rdx, 1
	mov rdi, STDOUT
	mov rax, SYSWRITE
	syscall

	inc rsp
	dec dword ptr [print_size]

	cmp dword ptr [print_size], 0
	jne print_done
	ret

print_answer:

	mov rbx, rax

	mov rax, SYSWRITE
	mov rdx, 7
	mov rdi, STDOUT
	lea rsi, [depth_label]
	syscall
	mov ebx, dword ptr [depth]
	call print_number
	call print_newline

	mov rax, SYSWRITE
	mov rdx, 6
	mov rdi, STDOUT
	lea rsi, [hpos_label]
	syscall
	mov ebx, dword ptr [hpos]
	call print_number
	call print_newline

	// Calculate Answer
	xor rax, rax
	mov eax, dword ptr [depth]
	imul eax, dword ptr [hpos]
	mov ebx, eax

	mov rax, SYSWRITE
	mov rdx, 8
	mov rdi, STDOUT
	lea rsi, [answer_label]
	syscall
	call print_number
	call print_newline

	ret

print_newline:
	mov byte ptr [digit], 10
	mov rax, SYSWRITE
	mov rdx, 1
	mov rdi, STDOUT
	lea rsi, [digit]
	syscall
	ret
	


.section .data
no_file_err:
	.asciz "You need to supply a file in arg[1]\n"
depth_label:
	.asciz "depth: "
hpos_label:
	.asciz "hpos: "
answer_label:
	.asciz "Answer: "

