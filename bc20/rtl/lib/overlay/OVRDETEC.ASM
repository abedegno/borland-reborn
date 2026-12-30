; opts: /T /ML
; library: OVERLAY
; models: s
; OVRDETEC.ASM: finds and claims expanded memory (EMS, a manager of version 3.2 or later) and extended
; memory (from an XMS driver, or from the BIOS with the marks of a VDISK RAM disk), and copies to and
; from extended memory. What was found is in OVRDAT's variables.
	INCLUDE	RULES.ASI
	INCLUDE	_OVERLAY.INC
	.186
	LOCALS

OvrSegments@

_OVRTEXT_	SEGMENT
	EXTRN	__DGROUP:WORD, __OVRGROUP:WORD
_OVRTEXT_	ENDS

_OVRDATA_	SEGMENT
	EXTRN	__EmsPageFrame:WORD, __EmsHandle:WORD, __EmsFirstPage:WORD, __EmsPages:WORD
	EXTRN	__EmsChecked:BYTE, __EmsVersion:BYTE
	EXTRN	__ExtStartAddress:DWORD, __ExtEndAddress:DWORD, __ExtChecked:BYTE
	EXTRN	__XmsControl:DWORD, __XmsHandle:WORD, __XmsBase:DWORD
	EXTRN	__EXTGDT:BYTE, __XMSGDT:BYTE
vdiskName	db	'VDISK'
VDISK_NAME_SIZE	equ	$ - vdiskName
_OVRDATA_	ENDS

_VDISKSEG_	SEGMENT
	EXTRN	__FakeVdisk:DWORD, __BootHandler:FAR
_VDISKSEG_	ENDS

; __EmsChecked
EMS_PRESENT	equ	1	; a memory manager was found
EMS_CLAIMED	equ	2	; __INITEMSPAGE has run
EMS_OURS	equ	4	; it allocated the handle, so __EXITEMS frees it

; __ExtChecked
EXT_CHECKED	equ	1	; __INITEXT has run
EXT_CLAIMED	equ	2	; __INITEXTMEM has run

; the header of a RAM disk made by VDISK, at the start of extended memory
vdiskHeader	STRUC
		db	3 dup (?)
vh_name		db	8 dup (?)	; 'VDISK  V'
vh_sectorSize	dw	?
		db	6 dup (?)
vh_sectors	dw	?
		db	11 dup (?)
vdiskHeader	ENDS

; what the XMS driver's block move takes, at __XMSGDT. An address with handle 0 is segment:offset.
xmsMove		STRUC
xm_length	dd	?
xm_fromHandle	dw	?
xm_from		dd	?
xm_toHandle	dw	?
xm_to		dd	?
xmsMove		ENDS

; the addresses in the descriptors of the BIOS's block move, at __EXTGDT
SOURCE_BASE	equ	12h
TARGET_BASE	equ	1Ah

INT19_VECTOR	equ	19h*4

_OVRTEXT_	SEGMENT
	ASSUME	CS:_OVRTEXT_, DS:_OVRGROUP_
	PUBLIC	__INITEMS, __INITEMSPAGE, __EXITEMS, __INITEXT, __INITEXTMEM, __EXITEXT, __EXTCOPY

emmName		db	'EMMXXXX0', 0	; the memory manager's device

; unsigned far pascal __INITEMS(void): looks for the expanded memory manager.
; Returns how many pages are free, or 0. After __INITEMSPAGE it returns the pages claimed.
__INITEMS	PROC	FAR
	push	bp
	mov	bp, sp
	sub	sp, 102h		; match: 100h bytes more than are used
	push	ds
	mov	ds, cs:__OVRGROUP
	push	si
	push	di
	test	__EmsChecked, EMS_PRESENT
	jz	@@detect
	test	__EmsChecked, EMS_CLAIMED
	jnz	@@claimed
	jmp	@@free_pages
@@claimed:
	mov	ax, __EmsPages
	jmp	@@done
@@detect:
	push	ds
	push	cs
	pop	ds
	mov	dx, offset emmName
	mov	ax, 3D00h		; open the device, for reading
	int	21h
	pop	ds
	mov	bx, ax
	jb	@@not_found
	mov	ax, 4400h		; is it a device, not a file?
	int	21h
	jc	@@close
	test	dx, 80h
	jz	@@close
	mov	ax, 4407h		; and is it ready?
	int	21h
	jc	@@close
	push	ax
	mov	ah, 3Eh
	int	21h
	pop	ax
	cmp	al, 0FFh
	je	@@present
