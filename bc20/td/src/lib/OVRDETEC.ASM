; /* target: seg002 */
; /* td bc30: seg002 */
; /* tprof: seg002 */
; /* tprof bc30: seg002 */
; /* opts: /ml */
; OVRDETEC.ASM: finds and claims expanded memory (EMS, a manager of version 3.2 or later) and extended
; memory (from an XMS driver, or from the BIOS with the marks of a VDISK RAM disk), and copies to and
; from extended memory. What was found is in the variables of OVRDAT.ASM.
	LOCALS

	INCLUDE	OVRDEFS.INC

_OVRDATA_	SEGMENT
	EXTRN	__EmsPageFrame:WORD, __EmsHandle:WORD, __EmsStart:DWORD, __EmsEnd:DWORD
	EXTRN	__EmsFirstPage:WORD, __EmsPages:WORD, __EmsChecked:BYTE
	EXTRN	__ExtStartAddress:DWORD, __ExtEndAddress:DWORD, __ExtChecked:BYTE
	EXTRN	__XmsControl:DWORD, __XmsHandle:WORD, __XmsBase:DWORD
	EXTRN	__EXTGDT:BYTE, __XMSGDT:BYTE
_OVRDATA_	ENDS
_VDISKSEG_	SEGMENT
	EXTRN	__FakeVdisk:DWORD, __BootHandler:FAR
_VDISKSEG_	ENDS

_OVRDATA_	SEGMENT
vdiskName	db	'VDISK'
VDISK_NAME_SIZE	equ	$ - vdiskName
_OVRDATA_	ENDS

	.186

; the header of a RAM disk made by VDISK, at the start of extended memory
vdiskHeader	STRUC
		db	3 dup (?)
vh_name		db	8 dup (?)	; 'VDISK  V'
		db	19 dup (?)
vh_freeMemory	dw	?		; the kilobyte where the memory after the disk begins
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
	PUBLIC	__OVRGROUP, __DGROUP, __EXTCOPY, segmentToLinear
	PUBLIC	__INITEMS, __INITEMSPAGE, __EXITEMS, __INITEXT, __INITEXTMEM, __EXITEXT
	PUBLIC	__EmsSaveMap, __EmsRestoreMap

emmName		db	'EMMXXXX0', 0	; the memory manager's device

__OVRGROUP	dw	_OVRGROUP_
__DGROUP	dw	DGROUP

; unsigned far __INITEMS(void): looks for the expanded memory manager, the first time it is called.
; Returns how many pages are free, or 0. Later it returns __EmsPages.
__INITEMS	PROC	FAR
	push	bp
	mov	bp, sp
	sub	sp, 102h		; match: none of it is used
	push	ds
	mov	ds, cs:__OVRGROUP
	push	si
	push	di
	cmp	__EmsChecked, 0
	je	@@detect
	mov	ax, __EmsPages
	jmp	short @@done
@@detect:
	inc	__EmsChecked
	push	ds
	push	cs
	pop	ds
	mov	dx, offset emmName
	mov	ax, 3D00h		; open the device, for reading
	int	21h
	pop	ds
	mov	bx, ax
	jb	@@none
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
@@none:
	xor	ax, ax
	jmp	short @@done
@@present:
	mov	ah, 40h			; the manager's status
	int	67h
	or	ah, ah
	jnz	@@none
	mov	ah, 46h			; its version
	int	67h
	or	ah, ah
	jnz	@@none
	cmp	al, 32h			; 3.2
	jb	@@none
	mov	ds, cs:__OVRGROUP
	mov	ah, 42h			; the free pages
	int	67h
	or	ah, ah
	jnz	@@no_pages
	mov	__EmsPages, bx
	mov	__EmsHandle, 0
	mov	ax, bx
	jmp	short @@done
@@no_pages:
	xor	ax, ax
@@done:
	pop	di
	pop	si
	pop	ds
	mov	sp, bp
	pop	bp
	ret
__INITEMS	ENDP

