; OVRDATA.ASM: the data of BCCX's overlay manager: __OVRGROUP's segment (selector 317h, image
; 0B3F0h; bcc's BCC_SEG_46). The code reaches it through DS with the offsets OVRDATA.INC names;
; each field below is under its name. Inside it are two more segments the descriptor table
; gives selectors of their own: the fake VDISK header (VDISK_HEADER_SEL, at 1F0h) and
; TLINK's segment table (SEGTABLE_SEL, at OVR_SEGMENT_TABLE).
	.286p
	locals
	include	OVRDATA.INC
	extrn	OVR_TRAP_HANDLER:near, OVR_EVENT_LOAD:near, OVR_EVENT_DISCARD:near
	extrn	OVR_EVENT_MOVED:near, OVR_EVENT_SET_ADDRESS:near, OVR_PATCH_TRAPS:near, OVR_UNPATCH_TRAPS:near

F0B350	segment byte public 'CODE'
F0B350	ends
F0B3E0	segment byte public 'CODE'
	db	8 dup (0)	; up to the paragraph
F0B3E0	ends

OVRGROUP_DATA	segment byte public 'CODE'
	db	'VDISK', 0	; 00h: not used by OVREXMEM.ASM or OVRMGR.ASM
	db	0Ah dup (0)
	dw	0	; OVR_CALLBACK_CAPACITY
	dw	0	; OVR_CALLBACK_USED
	db	0Ch dup (0)
	dw	0	; OVR_EMS_FRAME_SEG
	dw	-1	; OVR_EMS_HANDLE: none
	dw	0	; OVR_EMS_FIRST_PAGE
	dw	0	; OVR_EMS_PAGE_COUNT
	db	0	; OVR_EMS_FLAGS
	db	0	; OVR_EMS_VERSION
; 2Ah..0B9h: not named (bcc's data is 90h bytes shorter here)
	db	82h dup (0)
	db	0FFh, 0FFh
	db	0Bh dup (0)
	db	0A0h
	dd	0	; OVR_EXT_MEMORY_START
	dd	0	; OVR_EXT_MEMORY_END
	db	0	; OVR_EXT_FLAGS
	dd	0	; OVR_XMS_DRIVER
	dw	0	; OVR_XMS_HANDLE
	dd	0	; OVR_XMS_BASE
	dd	0	; XMS_MOVE_LENGTH: the block move's parameters, which are also the
			; start of the GDT int 15h function 87h takes
	db	0, 93h, 0, 0, 0, 0, 0, 0, 0, 93h, 0, 0, 0FFh, 0FFh, 0	; XMS_MOVE_SRC_HANDLE .. (the GDT's null and GDT alias descriptors)
	db	0, 0, 92h, 0, 0, 0FFh, 0FFh, 0, 0, 0, 92h, 0, 0, 0, 0, 0, 0, 0, 93h, 0, 0, 0, 0, 0, 0, 0, 93h, 0, 0, 0, 0, 0	; the source and destination descriptors (access 93h) and two more
	dw	0	; OVR_FIXUP_BUFFER
	dw	offset OVR_TRAP_HANDLER, RESIDENT_CODE_SEL	; OVR_TRAP_VECTOR
	dw	offset OVR_EVENT_DISCARD	; OVR_EVENT_HANDLERS: 1, discard
	dw	offset OVR_EVENT_LOAD	; 2, load
	dw	offset OVR_EVENT_MOVED	; 3, moved
	dw	offset OVR_EVENT_DISCARD	; 4, discard
	dw	offset OVR_EVENT_SET_ADDRESS	; 5, set address
	dw	offset OVR_UNPATCH_TRAPS	; 6, back to INT 3Fh
	dw	offset OVR_PATCH_TRAPS	; 7, to jmp far
	db	0Ch dup (0)
	dw	280h, 1Fh	; OVR_HEAP_HOOK
	dw	0Ch, 38Fh	; 124h: a far pointer OVREXMEM.ASM and OVRMGR.ASM do not use
	dw	0	; OVR_FIRST_HANDLE
	db	86h dup (0)	; OVR_FILE_NAME
	int	3Fh	; OVR_TRAP_INSN, OVR_TRAP_NUMBER
	dw	0
	dd	0	; OVR_DATA_OFFSET
	dw	0	; 1B8h
	dw	0	; OVR_MAX_SIZE
	db	4 dup (0)
	dw	0	; OVR_AREA_BASE
	dw	0	; OVR_DISABLED
	dw	0	; OVR_STUB_FIRST
	dw	0	; OVR_STUB_LIMIT
	dw	0	; OVR_FILE_HANDLE
	dw	0	; 1CAh
	dw	0	; OVR_CURRENT_HEADER
	db	22h dup (0)
; The fake VDISK header (VDISK_HEADER_SEL): a program that looks for a VDISK at the int 19h
; vector finds this one, and with it the extended memory the overlays use.
VDISK_HEADER	db	12h dup (0)
	db	'VDISK FAKE'	; +12h: the name VDISK checks look for
	db	10h dup (0)
	db	0, 0, 0	; VDISK_MEMORY_END: the end of the memory claimed (24 bits)
	dd	0	; VDISK_SAVED_INT19: the int 19h vector before ours
	db	0, 0, 0, 0, 1, 0, 0
	db	0, 0, 0	; VDISK_FREE_START: the start of the free memory (24 bits)
	db	0, 0
	jmp	dword ptr cs:[VDISK_SAVED_INT19]	; VDISK_INT19_HANDLER: our int 19h handler, on to the saved vector
	db	0Ch dup (0)
; OVR_SEGMENT_TABLE: TLINK's segment table (SEGTABLE_SEL), SEGTAB_SIZE bytes per segment: the
; selector, SEGTAB_MAX_OFFSET, the kind (1 resident code, 3 an overlay's stub, 4 data) and a
; fourth word (for resident code a small count, else 0).
	dw	1Fh, 418h, 1, 0	; resident code
	dw	2Fh, 53Fh, 1, 8	; resident code
	dw	3Fh, 5276h, 1, 0Fh	; resident code
	dw	4Fh, 0E0h, 1, 6	; resident code
	dw	5Fh, 1DFh, 1, 0	; resident code
	dw	6Fh, 1D4h, 1, 0Fh	; resident code
	dw	7Fh, 15Bh, 1, 4	; resident code
	dw	8Fh, 17E6h, 1, 0Bh	; resident code
	dw	9Fh, 1FBDh, 1, 6	; resident code
	dw	0AFh, 6A6h, 1, 0Dh	; resident code
	dw	0BFh, 78h, 1, 6	; resident code
	dw	0CFh, 1D8h, 1, 8	; resident code
	dw	0DFh, 1CEh, 1, 8	; resident code
	dw	0EFh, 8Ah, 1, 0Eh	; resident code
	dw	0FFh, 12Bh, 1, 0Ah	; resident code
	dw	10Fh, 0B5h, 1, 0Bh	; resident code
	dw	11Fh, 61h, 1, 5	; resident code
	dw	13Fh, 0Dh, 1, 1	; resident code
	dw	13Fh, 27h, 1, 0Dh	; resident code
	dw	14Fh, 2B9h, 1, 7	; resident code
	dw	15Fh, 7Ch, 1, 9	; resident code
	dw	16Fh, 36h, 1, 0Ch	; resident code
	dw	17Fh, 24h, 1, 6	; resident code
	dw	18Fh, 23h, 1, 4	; resident code
	dw	1AFh, 3, 1, 3	; resident code
	dw	1AFh, 64h, 1, 3	; resident code
	dw	1BFh, 5Eh, 1, 4	; resident code
	dw	1CFh, 38h, 1, 0Eh	; resident code
	dw	1DFh, 9Bh, 1, 8	; resident code
	dw	1EFh, 30h, 1, 0Bh	; resident code
	dw	1FFh, 23h, 1, 0	; resident code
	dw	20Fh, 22h, 1, 3	; resident code
	dw	21Fh, 22h, 1, 2	; resident code
	dw	22Fh, 89h, 1, 2	; resident code
	dw	23Fh, 2Ah, 1, 9	; resident code
	dw	24Fh, 74h, 1, 0Ah	; resident code
	dw	25Fh, 1Fh, 1, 4	; resident code
	dw	26Fh, 57h, 1, 0Fh	; resident code
	dw	27Fh, 2Dh, 1, 7	; resident code
	dw	28Fh, 2Dh, 1, 0Dh	; resident code
	dw	29Fh, 293h, 1, 0Dh	; resident code
	dw	2AFh, 0E5h, 1, 3	; resident code
	dw	2BFh, 33h, 1, 5	; resident code
	dw	2CFh, 124h, 1, 3	; resident code
	dw	2DFh, 83h, 1, 4	; resident code
	dw	2EFh, 58h, 1, 3	; resident code
	dw	2FFh, 98h, 1, 8	; resident code
	dw	317h, 0, 0, 0
	dw	317h, 830h, 0, 0
	dw	327h, -1, 4, 0	; data
	dw	337h, -1, 4, 0	; data
	dw	347h, -1, 4, 0	; data
	dw	367h, -1, 4, 0	; data
	dw	367h, -1, 4, 0	; data
	dw	377h, -1, 4, 0	; data
	dw	38Fh, 10h, 1, 0	; resident code
	dw	39Fh, 43h, 3, 0	; overlay
	dw	3AFh, 9Dh, 3, 0	; overlay
	dw	3BFh, 9Dh, 3, 0	; overlay
	dw	3CFh, 2Fh, 3, 0	; overlay
	dw	3DFh, 6Bh, 3, 0	; overlay
	dw	3EFh, 2Fh, 3, 0	; overlay
	dw	3FFh, 3Eh, 3, 0	; overlay
	dw	40Fh, 66h, 3, 0	; overlay
	dw	41Fh, 39h, 3, 0	; overlay
	dw	42Fh, 25h, 3, 0	; overlay
	dw	43Fh, 34h, 3, 0	; overlay
	dw	44Fh, 2Fh, 3, 0	; overlay
	dw	45Fh, 25h, 3, 0	; overlay
	dw	46Fh, 2Ah, 3, 0	; overlay
	dw	47Fh, 39h, 3, 0	; overlay
	dw	48Fh, 0F7h, 3, 0	; overlay
	dw	49Fh, 48h, 3, 0	; overlay
	dw	4AFh, 39h, 3, 0	; overlay
	dw	4BFh, 48h, 3, 0	; overlay
	dw	4CFh, 34h, 3, 0	; overlay
	dw	4DFh, 39h, 3, 0	; overlay
	dw	4EFh, 48h, 3, 0	; overlay
	dw	4FFh, 25h, 3, 0	; overlay
	dw	50Fh, 2Ah, 3, 0	; overlay
	dw	51Fh, 2Ah, 3, 0	; overlay
	dw	52Fh, 57h, 3, 0	; overlay
	dw	53Fh, 2Ah, 3, 0	; overlay
	dw	54Fh, 39h, 3, 0	; overlay
	dw	55Fh, 5Ch, 3, 0	; overlay
	dw	56Fh, 43h, 3, 0	; overlay
	dw	57Fh, 39h, 3, 0	; overlay
	dw	58Fh, 2Fh, 3, 0	; overlay
	dw	59Fh, 34h, 3, 0	; overlay
	dw	5AFh, 52h, 3, 0	; overlay
	dw	5BFh, 3Eh, 3, 0	; overlay
	dw	5CFh, 0D9h, 3, 0	; overlay
	dw	5DFh, 39h, 3, 0	; overlay
	dw	5EFh, 39h, 3, 0	; overlay
	dw	5FFh, 20h, 3, 0	; overlay
	dw	60Fh, 20h, 3, 0	; overlay
	dw	61Fh, 2Fh, 3, 0	; overlay
	dw	62Fh, 34h, 3, 0	; overlay
	dw	63Fh, 25h, 3, 0	; overlay
	dw	64Fh, 7Ah, 3, 0	; overlay
	dw	65Fh, 34h, 3, 0	; overlay
	dw	66Fh, 0E3h, 3, 0	; overlay
	dw	67Fh, 2Fh, 3, 0	; overlay
	dw	68Fh, 57h, 3, 0	; overlay
	dw	69Fh, 25h, 3, 0	; overlay
	dw	6AFh, 57h, 3, 0	; overlay
	dw	6BFh, 6Bh, 3, 0	; overlay
	dw	6CFh, 5Ch, 3, 0	; overlay
	dw	6DFh, 39h, 3, 0	; overlay
	dw	6EFh, 48h, 3, 0	; overlay
	dw	6FFh, 4Dh, 3, 0	; overlay
	dw	70Fh, 25h, 3, 0	; overlay
	dw	71Fh, 25h, 3, 0	; overlay
	dw	72Fh, 25h, 3, 0	; overlay
	dw	73Fh, 2Fh, 3, 0	; overlay
	dw	74Fh, 2Ah, 3, 0	; overlay
	dw	75Fh, 48h, 3, 0	; overlay
	dw	76Fh, 39h, 3, 0	; overlay
	dw	77Fh, 43h, 3, 0	; overlay
	dw	78Fh, 48h, 3, 0	; overlay
	dw	79Fh, 84h, 3, 0	; overlay
	dw	7AFh, 39h, 3, 0	; overlay
	dw	7BFh, 48h, 3, 0	; overlay
	dw	7CFh, 25h, 3, 0	; overlay
	dw	7DFh, 39h, 3, 0	; overlay
	dw	7EFh, 2Ah, 3, 0	; overlay
	dw	7FFh, 2Fh, 3, 0	; overlay
	dw	80Fh, 57h, 3, 0	; overlay
	dw	81Fh, 66h, 3, 0	; overlay
	dw	82Fh, 2Ah, 3, 0	; overlay
	dw	83Fh, 39h, 3, 0	; overlay
	dw	84Fh, 93h, 3, 0	; overlay
	dw	85Fh, 2Fh, 3, 0	; overlay
	dw	86Fh, 6Bh, 3, 0	; overlay
	dw	87Fh, 4Dh, 3, 0	; overlay
	dw	88Fh, 25h, 3, 0	; overlay
	dw	89Fh, 84h, 3, 0	; overlay
	dw	8AFh, 3Eh, 3, 0	; overlay
	dw	8BFh, 25h, 3, 0	; overlay
	dw	8CFh, 2Fh, 3, 0	; overlay
	dw	8DFh, 25h, 3, 0	; overlay
	dw	8EFh, 20h, 3, 0	; overlay
	dw	8FFh, 61h, 3, 0	; overlay
	dw	90Fh, 20h, 3, 0	; overlay
	dw	91Fh, 6Bh, 3, 0	; overlay
	dw	92Fh, 6Bh, 3, 0	; overlay
	dw	93Fh, 84h, 3, 0	; overlay
	dw	94Fh, 39h, 3, 0	; overlay
	dw	95Fh, 57h, 3, 0	; overlay
	dw	96Fh, 2Fh, 3, 0	; overlay
	dw	97Fh, 20h, 3, 0	; overlay
	dw	98Fh, 2Fh, 3, 0	; overlay
	dw	99Fh, 2Ah, 3, 0	; overlay
	dw	9AFh, 6Bh, 3, 0	; overlay
	dw	9BFh, 25h, 3, 0	; overlay
	dw	9CFh, 61h, 3, 0	; overlay
	dw	9DFh, 2Fh, 3, 0	; overlay
	dw	9EFh, 34h, 3, 0	; overlay
	dw	9FFh, 84h, 3, 0	; overlay
	dw	0A0Fh, 3Eh, 3, 0	; overlay
	dw	0A1Fh, 34h, 3, 0	; overlay
	dw	0A2Fh, 61h, 3, 0	; overlay
	dw	0A3Fh, 25h, 3, 0	; overlay
	dw	0A4Fh, 25h, 3, 0	; overlay
	dw	0A5Fh, 25h, 3, 0	; overlay
	dw	0A6Fh, 43h, 3, 0	; overlay
	dw	0A7Fh, 52h, 3, 0	; overlay
	dw	0A8Fh, 2Ah, 3, 0	; overlay
	dw	0A9Fh, 48h, 3, 0	; overlay
	dw	0AAFh, 2Fh, 3, 0	; overlay
	dw	0ABFh, 2Fh, 3, 0	; overlay
	dw	0ACFh, 39h, 3, 0	; overlay
	dw	0ADFh, 25h, 3, 0	; overlay
	dw	0AEFh, 25h, 3, 0	; overlay
	dw	0AFFh, 20h, 3, 0	; overlay
	dw	0B0Fh, 25h, 3, 0	; overlay
	dw	0B1Fh, 2Ah, 3, 0	; overlay
	dw	0B2Fh, 39h, 3, 0	; overlay
	dw	0B3Fh, 25h, 3, 0	; overlay
	dw	0B4Fh, 84h, 3, 0	; overlay
	dw	0B5Fh, 61h, 3, 0	; overlay
	dw	0B6Fh, 2Ah, 3, 0	; overlay
	dw	0B7Fh, 3Eh, 3, 0	; overlay
	dw	0B87h, 0A004h, 0, 0	; DGROUP
	dw	0B97h, 5, 4, 6	; data
	dw	0BA7h, 9, 4, 0Ah	; data
	dw	0BB7h, -1, 4, 0	; data
	dw	0BCFh, 4, 1, 4	; resident code
	db	'bccx.exe', 0	; SEGTABLE_OVR_NAME: the overlay file __OVRINIT opens when given none
	db	0, 0, 62h, 1Eh, 1, 0C7h, 7	; not used
	db	10h dup (0)
OVRGROUP_DATA	ends

	end
