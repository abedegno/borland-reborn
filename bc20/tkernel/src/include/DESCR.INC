; DESCRIPTOR: a descriptor in the GDT or an LDT (8 bytes): the 80286 fields, and the two bytes the
; 80386 gives to the limit's top, the granularity bit and the base's top, which the kernel keeps too.
DESCRIPTOR	struc
D_LIMIT	dw	0	; limit, bits 0 to 15
D_BASE_LO	dw	0	; base, bits 0 to 15
D_BASE_MID	db	0	; base, bits 16 to 23
; access byte: present, privilege, type (bit 1: a TSS's busy bit, a data segment's writable bit)
D_ACCESS	db	0
D_LIMIT_HI	db	0	; limit bits 16 to 19, and 80h the granularity bit
D_BASE_HI	db	0	; base, bits 24 to 31
DESCRIPTOR	ends
