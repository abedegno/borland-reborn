; opts: /T
; @_DDVTdispatch$qpvi and @_DDVTdispatchNULL$qpvi: the search for a dynamic virtual function, for classes whose virtual table
; is near. The compiler calls the first with the address of the virtual table and the number of the function.
;
; In front of its virtual table a class with such functions has the address of its parent's virtual table (PARENT), the
; count of its own dynamic functions (COUNT) and then, downwards from NUMBERS, their numbers and after these their
; addresses, four bytes each.
; Out: DX:AX, the place that holds the function's address. If neither the class nor a parent has the function, that place
; holds the address of abort(), or for the second NULL.
; match: RULES.ASI is no use here, as its _TEXT is not aligned to words.
IFDEF __MEDIUM__
FARCODE	=	1
ELSEIFDEF __LARGE__
FARCODE	=	1
ELSEIFDEF __HUGE__
FARCODE	=	1
ELSE
FARCODE	=	0
ENDIF
IFDEF __COMPACT__
FARDATA	=	1
ELSEIFDEF __LARGE__
FARDATA	=	1
ELSEIFDEF __HUGE__
FARDATA	=	1
ELSE
FARDATA	=	0
ENDIF
	LOCALS

PARENT	EQU	2
COUNT	EQU	4
NUMBERS	EQU	6

IF FARCODE
DDVT_TEXT	SEGMENT	WORD PUBLIC 'CODE'
	ENDS
TEXTSEG	EQU	<DDVT_TEXT>
ARGS	EQU	6
DIST	EQU	<FAR>
ELSE
_TEXT	SEGMENT	WORD PUBLIC 'CODE'
	ENDS
TEXTSEG	EQU	<_TEXT>
ARGS	EQU	4
DIST	EQU	<NEAR>
ENDIF
_DATA	SEGMENT	WORD PUBLIC 'DATA'
	ENDS
DGROUP	GROUP	_DATA
	ASSUME	CS:TEXTSEG, DS:DGROUP

	EXTRN	_abort:DIST
	PUBLIC	@_DDVTdispatch$qpvi, @_DDVTdispatchNULL$qpvi

TEXTSEG	SEGMENT
noFunction	DD	0
toAbort		DD	_abort

@_DDVTdispatchNULL$qpvi	PROC	DIST
	mov	ax, OFFSET noFunction
	jmp	SHORT search
@_DDVTdispatchNULL$qpvi	ENDP

@_DDVTdispatch$qpvi	PROC	DIST
	mov	ax, OFFSET toAbort
search:
	push	bp
	mov	bp, sp
	push	si
	push	di
	push	ax
	mov	bx, [bp + ARGS]
	push	ds
	pop	es
	std
@@class:
IF FARDATA
	mov	cx, es:[bx - COUNT]
ELSE
	mov	cx, [bx - COUNT]
ENDIF
	jcxz	@@parent
	mov	dx, cx
	mov	ax, [bp + ARGS + 2]		; the function's number
	lea	di, [bx - NUMBERS]
	repne	scasw
	je	@@found
@@parent:
	mov	bx, [bx - PARENT]
	or	bx, bx
	jnz	@@class
	pop	ax
	mov	dx, cs
	jmp	SHORT @@done
@@found:				; DX = the count, CX = the numbers that were not looked at
	shl	dx, 1
	sub	bx, dx			; past the numbers
	shl	cx, 1
	sub	dx, cx			; DX = 2 * (the function's place, from 1)
	shl	dx, 1
	add	dx, COUNT
	sub	bx, dx
	pop	ax
	mov	ax, bx
	mov	dx, es
@@done:	cld
	pop	di
	pop	si
	pop	bp
	ret
@_DDVTdispatch$qpvi	ENDP
	ENDS
	END
