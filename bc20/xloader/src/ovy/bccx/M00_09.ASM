; M00_09: image 05F8Eh..05FD1h of BCCX.OVY, in code segment F05E60 (between
; R5ALLOC and SETTOP).
;
; The heap's out-of-memory callback: the code of bcc's OOMHAND.C
; (../../../../bcc/src/heap/OOMHAND.C), compiled C in the original, kept here as
; assembler.  Its far calls go to the entry points in STUBS.ASM and its data are
; at BCCX's DGROUP offsets (bccx/symbols.tsv).

	.286p
	locals

; DGROUP offsets (bccx/symbols.tsv)
OPTION_ERROR_LIMIT	equ	1719h	; byte
SESSION_PHASE		equ	1504h	; word: 0 while the options are read
NAME_POOL_SEG		equ	7A4Eh	; word: the name pool's handle
HASH_CHAIN_LINK_SEG	equ	7A56h	; word: the hash-chain pool's handle
MSG_OUT_MEMORY		equ	6	; "Out of memory" (MSG.H)

; far entry points in STUBS.ASM
	extrn	EXIT_2F:far			; 2F:009F
	extrn	FREE_HANDLE_BLOCK:far		; 3F:1E8A
	extrn	_REPORT_FATAL_5F:far		; 5F:00C6
	extrn	_REPORT_ERROR_5F:far		; 5F:010D

F05E60	segment byte public 'CODE'
	assume	cs:F05E60

; ---------------------------------------------------------------------------
; 05F8E _OUT_OF_MEMORY_HANDLER(status, domain): far cdecl, the heap's status hook;
; it looks at neither argument.  Frees the name pool and the hash-chain pool to
; make room, then stops the compiler with "Out of memory": an error and exit(1)
; while SESSION_PHASE is 0, else a fatal error.  It does not return normally.
_OUT_OF_MEMORY_HANDLER:
	push	bp
	mov	bp, sp
	push	ds
	mov	ax, NAME_POOL_SEG
	push	ax
	call	far ptr FREE_HANDLE_BLOCK	; FREE_HANDLE_BLOCK(&NAME_POOL_SEG)
	push	ds
	mov	ax, HASH_CHAIN_LINK_SEG
	push	ax
	call	far ptr FREE_HANDLE_BLOCK	; FREE_HANDLE_BLOCK(&HASH_CHAIN_LINK_SEG)
	cmp	word ptr ds:[SESSION_PHASE], 0
	jne	@@fatal
	mov	byte ptr ds:[OPTION_ERROR_LIMIT], 0
	mov	ax, MSG_OUT_MEMORY
	push	ax
	call	far ptr _REPORT_ERROR_5F	; REPORT_ERROR(MSG_OUT_MEMORY)
	pop	cx
	mov	ax, 1
	push	ax
	call	far ptr EXIT_2F			; EXIT(1)
	jmp	short @@done
@@fatal:
	mov	ax, MSG_OUT_MEMORY
	push	ax
	call	far ptr _REPORT_FATAL_5F	; REPORT_FATAL(MSG_OUT_MEMORY)
	pop	cx
@@done:
	pop	bp
	retf
F05E60	ends
	end