@@close:
	mov	ah, 3Eh
	int	21h
@@not_found:
	jmp	@@none
@@present:
	mov	ax, 3567h		; the interrupt's handler
	int	21h
	mov	ax, es
	or	ax, bx
	jz	@@not_found
	mov	ah, 40h			; the manager's status
	int	67h
	or	ah, ah
	jnz	@@not_found
	mov	__EmsChecked, EMS_PRESENT
	mov	ah, 46h			; its version
	int	67h
	or	ah, ah
	jnz	@@not_found
	cmp	al, 32h			; 3.2
	jb	@@not_found
	mov	__EmsVersion, al
	mov	ah, 41h			; the page frame
	int	67h
	or	ah, ah
	jnz	@@not_found
	mov	__EmsPageFrame, bx
@@free_pages:
	mov	ah, 42h			; the free pages
	int	67h
	or	ah, ah
	jnz	@@none
	mov	__EmsPages, bx
	mov	__EmsHandle, 0FFFFh
	mov	ax, bx
	jmp	short @@done
@@none:
	xor	ax, ax
	mov	__EmsChecked, 0
@@done:
	pop	di
	pop	si
	pop	ds
	mov	sp, bp
	pop	bp
	ret
__INITEMS	ENDP

; int far pascal __INITEMSPAGE(unsigned handle, unsigned first, unsigned pages): claims pages of the
; handle, or of a new one when handle is 0. Returns 0, or -1 or the manager's error.
handle	equ	word ptr [bp+0Ah]
firstPage	equ	word ptr [bp+8]
pages	equ	word ptr [bp+6]
__INITEMSPAGE	PROC	FAR
	push	bp
	mov	bp, sp
	push	ds
	mov	ds, cs:__OVRGROUP
	test	__EmsChecked, EMS_PRESENT
	jnz	@@found
	jmp	@@error
@@found:
	test	__EmsChecked, EMS_CLAIMED
	jz	@@claim
	xor	ax, ax
	jmp	@@done
@@claim:
	or	__EmsChecked, EMS_CLAIMED
	mov	ax, firstPage
	mov	__EmsFirstPage, ax
	mov	bx, pages
	mov	__EmsPages, bx
	mov	dx, handle
	or	dx, dx
	jnz	@@own_handle
	mov	ah, 43h			; allocate
	int	67h
	or	ah, ah
	jnz	@@error
	or	__EmsChecked, EMS_OURS
@@own_handle:
	mov	__EmsHandle, dx
	mov	ah, 47h			; save the page map, and bring it back, to see that the handle is good
	int	67h
	or	ah, ah
	jnz	@@error
	mov	dx, __EmsHandle
	mov	ah, 48h
	int	67h
	mov	al, ah
	jmp	short @@done
@@error:
	mov	ax, 0FFFFh
@@done:
	pop	ds
	pop	bp
	ret	6
__INITEMSPAGE	ENDP

; void far __EXITEMS(void): frees the pages, if __INITEMSPAGE allocated them.
__EXITEMS	PROC	FAR
	push	bp
	mov	bp, sp
	push	ds
	mov	ds, cs:__OVRGROUP
	test	__EmsChecked, EMS_OURS
	jz	@@done
	mov	dx, __EmsHandle
IFDEF TC101
	or	dx, dx
	js	@@done
ELSE
	cmp	dx, 0FFFFh
	je	@@done
ENDIF
	mov	ah, 45h			; free the handle
	int	67h
	mov	__EmsHandle, 0FFFFh
	mov	__EmsChecked, 0
@@done:
	pop	ds
	pop	bp
	ret
__EXITEMS	ENDP

; unsigned long far __INITEXT(void): looks for extended memory and sets __ExtStartAddress and
; __ExtEndAddress to the part nobody uses. Returns its size, or 0.
dosVersion	equ	word ptr [bp-22h] ; the major version in the high byte
__INITEXT	PROC	FAR
	push	bp
	mov	bp, sp
	sub	sp, 22h
	push	ds
	mov	ds, cs:__OVRGROUP
	push	si
	push	di
	test	__ExtChecked, EXT_CHECKED
	jz	@@check
	test	__ExtChecked, EXT_CLAIMED
	jz	@@start
	jmp	@@size
@@check:
	mov	__ExtChecked, EXT_CHECKED
