; opts: /mx
; VIDEO.ASM: finds out what display and what computer the program runs on
	locals
	nosmart
	include	WINMAN.INC

DGROUP	group	_DATA
_DATA	segment	word public 'DATA'
; an EGA's switches 0 to 5 (and 6 to 11): its screen
egadisplays	dw	S_COLOUR, S_ENHANCED, S_MONO, S_COLOUR, S_ENHANCED, S_MONO
; a VGA BIOS's display codes: the kinds of display and screen
vgadisplays	dw	0, 0
	dw	D_MDA, S_MONO
	dw	D_CGA, S_COLOUR
	dw	0, 0
	dw	D_EGA, S_ENHANCED
	dw	D_EGA, S_MONO
	dw	0, 0
	dw	D_VGA, S_ANALOGMONO
	dw	D_VGA, S_ANALOG
	dw	0, 0
	dw	D_MCGA, S_ENHANCED
	dw	D_MCGA, S_ANALOGMONO
	dw	D_MCGA, S_ANALOG
; what to try; one that has an answer turns others off
probes	db	1
	dw	ASKVGA
	db	1
	dw	ASKEGA
	db	1
	dw	LOOKFORCGA
	db	1
	dw	LOOKFORMDA
video7	dd	0c0000030h		; the VGA's ROM
	db	' 761295520', 0
machinebyte	dd	0f000fffeh
machinebytes	db	0ffh, 0feh, 0fdh, 0fch, 2dh, 9ah, 0f8h, 0	; PC, XT, PCjr, AT, Compaq, Compaq Plus, PS/2
machinebits	dw	1, 2, 4, 8, 10h, 30h, 40h, 0
compaq	dd	0f000ffeah
	db	'COMPAQ', 0
known	dw	4 dup (0)		; V_KIND to V_SCREEN2, once they are known
known2	db	0			; and V_EQUIPMENT
_DATA	ends

	assume	cs:_TEXT, ds:DGROUP

_TEXT	segment	word public 'CODE'
	public	GETVIDEOINFO, ADDDISPLAY, ASKVGA, ASKEGA, LOOKFORCGA, LOOKFORMDA, TESTCRTC
	public	ORDERDISPLAYS, CHECKSECOND, CHECKDISPLAYS, CHECKDISPLAY, COPYBIOSDATA, FINDMACHINE, FINDMODE
	public	MODEOFMONO, COMPARETEXT, TIMERETRACE
	extrn	FIXSHAPE:near

; GETVIDEOINFO(struct videoinfo far *info): find out what display the computer has. It looks once, and after that
; only at the BIOS's data
INFO	=	4
GETVIDEOINFO	proc	near
	push	bp
	mov	bp, sp
	push	bx
	push	si
	push	di
	push	ds
	push	es
	mov	ax, DGROUP
	mov	ds, ax
	les	di, [bp+INFO]
	call	COPYBIOSDATA
	mov	al, [known2]
	mov	es:[di+V_EQUIPMENT], al
	mov	ax, [known+6]
	mov	es:[di+V_SCREEN2], ax
	mov	ax, [known+4]
	mov	es:[di+V_SCREEN], ax
	mov	ax, [known+2]
	mov	es:[di+V_KIND2], ax
	mov	ax, [known]
	mov	es:[di+V_KIND], ax
	or	ax, ax
	je	@@1
	call	ORDERDISPLAYS
	jmp	short @@4
@@1:
	mov	cx, 4
	lea	si, [probes]
@@2:
	cld
	lodsb
	test	al, al
	lodsw
	je	@@3
	push	si
	push	cx
	call	ax
	pop	cx
	pop	si
@@3:
	loop	@@2
	call	ORDERDISPLAYS
	call	CHECKSECOND
	call	CHECKDISPLAYS
	call	FINDMACHINE
	mov	ax, es:[di+V_KIND]
	mov	[known], ax
	mov	ax, es:[di+V_KIND2]
	mov	[known+2], ax
	mov	ax, es:[di+V_SCREEN]
	mov	[known+4], ax
	mov	ax, es:[di+V_SCREEN2]
	mov	[known+6], ax
	mov	al, es:[di+V_EQUIPMENT]
	mov	[known2], al
