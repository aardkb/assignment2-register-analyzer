default rel

section .data
    value_a   dq 100
    value_b   dq 250
    value_c   dq 500
    byte_data db 0x3A
    word_data dw 0x1234
    
    numbers dq 10, 20, 30, 40, 50
    
    bit_a       db 0x3C
    bit_b       db 0x0F 
    
    section .bss
    direct_result   resq 1
    indirect_result resq 1
    indexed_result  resq 1
    disp_result_1   resq 1
    disp_result_2   resq 1
    disp_result_4   resq 1
    
    and_result resb 1
    or_result  resb 1
    xor_result resb 1
    not_result resb 1

section .text
global main
main:
    mov rbp, rsp                    ; for SASM debugging

    ;Task 1
    mov rax, [value_a]
    mov rbx, [value_b]
    mov rcx, [value_c]
    mov al, [byte_data]             ; replaces only the lowest byte of RAX
    mov dx, [word_data]             ; replaces only the lowest 2 bytes of RDX

    ;Task 2
    mov rax, 0x123456789ABCDEF0
    mov al, 0x55                    ; RAX = 0x123456789ABCDE55
    mov ax, 0x1122                  ; RAX = 0x123456789ABC1122
    mov eax, 0xAABBCCDD             ; RAX = 0x00000000AABBCCDD

    ;2A: register and immediate addressing
    mov rax, rbx                    ; register -> register
    mov rcx, 100                    ; constant -> register
    mov rdx, 0x1234

    ;B Task 1
    mov rax, [numbers]
    mov [direct_result], rax

    ;B Task 2
    lea rbx, [numbers]              ; RBX = address of the array
    mov rax, [rbx]
    mov [indirect_result], rax

    ;B Task 3
    mov rcx, 2
    mov rax, [rbx + rcx*8]          ; numbers[2]
    mov [indexed_result], rax

    ;B Task 4
    mov rax, [rbx + 8]              ; numbers[1]
    mov [disp_result_1], rax
    mov rcx, 1
    mov rax, [rbx + rcx*8 + 8]      ; numbers[2]
    mov [disp_result_2], rax
    mov rcx, 2
    mov rax, [rbx + rcx*8 + 16]     ; numbers[4]
    mov [disp_result_4], rax
    
    ;ZF
    mov rax, 25
    sub rax, 25

    ;CF and SF
    mov ax, 3
    sub ax, 5                       ; AX = 0xFFFE

    ;OF
    mov al, 127
    add al, 1                       ; AL = 0x80
    
    ;AND
    mov al, [bit_a]
    and al, [bit_b]                 ; 0x0C
    mov [and_result], al

    ;OR
    mov al, [bit_a]
    or al, [bit_b]                  ; 0x3F
    mov [or_result], al

    ;XOR
    mov al, [bit_a]
    xor al, [bit_b]                 ; 0x33
    mov [xor_result], al

    ;NOT
    mov al, [bit_a]
    not al                          ; 0xC3
    mov [not_result], al
    
    xor rax, rax
    ret