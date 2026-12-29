; OVRDATA.INC: the overlay manager's data. TLINK put each module's part of _OVRDATA_ on a paragraph; the
; ALIGN 16 stand for that. What is about the overlays themselves is in _STUB_, which is laid out like an
; overlay's header: the manager's lists of headers start here as if this were the first header.

	EXTRN	__FAR_RETURN:FAR

_DATA	SEGMENT
	EXTRN	__psp:WORD, __envseg:WORD
	PUBLIC	__OvrSize
__OvrSize	dd	0		; bytes of overlays in the .EXE, after its FBOV header
_DATA	ENDS

_OVRDATA_	SEGMENT
;---- of module OVRMAN
		dw	0
otherTrap	dd	trapHandler	; the overlay interrupt's handler that is not installed now
; the first task is the program itself: it is in use, and has no state until it is left
tasks		taskState	<1, 1>, <>
returnSlot	dw	OVH_RETURN	; where a header has the current task's first return offset
currentTask	dw	0
taskCount	dw	1		; the tasks up to the last one in use

;---- of module OVRSWAP
		ALIGN	16
swapFlags	db	0

; in TPROF.EXE the data of OVRDATA comes after that of the other modules
ifndef PROFILER
;---- of module OVRDATA
		ALIGN	16
	PUBLIC	__OVRHOOK__, __OVRBACKLINK__, __OVRFILENAME
__OVRHOOK__	dd	__FAR_RETURN	; called when an overlay is called or loaded
; for a debugger: the offset of BLOCK_HEADER, and the segment of the first header
__OVRBACKLINK__	dw	BLOCK_HEADER, seg _1STUB_
		dw	4077h		; not used by the manager; its meaning is not known
__OVRFILENAME	db	128 dup (0)	; the .EXE's path

endif
;---- of module OVRDAT: expanded and extended memory
		ALIGN	16
	PUBLIC	__EmsPages
descriptor	STRUC			; an 80286 segment descriptor
descLimit	dw	0
descBase	dw	0
descBaseHigh	db	0
descAccess	db	0
		dw	0
descriptor	ENDS

DATA_ACCESS	equ	93h		; present, writable data, accessed
SOURCE_ACCESS	equ	92h		; present, writable data

__EmsPageFrame	dw	0		; the page frame's segment
__EmsHandle	dw	0
__EmsStart	dd	0		; our pages as addresses, counted from the handle's page 0
__EmsEnd	dd	0
__EmsFirstPage	dw	0		; the first of the handle's pages that is ours
__EmsPages	dw	0		; and how many
__EmsChecked	db	0		; not 0 after the memory manager was looked for
__ExtStartAddress	dd	0	; the extended memory that may be used, as linear addresses
__ExtEndAddress	dd	0
__ExtChecked	db	0		; not 0 after extended memory was looked for
__XmsControl	dd	0		; the XMS driver's entry, or 0
__XmsHandle	dw	0
__XmsBase	dd	0		; the linear address of the locked XMS block

; the descriptor table for int 15h, function 87h (copy to or from extended memory). A block move by the
; XMS driver uses the same bytes for its own table.
__EXTGDT	label	byte
__XMSGDT	label	byte
	descriptor	<0, 0, 0, DATA_ACCESS, 0>	; the null descriptor
	descriptor	<0, 0, 0, DATA_ACCESS, 0>	; this table
	descriptor	<0FFFFh, 0, 0, SOURCE_ACCESS, 0>	; from
	descriptor	<0FFFFh, 0, 0, SOURCE_ACCESS, 0>	; to
	descriptor	<0, 0, 0, DATA_ACCESS, 0>	; the BIOS's code
	descriptor	<0, 0, 0, DATA_ACCESS, 0>	; the stack

;---- of module OVRDETEC
		ALIGN	16
vdiskName	db	'VDISK'
VDISK_NAME_SIZE	equ	$ - vdiskName
ifdef PROFILER
;---- of module OVRDATA
		ALIGN	16
	PUBLIC	__OVRHOOK__, __OVRBACKLINK__, __OVRFILENAME
__OVRHOOK__	dd	__FAR_RETURN	; called when an overlay is called or loaded
; for a debugger: the offset of BLOCK_HEADER, and the segment of the first header
__OVRBACKLINK__	dw	BLOCK_HEADER, seg _1STUB_
		dw	4077h		; not used by the manager; its meaning is not known
__OVRFILENAME	db	128 dup (0)	; the .EXE's path

endif
_OVRDATA_	ENDS

;---- of module OVRDATA
_STUB_	SEGMENT
	PUBLIC	__OVRTRAP__
__OVRTRAP__		dw	0	; the int 0FEh that starts an entry; TLINK fills it in
__OvrMemorySwap		dw	0	; 1 when overlays are swapped to EMS or extended memory; only set
__OvrFileBase		dd	0	; where the overlays start in the .EXE
__OvrRetrySize		dw	0	; overlays with this many paragraphs free after them are safe
__OvrMinHeapSize	dw	0	; paragraphs the largest overlay needs, with its fixups
__OvrTrapCount		dw	0	; calls that came through the interrupt
__OvrResult		dw	0	; what __OVRINIT returned
__OvrHeapPtr		dw	0	; the first free paragraph of the buffer
__OvrCodeList		dw	0	; the first of all headers (OVH_NEXT)
__OvrHeapOrg		dw	0	; the buffer's first paragraph
__OvrHeapEnd		dw	0	; the paragraph after it
__OvrDosHandle		dw	0	; the open .EXE, or 0
__OvrLoadCount		dw	0	; overlays read
__OvrLoadList		dw	0	; the first header of those in the buffer (OVH_CHAIN)
_STUB_	ENDS

;---- of module OVRDAT
_EXTSEG_	SEGMENT
__ExtRec	swapArea	<>
_EXTSEG_	ENDS

_EMSSEG_	SEGMENT
__EmsRec	swapArea	<>
_EMSSEG_	ENDS

; Extended memory that we use without an XMS driver is marked as VDISK marks a RAM disk's: by an int
; 19h handler whose segment has a name and the disk's end address at fixed offsets.
_VDISKSEG_	SEGMENT
	ASSUME	CS:_VDISKSEG_
__FakeVdisk	label	byte
	db	VD_NAME dup (0)
	db	'VDISK FAKE', 0
	db	0Fh dup (0)
	db	0, 0, 0			; VD_END
oldBoot	dd	0			; VD_OLD_BOOT
	db	4 dup (0)
	db	1
	db	2 dup (0)
	db	0, 0, 0			; VD_START
	db	2 dup (0)

; the int 19h handler, which only goes on to the old one
__BootHandler	PROC	FAR
	jmp	cs:oldBoot
__BootHandler	ENDP
_VDISKSEG_	ENDS