@@4:
	call	FINDMODE
	pop	es
	pop	ds
	pop	di
	pop	si
	pop	bx
	pop	bp
	ret	4
GETVIDEOINFO	endp

; es:di = info: note display AX with screen BX as the first, or as the second when there is one already
ADDDISPLAY	proc	near
	push	si
	lea	si, [di+V_KIND]
	cmp	byte ptr [si], 0
	je	@@1
	lea	si, [di+V_KIND2]
@@1:
	mov	[si], ax
	mov	[si+2], bx
	pop	si
	ret
ADDDISPLAY	endp

; ask a VGA BIOS
ASKVGA	proc	near
	mov	ax, 1a00h
	int	10h
	cmp	al, 1ah
	jne	@@3
	mov	cx, bx
	mov	bh, 0
	or	ch, ch
	je	@@1
	mov	bl, ch
	shl	bx, 1
	shl	bx, 1
	mov	ax, [bx+vgadisplays]
	mov	es:[di+V_KIND2], ax
	mov	ax, [bx+vgadisplays+2]
	mov	es:[di+V_SCREEN2], ax
	mov	bl, cl
	mov	bh, 0
@@1:
	shl	bx, 1
	shl	bx, 1
	mov	ax, [bx+vgadisplays]
	mov	es:[di+V_KIND], ax
	mov	ax, [bx+vgadisplays+2]
	mov	es:[di+V_SCREEN], ax
	mov	al, 0
	mov	[probes+6], al
	mov	[probes+3], al
	mov	[probes+9], al
	lea	bx, [di+V_KIND]
	test	word ptr [bx], 1
	jne	@@2
	lea	bx, [di+V_KIND2]
	test	word ptr [bx], 1
	je	@@3
@@2:
	mov	word ptr [bx], 0
	mov	byte ptr [probes+9], 0ffh
@@3:
	mov	byte ptr [probes], 0
	ret
ASKVGA	endp

; ask an EGA BIOS
ASKEGA	proc	near
	mov	bl, 10h
	mov	ah, 12h
	int	10h
	cmp	bl, 10h
	je	@@2
	mov	ax, 4
	lea	bx, [egadisplays]
	and	cx, 0feh
	add	bx, cx
	mov	bx, [bx]
	call	ADDDISPLAY
	test	bx, 1
	jne	@@1
	mov	byte ptr [probes+6], 0
	jmp	short @@2
@@1:
	mov	byte ptr [probes+9], 0
@@2:
	mov	byte ptr [probes+3], 0
	ret
ASKEGA	endp

; is there a 6845 at the ports of a CGA?
LOOKFORCGA	proc	near
	mov	dx, 3d4h
	call	TESTCRTC
	jb	@@1
	mov	ax, 2
	mov	bx, 2
	call	ADDDISPLAY
@@1:
	mov	byte ptr [probes+6], 0
	ret
LOOKFORCGA	endp

; is there a 6845 at the ports of a monochrome display? Its status port tells a Hercules from an MDA
LOOKFORMDA	proc	near
	mov	dx, 3b4h
	call	TESTCRTC
	jb	@@4
	mov	cx, 0ffffh
	call	TIMERETRACE
	jcxz	@@1
	mov	dl, 0bah
	in	al, dx
	mov	cl, al
	and	cl, 70h
	mov	ax, 104h
	mov	bx, 4
	cmp	cl, 50h
	je	@@3
	mov	ax, 0c1h
	cmp	cl, 10h
	je	@@2
	mov	ax, 41h
	jmp	short @@2
@@1:
	mov	ax, 1
@@2:
	mov	bx, 1
@@3:
	call	ADDDISPLAY
@@4:
	mov	byte ptr [probes+9], 0
	ret
