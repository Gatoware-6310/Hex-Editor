global _start
default rel
section .text

; GLOBAL VARIABLES:
; File size: r13
; Pointer to allocated memory: r12
; Current output buffer offset: r15
; Current file offset: r14

_start:
    cmp qword [rsp], 2 ; If we don't have exactly one argument, error out. Otherwise, continue as usual
    jne .exit
    jmp .continue

    .exit:
        mov rax, 1
        mov rdi, 1
        lea rsi, [error_invalid_arguments] ; Print the error message
        mov rdx, 41
        syscall

        jmp error ; Then error out

    .continue: ; continue execution as normal

    mov rax, 2 ; Open it to a file descriptor
    mov rdi, [rsp + 16]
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

    xor r14, r14 ; Ensure both offsets are zero before continuing
    xor r15, r15

    print_loop:
        cmp r14, r13 ; Compare the file offset with the filesize
        jae finish ; Finish if it's greater than or equal to

        movzx rdi, byte [r12 + r14] ; Move the offset + file pointer into rdi, zero extended

        call convert_byte_to_hex ; Convert it
        call add_to_buffer ; Add it to the buffer

        inc r14 ; Increase the offset

        cmp r15, 48 ; Loop for the buffer size
        jne print_loop

        call flush_buffer ; Flush the buffer after the offset reaches the buffer's limit
        jmp print_loop

    finish:
        call flush_buffer ; Flush the buffer once before exiting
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
        lea rsi, [output_buffer] ; Get the address of the output buffer
        add rsi, r15 ; Add the offset

        mov ax, [current_byte] ; Put the current byte in ax and then the output buffer
        mov [rsi], ax

        mov al, [current_byte + 2] ; Same with the next
        mov [rsi + 2], al

        add r15, 3 ; Increment the offset
        ret

    flush_buffer:
        lea rsi, [output_buffer]
        mov byte [rsi + r15 - 1], 10 ; Replace the last space with a newline so it looks cleaner

        test r15, r15 ; If the offset is zero, return immediately
        jz .return

        mov rax, 1
        mov rdi, 1
        lea rsi, [output_buffer]
        mov rdx, r15
        syscall ; If not, print it to the terminal

        xor r15, r15 ; Then reset the offset

        .return: ; And fall through to return
            ret

section .rodata
hex_characters:
    db "0123456789ABCDEF"

error_invalid_arguments:
    db "This command takes exactly one argument!", 10

section .bss
output_buffer:
    resb 48

section .data
current_byte:
    db "XX "
