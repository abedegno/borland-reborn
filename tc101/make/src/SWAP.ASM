; /* target: SWAP */
; SWAP.ASM: running a command with MAKE swapped out of memory (-S, .SWAP).
_TEXT		segment	word public 'CODE'
_TEXT		ends
_DATA		segment	word public 'DATA'
		extrn	__psp:word, _errno:word, __brklvl:dword
_DATA		ends
DGROUP		group	_DATA

		public	DOSWAP, _swapsize

_TEXT		segment
		assume	cs:_TEXT, ds:DGROUP

;
; stub: the code DOS runs the command from while MAKE is in the swap file.
; DOSWAP copies stub..stubend to stubseg:0 (MAKE's PSP segment + 6, so over
; the end of the PSP and the start of MAKE's code, which were saved first) and
; jumps there with DS = CS = stubseg, so its data is addressed as name-stub.
; It shrinks MAKE's block to newsize paragraphs, runs execpath with DOS 4B00h,
; keeps the error code (0 if none) in SI, grows the block back to oldsize,
; reopens the swap file and reads MAKE's code and data back above itself,
; then jumps far to reload in the restored code.
;
stub		label	byte
		mov	ax, cs
		cli
		mov	ss, ax
		mov	sp, stacktop-stub
		sti
		push	word ptr ds:[pspseg-stub]
		push	word ptr ds:[newsize-stub]
		call	resize
		push	ds
		mov	word ptr ds:[savess-stub], ss
		mov	word ptr ds:[savesp-stub], sp
					; EXEC: DS:DX = program, ES:BX = parameter block
		mov	dx, execpath-stub
		mov	bx, envseg-stub
		mov	ax, 4B00h
		int	21h
		jb	exec_done
		xor	ax, ax
exec_done:
		cli
		mov	ss, word ptr cs:[savess-stub]
		mov	sp, word ptr cs:[savesp-stub]
		sti
		pop	ds
		mov	si, ax
		push	word ptr ds:[pspseg-stub]
		push	word ptr ds:[oldsize-stub]
		call	resize
					; clear the read-only attribute, reopen the swap file read/write;
					; the new handle is not stored: the old number in handle is reused (inferred: DOS gives the same one back)
		mov	dx, swapfile-stub
		mov	ax, 4301h
		xor	cx, cx
		int	21h
		mov	ax, 3D02h
		int	21h
					; read swaplen bytes back to stubseg:stubend (MAKE's code and data)
		mov	ax, 3F00h
		push	ax
		push	word ptr ds:[handle-stub]
		push	cs
		mov	ax, stubend-stub
		push	ax
		push	word ptr ds:[swaplen+2-stub]
		push	word ptr ds:[swaplen-stub]
		call	transfer
		cli
		mov	ss, word ptr ds:[stubss-stub]
		mov	sp, word ptr ds:[stubsp-stub]
		sti
		db	0EAh			; jmp far ptr reload: TASM would make it near
		dw	offset reload, seg reload
;
; transfer: reads or writes a block of memory of any length with one handle.
; Args (pushed in this order, popped by RET 0Ch): AX for DOS (3F00h read or
; 4000h write), handle, segment, offset, high word of length, low word.
; Moves 8000h bytes at a time, adding 800h paragraphs to the segment each time.
; Returns AX = 0 when done, 1 if DOS fails or moves fewer bytes than asked.
;
transfer	proc	near
		push	bp
		mov	bp, sp
		push	ds
		push	bx
		push	cx
		push	dx
		mov	bx, word ptr [bp+0Ch]
		mov	ds, word ptr [bp+0Ah]
		mov	dx, word ptr [bp+8]
		mov	cx, 8000h
xfer_loop:
		cmp	word ptr [bp+6], 0
		jne	xfer_chunk
		cmp	word ptr [bp+4], 0
		je	xfer_ok
		cmp	word ptr [bp+4], cx
		jae	xfer_chunk
		mov	cx, word ptr [bp+4]
xfer_chunk:
		mov	ax, word ptr [bp+0Eh]
		int	21h
		jb	xfer_fail
		cmp	ax, cx
		jb	xfer_fail
		sub	word ptr [bp+4], ax
		sbb	word ptr [bp+6], 0
		mov	ax, ds
		add	ax, 800h
		mov	ds, ax
		jmp	xfer_loop
xfer_ok:
		xor	ax, ax
		jmp	short xfer_ret
xfer_fail:
		mov	ax, 1
xfer_ret:
		pop	dx
		pop	cx
		pop	bx
		pop	ds
		pop	bp
		ret	0Ch
transfer	endp

;
; resize: changes the size of a memory block (DOS function 4Ah); an error is
; not looked at. Args: segment, paragraphs (pushed in that order, popped by RET 4).
;
resize		proc	near
		push	bp
		mov	bp, sp
		push	ax
		push	bx
		push	es
		mov	ah, 4Ah
		mov	bx, word ptr [bp+4]
		mov	es, word ptr [bp+6]
		int	21h
		pop	es
		pop	bx
		pop	ax
		pop	bp
		ret	4
resize		endp

;
; The stub's data, copied with it: the swap file, the EXEC parameter block
; (envseg, tailptr, fcb1ptr, fcb2ptr), the block sizes before and while
; the command runs, and the command's path, tail and FCBs.
;
handle		dw	0
envseg		dw	0
tailptr		dd	0
fcb1ptr		dd	0
fcb2ptr		dd	0
oldsize		dw	0
newsize		dw	0
swaplen		dd	0
fcb1		db	37 dup (0)
fcb2		db	37 dup (0)
savess		dw	0
savesp		dw	0
pspseg		dw	0
swapfile	db	80 dup (0)
execpath	db	80 dup (0)
tail		db	129 dup (0)
stubss		dw	0
stubsp		dw	0
		db	64 dup (0)
stacktop	label	word
; DOSWAP's own data: above stacktop, so not kept in the shrunken block
stubseg		dw	0
saveds		dw	0
swapname	db	'SWAP000.$$$',0
imagelen	dd	0
mainsp		dw	0
mainss		dw	0
stubentry	dd	0
; DOS version (from 30h: major, minor) and the offset in the DOS data segment
; of the word holding the first memory block; 0 ends the list, 0024h for 3.1 up
dostab		dw	0002h, 010Ch, 0B02h, 00ECh, 0A02h, 00F8h, 0003h, 012Ah, 0, 0024h
stubend		label	byte

;
; linear: turns a far address into a 20-bit linear one.
; Args: segment, offset (pushed in that order, popped by RET 4).
; Returns DX:AX = segment * 16 + offset.
;
linear	proc	near
		push	bp
		mov	bp, sp
		push	cx
		mov	cx, 4
		mov	ax, word ptr [bp+6]
		xor	dx, dx
lin_shift:
		shl	ax, 1
		rcl	dx, 1
		loop	lin_shift
		add	ax, word ptr [bp+4]
		adc	dx, 0
		pop	cx
		pop	bp
		ret	4
linear	endp
;
; DOSWAP (doswap() in SPAWN.C): pascal int doswap(char *prog, char *args).
; Runs prog with the tail args while MAKE waits in a swap file on disk:
; finds a free name SWAP0nn.$$$ in the current directory, writes MAKE's
; code and data, the bytes the stub will cover and the stack up to __brklvl
; to it, copies the stub to PSP:60h and jumps to it (see stub and reload).
; Returns 0, or -1 with the DOS error code in errno. The exit code is read
; by getrc() afterwards.
; bug: the search for MAKE's memory block stops at the last block (5Ah) without
; looking at its owner and goes on as if it had been found, with oldsize as it was;
; and nothing looks at the result of the third write, the stack's.
;
DOSWAP:
DOSWAP	proc	near
		push	bp
		mov	bp, sp
		push	ds
		push	es
		push	di
		push	si
		cld
		push	ds
					; DTA = PSP:80h for the find calls
		mov	ah, 1Ah
		mov	ds, word ptr __psp
		mov	dx, 80h
		int	21h
		mov	si, cs
		mov	ds, si
		mov	bx, offset swapname
		mov	dx, bx
		mov	cx, 1Fh
find_free:
					; find first (4Eh): count up the digits until the name is unused
		mov	ah, 4Eh
		int	21h
		cmp	ax, 0
		jne	name_free
		cmp	byte ptr [bx+6], 39h
		je	next_tens
		inc	byte ptr [bx+6]
		jmp	find_free
next_tens:
		mov	byte ptr [bx+6], 30h
		inc	byte ptr [bx+5]
		jmp	find_free
name_free:
					; swapfile = "D:\" + current directory + "\" + name
		mov	es, si
		mov	di, offset swapfile
		mov	ah, 19h
		int	21h
		add	al, 41h
		stosb
		mov	al, 3Ah
		stosb
		mov	al, 5Ch
		stosb
		mov	ah, 47h
		xor	dl, dl
		mov	si, di
		int	21h
		mov	cx, 50h
		xor	al, al
		repne scasb
		dec	di
		cmp	byte ptr [si], 0
		je	add_name
		mov	al, 5Ch
		stosb
add_name:
		mov	si, offset swapname
		mov	cx, 0Ch
		rep movsb
					; create it (3Ch) with no attributes
		mov	dx, offset swapfile
		mov	ah, 3Ch
		xor	cx, cx
		int	21h
		pop	ds
		jae	swap_created
		mov	word ptr cs:handle, 0FFFFh
		jmp	swap_exit
swap_created:
		mov	word ptr cs:handle, ax
		mov	word ptr cs:mainss, ss
		mov	word ptr cs:mainsp, sp
		mov	ax, word ptr __psp
		mov	word ptr cs:pspseg, ax
		add	ax, 6
		mov	word ptr cs:stubseg, ax
		mov	word ptr cs:stubss, ss
		mov	word ptr cs:stubsp, sp
					; find MAKE's memory block: get the DOS version, look up where
					; the first block is kept, and walk the chain to the block of _psp
		mov	ah, 30h
		int	21h
		mov	bx, offset dostab
dos_lookup:
		cmp	ax, word ptr cs:[bx]
		je	got_mcbptr
		add	bx, 4
		cmp	word ptr cs:[bx], 0
		je	got_mcbptr
		jmp	dos_lookup
got_mcbptr:
		mov	bx, word ptr cs:[bx+2]
		xor	ax, ax
		mov	es, ax
		mov	es, word ptr es:[0C3h]
		mov	es, word ptr es:[bx]
		jmp	short check_mcb
next_mcb:
					; ES = next block
		mov	ax, es
		add	ax, word ptr es:[3]
		inc	ax
		mov	es, ax
check_mcb:
		cmp	byte ptr es:[0], 5Ah
		je	mcb_done
		mov	ax, word ptr es:[1]
		cmp	ax, word ptr __psp
		jne	next_mcb
					; owner is _psp: is it the block of the PSP itself?
		mov	ax, es
		inc	ax
		cmp	ax, word ptr __psp
		jne	next_mcb
		mov	ax, word ptr es:[3]
		mov	word ptr cs:oldsize, ax
mcb_done:
					; newsize = 6 paragraphs of PSP + the stub up to stacktop
		mov	ax, 6
		mov	bx, stacktop-stub
		mov	cl, 4
		add	bx, 15
		shr	bx, cl
		add	ax, bx
		mov	word ptr cs:newsize, ax
					; imagelen = linear(__brklvl) - linear(SS:SP)
		push	ss
		mov	ax, sp
		push	ax
		call	linear
		mov	cx, dx
		mov	bx, ax
		push	word ptr __brklvl+2
		push	word ptr __brklvl
		call	linear
		sub	ax, bx
		sbb	dx, cx
		mov	word ptr cs:imagelen+2, dx
		mov	word ptr cs:imagelen, ax
		push	ds
					; execpath = prog
		lds	si, dword ptr [bp+8]
		mov	ax, cs
		mov	es, ax
		mov	di, offset execpath
copy_path:
		cmp	byte ptr [si], 0
		je	path_end
		movsb
		jmp	copy_path
path_end:
		movsb
					; tail = count, " " + args, CR
		lds	si, dword ptr [bp+4]
		mov	di, offset tail+1
		mov	cx, di
		mov	bx, cx
		mov	al, 20h
		stosb
copy_args:
		cmp	byte ptr [si], 0
		je	args_end
		movsb
		jmp	copy_args
args_end:
		mov	al, 0Dh
		stosb
		xchg	di, cx
		sub	cx, di
		dec	cl
		mov	byte ptr es:[bx-1], cl
					; clear both FCBs and parse the first two names of the tail into them (2901h)
		mov	cx, 25h
		mov	bx, cs
		mov	es, bx
		mov	di, offset fcb1
		xor	ax, ax
		rep stosw
		mov	ds, bx
		mov	si, offset tail
		inc	si
		mov	di, offset fcb1
		mov	ax, 2901h
		int	21h
		mov	es, bx
		mov	di, offset fcb2
		mov	ax, 2901h
		int	21h
		pop	ds
		mov	word ptr cs:saveds, ds
					; parameter block: MAKE's environment, far pointers into the stub copy
		mov	es, word ptr __psp
		mov	ax, word ptr es:[2Ch]
		mov	word ptr cs:envseg, ax
		mov	ax, word ptr cs:stubseg
		mov	word ptr cs:tailptr+2, ax
		mov	word ptr cs:tailptr, tail-stub
		mov	word ptr cs:fcb1ptr+2, ax
		mov	word ptr cs:fcb1ptr, fcb1-stub
		mov	word ptr cs:fcb2ptr+2, ax
		mov	word ptr cs:fcb2ptr, fcb2-stub
					; swaplen = linear(SS:0) - linear(stubseg:stubend); write that
		push	word ptr cs:stubseg
		mov	di, stubend-stub
		push	di
		call	linear
		mov	cx, dx
		mov	bx, ax
		push	ss
		xor	ax, ax
		push	ax
		call	linear
		sub	ax, bx
		sbb	dx, cx
		mov	word ptr cs:swaplen+2, dx
		mov	word ptr cs:swaplen, ax
		mov	bx, 4000h
		push	bx
		push	word ptr cs:handle
		push	word ptr cs:stubseg
		push	di
		push	dx
		push	ax
		call	transfer
		cmp	ax, 0
		je	write_stubarea
		jmp	swap_exit
write_stubarea:
					; write the bytes at stubseg:0 that the stub will cover
		mov	bx, 4000h
		push	bx
		push	word ptr cs:handle
		push	word ptr cs:stubseg
		xor	ax, ax
		push	ax
		push	ax
		push	di
		call	transfer
		cmp	ax, 0
		je	write_stack
		jmp	swap_exit
write_stack:
					; write the stack, SS:SP up to __brklvl
		mov	bx, 4000h
		push	bx
		push	word ptr cs:handle
		push	word ptr cs:mainss
		push	word ptr cs:mainsp
		push	word ptr cs:imagelen+2
		push	word ptr cs:imagelen
		call	transfer
					; close the swap file
		mov	ah, 3Eh
		mov	bx, word ptr cs:handle
		int	21h
		jae	swap_closed
		jmp	short swap_exit
swap_closed:
					; make the swap file read-only (4301h, CX = 1)
		mov	ax, cs
		mov	ds, ax
		mov	dx, offset swapfile
		mov	ax, 4301h
		mov	cx, 1
		int	21h
		mov	ax, cs
		mov	ds, ax
					; copy the stub to stubseg:0 and jump to it
		mov	si, offset stub
		mov	es, word ptr cs:stubseg
		xor	di, di
		mov	cx, stubend-stub
		rep movsb
		mov	word ptr cs:stubentry, 0
		mov	ax, word ptr cs:stubseg
		mov	ds, ax
		mov	es, ax
		mov	word ptr cs:stubentry+2, ax
		jmp	dword ptr cs:stubentry
;
; reload: where the stub jumps back to once MAKE's code and data are in
; memory again. Reads back the bytes the stub covered, then the stack,
; switches to MAKE's DS and falls into swap_exit with AX = the EXEC error
; code the stub kept in SI. The stack is MAKE's again already: the stub set
; SS:SP from stubss and stubsp.
;
reload:
		mov	ax, 3F00h
		push	ax
		push	word ptr cs:handle
		push	word ptr cs:stubseg
		xor	ax, ax
		push	ax
		push	ax
		mov	ax, stubend-stub
		push	ax
		call	transfer
		mov	ax, 3F00h
		push	ax
		push	word ptr cs:handle
		push	word ptr cs:mainss
		push	word ptr cs:mainsp
		push	word ptr cs:imagelen+2
		push	word ptr cs:imagelen
		call	transfer
		mov	ax, si
		mov	ds, word ptr cs:saveds
swap_exit:
					; errno = AX; close and delete the swap file; return 0 or -1
		mov	word ptr _errno, ax
		mov	ah, 3Eh
		mov	bx, word ptr cs:handle
		int	21h
		push	ds
		mov	ax, cs
		mov	ds, ax
		mov	dx, offset swapfile
		mov	ah, 41h
		int	21h
		pop	ds
		cmp	word ptr _errno, 0
		je	ret_ok
		mov	ax, 0FFFFh
		jmp	short ret_done
ret_ok:
		xor	ax, ax
ret_done:
		pop	si
		pop	di
		pop	es
		pop	ds
		pop	bp
		ret	8
DOSWAP	endp

; the bytes of MAKE that stay in memory: 60h of its PSP, then the stub up to stacktop
_swapsize	dw	stacktop-stub+60h
_TEXT		ends
		end
