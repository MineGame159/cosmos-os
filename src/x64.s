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

.section .note.GNU-stack,"",@progbits
