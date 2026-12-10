global   _start
default rel
section  .text

_start:
    mov rax, 2
    lea rdi, [filename]
    mov rsi, 2 ; Set the flags to readwrite, no need to create it or anything
    syscall

    mov r8, rax ; Put the file descriptor in r8 to be used later

    test rax, rax
    js error ; Error out if there was an error opening the file (if the return value of `open` is < 0)

    xor rax, rax
    mov rdi, r8 ; Put the file descriptor back into RDI in order to read
    lea rsi, [file]
    mov rdx, 64 ; We expect it to be up to 64 in size
    syscall

    push rax ; Push the length of the file

    mov rax, 1
    mov rdi, 1
    lea rsi, [file]
    pop rdx ; Pop it back into rdx
    syscall

    mov rax, 8
    mov rdi, r8 ; Put the file descriptor in here too, this is to get the file size
    xor rsi, rsi
    mov rdx, 2
    syscall
    
    push rax ; Save the file size first

    mov rax, 8
    xor rsi, rsi ; No need to set rdi because it's already there
    xor rdx, rdx
    syscall ; Reset the cursor so we can read through the file normally

    ; TODO: MALLOC THE FILE SIZE AND PUT IT IN A BUFFER

    jmp done

error:
    mov rdi, 1
    jmp exit
done:
    xor rdi, rdi
exit:
    mov rax, 60
    syscall

section .rodata
    filename:
    db "hello.txt", 0

section .bss
file:
    resb 64
