; Assignment 2: Register and Memory Operations Analyzer
; NASM x86-64, Intel syntax, SASM (x64 mode)

default rel                     ; RIP-relative addressing for labels

section .data
    value_a     dq 100
    value_b     dq 250
    value_c     dq 500
    byte_data   db 0x3A
    word_data   dw 0x1234
    numbers     dq 10, 20, 30, 40, 50
    bit_a       db 0x3C
    bit_b       db 0x0F

section .bss
    direct_result       resq 1
    indirect_result     resq 1
    indexed_result      resq 1
    second_element      resq 1
    third_element       resq 1
    fifth_element       resq 1
    zf_result           resq 1
    cf_result           resw 1
    of_result           resb 1
    and_result          resb 1
    or_result           resb 1
    xor_result          resb 1
    not_result          resb 1

section .text
global main
main:
    mov rbp, rsp                ; for correct debugging in SASM
    push rbx                    ; RBX is callee-saved, RSP decreases by 8

    ; ----- 1. Register assignment -----
    mov rax, [value_a]          ; RAX = 100
    mov rbx, [value_b]          ; RBX = 250
    mov rcx, [value_c]          ; RCX = 500
    mov al, [byte_data]         ; changes only the low byte of RAX
    xor edx, edx                ; clear RDX
    mov dx, [word_data]         ; DX = 0x1234

    ; ----- 1. Register relationships: RAX -----
    mov rax, 0x123456789ABCDEF0 ; EAX=9ABCDEF0 AX=DEF0 AH=DE AL=F0
    mov al, 0x55                ; RAX = 0x123456789ABCDE55
    mov ax, 0x1122              ; RAX = 0x123456789ABC1122
    mov eax, 0xAABBCCDD         ; RAX = 0x00000000AABBCCDD

    ; ----- 1. Register relationships: RBX, RCX, RDX -----
    mov rbx, 0x1111111111111111
    mov bh, 0x22                ; changes bits 8-15 only
    mov bl, 0x33                ; changes bits 0-7 only

    mov rcx, 0x1111111111111111
    mov cx, 0x4444              ; changes bits 0-15 only
    mov ch, 0x55                ; CX = 0x5544
    mov cl, 0x66                ; CX = 0x5566

    mov rdx, 0x1111111111111111
    mov dl, 0x77                ; changes bits 0-7 only
    mov dh, 0x88                ; DX = 0x8877
    mov edx, 0x99999999         ; upper 32 bits of RDX become 0

    ; ----- 2A. Register and immediate addressing -----
    mov rax, rbx                ; register: source RBX, destination RAX
    mov rcx, 100                ; immediate: source 100, destination RCX
    mov rdx, 0x1234             ; immediate: source 0x1234, destination RDX

    ; ----- 2B. Memory addressing -----
    ; direct
    mov rax, [numbers]          ; RAX = 10
    mov [direct_result], rax

    ; register indirect
    lea rbx, [numbers]          ; RBX = address of numbers[0]
    mov rax, [rbx]              ; RAX = 10
    mov [indirect_result], rax

    ; based-indexed with scale
    mov rcx, 2                  ; index
    mov rax, [rbx + rcx*8]      ; numbers[2] = 30
    mov [indexed_result], rax

    ; displacement: numbers[1]
    mov rax, [rbx + 8]          ; 20
    mov [second_element], rax

    ; base + index*scale: numbers[2]
    mov rsi, 2
    mov rax, [rbx + rsi*8]      ; 30
    mov [third_element], rax

    ; base + index*scale + displacement: numbers[4]
    mov rax, [rbx + rcx*8 + 16] ; 2*8 + 16 = 32 bytes -> 50
    mov [fifth_element], rax

    ; ----- 3A. Zero Flag -----
    mov rax, 25
    sub rax, 25                 ; ZF=1 CF=0 SF=0 OF=0
    mov [zf_result], rax

    ; ----- 3B, 3C. Carry Flag and Sign Flag -----
    mov ax, 3
    sub ax, 5                   ; AX=0xFFFE, ZF=0 CF=1 SF=1 OF=0
    mov [cf_result], ax

    ; ----- 3D. Overflow Flag -----
    mov al, 127
    add al, 1                   ; AL=0x80, ZF=0 CF=0 SF=1 OF=1
    mov [of_result], al

    ; ----- 4A. AND -----
    mov al, [bit_a]
    and al, [bit_b]             ; 0x0C
    mov [and_result], al

    ; ----- 4B. OR -----
    mov al, [bit_a]
    or al, [bit_b]              ; 0x3F
    mov [or_result], al

    ; ----- 4C. XOR -----
    mov al, [bit_a]
    xor al, [bit_b]             ; 0x33
    mov [xor_result], al

    ; ----- 4D. NOT -----
    mov al, [bit_a]
    not al                      ; 0xC3, flags are not changed
    mov [not_result], al

    pop rbx                     ; restore RBX, RSP increases by 8
    xor eax, eax                ; return 0
    ret
