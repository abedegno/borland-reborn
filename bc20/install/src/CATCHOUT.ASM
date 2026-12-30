; opts: /mx
; CATCHOUT.ASM: while RULES.C runs a program for a CMD_RUNNOTE, take its output from DOS (int 21h) and hand it
; to a function. It stays away from the output to files: only handles 1 and 2 of function 40h, and the functions
; 2 and 6 that write a character. The variables are in the code segment, where the interrupt can find them

; the segment begins behind the rest of the code; Turbo C++ 1.01's INSTALL.EXE shows that it is not aligned to 16
CATCHOUT_TEXT	segment	word public 'CODE'
	assume	cs:CATCHOUT_TEXT
	public	_catchoutput, _releaseoutput

oldint21	dw	0, 0
outputfunction	dw	0, 0		; void far function(char far *text, int length)
character	db	0

INT21		=	21h * 4		; its interrupt vector

newint21	proc	far
	pushf
	cmp	ah, 40h			; write CX bytes from ds:dx to the handle BX
	jne	@@other
	cmp	bx, 2
	ja	@@other
	cmp	bx, 0
	jne	@@write
@@other:
	; bug: function 6 has its character in DL, as 2 has, not CX characters at ds:dx
	cmp	ah, 6
	je	@@write
	cmp	ah, 2
	je	@@character
	popf
	jmp	dword ptr cs:[oldint21]

@@write:
	popf
	push	bx
	push	si
	push	di
	push	es
	push	cx
	push	ds
	push	dx
@@show:
	push	cx			; the function's arguments
	push	ds
	push	dx
	call	dword ptr cs:[outputfunction]
	pop	dx
	pop	ds
	pop	cx
	pop	dx
	pop	ds
	pop	cx
	pop	es
	pop	di
	pop	si
	pop	bx
	mov	ax, cx			; everything is written
	clc
	ret	2			; keeps the carry flag

@@character:
	popf
	push	bx
	push	si
	push	di
	push	es
	push	cx
	push	ds
	push	dx
	mov	cs:[character], dl
	mov	dx, offset character
	push	cs
	pop	ds
	mov	cx, 1
	jmp	@@show
newint21	endp

; void far catchoutput(void (far *function)(char far *text, int length))
_catchoutput	proc	far
	push	bp
	mov	bp, sp
	push	es
	push	di
	mov	ax, [bp+6]
	mov	cs:[outputfunction], ax
	mov	ax, [bp+8]
	mov	cs:[outputfunction+2], ax
	mov	ax, 0
	mov	es, ax
	mov	di, INT21
	mov	ax, es:[di]
	mov	cs:[oldint21], ax
	mov	ax, es:[di+2]
	mov	cs:[oldint21+2], ax
	mov	word ptr es:[di], offset newint21
	mov	word ptr es:[di+2], CATCHOUT_TEXT
	pop	di
	pop	es
	pop	bp
	ret
_catchoutput	endp

; void far releaseoutput(void)
_releaseoutput	proc	far
	push	es
	push	di
	mov	ax, 0
	mov	es, ax
	mov	di, INT21
	mov	ax, cs:[oldint21]
	mov	es:[di], ax
	mov	ax, cs:[oldint21+2]
	mov	es:[di+2], ax
	pop	di
	pop	es
	ret
_releaseoutput	endp

CATCHOUT_TEXT	ends
	end