; int far pascal __INITEMSPAGE(unsigned handle, unsigned first, unsigned pages): claims pages of the
; handle, or of a new one when handle is 0. pages 0 is __EmsPages. Returns 0, or the manager's error.
; bug (read, not run): a new handle has only `pages` pages, so a `first` above 0 runs past them.
pageHandle	equ	word ptr [bp+0Ah]
pageFirst	equ	word ptr [bp+8]
pageCount	equ	word ptr [bp+6]
__INITEMSPAGE	PROC	FAR
	push	bp
	mov	bp, sp
	push	ds
	mov	ds, cs:__OVRGROUP
	inc	__EmsChecked
	mov	ax, pageFirst
	mov	__EmsFirstPage, ax
	mov	cx, ax
	mov	bx, PAGE_SIZE
	mul	bx
	mov	word ptr __EmsStart, ax
	mov	word ptr __EmsStart+2, dx
	mov	ax, pageCount
	or	ax, ax
	jnz	@@count_given
	mov	ax, __EmsPages
@@count_given:
	mov	__EmsPages, ax
	add	ax, cx
	mul	bx
	mov	word ptr __EmsEnd, ax
	mov	word ptr __EmsEnd+2, dx
	mov	dx, pageHandle
	or	dx, dx
	jnz	@@have_handle
	mov	bx, __EmsPages
	mov	ah, 43h			; allocate
	int	67h
	or	ah, ah
	jnz	@@done
@@have_handle:
	mov	__EmsHandle, dx
	mov	ah, 41h			; the page frame
	int	67h
	or	ah, ah
	jnz	@@done
	mov	__EmsPageFrame, bx
	mov	dx, __EmsHandle
	mov	ah, 47h			; save the page map, and bring it back, to see that the handle is good
	int	67h
	or	ah, ah
	jnz	@@done
	mov	dx, __EmsHandle
	mov	ah, 48h
	int	67h
@@done:
	mov	al, ah
	cbw
	pop	ds
	pop	bp
	ret	6
__INITEMSPAGE	ENDP

; void far __EXITEMS(void): frees the handle.
; bug (read, not run): also when it was not allocated here but given to _OvrInitEms.
__EXITEMS	PROC	FAR
	push	bp
	mov	bp, sp
	push	ds
	mov	ds, cs:__OVRGROUP
	cmp	__EmsChecked, 0
	je	@@done
	mov	dx, __EmsHandle
	or	dx, dx
	jz	@@done
	mov	ah, 45h			; free the handle
	int	67h
@@done:
	pop	ds
	pop	bp
	ret
__EXITEMS	ENDP

; unsigned long far __INITEXT(void): looks for extended memory, the first time it is called, and sets
; __ExtStartAddress and __ExtEndAddress to the part nobody uses. Returns its size, or 0.
dosVersion	equ	word ptr [bp-22h] ; the major version in the high byte
vdiskCopy	equ	[bp-20h]
__INITEXT	PROC	FAR
	push	bp
	mov	bp, sp
	sub	sp, 22h
	push	ds
	mov	ds, cs:__OVRGROUP
	push	si
	push	di
	cmp	__ExtChecked, 0
	je	@@check
	mov	ax, word ptr __ExtEndAddress
	mov	dx, word ptr __ExtEndAddress+2
	sub	ax, word ptr __ExtStartAddress
	sbb	dx, word ptr __ExtStartAddress+2
	jmp	@@done
@@check:
	inc	__ExtChecked
	mov	ah, 30h
	int	21h
	cmp	al, 0Ah			; OS/2 says it is DOS 10 or later
	jae	@@to_none
	xchg	al, ah
	mov	dosVersion, ax
	mov	ax, 0F000h
	mov	es, ax
	mov	al, es:[0FFFEh]		; the machine's model
	cmp	al, 0FCh		; an AT
	jne	@@to_none
	mov	ah, 88h			; the kilobytes after 1 megabyte
	int	15h
	jc	@@to_none
	or	ax, ax
	jne	@@has_memory
@@to_none:
	jmp	@@none
@@has_memory:
	mov	dx, 400h
	mul	dx
	add	dl, 10h			; from 1 megabyte
	mov	word ptr __ExtEndAddress, ax
	mov	word ptr __ExtEndAddress+2, dx
	mov	word ptr __ExtStartAddress, 0
	mov	word ptr __ExtStartAddress+2, 10h
	mov	ax, ss			; CX:BX = the header buffer's linear address
	call	segmentToLinear
	lea	bx, vdiskCopy
	xor	cx, cx
	add	bx, ax
	adc	cx, dx
	mov	ax, 0			; the first bytes of extended memory
	mov	dx, 10h
	mov	si, size vdiskHeader
	xor	di, di
	call	__EXTCOPY
	jb	@@to_none
	lea	di, vdiskCopy.vh_name
	push	ss
	pop	es
	lea	si, vdiskName
	mov	cx, VDISK_NAME_SIZE
	cld
	repe	cmpsb
	jne	@@boot_vector
	mov	ax, word ptr vdiskCopy.vh_freeMemory
	mov	dx, 400h
	mul	dx
	mov	word ptr __ExtStartAddress, ax
	mov	byte ptr __ExtStartAddress+2, dl
