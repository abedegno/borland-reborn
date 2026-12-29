; /* target: seg112 */
; /* place: _OVRDATA_ seg112:0020 */
; /* place: _EXTSEG_ seg112:0140 */
; /* place: _EMSSEG_ seg112:0150 */
; /* place: _VDISKSEG_ seg112:0160 */
; /* bcx place: _EXTSEG_ seg112:01D0 */
; /* bcx place: _EMSSEG_ seg112:01E0 */
; /* bcx place: _VDISKSEG_ seg112:01F0 */
; /* opts: /mu */
; OVRDAT.ASM: the data of the overlay manager's use of expanded and extended memory.
	INCLUDE	_OVERLAY.INC

	EXTRN	__FAR_RETURN:FAR		; match: declared, not used

OvrSegments@

descriptor	STRUC			; an 80286 segment descriptor
descLimit	dw	0
descBase	dw	0
descBaseHigh	db	0
descAccess	db	0
		dw	0
descriptor	ENDS

DATA_ACCESS	equ	93h		; present, writable data, accessed
SOURCE_ACCESS	equ	92h		; present, writable data

_OVRDATA_	SEGMENT
	PUBLIC	__EmsPageFrame, __EmsHandle, __EmsFirstPage, __EmsPages, __EmsChecked, __EmsVersion
	PUBLIC	__ExtStartAddress, __ExtEndAddress, __ExtChecked
	PUBLIC	__XmsControl, __XmsHandle, __XmsBase, __EXTGDT, __XMSGDT
__EmsPageFrame	dw	0		; the page frame's segment
__EmsHandle	dw	-1		; -1: no pages allocated
__EmsFirstPage	dw	0		; the first of the handle's pages that is ours
__EmsPages	dw	0		; and how many
__EmsChecked	db	0		; 1 after the memory manager was looked for
__EmsVersion	db	0
ifdef	BCX
; only in BCX.OVY and BCCX.OVY, and used by no code that is known
		db	82h dup (0)
		dw	-1
		db	0Bh dup (0)
		db	0A0h
endif
__ExtStartAddress	dd	0	; the extended memory that may be used, as linear addresses
__ExtEndAddress	dd	0
__ExtChecked	db	0		; 1 after extended memory was looked for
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
_OVRDATA_	ENDS

swapArea	STRUC			; EMS or extended memory that overlays are swapped to
swapStart	dd	0		; its first address (for EMS: counted from the handle's page 0)
swapEnd		dd	0		; the address after it
swapFree	dd	0		; where the next overlay goes
swapLoader	dw	0		; near procedure that reads an overlay back
swapFirst	dw	0		; the header of the first overlay in it (OVH_SWAP_NEXT)
swapArea	ENDS

_EXTSEG_	SEGMENT
	PUBLIC	__ExtRec
__ExtRec	swapArea	<>
_EXTSEG_	ENDS

_EMSSEG_	SEGMENT
	PUBLIC	__EmsRec
__EmsRec	swapArea	<>
_EMSSEG_	ENDS

; Extended memory that we use without an XMS driver is marked as VDISK marks a RAM disk's: by an int
; 19h handler whose segment has a name and the disk's end address at fixed offsets.
_VDISKSEG_	SEGMENT
	ASSUME	CS:_VDISKSEG_
	PUBLIC	__FakeVdisk, __BootHandler
__FakeVdisk	label	dword
	db	VD_NAME dup (?)
	db	'VDISK FAKE', 0
	db	0Fh dup (?)
	db	0, 0, 0			; VD_END
oldBoot	dd	0			; VD_OLD_BOOT
	db	4 dup (?)
	db	1
	db	2 dup (?)
	db	0, 0, 0			; VD_START
	db	2 dup (?)

; the int 19h handler, which only goes on to the old one
__BootHandler	PROC	FAR
	jmp	cs:oldBoot
__BootHandler	ENDP
_VDISKSEG_	ENDS
	END