LOOKFORMDA	endp

; carry: there is no 6845 at port DX
TESTCRTC	proc	near
	mov	al, 0fh
	out	dx, al
	inc	dx
	in	al, dx
	mov	ah, al
	mov	al, 66h
	out	dx, al
	mov	cx, 100h
@@1:
	loop	@@1
	in	al, dx
	xchg	ah, al
	out	dx, al
	cmp	ah, 66h
	je	@@2
	stc
@@2:
	ret
TESTCRTC	endp

; the active display must be the first
ORDERDISPLAYS	proc	near
	cmp	word ptr es:[di+V_KIND2], 0
	je	@@3
	cmp	byte ptr [di+V_BIOSDATA+BIOS_CRTPORT], 0b4h
	je	@@1
	test	word ptr es:[di+V_SCREEN], 1
	je	@@3
	jmp	short @@2
@@1:
	test	word ptr es:[di+V_SCREEN], 1
	jne	@@3
@@2:
	mov	ax, es:[di+V_KIND]
	xchg	es:[di+V_KIND2], ax
	mov	es:[di+V_KIND], ax
	mov	ax, es:[di+V_SCREEN]
	xchg	es:[di+V_SCREEN2], ax
	mov	es:[di+V_SCREEN], ax
@@3:
	ret
ORDERDISPLAYS	endp

; forget the second display when its 6845 does not answer
CHECKSECOND	proc	near
	cmp	word ptr es:[di+V_KIND2], 0
	je	@@2
	mov	dx, 3b4h
	test	word ptr es:[di+V_SCREEN2], 1
	jne	@@1
	mov	dx, 3d4h
@@1:
	call	TESTCRTC
	jae	@@2
	xor	ax, ax
	mov	es:[di+V_KIND2], ax
	mov	es:[di+V_SCREEN2], ax
@@2:
	ret
CHECKSECOND	endp

; look closer at both
CHECKDISPLAYS	proc	near
	lea	bx, [di+V_KIND]
	call	CHECKDISPLAY
	lea	bx, [di+V_KIND2]
	call	CHECKDISPLAY
	ret
CHECKDISPLAYS	endp

; BX = a display: is the CGA a Compaq's, or the VGA a Video-7?
CHECKDISPLAY	proc	near
	test	word ptr [bx], 4
	je	@@1
	lea	ax, [video7]
	call	COMPARETEXT
	mov	ax, 20h
	je	@@2
	jmp	short @@3
@@1:
	test	word ptr [bx], 10h
	je	@@3
	push	bx
	mov	ax, 6f00h
	int	10h
	cmp	bx, 5637h
	mov	ax, 200h
	pop	bx
	jne	@@3
@@2:
	or	[bx], ax
@@3:
	ret
CHECKDISPLAY	endp

; copy the BIOS's data to the info
COPYBIOSDATA	proc	near
	push	si
	push	di
	push	ds
	xor	si, si
	mov	ds, si
	mov	si, 400h
	lea	di, [di+V_BIOSDATA]
	mov	cx, 90h
	shr	cx, 1
	cld
	rep movsw
	pop	ds
	pop	di
	pop	si
	ret
COPYBIOSDATA	endp

; V_EQUIPMENT = a bit for the model of the computer
FINDMACHINE	proc	near
	push	di
	push	es
	lea	di, [machinebyte]
	les	di, [di]
	mov	al, es:[di]
	push	ds
	pop	es
	lea	di, [machinebytes]
	mov	cx, 8
	repne scasb
	dec	di
	lea	ax, [machinebytes]
	sub	di, ax
	shl	di, 1
	mov	ax, [di+machinebits]
	cmp	al, 10h
	je	@@1
	cmp	al, 30h
	je	@@1
	push	ax
	lea	ax, [compaq]
	call	COMPARETEXT
	pop	ax
	jne	@@1
	mov	al, 10h
@@1:
	pop	es
	pop	di
	mov	es:[di+V_EQUIPMENT], al
	ret
