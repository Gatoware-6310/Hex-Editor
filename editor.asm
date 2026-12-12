global   _start
default rel
section  .text

; GLOBAL VARIABLES:
; File size: r13
; Pointer to allocated memory: r12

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
    jle error ; Skip allocation if the file is empty or if an error is thrown

    mov rsi, rax ; Save the file size in rsi to prepare for the mmap
    mov r13, rax ; Save the file size in a more persistent register aswell

    mov rax, 9 ; mmap
    xor rdi, rdi ; Let the kernel decide the address
    mov rdx, 3 ; Let us read and write to it
    mov r10, 1 ; Let it write to disk
    xor r9, r9 ; Offset is nothing, r8 already has the fd
    syscall

    mov r12, rax ; r12 now has the pointer to the allocated memory

    mov rax, 3 ; close
    mov rdi, r8
    syscall

    mov dil, byte [r12]
    call convert_byte_to_hex

    mov rax, 1 ; Write (to the console)
    mov rdi, 1
    lea rsi, [current_byte] ; Print out the current byte
    mov rdx, 3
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

convert_byte_to_hex:
    mov r10, rdi
    mov r11, rdi

    shr r10, 4 ; High nibble
    and r11, 0x0F ; Low nibble

    mov al, [hex_characters + r10]
    mov [current_byte], al

    mov al, [hex_characters + r11]
    mov [current_byte + 1], al

    ret

add_to_buffer:
    ; TODO: add


section .rodata
filename:
    db "hello.txt", 0

hex_characters:
    db "0123456789ABCDEF"

section .bss
    resb 64

section .data
current_byte:
    db "XX "