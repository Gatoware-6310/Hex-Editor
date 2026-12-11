global   _start
default rel
section  .text

_start:
    mov rax, 2 ; Open it to a file descriptor
    lea rdi, [filename]
    mov rsi, 2 ; Set the flags to readwrite, no need to create it or anything
    syscall

    mov r8, rax ; Put the file descriptor in r8 to be used later

    test rax, rax
    js error ; Error out if there was an error opening the file (if the return value of `open` is < 0)

    mov rax, 8 ; lseek
    mov rdi, r8 ; Put the file descriptor in here too, this is to get the file size
    xor rsi, rsi
    mov rdx, 2
    syscall

    test rax, rax
    jz error ; Skip allocation if the file is empty

    mov rsi, rax ; Save the file size in rsi to prepare for the mmap

    ; TODO: ALLOCATE THE FILE SIZE AND PUT THE FILE IN A BUFFER THAT WILL CHANGE DISK
    mov rax, 9 ; mmap
    xor rdi, rdi ; Let the kernel decide the address
    mov rdx, 3 ; Let us read and write to it
    mov r10, 2 ; Let it write to disk
    xor r9, r9 ; Offset is nothing, r8 already has the fd
    syscall
    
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
