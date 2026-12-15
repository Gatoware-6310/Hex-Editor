global _start
default rel

section .text
; GLOBAL VARIABLES:
; File size: r13
; Pointer to allocated memory: r12
; Current output buffer offset: r15
; Current file offset: r14

_start:
    cmp qword [rsp], 2
    jne .exit
    jmp .continue

    .exit:
        mov rax, 1
        mov rdi, 2
        lea rsi, [error_invalid_arguments]
        mov rdx, error_invalid_arguments_len
        syscall

        jmp error

    .continue:
        mov byte [current_offset + 16], ':' ; Initialize this here once, adds a nice seperator between the offset and the data
        mov byte [current_offset + 17], ' '

        mov rax, 2 ; Open the file
        mov rdi, [rsp + 16]
        mov rsi, 2 ; O_RDWR
        xor rdx, rdx
        syscall

        test rax, rax
        js error

        mov r8, rax ; Save the file descriptor

        mov rax, 8 ; lseek
        mov rdi, r8
        xor rsi, rsi
        mov rdx, 2 ; SEEK_END
        syscall

        test rax, rax
        js close_error
        jz empty_file

        mov rsi, rax ; File size for mmap
        mov r13, rax ; Save the file size

        mov rax, 9 ; mmap
        xor rdi, rdi ; Let the kernel decide the address
        mov rdx, 3 ; PROT_READ | PROT_WRITE
        mov r10, 1 ; MAP_SHARED
        xor r9, r9 ; File offset
        syscall

        test rax, rax
        js close_error

        mov r12, rax ; Save the mapped memory pointer

        mov rax, 3 ; close
        mov rdi, r8
        syscall

        xor r14, r14 ; Reset file offset
        xor r15, r15 ; Reset output buffer offset

    print_loop:
        cmp r14, r13 ; Compare the offset with the filesize
        jae finish ; If we reached it, we're done

        test r15, r15
        jnz .dont_print_offset
        
        mov rdi, r14 ; We're gonna do this here because..... because.
        call convert_qword_to_hex ; Call the conversion

        mov rax, 1 ; write ofc
        mov rdi, 1
        mov rdx, 18
        lea rsi, [current_offset] ; Write the offset
        syscall

        .dont_print_offset:

        movzx rdi, byte [r12 + r14] ; Move the pointer to the current offset into rdi, zero extended

        call convert_byte_to_hex ; Call this
        call add_to_buffer ; And this

        inc r14 ; Increment the offset

        cmp r15, 48 ; Compare the output offset to 48
        jne print_loop ; Loop again if we haven't finished that

        call flush_buffer ; Otherwise, flush the buffer and loop
        jmp print_loop

    finish:
        call flush_buffer

        mov rax, 11 ; munmap
        mov rdi, r12
        mov rsi, r13
        syscall

        test rax, rax
        js error

        jmp done

    empty_file:
        mov rax, 3 ; close
        mov rdi, r8
        syscall

        jmp done

    close_error:
        mov rax, 3 ; close
        mov rdi, r8
        syscall

        jmp error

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

        lea rsi, [hex_characters]

        mov al, [rsi + r10]
        mov [current_byte], al

        mov al, [rsi + r11]
        mov [current_byte + 1], al

        ret

    convert_qword_to_hex:
        mov r10, rdi ; Move the 64 bit integer into r10
        mov rcx, 16

        lea rsi, [hex_characters] ; Load the address of the hexadecimal characters into rsi
        lea rdx, [current_offset] ; Load the current offset buffer into rdx

        .loop:
            mov r11, r10 ; We use r11 for local calculations if that makes sense
            and r11, 0x0F ; Mask

            mov al, [rsi + r11] ; Move the relevant hex character into al
            mov [rdx + rcx - 1], al ; And move it into the right spot in the offset buffer

            shr r10, 4 ; Shift 4 bits to the right on r10

            dec rcx ; Decrement rcx
            jnz .loop ; Loop (until 16 iterations is up)!

        ret

    add_to_buffer:
        lea rsi, [output_buffer]
        add rsi, r15

        mov ax, [current_byte]
        mov [rsi], ax

        mov al, [current_byte + 2]
        mov [rsi + 2], al

        add r15, 3
        ret

    flush_buffer:
        test r15, r15 ; Return if the buffer is empty
        jz .return
        
        lea rsi, [output_buffer]

        ; Replace the final space with a newline
        mov byte [rsi + r15 - 1], 10

        mov rdx, r15

        .write_loop:
            mov rax, 1 ; write
            mov rdi, 1 ; stdout
            syscall

            cmp rax, -4 ; EINTR
            je .write_loop

            test rax, rax
            jle error

            ; Handle partial writes
            add rsi, rax
            sub rdx, rax
            jnz .write_loop

        xor r15, r15

        .return:
            ret

section .rodata
hex_characters:
    db "0123456789ABCDEF"

error_invalid_arguments:
    db "This command takes exactly one argument!", 10

error_invalid_arguments_len equ $ - error_invalid_arguments ; Cool nasm thing

section .bss
current_offset:
    resb 18 ; We need to set current_offset + 16 and current_offset + 17 respectively to ':' and ' '

output_buffer:
    resb 48

section .data
current_byte:
    db "XX "