@@start:
	mov	word ptr __ExtStartAddress, 0
	mov	word ptr __ExtStartAddress+2, 10h ; 1 megabyte
	mov	word ptr __ExtEndAddress, 0
	mov	word ptr __ExtEndAddress+2, 10h
	push	sp			; the 8086 and 80186 push SP as it is after the push
	pop	ax
	cmp	ax, sp
	jne	@@none_far
	mov	ah, 30h
	int	21h
	cmp	al, 0Ah			; OS/2 says it is DOS 10 or later
	jb	@@real_dos
@@none_far:
	jmp	@@none
@@real_dos:
	xchg	al, ah
	mov	dosVersion, ax
	mov	ax, 0F000h
	mov	es, ax
	mov	al, es:[0FFFEh]		; the machine's model
	cmp	al, 0FCh		; 0FCh is an AT; 0FDh to 0FFh are the PCjr, the XT and the PC
	ja	@@none_far
	cmp	al, 0FBh		; a later XT
	je	@@none_far
	cmp	al, 0F9h		; a PC Convertible
	je	@@none_far
	cmp	dosVersion, 31h		; bug: meant as DOS 3.1, which is 30Ah here; every version passes
	jae	@@look_for_xms
@@to_bios:
	jmp	@@bios
@@look_for_xms:
	mov	ax, 4300h
	int	2Fh
	cmp	al, 80h
	jne	@@to_bios
	mov	ax, 4310h
	int	2Fh
	mov	word ptr __XmsControl, bx
	mov	word ptr __XmsControl+2, es
	xor	ax, ax			; the driver's version
	call	__XmsControl
	cmp	ah, 2
	jb	@@bios
	mov	ah, 8			; the largest free block, in kilobytes
	call	__XmsControl
	or	ax, ax
	jz	@@to_done
	mov	si, ax
	xchg	dx, ax
	mov	ah, 9			; allocate it all
	call	__XmsControl
	or	ax, ax
	jz	@@to_done
	mov	__XmsHandle, dx
	mov	ah, 0Ch			; lock it: DX:BX = its address
	call	__XmsControl
	or	ax, ax
	jz	@@unlock
	mov	word ptr __ExtStartAddress, bx
	mov	word ptr __ExtStartAddress+2, dx
	mov	ax, 400h
	mul	si
	add	ax, word ptr __ExtStartAddress
	adc	dx, word ptr __ExtStartAddress+2
	mov	word ptr __ExtEndAddress, ax
	mov	word ptr __ExtEndAddress+2, dx
@@unlock:
	mov	ah, 0Dh			; unlock, and free it again
	mov	dx, __XmsHandle
	call	__XmsControl
	mov	ah, 0Ah
	mov	dx, __XmsHandle
	call	__XmsControl
	mov	__XmsHandle, 0
@@to_done:
	jmp	@@size
@@bios:
	mov	ah, 88h			; the kilobytes after 1 megabyte
	int	15h
	or	ax, ax
	jnz	@@has_memory
@@to_none:
	jmp	@@none
@@has_memory:
	mov	dx, 400h
	mul	dx
	add	dl, 10h			; from 1 megabyte
	mov	word ptr __ExtEndAddress, ax
	mov	word ptr __ExtEndAddress+2, dx
	mov	cx, word ptr __XmsControl
	or	cx, word ptr __XmsControl+2
	jcxz	@@look_for_vdisk
	mov	byte ptr __ExtStartAddress+2, 11h ; with an old XMS driver, leave it the first 64K
	mov	word ptr __ExtStartAddress, 0
@@look_for_vdisk:
	mov	ax, ss			; CX:BX = the header buffer's linear address
	mov	dx, 10h
	mul	dx
	lea	bx, [bp-20h]
	xor	cx, cx
	add	bx, ax
	adc	cx, dx
	mov	ax, 0			; the first bytes of extended memory
	mov	dx, 10h
	mov	si, 20h
	xor	di, di
	call	__EXTCOPY
	jb	@@to_none
	lea	di, [bp-20h].vh_name
	push	ss
	pop	es
	LeaMem@	si, vdiskName
	mov	cx, VDISK_NAME_SIZE
	cld
	repe	cmpsb
	jne	@@boot_vector
	mov	ax, [bp-20h].vh_sectorSize ; the end of the RAM disk
	mul	[bp-20h].vh_sectors
	add	dl, 10h
	mov	word ptr __ExtStartAddress, ax
	mov	byte ptr __ExtStartAddress+2, dl
