/* 
 * This is a util library for generic functions 
 *  that I may need during advent of code.
 * 
 * See the .global section for util__* funcs.
 *
 * Conventions:
 *  Most of the below comes from discussions with
 *  ChatGPT, and I had no reason not to follow
 *  them. I asked what the normal Linux calling 
 *  conventions are, and I believe the below is 
 *  the *System V AMD64 ABI* standards, though
 *  I didn't bother to confirm.
 *
 * ## Arguments to functions follow:
 * 1. rdi
 * 2. rsi
 * 3. rdx
 * 4. rcx
 * 5. r8
 * 6. r9
 * 7+. stack
 *
 * ## Return values:
 * Integer / pointer (up to 64-bit): rax
 * 128-bit integer: rdx:rax
 * Float / double: xmm0
 * Larger structures: Depends on the structure
 *  and ABI rules 
 *  Note: probably just pointer to struct in rax
 *
 * ## Caller-saved registers (can be clobbered!)
 * - rax
 * - rcx
 * - rdx
 * - rsi
 * - r8-r11
 * ## Callee-saved registers (I won't clobber them :) )
 * - rbx
 * - rbp
 * - r12-r15
 * (and I'll put the stack (rsp) as it should be...)
 *
*/



SYSREAD    = 0
SYSWRITE   = 1
SYSOPEN    = 2
SYSEXIT    = 60

STDIN      = 0
STDOUT     = 1
STDERR     = 2

// EXIT CODES
util__EXIT_CODE_SUCCESS   =  0
util__EXIT_CODE_NO_FILE   =  1
util__EXIT_CODE_FAIL      = 99

.section .text
	.intel_syntax noprefix
	// constants
	.global util__EXIT_CODE_SUCCESS
	.global util__EXIT_CODE_NO_FILE
	.global util__EXIT_CODE_FAIL
	// Functions
	.global util__exit
	.global util__parse_number
	.global util__print_newline
	.global util__print_no_file_and_exit
	.global util__print_number
	.global util__read_file




.section .bss
print_size:
	.skip 4
digit:
	.skip 1




.section .text

// ----------------------------------------------
// TEMPLATE MESSAGE
// 
// rdi =
// rsi = 
// rdx = 
// rcx = 
// r8 = 
// r9 = 
//
// return 
// rax = 
// ----------------------------------------------





// ----------------------------------------------
// Exit with exit code
// 
// rdi = filename
// rsi = address of buffer
//
// return 
// rax = bytes read by SYSREAD
// ----------------------------------------------
util__read_file:
	mov rax, SYSOPEN
	xor rsi, rsi
	xor rdx, rdx
	syscall

	mov r14, rax

	mov rdi, r14
	mov rax, SYSREAD
	mov rsi, r15
	mov rdx, 8192
	syscall

	ret

// ----------------------------------------------
// Exit with exit code
// 
// rdi = exit code
// ----------------------------------------------
util__exit:
	mov rax, SYSEXIT
	syscall
	
// ----------------------------------------------
// Print 'no file' message and exit with code 1 
//  (EXIT_CODE_NO_FILE)
// 
// rdi = exit code
// ----------------------------------------------
util__print_no_file_and_exit:
	mov rax, SYSWRITE
	mov rdi, STDOUT
	mov rdx, 36
	lea rsi, [no_file_err]
	syscall
	mov rdi, 1
	jmp util__exit


// ----------------------------------------------
// Print a number to the console 
// 
// rdi = number to print to console
// ----------------------------------------------
util__print_number:
	mov dword ptr [print_size], 0
print_loop:
	sub rsp, 1
	inc dword ptr [print_size]
	mov rax, rdi
	xor rdx, rdx
	mov rcx, 10
	div rcx

	add dl, '0'
	mov byte ptr [rsp], dl

	mov rdi, rax

	xor rax, rax
	cmp rdi, rax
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
	

// ----------------------------------------------
// Print a newline (`\n`) to the console 
// ----------------------------------------------
util__print_newline:
	mov byte ptr [digit], 10
	mov rax, SYSWRITE
	mov rdx, 1
	mov rdi, STDOUT
	lea rsi, [digit]
	syscall
	ret
	

// ----------------------------------------------
// Parse a number from a ascii buffer. Will start
//  reading and then stop reading either after 
//  `rdi` bytes or after finding a non-numeric
//  value (0-9)
// 
// rdi = bytes_to_read
// rsi = pointer location to start reading
//
// return 
// eax = number read (4 bits...)
// ----------------------------------------------
util__parse_number:
	sub rsp, 4
	mov dword ptr [rsp], 0

parse_loop:
	cmp rdi, 0
	je return

	mov al, byte ptr [rsi]
	inc rsi
	dec rdi

	// Technically dont need, rsi would still be 0 and non-number read returns
	cmp al, '\n' 
	je return

	xor r8, r8 

	// TODO: just compare or subtact against '0'
	mov rcx, 0
	cmp al, '0'
	cmove r8, rcx
	je found

	mov rcx, 1
	cmp al, '1'
	cmove r8, rcx
	je found

	mov rcx, 2
	cmp al, '2'
	cmove r8, rcx
	je found

	mov rcx, 3
	cmp al, '3'
	cmove r8, rcx
	je found

	mov rcx, 4
	cmp al, '4'
	cmove r8, rcx
	je found

	mov rcx, 5
	cmp al, '5'
	cmove r8, rcx
	je found

	mov rcx, 6
	cmp al, '6'
	cmove r8, rcx
	je found

	mov rcx, 7
	cmp al, '7'
	cmove r8, rcx
	je found

	mov rcx, 8
	cmp al, '8'
	cmove r8, rcx
	je found

	mov rcx, 9
	cmp al, '9'
	cmove r8, rcx
	je found

	// not found, non-number
	jmp return

found:

	mov eax, dword ptr [rsp]
	mov ecx, 10
	imul eax, ecx
	add eax, r8d
	mov dword ptr [rsp], eax
	xor rax, rax
	jmp parse_loop

return:
	mov eax, dword ptr [rsp]
	add rsp, 4
	ret

.section .data
no_file_err:
	.asciz "You need to supply a file in arg[1]\n"
