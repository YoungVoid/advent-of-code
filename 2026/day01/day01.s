SYSREAD    = 0
SYSWRITE   = 1
SYSOPEN    = 2
SYSEXIT    = 60

STDIN      = 0
STDOUT     = 1
STDERR     = 2

DICT_SIZE  = 8
DICT_CAP   = 2048
DICT_KEY_OFFSET   = 0
DICT_VAL_OFFSET   = 4

.section .text
	.global _start
	.intel_syntax noprefix
	.global bytes_to_read
	// = UTIL LIBRARY =
	// constants
	.extern util__EXIT_CODE_SUCCESS
	.extern util__EXIT_CODE_NO_FILE
	.extern util__EXIT_CODE_FAIL
	// Functions
	.extern util__exit
	.extern util__parse_number
	.extern util__print_newline
	.extern util__print_no_file_and_exit
	.extern util__print_number
	.extern util__read_file


.section .bss
buffer: 
	.skip 8192
bytes_to_read:
	.skip 2
line_length:
	.skip 2
fd:
	.skip 4
count_dict:
	.skip DICT_SIZE * DICT_CAP
dict_elements:
	.skip 2



.section .text
_start:
	cmp qword ptr [rsp], 2
	jl util__print_no_file_and_exit

	mov word ptr [bytes_to_read], 0

	lea r15, buffer

	mov rdi, [rsp+16]
	lea rsi, buffer
	call util__read_file

	mov bytes_to_read, rax


	mov word ptr [line_length], 0

	// r14 the start of line, r15 the newline char
	mov r14, r15

find_new_line:
	mov al, byte ptr [r15]
	inc r15
	inc word ptr [line_length]

	cmp al, 10
	je read_line

	cmp al, 0
	je read_done

	jmp find_new_line


read_line:
	mov rdi, r15
	sub rdi, r14
	mov rsi, r14
	call util__parse_number

	mov r13, rax
	mov edi, r13d
	call find_key
	
	mov edi, r13d
	call util__print_number
	call util__print_newline

	mov word ptr [line_length], 0
	// newline already accounted for when read...
	mov r14, r15
	jmp find_new_line
	
read_done:
	call print_dict
	call bubble_sort
	mov rax, SYSWRITE
	mov rdi, STDOUT
	mov rdx, 7
	lea rsi, [debug_label]
	syscall
	call util__print_newline

	call print_dict
	call get_answer
	mov edi, eax
	push rdi
	// print answer
	mov rax, SYSWRITE
	mov rdi, STDOUT
	mov rdx, 8
	lea rsi, [answer_label]
	syscall

	pop rdi
	call util__print_number
	call util__print_newline

	mov rdi, 0
	call util__exit

find_key:
	# edi = key (4 byte keys currently)
	# return rax: position of key, -1 = not found
	mov rax, -1
	mov ecx, -1
find_loop:
	inc ecx
	cmp ecx, DICT_CAP
	jge find_done

	xor r8d, r8d
	imul r8d, ecx, DICT_SIZE
	lea rdx, [count_dict]
	add edx, r8d

	xor r8d, r8d
	mov r8d, dword ptr [edx]
	cmp r8d, 0
	je key_not_registered

	cmp r8d, edi
	je key_found

	jmp find_loop

	
key_found:
	inc dword ptr [edx+DICT_VAL_OFFSET]
	
find_done:
	ret
key_not_registered:
	mov dword ptr [edx], edi
	mov dword ptr [edx+DICT_VAL_OFFSET], 1
	mov rax, rcx
	inc word ptr [dict_elements]
	ret

print_dict:
	mov rax, -1
	mov ecx, -1
print_dict_loop:
	inc ecx
	cmp ecx, DICT_CAP
	jge print_dict_done

	xor r8d, r8d
	imul r8d, ecx, DICT_SIZE
	lea rdx, [count_dict]
	add edx, r8d

	xor r9d, r9d
	mov r9d, edx

	cmp dword ptr [edx], 0
	je print_dict_done

	push rcx
	push rdx
	mov rax, SYSWRITE
	mov rdi, STDOUT
	mov rdx, 5
	lea rsi, [key_label]
	syscall

	mov edi, dword ptr [r9d]
	call util__print_number

	call util__print_newline


	mov rax, SYSWRITE
	mov rdi, STDOUT
	mov rdx, 5
	lea rsi, [val_label]
	syscall

	mov edi, dword ptr [r9d+DICT_VAL_OFFSET]
	call util__print_number

	call util__print_newline
	call util__print_newline
	pop rdx
	pop rcx
	jmp print_dict_loop

print_dict_done:
	mov eax, ecx
	ret
	
bubble_sort:
	mov edi, DICT_CAP
bubble_sort_loop_outer:
	mov ecx, -1
	xor r9d, r9d
bubble_sort_loop_inner:
	inc ecx
	cmp ecx, edi
	jge bubble_sort_done

	xor r8d, r8d
	imul r8d, ecx, DICT_SIZE
	lea rdx, [count_dict]
	add edx, r8d

	// check next el valid
	cmp dword ptr [edx+DICT_SIZE], 0
	je bubble_sort_done


	mov eax, dword ptr [edx+DICT_VAL_OFFSET]
	cmp eax, dword ptr [edx+DICT_SIZE+DICT_VAL_OFFSET]
	jg bubble_sort_do_swap

	jmp bubble_sort_loop_inner

bubble_sort_do_swap:
	call bubble_sort_swap
	jmp bubble_sort_loop_inner

bubble_sort_done:
	cmp r9d, 0
	je bubble_sort_return
	dec edi
	jmp bubble_sort_loop_outer

bubble_sort_return:
	ret
	
bubble_sort_swap:
	mov r9d, 1
	mov r10d, dword ptr [edx]
	mov r11d, dword ptr [edx+DICT_SIZE]
	mov dword ptr [edx], r11d
	mov dword ptr [edx+DICT_SIZE], r10d
	mov r10d, dword ptr [edx+DICT_VAL_OFFSET]
	mov r11d, dword ptr [edx+DICT_SIZE+DICT_VAL_OFFSET]
	mov dword ptr [edx+DICT_VAL_OFFSET], r11d
	mov dword ptr [edx+DICT_SIZE+DICT_VAL_OFFSET], r10d
	ret

get_answer:
	mov rax, 1

	xor cx, cx
	mov cx, word ptr [dict_elements]
	dec cx

	xor r8d, r8d
	imul r8d, ecx, DICT_SIZE
	lea rdx, [count_dict]
	add edx, r8d

	imul eax, dword ptr [edx]
	sub edx, DICT_SIZE
	imul eax, dword ptr [edx]
	sub edx, DICT_SIZE
	imul eax, dword ptr [edx]
	ret


.section .data
answer_label:
	.asciz "Answer: "
key_label:
	.asciz "Key: "
val_label:
	.asciz "Val: "
debug_label:
	.asciz "DEBUG: "
