; SERVER.ASM: server functions for the task, the protected-mode program.  It calls them with INT 41h; the kernel then stops the task, and
; main (MAIN.C) calls serveTask.  In turn a server function can ask the task something (askTask).
;
; Only BCX.OVY, the protected-mode IDE, uses this, for its debugger: DEBUGGER.ASM and PROGRAM.ASM have the functions.
	.286p
	LOCALS
	INCLUDE	LOADER.INC

REQUEST_DONE	EQU	-1

; MAIN.C's struct task_regs: the task's state segment, as the kernel gives it (an 80286 one)
state		STRUC
		DB	0Eh DUP (?)
tIP		DW	?
		DW	?		; the flags
tAX		DW	?
tCX		DW	?
tDX		DW	?
tBX		DW	?
tSP		DW	?
tBP		DW	?
tSI		DW	?
tDI		DW	?
tES		DW	?
tCS		DW	?
tSS		DW	?
tDS		DW	?
state		ENDS

; an entry of serverTable
entry		STRUC
firstNumber	DW	?
lastNumber	DW	?
serves		DD	?		; called with BX less firstNumber
entry		ENDS
SERVED_SIZE	EQU	SIZE entry
SERVER_TABLE_SIZE	EQU	2 * SERVED_SIZE	; in HOOKS.ASM and PROGRAM.ASM

	PUBLIC	_serveTask, askTask

_DATA	SEGMENT	BYTE PUBLIC 'DATA'
_DATA	ENDS
_BSS	SEGMENT	WORD PUBLIC 'BSS'
	EXTRN	_our_task_regs:state, _tss_sel:WORD	; MAIN.C
_BSS	ENDS
DGROUP	GROUP	_DATA, _BSS
	EXTRN	_task:WORD			; MAIN.C
	EXTRN	__psp:WORD, __envseg:WORD	; C0

SERVER_DATA	SEGMENT BYTE PUBLIC 'CODE'	; DEBUGGER.ASM
	EXTRN	serverBP:WORD, serverSP:WORD, servedTask:WORD, taskState:WORD, loaderPsp:WORD, loaderEnvironment:WORD
	EXTRN	served:requestRegisters, keptStack:BYTE, keptSP:WORD, keptBP:WORD, keptWords:WORD, askedAt:DWORD
SERVER_DATA	ENDS

SERVER_TABLES	SEGMENT PARA PUBLIC 'CODE'
SERVER_TABLES	ENDS

ifdef	TLINKX
SERVER_TEXT	SEGMENT PARA PUBLIC 'CODE'
else
SERVER_TEXT	SEGMENT BYTE PUBLIC 'CODE'
endif
	ASSUME	CS:SERVER_TEXT, DS:SERVER_DATA

; between MAIN.C's our_task_regs and the registers at ES:DI
fromTask:
	mov	si, offset DGROUP:_our_task_regs
	push	ds
	mov	ax, DGROUP
	mov	ds, ax
	mov	ax, [si].tAX
	mov	es:[di].qAX, ax
	mov	ax, [si].tBX
	mov	es:[di].qBX, ax
	mov	ax, [si].tCX
	mov	es:[di].qCX, ax
	mov	ax, [si].tDX
	mov	es:[di].qDX, ax
	mov	ax, [si].tSI
	mov	es:[di].qSI, ax
	mov	ax, [si].tDI
	mov	es:[di].qDI, ax
	mov	ax, [si].tSP
	mov	es:[di].qSP, ax
	mov	ax, [si].tBP
	mov	es:[di].qBP, ax
	mov	ax, [si].tIP
	mov	es:[di].qIP, ax
	mov	ax, [si].tCS
	mov	es:[di].qCS, ax
	mov	ax, [si].tSS
	mov	es:[di].qSS, ax
	mov	ax, [si].tDS
	mov	es:[di].qDS, ax
	mov	ax, [si].tES
	mov	es:[di].qES, ax
	pop	ds
	ret