@@boot_vector:
	xor	ax, ax
	mov	es, ax
	mov	es, es:[INT19_VECTOR+2]	; the int 19h handler's segment
	mov	di, VD_NAME		; VDISK's has the name of its device driver here
	LeaMem@	si, vdiskName
	mov	cx, VDISK_NAME_SIZE
	cld
	repe	cmpsb
	jne	@@size
	mov	ax, es:[VD_END]		; and the first address after its disks
	mov	dl, es:[VD_END+2]
	cmp	dl, byte ptr __ExtStartAddress+2
	jb	@@size
	ja	@@after_disks
	cmp	ax, word ptr __ExtStartAddress
	jbe	@@size
@@after_disks:
	mov	word ptr __ExtStartAddress, ax
	mov	byte ptr __ExtStartAddress+2, dl
@@size:
	mov	ax, word ptr __ExtEndAddress
	mov	dx, word ptr __ExtEndAddress+2
	sub	ax, word ptr __ExtStartAddress
	sbb	dx, word ptr __ExtStartAddress+2
	jmp	short @@done
@@none:
	xor	ax, ax
	cwd
@@done:
	pop	di
	pop	si
	pop	ds
	mov	sp, bp
	pop	bp
	ret
__INITEXT	ENDP

; int far pascal __INITEXTMEM(unsigned long start, unsigned long size): claims extended memory. From
; the XMS driver it takes a block of that size, wherever it is; without one it marks the memory with
; a RAM disk's int 19h handler. Sets the start and end addresses. Returns 0, or -1.
start	equ	word ptr [bp+0Ah]
startHigh	equ	word ptr [bp+0Ch]
memSize	equ	word ptr [bp+6]
memSizeHigh	equ	word ptr [bp+8]
__INITEXTMEM	PROC	FAR
	push	bp
	mov	bp, sp
	push	ds
	mov	ds, cs:__OVRGROUP
	push	si
	push	di
	test	__ExtChecked, EXT_CHECKED
	jnz	@@checked
	jmp	@@error
@@checked:
	test	__ExtChecked, EXT_CLAIMED
	jz	@@claim
	xor	ax, ax
	jmp	@@done
@@claim:
	or	__ExtChecked, EXT_CLAIMED
	mov	ax, start
	mov	dx, startHigh
	mov	si, memSize
	mov	di, memSizeHigh
	mov	bx, word ptr __XmsControl
	or	bx, word ptr __XmsControl+2
	jz	@@no_xms
	mov	ax, si
	mov	dx, di
	add	ax, 3FFh		; bytes to kilobytes, rounded up
	adc	dx, 0
	mov	bx, 400h
	div	bx
	xchg	dx, ax
	mov	ah, 9			; allocate
	call	__XmsControl
	or	ax, ax
	jz	@@xms_failed
	mov	__XmsHandle, dx
	mov	ah, 0Ch			; lock
	call	__XmsControl
	or	ax, ax
	jz	@@xms_failed
	mov	word ptr __ExtStartAddress, bx
	mov	word ptr __ExtStartAddress+2, dx
	mov	word ptr __XmsBase, bx
	mov	word ptr __XmsBase+2, dx
	mov	ax, bx
	add	ax, si
	adc	dx, di
	jmp	short @@set_end
@@xms_failed:
	jmp	@@error
@@no_xms:
	mov	word ptr __ExtStartAddress, ax
	mov	word ptr __ExtStartAddress+2, dx
	xor	bx, bx
	mov	es, bx
	push	ds
	mov	bx, _VDISKSEG_
	mov	ds, bx
	ASSUME	DS:_VDISKSEG_
	mov	bx, es:[INT19_VECTOR]	; the int 19h handler
	mov	word ptr __FakeVdisk+VD_OLD_BOOT, bx
	mov	bx, es:[INT19_VECTOR+2]
	mov	word ptr __FakeVdisk+VD_OLD_BOOT+2, bx
	mov	word ptr es:[INT19_VECTOR], offset __BootHandler
	mov	word ptr es:[INT19_VECTOR+2], seg __BootHandler
	mov	word ptr __FakeVdisk+VD_START, ax ; where our disk starts
	mov	byte ptr __FakeVdisk+VD_START+2, dl
	add	ax, si
	adc	dx, di
	mov	word ptr __FakeVdisk+VD_END, ax ; and ends
	mov	byte ptr __FakeVdisk+VD_END+2, dl
	pop	ds
	ASSUME	DS:_OVRGROUP_