@@boot_vector:
	xor	ax, ax
	mov	es, ax
	mov	es, es:[INT19_VECTOR+2]	; the int 19h handler's segment
	mov	di, VD_NAME		; VDISK's has the name of its device driver here
	lea	si, vdiskName
	mov	cx, VDISK_NAME_SIZE
	cld
	repe	cmpsb
	jne	@@look_for_xms
	mov	ax, es:[VD_END]		; and the first address after its disks
	mov	dl, es:[VD_END+2]
	cmp	dl, byte ptr __ExtStartAddress+2
	jb	@@look_for_xms
	ja	@@after_disks
	cmp	ax, word ptr __ExtStartAddress
	jbe	@@look_for_xms
@@after_disks:
	mov	word ptr __ExtStartAddress, ax
	mov	byte ptr __ExtStartAddress+2, dl
@@look_for_xms:
	cmp	dosVersion, 31h		; bug (read, not run): meant as DOS 3.1, which is 30Ah here; every version passes
	jae	@@ask_driver
@@to_size:
	jmp	@@size
@@ask_driver:
	mov	ax, 4300h
	int	2Fh
	cmp	al, 80h
	jne	@@to_size
	jmp	short @@driver		; so the driver is never used, only its first 64K are left alone, and
	mov	ax, 4310h		; what follows up to @@driver never runs. __XmsControl stays 0
	int	2Fh
	mov	word ptr __XmsControl, bx
	mov	word ptr __XmsControl+2, es
	xor	ax, ax			; the driver's version
	call	__XmsControl
	cmp	ah, 2
	jb	@@driver
	mov	ah, 8			; the largest free block, in kilobytes
	call	__XmsControl
	mov	si, ax
	xchg	dx, ax
	mov	ah, 9			; allocate it all
	call	__XmsControl
	or	ax, ax
	jz	@@driver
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
@@driver:
	cmp	byte ptr __ExtStartAddress+2, 11h
	jae	@@size
	mov	byte ptr __ExtStartAddress+2, 11h ; leave the driver the first 64K
	mov	word ptr __ExtStartAddress, 0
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

; int far pascal __INITEXTMEM(unsigned long start, unsigned long size): claims extended memory. start 0
; is the first free address, and then size is at most what is free. From the XMS driver it takes a block of
; that size, wherever it is; without one it marks the memory with a RAM disk's int 19h handler. Sets the
; start and end addresses. Returns 0, or -1.
memSize		equ	word ptr [bp+6]
memSizeHigh	equ	word ptr [bp+8]
memStart	equ	word ptr [bp+0Ah]
memStartHigh	equ	word ptr [bp+0Ch]
__INITEXTMEM	PROC	FAR
	push	bp
	mov	bp, sp
	push	ds
	mov	ds, cs:__OVRGROUP
	inc	__ExtChecked
	push	si
	push	di
	mov	ax, memStart
	or	ax, memStartHigh
	jz	@@first_free
	jmp	@@as_given
@@first_free:
	mov	ax, word ptr __ExtStartAddress
	mov	dx, word ptr __ExtStartAddress+2
	mov	si, word ptr __ExtEndAddress
	mov	di, word ptr __ExtEndAddress+2
	sub	si, ax			; DI:SI = the size
	sbb	di, dx
	cmp	di, memSizeHigh
	jb	@@size_known
	ja	@@as_asked
	cmp	si, memSize
	jb	@@size_known
@@as_asked:
	mov	si, memSize
	mov	di, memSizeHigh
@@size_known:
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
	jmp	short @@error
@@no_xms:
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
	mov	word ptr es:[INT19_VECTOR], offset _VDISKSEG_:__BootHandler
	mov	word ptr es:[INT19_VECTOR+2], seg __BootHandler
	mov	word ptr __FakeVdisk+VD_START, ax ; where our disk starts
	mov	byte ptr __FakeVdisk+VD_START+2, dl
	add	ax, si
	adc	dx, di
	mov	word ptr __FakeVdisk+VD_END, ax ; and ends
	mov	byte ptr __FakeVdisk+VD_END+2, dl
	pop	ds
	ASSUME	DS:_OVRGROUP_
	jmp	short @@set_end