toTask:
	mov	si, offset DGROUP:_our_task_regs
	push	ds
	mov	ax, DGROUP
	mov	ds, ax
	mov	ax, es:[di].qAX
	mov	[si].tAX, ax
	mov	ax, es:[di].qBX
	mov	[si].tBX, ax
	mov	ax, es:[di].qCX
	mov	[si].tCX, ax
	mov	ax, es:[di].qDX
	mov	[si].tDX, ax
	mov	ax, es:[di].qSI
	mov	[si].tSI, ax
	mov	ax, es:[di].qDI
	mov	[si].tDI, ax
	mov	ax, es:[di].qSP
	mov	[si].tSP, ax
	mov	ax, es:[di].qBP
	mov	[si].tBP, ax
	mov	ax, es:[di].qIP
	mov	[si].tIP, ax
	mov	ax, es:[di].qCS
	mov	[si].tCS, ax
	mov	ax, es:[di].qSS
	mov	[si].tSS, ax
	mov	ax, es:[di].qDS
	mov	[si].tDS, ax
	mov	ax, es:[di].qES
	mov	[si].tES, ax
	pop	ds
	ret

; int serveTask(void): the task has asked for a server function, with INT 41h and the number in BX.  Calls it, with DS as SERVER_DATA
; and SI as `served`; the task's registers are there, and go back to MAIN.C's our_task_regs.  Gives 0, or 1 when there is no such
; function.  REQUEST_DONE is not a function but the task's answer to askTask: the server function goes on where it was
	assume	ds:DGROUP
_serveTask:
	push	ds
	mov	bx, SERVER_DATA
	mov	es, bx
	mov	ax, DGROUP:_tss_sel
	mov	es:taskState, ax
	mov	ax, DGROUP:_task
	mov	es:servedTask, ax
	mov	ax, DGROUP:__psp
	mov	es:loaderPsp, ax
	mov	ax, DGROUP:__envseg
	mov	es:loaderEnvironment, ax
	mov	ds, bx
	assume	ds:SERVER_DATA
	mov	si, offset DGROUP:_our_task_regs
	mov	ax, DGROUP
	mov	es, ax
	mov	bx, es:[si].tBX
	cmp	bx, REQUEST_DONE
	je	@@answered
	mov	serverBP, bp
	mov	serverSP, sp
	mov	di, offset served
	push	ds
	pop	es
	call	fromTask
	mov	dx, SERVER_TABLE_SIZE
	and	dx, dx
	je	@@noFunction
	mov	ax, SERVER_TABLES
	mov	es, ax
	xor	di, di
@@tryEntry:	cmp	bx, es:[di].firstNumber
	jb	@@nextEntry
	cmp	bx, es:[di].lastNumber
	jbe	@@found
@@nextEntry:	add	di, SERVED_SIZE
	cmp	di, dx
	jb	@@tryEntry
@@noFunction:	mov	ax, 1
	pop	ds
	retf
@@found:	mov	si, offset served
	sub	bx, es:[di].firstNumber
	call	es:[di].serves
	mov	di, offset served
	push	ds
	pop	es
	call	toTask
	xor	ax, ax
	pop	ds
	retf
@@answered:	mov	di, keptSP
	mov	sp, di
	mov	ax, ss
	mov	es, ax
	mov	cx, keptWords
	mov	si, offset keptStack
	rep movsw
	les	di, askedAt
	call	fromTask
	mov	bp, keptBP
	mov	di, word ptr askedAt
	retf

; Asks the task something, from inside a server function.  ES:DI are the registers for the request.  The task can only work when main
; lets it, so everything that the server function has on the stack is kept in keptStack, and serveTask returns to main as if the
; function had ended.  The task answers with REQUEST_DONE; then the stack is as before, and the answer is in the registers at ES:DI
askTask:
	mov	word ptr askedAt, di
	mov	word ptr askedAt+2, es
	call	toTask
	mov	keptSP, sp
	mov	keptBP, bp
	mov	si, sp
	mov	cx, serverBP
	add	cx, 6	; the frame of main too, up to its arguments
	sub	cx, si
	shr	cx, 1
	mov	keptWords, cx
	mov	di, offset keptStack
	push	ds
	push	ss
	pop	ds
	pop	es
	rep movsw
	push	es
	pop	ds
	mov	sp, serverSP
	mov	bp, serverBP
	xor	ax, ax
	pop	ds
	retf
SERVER_TEXT	ENDS
	END
