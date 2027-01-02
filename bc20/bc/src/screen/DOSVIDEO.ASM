; /* target: seg019 */
; /* place: DOSVIDEO_TEXT seg019:0008 */
; /* place: _BSS DS:8D80 */
; /* opts: /mu */
; /* in 3.0: 16 at 0000 */
; DOSVIDEO.ASM: the way to DOS and to the video BIOS. Both functions take and return the registers of the
; interrupt.

DOS		equ	21h
VIDEO_BIOS	equ	10h
ifdef	BC30
	.286p
	include	EXTENDER.INC
FRAME_SIZE	equ	20		; catchFrame of CATCH.H
else
EXTENDER_CALL	equ	0e310h		; of the DOS extender: see VIDEO_CALL
FRAME_SIZE	equ	14		; catchFrame of CATCH.H
endif
FRAME_SEGMENT	equ	6		; there: -1 when the frame cannot be used
NO_CATCH	equ	-1

_DATA	segment	word public 'DATA'
	extrn	haveExtended:byte
	extrn	abortPending:word	; 1: the user stopped a DOS call that failed (ERRORBOX.C); 2: that is being done
	extrn	abortError:word		; and its error
	extrn	catchDepth:word
_DATA	ends
_BSS	segment	word public 'BSS'
	extrn	dosAtWork:word		; CTRLBRK.C: 1 during the INT 21h here
	extrn	catches:byte
ownBP	dw	?
_BSS	ends

	extrn	USER_BREAK:far		; bcc/src/driver/OPTIONS.C: stops the compiler
	extrn	breakLink:far
	extrn	LONG_JUMP:far

DOSVIDEO_TEXT	segment	byte public 'CODE'
	assume	cs:DOSVIDEO_TEXT, ds:DGROUP
	public	DOS_CALL, VIDEO_CALL

; INT 21h. When the user stopped the call after a critical error, this goes back to the last place that waits for
; an error (CATCH.H). When that place cannot be used it returns with carry and the error.
; bug (read, not run): when no place waits it jumps through catches[-1], which is before the array
DOS_CALL	proc	far
	push	bp
	mov	bp, sp
ifdef	BC30
	push	si
	push	di
	push	si
endif
	push	di
	push	ds
	push	ax
	mov	ax, DGROUP
	mov	ds, ax
	mov	dosAtWork, 1
	pop	ax
	pop	ds
	int	DOS
	push	ds
	push	ax
	pushf
	mov	ax, DGROUP
	mov	ds, ax
	mov	dosAtWork, 0
	cmp	abortPending, 0
	je	good
	push	bx
	push	cx
	push	dx
	push	es
	cmp	abortPending, 1
	ja	stopped			; USER_BREAK calls DOS, too
	inc	abortPending
	call	USER_BREAK		; return only when the compiler and
	call	breakLink		; the linker are not at work
stopped:
	mov	abortPending, 0
	cmp	catchDepth, NO_CATCH
	je	goBack
	mov	ax, catchDepth
	mov	dx, FRAME_SIZE
	imul	dx
	mov	bx, ax
	cmp	word ptr catches[bx+FRAME_SEGMENT], -1
	je	noFrame
goBack:					; LONG_JUMP(&catches[catchDepth], 1)
	push	ds
	mov	ax, catchDepth
	mov	dx, FRAME_SIZE
	imul	dx
	add	ax, offset DGROUP:catches
	push	ax
	mov	ax, 1
	push	ax
	call	LONG_JUMP
noFrame:
	pop	es
	pop	dx
	pop	cx
	pop	bx
	popf
	stc
	pop	ax
	mov	ax, abortError
	jmp	short leave_
good:
	popf
	pop	ax
leave_:
	pop	ds
	pop	di
ifdef	BC30
	pop	si
	pop	di
	pop	si
endif
	pop	bp
	ret
DOS_CALL	endp

; Only here: TASM then writes the two fixups in DOS_CALL that need it at the end, and the .EXE has its relocations in that order
DGROUP	group	_DATA, _BSS

; INT 10h; keeps SI, DI and BP, which some BIOSes do not. In extended memory function 6Fh goes to the DOS extender
; instead, with the address of the registers; what it does there is not known
VIDEO_CALL	proc	far
	push	bp
	mov	bp, sp
	push	si
	push	di
	mov	ownBP, bp
	cmp	ah, 6fh
	je	byExtender
	jmp	bios
byExtender:
	push	ax
	push	es
	mov	ax, DGROUP
	mov	es, ax
	assume	es:DGROUP
	cmp	es:haveExtended, 0
	assume	es:nothing
	pop	es
	pop	ax
	je	bios
ifdef	BC30
	REAL_INTERRUPT VIDEO_BIOS
else
	push	es
	push	ds
	push	di
	push	si
	pushf
	push	dx
	push	cx
	push	bx
	push	ax
	mov	dx, sp
	push	ss
	pop	ds
	mov	bx, 8
	mov	ax, EXTENDER_CALL
	int	DOS
	pop	ax
	pop	bx
	pop	cx
	pop	dx
	popf
	pop	si
	pop	di
	pop	ds
	pop	es
endif
	jmp	short done
bios:
	int	VIDEO_BIOS
done:
	mov	bp, ownBP
	pop	di
	pop	si
	pop	bp
	ret
VIDEO_CALL	endp

DOSVIDEO_TEXT	ends
	end
