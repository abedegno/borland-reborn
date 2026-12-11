; WINAPP.ASM: a small Windows program for TLINK /Twe with a module definition
; file (padtest input for TLINK). It is linked, not run.
	extrn	INITTASK:far, WAITEVENT:far, INITAPP:far, MESSAGEBOX:far

DGROUP	group	_DATA, _BSS

_TEXT	segment word public 'CODE'
	assume	cs:_TEXT, ds:DGROUP
start:	call	INITTASK
	xor	ax, ax
	push	ax
	call	WAITEVENT
	push	di
	call	INITAPP
	xor	ax, ax
	push	ax
	push	ds
	mov	ax, offset caption
	push	ax
	push	ds
	push	ax
	xor	ax, ax
	push	ax
	call	MESSAGEBOX
	mov	ax, 4C00h
	int	21h

	public	WNDPROC
WNDPROC	proc	far
	push	bp
	mov	bp, sp
	xor	ax, ax
	cwd
	pop	bp
	ret	10
WNDPROC	endp
_TEXT	ends

_TEXT2	segment word public 'CODE'
	assume	cs:_TEXT2
	public	HELPER
HELPER	proc	far
	mov	ax, seg counter
	ret
HELPER	endp
_TEXT2	ends

_DATA	segment word public 'DATA'
	dw	0, 0, 5, 0, 0, 0, 0, 0	; the reserved words Windows wants at DGROUP:0
caption	db	'padtest', 0
counter	dw	0
_DATA	ends

_BSS	segment word public 'BSS'
buffer	db	200 dup (?)
_BSS	ends

	end	start
