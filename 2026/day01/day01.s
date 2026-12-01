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
number:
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

	mov rdi, rax
	call util__print_number
	call util__print_newline

	mov word ptr [line_length], 0
	// newline already accounted for when read...
	mov r14, r15
	jmp find_new_line
	
read_done:
	mov rdi, 0
	call util__exit

.section .data
answer_label:
	.asciz "Answer: "
