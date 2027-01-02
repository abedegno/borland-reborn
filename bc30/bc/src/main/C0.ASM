; /* in 3.0: 1 at 0000, with tables in the code */
; /* opts in 3.0: /ml */
; C0.ASM: the start of the program. It empties the variables that start as 0, makes argv from the command line on the stack
; and calls main(argc, argv). CPP.EXE and BCC.EXE have another version of the same file (bc30/cpp/src/driver/C0.ASM).
		.286p
		locals

BOSS_SERVICE	equ	0FB42h		; INT 2Fh, the DOS extender
GET_MODE	equ	1

DGROUP		group	_DATA, _BSS, _BSSEND, _STACK
_DATA		segment	word public 'DATA'
		public	ERRNO, HEAP_START, HEAP_LIMIT, HEAP_NEXT, ENVIRONMENT_SEGMENT
		public	LIBRARY_PSP, PROGRAM_SEGMENT, EXTENDER_MODE, EXT_SEGMENT, EXT_FIRST_PARAGRAPH
ERRNO		dw	0		; the last error of the library; the IDE has one more, RTL_ERRNO
HEAP_START	dd	0		; these three are of the compiler; the IDE has no use for them
HEAP_LIMIT	dd	0
HEAP_NEXT	dd	0
		dw	2 dup (0)
LIBRARY_PSP	dw	0		; the program segment prefix; _exec of the library uses this one
ENVIRONMENT_SEGMENT dw	0		; the environment's segment
PROGRAM_SEGMENT	dw	0		; the prefix again
		dw	offset DGROUP:BSS_END
EXTENDER_MODE	db	0		; what runs the program: cl from GET_MODE
EXT_SEGMENT	dw	0
EXT_FIRST_PARAGRAPH dw	0
		db	8 dup (0)
; nothing prints these two
real_text	db	10, 13, 'BC: Real Mode', 10, 13, '$'
protected_text	db	10, 13, 'BC: Protected Mode', 10, 13, '$'
stack_top	dw	0		; only set here
		dd	stack_top	; nobody uses it
_DATA		ends
_BSS		segment	word public 'BSS'
BSS_START	label	byte
_BSS		ends
_BSSEND		segment	byte public 'BSSEND'
BSS_END		label	byte
_BSSEND		ends
_STACK		segment	para stack 'STACK'
STACK_START	label	byte
_STACK		ends

		extrn	_main:far

CODE0		segment	byte public 'CODE'
		assume	cs:CODE0
		public	_C0_TERMINATE, C0_INT_DISPATCH_HANDLER

START:		jmp	short @@begin
		db	0, 0, 0, 0, 1, 0, 2	; not used; the meaning is unknown
@@begin:	mov	dx, DGROUP
		mov	es, dx
		assume	es:DGROUP
		mov	di, sp
		mov	es:PROGRAM_SEGMENT, ds
		push	di
		xor	ax, ax
		mov	cx, offset DGROUP:BSS_END
		mov	di, offset DGROUP:BSS_START
		sub	cx, di
		rep stosb
		mov	bx, ss			; the paragraph behind the stack; the next INT 2Fh makes no use of it
		pop	di
		mov	ax, di
		add	ax, 15
		shr	ax, 1
		shr	ax, 1
		shr	ax, 1
		shr	ax, 1
		add	bx, ax
		mov	ax, offset DGROUP:STACK_START
		add	ax, 20h
		mov	es:stack_top, ax
		push	bx
		push	dx
		push	es
		mov	bx, GET_MODE
		mov	ax, BOSS_SERVICE
		int	2Fh
		pop	es
		pop	dx
		pop	bx
		mov	es:EXTENDER_MODE, cl
		mov	es:LIBRARY_PSP, ds
		mov	cx, ds:[2Ch]
		mov	es:ENVIRONMENT_SEGMENT, cx

; the command line goes to the stack and becomes the words of argv there, from the last to the first: each word ends with a 0
; and its address is pushed
		mov	ch, 0
		mov	si, 81h
		mov	cl, ds:[80h]
		mov	ax, cx
		sub	di, cx
		dec	di
		and	di, 0FFFEh
		mov	sp, di
		push	ss
		pop	es
		assume	es:nothing
		cld
		rep movsb
		mov	bp, di
		mov	ds, dx
		assume	ds:DGROUP
		mov	es, dx
		mov	cx, ax
		xor	ax, ax			; al: the 0; ah: inside a word
		mov	bx, 1			; argc
		push	ax			; argv ends with a null pointer
		push	ax
		mov	[bp], al
		jcxz	@@end_of_line
@@character:	dec	bp
		cmp	byte ptr [bp], ' '
		je	@@space
		cmp	byte ptr [bp], 9
		je	@@space
		mov	ah, 1
		jmp	short @@next
@@space:	or	ah, ah
		mov	[bp], al
		je	@@next
		inc	bp
		push	ss
		push	bp
		dec	bp
		inc	bx
		xor	ax, ax
@@next:		loop	@@character
@@end_of_line:	or	ah, ah
		je	@@name
		inc	bx
		push	ss
		push	bp

; argv[0]: since DOS 3 the program's name stands after the environment
@@name:		push	ss
		push	bp
		push	bx
		mov	ah, 30h
		int	21h
		pop	bx
		cmp	al, 3
		jb	@@call_main
		pop	ax
		pop	ax
		mov	es, ENVIRONMENT_SEGMENT
		xor	ax, ax
		mov	di, ax
		mov	cx, ax
		dec	cx
@@variable:	repne scasb
		inc	di
		cmp	es:[di-1], al
		jne	@@variable
		inc	di			; over the count of names
		inc	di
		push	es
		push	di
@@call_main:	mov	ax, sp
		push	ss
		push	ax
		push	bx
		xor	bp, bp
		call	_main
		push	ax			; the status, where C0_TERMINATE has its argument
		push	ax
		push	ax

; void far cdecl C0_TERMINATE(int status)
_C0_TERMINATE:	mov	bp, sp
		mov	al, [bp+4]
		mov	ah, 4Ch
		int	21h

; The handler of an interrupt as a gate to near functions of this segment: the byte after the INT is the number of an entry
; of the table, counted from its end. installDispatchVector() (MEMORY.C)
; sets the vector when the table is filled; nothing fills it.
C0_INT_DISPATCH_HANDLER:
		sti
		push	bx
		push	bp
		mov	bp, sp
		push	es
		mov	bx, [bp+4]		; bx, ip, cs and the flags change places
		xchg	bx, [bp+6]
		xchg	bx, [bp+8]
		xchg	bx, [bp+2]
		mov	[bp+4], bx
		les	bx, [bp+6]
		inc	word ptr [bp+6]
		mov	bl, es:[bx]
		mov	bh, 0
		shl	bx, 1
		neg	bx
		mov	bx, cs:[bx+handlers_last]
		xchg	bx, [bp+4]
		pop	es
		pop	bp
		popf
		ret
		even
HANDLER_TABLE	dw	127 dup (9090h)
handlers_last	dw	9090h
		public	HANDLER_TABLE
CODE0		ends
		end	START
