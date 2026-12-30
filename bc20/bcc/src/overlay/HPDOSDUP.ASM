; /* target: CODE_2_RH4682 */
; /* opts: /ml */
; HPDOSDUP.ASM: DOS's duplicate of a file handle, in the style of HPDOSIO.ASM, and three routines
; that only the IDE has.  BC.EXE is made with /dIDE, BCX.OVY with /dIDE /dBCX.  In front of the
; overlay manager (OVRMGR.ASM), but a file of its own: in BC.EXE the relocations of the two stand
; in two groups.

		.186
		locals
DGROUP		group	_DATA
_DATA		segment word public 'DATA'
ifdef IDE
		extrn	HEAP_STATUS:word
endif
_DATA		ends

CODE2		segment byte public 'CODE'
		assume	cs:CODE2
		public	RH_DOS_DUP

; RH_DOS_DUP(handle): near pascal.  DOS function 45h, duplicate a handle.  Returns the new
; handle, or -1 with carry set.
RH_DOS_DUP:
		push	bp
		mov	bp, sp
		mov	bx, word ptr [bp+4]		; handle
		mov	ah, 45h
		int	21h
		jae	@@done
		sbb	ax, ax				; -1
@@done:
		pop	bp
		ret	2

ifndef TC101				; the IDE of 1.01 has only RH_DOS_DUP
ifdef IDE
; No direct call to the next three was found.  The first calls only itself, probably a leftover.
; The other two are DOS's allocate and free (in BCX.OVY the extender's allocate).
DOS_UNUSED:
		push	bp
		mov	bp, sp
		call	DOS_UNUSED
		pop	bp
		ret

ifdef BCX
; DOS_ALLOCATE(long size): far pascal.  Function E800h of the extender, with the size in CX:DX.
; Returns a far pointer to the block.  For size -1 it asks twice, as BC.EXE does; there the first
; call fails and gives the largest size for the second one.
; bug (read, not run): the test for a failure compares 0 with 0, so it never finds one.
DOS_ALLOCATE:
		push	bp
		mov	bp, sp
		sub	sp, 4
		push	ds
		mov	ax, DGROUP
		mov	ds, ax
		assume	ds:DGROUP
		cmp	word ptr [bp+8], -1
		jne	@@sized
		cmp	word ptr [bp+6], -1
		jne	@@sized
		mov	cx, 0FFFFh
		mov	dx, cx
		mov	ax, 0E800h
		int	21h
		mov	ax, 0E800h
		int	21h
		mov	word ptr [bp-4], 0
		mov	word ptr [bp-2], ax
		jmp	short @@allocated
@@sized:
		mov	cx, word ptr [bp+8]
		mov	dx, word ptr [bp+6]
		mov	ax, 0E800h
		int	21h
		mov	word ptr [bp-4], 0
		mov	word ptr [bp-2], ax
		cmp	word ptr [bp-4], 0
		jae	@@allocated
		xor	dx, dx
		xor	ax, ax
		jmp	short @@return
@@allocated:
		mov	dx, word ptr [bp-2]
		mov	ax, word ptr [bp-4]
@@return:
		pop	ds
		assume	ds:nothing
		leave
		retf	4

; DOS_FREE(void far *block): far pascal.  DOS function 49h.  Returns HEAP_STATUS when AX comes
; back as an error number (below 0Ah), else 0.
DOS_FREE:
		push	bp
		mov	bp, sp
		push	ds
		mov	ax, DGROUP
		mov	ds, ax
		assume	ds:DGROUP
		mov	es, word ptr [bp+8]
		mov	ax, 4900h
		int	21h
		cmp	ax, 0Ah
		jae	@@freed
		mov	ax, HEAP_STATUS
		jmp	short @@free_done
@@freed:
		xor	ax, ax
@@free_done:
		pop	ds
		assume	ds:nothing
		pop	bp
		retf	4

else
; DOS_ALLOCATE(long size): far pascal.  DOS function 48h.  Returns a far pointer to at least
; size bytes, 0 when there is no such block (or size is 1M or more), and for size -1 the
; largest block there is.
DOS_ALLOCATE:
		push	bp
		mov	bp, sp
		sub	sp, 4
		push	ds
		mov	ax, DGROUP
		mov	ds, ax
		assume	ds:DGROUP
		cmp	word ptr [bp+8], -1
		jne	@@round
		cmp	word ptr [bp+6], -1
		jne	@@round
		mov	bx, 0FFFFh		; fails with the largest size in BX; ask again for that
		mov	ax, 4800h
		int	21h
		mov	ax, 4800h
		int	21h
		mov	word ptr [bp-4], 0
		mov	word ptr [bp-2], ax
		jmp	short @@allocated
@@round:
		mov	cx, word ptr [bp+8]		; BX = the paragraphs, rounded up
		mov	bx, word ptr [bp+6]
		add	bx, 0Fh
		adc	cx, 0
		mov	bl, bh
		mov	bh, cl
		or	ch, ch
		je	@@ask
		xor	dx, dx
		xor	ax, ax
		jmp	short @@return
@@ask:
		mov	ax, 4800h
		int	21h
		mov	word ptr [bp-4], 0
		mov	word ptr [bp-2], ax
		jae	@@allocated
		xor	dx, dx
		xor	ax, ax
		jmp	short @@return
@@allocated:
		mov	dx, word ptr [bp-2]
		mov	ax, word ptr [bp-4]
@@return:
		pop	ds
		assume	ds:nothing
		mov	sp, bp
		pop	bp
		retf	4

; DOS_FREE(void far *block): far pascal.  DOS function 49h.  Returns 0, or HEAP_STATUS when
; DOS refuses.
DOS_FREE:
		push	bp
		mov	bp, sp
		push	ds
		mov	ax, DGROUP
		mov	ds, ax
		assume	ds:DGROUP
		mov	es, word ptr [bp+8]
		mov	ax, 4900h
		int	21h
		jae	@@freed
		mov	ax, HEAP_STATUS
		jmp	short @@return
@@freed:
		xor	ax, ax
@@return:
		pop	ds
		assume	ds:nothing
		pop	bp
		retf	4
endif
endif
endif

CODE2		ends
		end
