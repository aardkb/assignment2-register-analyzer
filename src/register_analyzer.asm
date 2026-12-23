default rel

section .text
global main
main:
    mov rbp, rsp                    ; for SASM debugging
    xor rax, rax
    ret