@@set_end:
	mov	word ptr __ExtEndAddress, ax
	mov	word ptr __ExtEndAddress+2, dx
	xor	ax, ax
	jmp	short @@done
@@error:
	mov	ax, 0FFFFh
@@done:
	pop	di
	pop	si
	pop	ds
	pop	bp
	ret	8
__INITEXTMEM	ENDP

; void far __EXITEXT(void): gives the extended memory back.
__EXITEXT	PROC	FAR
	push	bp
	mov	bp, sp
	push	ds
	mov	ds, cs:__OVRGROUP
	cmp	__ExtChecked, 0
	je	@@done
	cmp	__XmsHandle, 0
	je	@@no_xms
	mov	ah, 0Dh			; unlock and free the block
	mov	dx, __XmsHandle
	call	__XmsControl
	mov	ah, 0Ah
	mov	dx, __XmsHandle
	call	__XmsControl
	jmp	short @@done
@@no_xms:
	xor	ax, ax
	mov	es, ax
	mov	ax, es:[INT19_VECTOR+2]
	cmp	ax, _VDISKSEG_		; still our handler?
	jne	@@done
	push	ds
	mov	ds, ax
	ASSUME	DS:_VDISKSEG_
	mov	ax, word ptr __FakeVdisk+VD_OLD_BOOT
	mov	es:[INT19_VECTOR], ax
	mov	ax, word ptr __FakeVdisk+VD_OLD_BOOT+2
	mov	es:[INT19_VECTOR+2], ax
	pop	ds
	ASSUME	DS:_OVRGROUP_
	mov	__ExtChecked, 0
@@done:
	pop	ds
	pop	bp
	ret
__EXITEXT	ENDP

; copies DI:SI bytes, rounded up to an even number, from the linear address DX:AX to CX:BX.
; With an XMS driver an address from 1 megabyte on must be in our block, and goes to the driver as an
; offset in it; a lower one goes as a segment and offset, with handle 0.
; Returns AX = 0, or AX = -1 and the carry set.
__EXTCOPY	PROC	NEAR
	push	ds
	push	es
	add	si, 1
	adc	di, 0
	and	si, 0FFFEh
	cld
	mov	ds, cs:__OVRGROUP
	cmp	__XmsHandle, 0
	je	@@bios
	mov	word ptr __XMSGDT.xm_length, si
	mov	word ptr __XMSGDT.xm_length+2, di
	cmp	dl, 10h
	jb	@@from_low
	mov	si, __XmsHandle
	mov	word ptr __XMSGDT.xm_fromHandle, si
	sub	ax, word ptr __XmsBase
	sbb	dx, word ptr __XmsBase+2
	jmp	@@1
@@from_low:
	mov	word ptr __XMSGDT.xm_fromHandle, 0
	ror	dx, 4			; a linear address to segment and offset: the high 4 bits make the segment
@@1:
	mov	word ptr __XMSGDT.xm_from, ax
	mov	word ptr __XMSGDT.xm_from+2, dx
@@target:
	cmp	cl, 10h
	jb	@@to_low
	mov	si, __XmsHandle
	mov	word ptr __XMSGDT.xm_toHandle, si
	sub	bx, word ptr __XmsBase
	sbb	cx, word ptr __XmsBase+2
	jmp	@@copy
@@to_low:
	mov	word ptr __XMSGDT.xm_toHandle, 0
	ror	cx, 4
@@copy:
	mov	word ptr __XMSGDT.xm_to, bx
	mov	word ptr __XMSGDT.xm_to+2, cx
	mov	ah, 0Bh			; move the block
	LeaMem@	si, __XMSGDT
	call	__XmsControl
	or	ax, ax
	jnz	@@ok
	stc				; match: jumps to the error exit below
	jmp	short @@error
@@bios:
	shr	di, 1			; words
	rcr	si, 1
	mov	word ptr __EXTGDT[SOURCE_BASE], ax
	mov	__EXTGDT[SOURCE_BASE+2], dl
	mov	word ptr __EXTGDT[TARGET_BASE], bx
	mov	__EXTGDT[TARGET_BASE+2], cl
	mov	cx, si
	LeaMem@	si, __EXTGDT
	push	ds
	pop	es
	mov	ah, 87h			; move words
	int	15h
	jnc	@@ok
@@error:
	sbb	ax, ax
	stc
	jmp	short @@done
@@ok:
	xor	ax, ax
@@done:
	pop	es
	pop	ds
	ret
__EXTCOPY	ENDP
_OVRTEXT_	ENDS
	END
