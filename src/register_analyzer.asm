default rel

section .data
    value_a   dq 100
    value_b   dq 250
    value_c   dq 500
    byte_data db 0x3A
    word_data dw 0x1234

section .text
global main
main:
    mov rbp, rsp                    ; for SASM debugging

    ;Task 1: register assignment
    mov rax, [value_a]
    mov rbx, [value_b]
    mov rcx, [value_c]
    mov al, [byte_data]             ; replaces only the lowest byte of RAX
    mov dx, [word_data]             ; replaces only the lowest 2 bytes of RDX

    ;Task 2: register relationships experiment
    mov rax, 0x123456789ABCDEF0
    mov al, 0x55                    ; RAX = 0x123456789ABCDE55
    mov ax, 0x1122                  ; RAX = 0x123456789ABC1122
    mov eax, 0xAABBCCDD             ; RAX = 0x00000000AABBCCDD

    xor rax, rax
    ret