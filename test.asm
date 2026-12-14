global _start
default rel
section .text

_start:

    mov rdi, [rsp + 16]
    call strlen

    mov rdi, rax
    mov rax, 60
    syscall

    strlen: ; Quick strlen implementation, requires RDI to be the pointer to the string
        xor rax, rax
        .loop:
            cmp byte [rdi], `\0`
            je .done
            inc rdi
            inc rax
            jmp .loop
        .done:
            ret