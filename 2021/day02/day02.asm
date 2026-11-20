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
	.skip 1024
bufsize:
	.skip 64
fd:
	.skip 4

.section .text
_start:
	// mov rax, SYSREAD
	// mov rdi, STDIN
	// lea rsi, buffer
	// mov rdx, 1024
	// syscall

	cmp qword ptr [rsp], 2
	jl no_file

	mov rax, SYSOPEN
	mov rdi, [rsp+16]
	mov rsi, 0
	mov rdx, 0
	syscall

	mov fd, rax

read_loop:

	mov rdi, fd
	mov rax, SYSREAD
	lea rsi, buffer
	mov rdx, 1024
	syscall

	cmp rax, 0
	jle read_done


	mov rdx, rax
	mov rax, SYSWRITE
	mov rdi, STDOUT
	lea rsi, buffer
	syscall

	jmp read_loop

read_done:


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
	



.section .data
no_file_err:
	.asciz "You need to supply a file in arg[1]\n"
