; VECTORS.INC: the vectors of the program that is being debugged, and its overlays (HOOKS.ASM; in 3.0 DEBUGGER.ASM).

; prepareVectors(int): pascal; the argument is not used.  The program has been loaded, and is about to begin.  It gets the vectors
; that it would have without the debugger
; bug: oldBreakHandler gets its two words the wrong way round, so breakHandler's jump to it goes astray
prepareVectors:
	push	bp
	mov	bp, sp
	push	si
	push	di
	push	ds
	mov	ds, serverData
ifndef	BC30
	mov	ax, [bp+6]
endif
	mov	ax, stopped.rDS	; at its start DS is its prefix
	mov	programPsp, ax
	or	stopped.rFlags, INTERRUPT_FLAG
	mov	es, ax
	mov	es, word ptr es:[PSP_PARENT]
	les	si, dword ptr es:[PSP_STACK]
	mov	parentDosStack, si
	mov	parentDosStack+2, es
	mov	stubSegment, 0FFFFh
	mov	holdEntry, 0
	mov	es, serverData
	xor	ax, ax
	mov	ds, ax
	xor	si, si
	mov	di, offset programVectors
	mov	cx, VECTOR_WORDS
	rep	movsw
	push	word ptr ds:[BREAK_VECTOR+2]
	push	word ptr ds:[BREAK_VECTOR]
	mov	ax, HOOKS_TEXT
	mov	ds, ax
	assume	ds:HOOKS_TEXT
	pop	word ptr oldBreakHandler+2	; the offset
	pop	word ptr oldBreakHandler
; INT 21h comes here first
	mov	di, offset programVectors + 21h * 4
	mov	ax, es:[di]
	mov	word ptr oldDos, ax
	mov	ax, es:[di+2]
	mov	word ptr oldDos+2, ax
	mov	ax, offset dosHandler
	stosw
	mov	ax, HOOKS_TEXT
	stosw
	pop	ds
	assume	ds:SERVER_DATA
	pop	di
	pop	si
	pop	bp
	retf	2

; The overlay manager of the program calls it: AX is OVERLAY_ENTER, OVERLAY_LEAVE or something else, ES the overlay's stub, or for
; OVERLAY_ENTER ES:BX where it goes on.  Takes the traps in the overlay out, or puts them in
overlayHook:
	push	ds
	mov	ds, cs:dataSegment
	and	ax, ax
	je	@@toEnter
	cmp	ax, OVERLAY_LEAVE
	je	@@moved
	test	breakFlags, BREAK_END
	je	@@moved
	pop	ds
	retf
@@toEnter:
ifdef	BC30
	jmp	@@enter
else
	jmp	short @@enter
endif
@@moved:
	mov	codeSegment, es
	push	bx
	push	ax
	mov	dx, es
	CALL_FAR	findCodeFar
	pop	bx
	mov	cx, userTrapCount
	jcxz	@@tryStepTraps
	push	ds
	lds	si, userTraps
@@nextUserTrap:
	cmp	dx, word ptr [si].trapAt+2
	jne	@@userTrapDone
	mov	di, word ptr [si].trapAt
	cmp	bx, OVERLAY_LEAVE
	je	@@userTrapOut
	mov	al, es:[di]
	mov	[si].trapByte, al
	mov	byte ptr es:[di], INT3_CODE
	jmp	short @@userTrapDone
@@userTrapOut:
	cmp	byte ptr es:[di], INT3_CODE
	jne	@@userTrapDone
	mov	al, [si].trapByte
	stosb
@@userTrapDone:
	add	si, TRAP_SIZE
	loop	@@nextUserTrap
	pop	ds
@@tryStepTraps:
	mov	cx, stepTrapCount
	jcxz	@@trapsDone
	push	ds
	lds	si, stepTraps
@@nextStepTrap:
	cmp	dx, word ptr [si].trapAt+2
	jne	@@stepTrapDone
	mov	di, word ptr [si].trapAt
	cmp	bx, OVERLAY_LEAVE
	je	@@stepTrapOut
	mov	al, es:[di]
	mov	[si].trapByte, al
	mov	byte ptr es:[di], INT3_CODE
	jmp	short @@stepTrapDone
@@stepTrapOut:
	cmp	byte ptr es:[di], INT3_CODE
	jne	@@stepTrapDone
	mov	al, [si].trapByte
	stosb
@@stepTrapDone:
	add	si, TRAP_SIZE
	loop	@@nextStepTrap
	pop	ds
@@trapsDone:
	pop	bx
; a single step wants to stop where the overlay is entered
@@enter:
	cmp	holdEntry, 0
	je	@@noEntry
	cmp	bx, 0FFFFh
	je	@@noEntry
	mov	di, bx
	mov	bl, es:[di]
	xor	bh, bh
	mov	byte ptr es:[di], INT3_CODE
	mov	word ptr entryAt, di
	mov	word ptr entryAt+2, es
@@noEntry:
	mov	entryByte, bx
	pop	ds
	retf
