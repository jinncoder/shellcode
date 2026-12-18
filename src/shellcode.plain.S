.intel_syntax noprefix # GNU Assembler (GAS) directive - from AT&T syntax to Intel syntax - no % required

.text
.global ENTRY

ENTRY:
    xor eax, eax
    mov al, 1                       # sys_write (1)
    mov edi, eax                    # stdout (1)
    lea rsi, [rip + .Lmsg]          # RIP relative address of string
    xor edx, edx
    mov dl, offset .Lmsg_len        # 'offset' forces immediate constant
    syscall

    xor eax, eax
    mov al, 60                      # sys_exit (60)
    xor edi, edi                    # status 0
    syscall

.Lmsg:
    .ascii "PIC shellcode plain\n"
.equ .Lmsg_len, . - .Lmsg

