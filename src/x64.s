.section .text

// General

.macro inst_fn name
.global \name
.type \name, @function
\name:
    \name
    ret
.size \name, .-\name
.endm

inst_fn cli
inst_fn sti
inst_fn hlt

// Port IO

.macro in_fn type, suffix, reg
.global in_\type
.type in_\type, @function
in_\type:
    movl %edi, %edx
    xorl %eax, %eax
    in\suffix %dx, %\reg
    ret
.size in_\type, .-in_\type
.endm

.macro out_fn type, suffix, reg
.global out_\type
.type out_\type, @function
out_\type:
    movl %edi, %edx
    movl %esi, %eax
    out\suffix %\reg, %dx
    ret
.size out_\type, .-out_\type
.endm

in_fn 8,  b, al
in_fn 16, w, ax
in_fn 32, l, eax

out_fn 8,  b, al
out_fn 16, w, ax
out_fn 32, l, eax

// GDT

.global load_gdt
.type load_gdt, @function
load_gdt:
    lgdt (%rdi)

    // Reload data segment registers with Kernel Data (0x10)
    movw $0x10, %ax
    movw %ax, %ds
    movw %ax, %es
    movw %ax, %fs
    movw %ax, %gs
    movw %ax, %ss

    // Far-return to reload CS with Kernel Code (0x08)
    popq %rdi
    pushq $0x08
    pushq %rdi
    lretq
.size load_gdt, .-load_gdt

// void *memset(void *dst, int val, size_t count)

.global memset
.type memset, @function
memset:
    movq %rdi, %r8
    movl %esi, %eax
    movq %rdx, %rcx
    rep stosb
    movq %r8, %rax
    ret
.size memset, .-memset

// void *memcpy(void *dst, const void *src, size_t count)

.global memcpy
.type memcpy, @function
memcpy:
    movq %rdi, %rax
    movq %rdx, %rcx
    rep movsb
    ret
.size memcpy, .-memcpy

// void *memmove(void *dst, const void *src, size_t count)

.global memmove
.type memmove, @function
memmove:
    movq %rdi, %rax
    testq %rdx, %rdx
    jz .Lmemmove_done
    cmpq %rsi, %rdi
    je .Lmemmove_done
    jb .Lmemmove_forward

    // Copy backward (dst > src) so overlapping regions aren't overwritten
    leaq -1(%rdi, %rdx), %rdi
    leaq -1(%rsi, %rdx), %rsi
    movq %rdx, %rcx
    std
    rep movsb
    cld
    ret

.Lmemmove_forward:
    movq %rdx, %rcx
    rep movsb

.Lmemmove_done:
    ret
.size memmove, .-memmove

.section .note.GNU-stack,"",@progbits
