.intel_syntax noprefix # GNU Assembler (GAS) directive - from AT&T syntax to Intel syntax - no % required

.text
.global ENTRY

ENTRY:
    jmp short .Lcall_site       # 2-byte short jump (eb 15) — no nulls

.Lpayload:
    pop rsi                     # pop return address (= address of .Lmsg) into rsi
    xor eax, eax
    mov al, 1                   # sys_write (1)
    mov edi, eax                # stdout (1)
    xor edx, edx
    mov dl, offset .Lmsg_len    # string length
    syscall

    xor eax, eax
    mov al, 60                  # sys_exit (60)
    xor edi, edi                # status 0
    syscall

.Lcall_site:
    call .Lpayload              # backward 5-byte call - no nulls
.Lmsg:
    .ascii "PIC shellcode zero null\n"
.equ .Lmsg_len, . - .Lmsg
