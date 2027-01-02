; HANDLERS.INC: the interrupt handlers that stop the program (HOOKS.ASM; in 3.0 DEBUGGER.ASM).

; INT 1 and INT 3 while the program runs
traceHandler:
	push	ds
	mov	ds, cs:dataSegment
	cmp	expected, EXPECT_TRACE
	je	stopProgram
	pop	ds
	iret

int3Handler:
	push	ds
	mov	ds, cs:dataSegment
	cmp	expected, EXPECT_INT3
	je	stopProgram
	pop	ds
	iret

stopProgram	label	near
; the stack has DS, IP, CS and the flags of the program
	push	bx
	mov	bx, offset stopped
	mov	[bx].rAX, ax
	pop	[bx].rBX
	mov	[bx].rCX, cx
	mov	[bx].rDX, dx
	mov	[bx].rSI, si
	mov	[bx].rDI, di
	mov	[bx].rBP, bp
	pop	[bx].rDS
	mov	[bx].rES, es
	pop	[bx].rIP
	pop	[bx].rCS
	pop	[bx].rFlags
	mov	[bx].rSS, ss
	mov	[bx].rSP, sp
	cli
	mov	ss, handlerSS
	mov	sp, handlerSP
	sti
	mov	bp, handlerBP
	and	[bx].rFlags, not TRACE_FLAG
	dec	stopped.rIP	; back to the INT 3; after INT 1 DEBUGGER.ASM adds it again
	cld
	retf	; to the caller of switchToProgram

; INT 9.  The program's handler does the work, and INT 1Bh is breakHandler meanwhile
keyboardHandler:
	push	ds
	push	di
	xor	di, di
	mov	ds, di
	mov	di, BREAK_VECTOR
	push	word ptr [di]
	push	word ptr [di+2]
	cli
	mov	word ptr [di], offset breakHandler
	mov	[di+2], cs
	pushf
	call	cs:oldKeyboard
	cli
	pop	word ptr [di+2]
	pop	word ptr [di]
	cmp	cs:breakPending, 0
	je	@@noBreak
; the BIOS has put a key into its queue for Ctrl-Break
	and	byte ptr ds:[BIOS_BREAK], 7Fh
	mov	cs:breakPending, 0
	push	ax
	push	bx
	push	si
	xor	ah, ah	; KEY_READ
	int	16h
	pop	si
	pop	bx
	pop	ax
@@noBreak:
	pop	di
	mov	ds, cs:dataSegment
	test	breakFlags, BREAK_PRESSED
	jne	breakNow
endInterrupt	label	near
	pop	ds
	iret

; INT 1Bh during INT 9.  A second Ctrl-Break also goes to the handler from before the loader
breakHandler:
	push	ds
	mov	ds, cs:dataSegment
	or	breakFlags, BREAK_PRESSED
	test	breakFlags, BREAK_END or BREAK_SEEN
	jne	@@secondBreak
	mov	cs:breakPending, 1
	mov	lineFound, 1	; line 1, unless DEBUGGER.ASM finds one
	mov	lineFound+2, 0
	pop	ds
	iret
@@secondBreak:
	or	breakFlags, BREAK_END
	pop	ds
	jmp	cs:oldBreakHandler

breakNow	label	near
; Ctrl-Break has been pressed: stops the program, but not in DOS or the BIOS.  DS of the program is on the stack
	or	breakFlags, BREAK_SEEN
	cmp	inSystem, 0
	jne	endInterrupt
breakOutside	label	near
; also from returnToProgram
	push	bx
	test	breakFlags, BREAK_END
	jne	@@interruptProgram
	cmp	hasSymbols, 0
	jne	@@interruptProgram
	mov	breakFlags, BREAK_END or BREAK_SEEN
	pop	bx
	nop
	jmp	endInterrupt
@@interruptProgram:
ifdef	BC30
	jmp	programInterrupted
else
	jmp	far ptr programInterrupted
endif

diskHandler:
	push	ds
	mov	ds, cs:dataSegment
	inc	inSystem
	pop	ds
	pushf
	call	cs:oldDisk
	jmp	short returnToProgram

videoHandler:
	push	ds
	mov	ds, cs:dataSegment
	inc	inSystem
	pop	ds
	pushf
	call	cs:oldVideo
	jmp	short returnToProgram

; INT 21h.  While DOS_EXEC works, the calls of the other program are not counted
dosHandler:
	push	ds
	mov	ds, cs:dataSegment
	cmp	inExec, 0
	jne	@@passOn
	inc	inSystem
	cmp	ah, DOS_EXEC
	je	@@execProgram
	pop	ds
	push	bp
	mov	bp, sp
	push	word ptr [bp+6]	; DOS sees the flags of the caller
	popf
	pop	bp
	pushf
	call	cs:oldDos

returnToProgram	label	near
; back to the program, with the flags of DOS or the BIOS, but its own interrupt flag
	push	bp
	mov	bp, sp
	push	ax
	pushf
	pop	ax
	and	word ptr [bp+6], INTERRUPT_FLAG
	or	[bp+6], ax
	pop	ax
	pop	bp
	push	ds
	mov	ds, cs:dataSegment
	dec	inSystem
	test	breakFlags, BREAK_PRESSED
	jne	@@wasPressed
@@returnNow:
	pop	ds
	iret
@@passOn:
	pop	ds
	jmp	cs:oldDos
@@execProgram:
	inc	inExec
	pop	ds
	pushf
	call	cs:oldDos
	push	ds
	mov	ds, cs:dataSegment
	pushf
	dec	inExec
	popf
	pop	ds
	jmp	returnToProgram
@@wasPressed:
	cmp	inSystem, 0
	jne	@@returnNow
	jmp	breakOutside