@@as_given:
	mov	ax, memStart
	mov	dx, memStartHigh
	mov	word ptr __ExtStartAddress, ax
	mov	word ptr __ExtStartAddress+2, dx
	add	ax, memSize
	adc	dx, memSizeHigh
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
@@done:
	pop	ds
	pop	bp
	ret
__EXITEXT	ENDP

; DX:AX = the linear address of segment AX. Changes CL.
segmentToLinear	PROC	NEAR
	mov	cl, 4
	rol	ax, cl
	mov	dx, ax
	and	ax, 0FFF0h
	and	dx, 0Fh
	ret
segmentToLinear	ENDP

; copies DI:SI bytes from the linear address DX:AX to CX:BX.
; With an XMS driver an address from 1 megabyte on must be in our block, and goes to the driver as an
; offset in it; a lower one goes as a segment and offset, with handle 0.
; An error runs an int 3, and after it the copy counts as good.
__EXTCOPY	PROC	NEAR
	push	ds
	push	es
	mov	es, cs:__OVRGROUP
	cmp	es:__XmsHandle, 0
	je	@@bios
	add	si, 1			; bug (read, not run): only this way rounds an odd size up
	adc	di, 0
	and	si, 0FFFEh
	mov	word ptr es:__XMSGDT.xm_length, si
	mov	word ptr es:__XMSGDT.xm_length+2, di
	cmp	dl, 10h
	jb	@@from_low
	mov	si, __XmsHandle		; bug (read, not run): here and below DS is the caller's; right because every caller
	mov	es:__XMSGDT.xm_fromHandle, si ; has it on _OVRGROUP_
	sub	ax, word ptr __XmsBase
	sbb	dx, word ptr __XmsBase+2
	jmp	short @@from
@@from_low:
	mov	es:__XMSGDT.xm_fromHandle, 0
	ror	dx, 4			; a linear address to segment and offset: the high 4 bits make the segment
@@from:
	mov	word ptr es:__XMSGDT.xm_from, ax
	mov	word ptr es:__XMSGDT.xm_from+2, dx
	cmp	cl, 10h
	jb	@@to_low
	mov	si, __XmsHandle
	mov	es:__XMSGDT.xm_toHandle, si
	sub	bx, word ptr __XmsBase
	sbb	cx, word ptr __XmsBase+2
	jmp	short @@to
@@to_low:
	mov	es:__XMSGDT.xm_toHandle, 0
	ror	cx, 4
@@to:
	mov	word ptr es:__XMSGDT.xm_to, bx
	mov	word ptr es:__XMSGDT.xm_to+2, cx
	mov	ah, 0Bh			; move the block
	push	es
	pop	ds
	lea	si, __XMSGDT
	call	__XmsControl
	or	ax, ax
	jnz	@@done
	int	3
@@bios:
	shr	di, 1			; words
	rcr	si, 1
	mov	word ptr es:__EXTGDT[SOURCE_BASE], ax
	mov	es:__EXTGDT[SOURCE_BASE+2], dl
	mov	word ptr es:__EXTGDT[TARGET_BASE], bx
	mov	es:__EXTGDT[TARGET_BASE+2], cl
	mov	cx, si
	lea	si, __EXTGDT
	mov	ah, 87h			; move words
	int	15h
	jae	@@done
	int	3
@@done:
	pop	es
	pop	ds
	ret
__EXTCOPY	ENDP

; the next two are like what a program that uses EMS itself would need around an overlay call. Nothing calls
; them. They return 0, or the manager's error.
; int far __EmsSaveMap(void): saves the page map for our handle, if there is one.
__EmsSaveMap	PROC	FAR
	mov	ax, _OVRGROUP_
	mov	es, ax
	mov	ax, es:__EmsHandle
	or	ax, ax
	jz	@@done
	mov	dx, ax
	mov	ah, 47h
	int	67h
@@done:
	mov	al, ah
	mov	ah, 0
	ret
__EmsSaveMap	ENDP

; int far __EmsRestoreMap(void)
__EmsRestoreMap	PROC	FAR
	mov	ax, _OVRGROUP_
	mov	es, ax
	mov	ax, es:__EmsHandle
	or	ax, ax
	jz	@@done
	mov	dx, ax
	mov	ah, 48h
	int	67h
@@done:
	mov	al, ah
	mov	ah, 0
	ret
__EmsRestoreMap	ENDP
_OVRTEXT_	ENDS
	END