FINDMACHINE	endp

; the mode, the size and the memory of the screen
FINDMODE	proc	near
	push	ds
	push	es
	pop	ds
	mov	al, 19h
	test	word ptr [di+V_KIND], 1ch
	je	@@1
	push	ax
	push	di
	push	bp
	push	es
	mov	ax, 1130h
	mov	bh, 0
	mov	dl, 0ffh
	int	10h
	pop	es
	pop	bp
	pop	di
	pop	ax
	inc	dl
	je	@@1
	mov	al, dl
@@1:
	mov	[di+V_ROWS], al
	mov	ax, [di+V_KIND]
	test	ax, 200h
	je	@@2
	mov	ax, 6f04h
	int	10h
	jmp	short @@6
@@2:
	test	ax, 20h
	je	@@5
	mov	al, [di+V_BIOSDATA+BIOS_MODE]
	cmp	al, 4
	jb	@@3
	cmp	al, 7
	jne	@@5
@@3:
	cmp	byte ptr [di+V_BIOSDATA+BIOS_ROWS], 2ch
	jne	@@4
	or	al, 10h
@@4:
	cmp	word ptr [di+V_BIOSDATA+BIOS_COLUMNS], 84h
	jne	@@6
	or	al, 20h
	jmp	short @@6
@@5:
	mov	al, [di+V_BIOSDATA+BIOS_MODE]
	and	al, 7fh
	test	word ptr [di+V_KIND], 40h
	je	@@6
	call	MODEOFMONO
@@6:
	mov	[di+V_MODE], al
	mov	ah, 0
	mov	bx, MONOSCREEN
	cmp	byte ptr [di+V_BIOSDATA+BIOS_CRTPORT], 0b4h
	je	@@7
	mov	bh, 0b8h
	mov	ah, 2
	cmp	al, 0
	je	@@7
	cmp	al, 2
	je	@@7
	mov	ah, 1
@@7:
	mov	[di+V_COLOUR], ah
	mov	[di+V_SEGMENT], bx
	mov	al, 0
	test	word ptr [di+V_KIND], 2
	je	@@8
	test	byte ptr [di+V_EQUIPMENT], 10h
	jne	@@8
	mov	al, 0ffh
@@8:
	mov	[di+V_SNOW], al
	mov	ax, [di+V_BIOSDATA+BIOS_CURSOR]
	mov	dx, [di+V_KIND]
	call	FIXSHAPE
	mov	[di+V_CURSOR], ax
	pop	ds
	ret
FINDMODE	endp

; AL = the mode of a display that is monochrome
MODEOFMONO	proc	near
	mov	ax, 40h
	mov	es, ax
	mov	al, es:[65h]
	test	al, 2
	mov	al, 0fh
	jne	@@1
	mov	al, 7
@@1:
	ret
MODEOFMONO	endp

; zero flag: the text at the far pointer at AX is the one that follows the pointer
COMPARETEXT	proc	near
	push	si
	push	di
	push	es
	mov	di, ax
	les	di, [di+V_KIND]
	mov	si, ax
	add	si, 4
@@1:
	cmp	byte ptr [si], 0
	je	@@2
	cmpsb
	je	@@1
@@2:
	pop	es
	pop	di
	pop	si
	ret
COMPARETEXT	endp

; CX = 0: no retrace within CX looks at a monochrome display's status port; else BX is its length
TIMERETRACE	proc	near
	push	si
	mov	dx, 3bah
	mov	si, cx
	xor	bx, bx
@@1:
	in	al, dx
	test	al, 80h
	loopne	@@1
	jne	@@4
	mov	cx, si
	cli
@@2:
	in	al, dx
	inc	bx
	test	al, 80h
	loope	@@2
	je	@@4
	mov	cx, si
@@3:
	in	al, dx
	inc	bx
	test	al, 80h
	loopne	@@3
@@4:
	sti
	pop	si
	ret
TIMERETRACE	endp

_TEXT	ends
	end
