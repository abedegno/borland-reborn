; CREF.ASM: reading TASM's .XRF files into the symbol and module tables and driving the
; reports (cref).


	public	L00720, L00732, L00749, L00902, L00AA5, L00AB2, L00ACD, cref
	extrn	L0002A:far
	extrn	L00031:far
	extrn	L000D3:far
	extrn	L000F5:far
	extrn	L000FD:far
	extrn	L00104:far
	extrn	L00108:far
	extrn	L0010F:far
	extrn	L00113:far
	extrn	L00122:far
	extrn	L00144:far
	extrn	L00171:far
	extrn	L00637:near
	extrn	L00646:near
	extrn	L0065B:near
	extrn	L0065D:near
	extrn	L00673:near
	extrn	L006C7:near
	extrn	L006E6:near
	locals
DATA	segment word public 'DATA'
	extrn	s_Copyright_c_1988:byte
	extrn	v_0002:byte
	extrn	v_068E:byte
	extrn	v_0690:byte
	extrn	v_0696:byte
	extrn	v_0AE6:byte
	extrn	v_0AE8:byte
	extrn	v_0AEA:byte
	extrn	v_0AEC:byte
	extrn	v_0AEE:byte
	extrn	v_0AF0:byte
	extrn	v_0AF2:byte
	extrn	v_0AF4:byte
	extrn	v_0AF6:byte
	extrn	v_0AF8:byte
	extrn	v_0AFC:byte
	extrn	v_0AFE:byte
	extrn	v_0B00:byte
	extrn	v_0B02:byte
	extrn	v_0B06:byte
	extrn	v_0B08:byte
	extrn	v_0B0A:byte
	extrn	v_0B0C:byte
	extrn	v_0B10:byte
	extrn	v_0B12:byte
	extrn	v_0B14:byte
	extrn	v_0B16:byte
	extrn	v_0B1A:byte
	extrn	v_0B1C:byte
	extrn	v_0B1E:byte
	extrn	v_0B20:byte
	extrn	v_0B24:byte
	extrn	v_0B26:byte
DATA	ends

CODE	segment word public 'CODE'
	assume	cs:CODE,ds:DATA
L00720:	mov	word ptr v_0AE6, ax
	mov	es, ax
	mov	word ptr es:[0], 0
	mov	word ptr es:[2], cx
	retf
L00732:	xor	ax, ax
	mov	cx, word ptr v_0AE6
@@1:	jcxz	@@2
	mov	es, cx
	add	ax, word ptr es:[2]
	mov	cx, word ptr es:[0]
	jmp	short @@1
@@2:	retf
L00749:	push	bx
	push	dx
	push	es
	push	ds
@@3:	mov	bx, 0AE6h
@@1:	mov	dx, word ptr [bx]
	and	dx, dx
	je	@@2
	mov	es, dx
	cmp	word ptr es:[2], ax
	je	@@4
	jae	@@5
	mov	ds, dx
	mov	bx, 0
	jmp	short @@1
@@2:	pop	ds
	push	ds
	call	L00ABA
	jae	@@3
	mov	byte ptr v_0696, 1
	mov	sp, word ptr v_068E
	retf
@@4:	mov	ax, word ptr es:[0]
	mov	word ptr [bx], ax
	mov	ax, es
	jmp	short @@6
@@5:	add	dx, ax
	mov	word ptr [bx], dx
	mov	ds, dx
	mov	bx, word ptr es:[0]
	mov	word ptr ds:[0], bx
	mov	bx, word ptr es:[2]
	sub	bx, ax
	mov	word ptr v_0002, bx
	mov	ax, es
@@6:	pop	ds
	pop	es
	pop	dx
	pop	bx
	retf
L007A4:	push	ax
	push	bx
	push	cx
	push	dx
	push	es
	add	dx, ax
	mov	bx, 0AE6h
@@4:	mov	cx, word ptr [bx]
@@3:	mov	es, cx
	jcxz	@@5
	cmp	dx, cx
	jb	@@5
	je	@@2
	add	cx, word ptr es:[2]
	cmp	cx, ax
	je	@@1
	mov	cx, es
	mov	ds, cx
	mov	bx, 0
	jmp	short @@4
@@1:	mov	ax, es
	mov	cx, word ptr es:[0]
	mov	word ptr [bx], cx
	jmp	short @@3
@@2:	add	dx, word ptr es:[2]
	mov	cx, word ptr es:[0]
	mov	word ptr [bx], cx
	jmp	short @@3
@@5:	mov	word ptr [bx], ax
	sub	dx, ax
	mov	ds, ax
	mov	word ptr v_0002, dx
	mov	word ptr ds:[0], es
	push	ss
	pop	ds
	pop	es
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	retf
	add	ax, cx
	sub	dx, cx
	jmp	short L007A4
L00801:	push	bx
	push	dx
	call	L00ABA
	pop	dx
	pop	bx
	jae	L00816
	mov	byte ptr v_0696, 1
	mov	sp, word ptr v_068E
	retf
L00814:	push	es
	push	cx
L00816:	mov	cx, word ptr v_0AE6
L0081A:	jcxz	L00801
	mov	es, cx
	cmp	cx, bx
	jae	L00839
	cmp	word ptr es:[2], ax
	jae	L0089C
	add	cx, word ptr es:[2]
	cmp	cx, bx
	je	L0087A
L00832:	mov	cx, word ptr es:[0]
	jmp	short L0081A
L00839:	sub	cx, dx
	cmp	cx, bx
	je	@@1
	cmp	word ptr es:[2], ax
	jae	L0089C
	jmp	short L00832
@@1:	mov	cx, dx
	add	cx, word ptr es:[2]
	cmp	cx, ax
	jb	L00832
	pop	cx
	mov	es, bx
	push	word ptr es:[0]
	push	word ptr es:[2]
	push	ax
	mov	ax, bx
	push	cs
	call	L007A4
	pop	ax
	push	cs
	call	L00902
	mov	es, ax
	pop	word ptr es:[2]
	pop	word ptr es:[0]
	pop	es
	retf
L0087A:	push	ax
	mov	ax, word ptr es:[2]
	add	ax, dx
	push	es
	mov	cx, word ptr es:[0]
	mov	es, cx
	sub	cx, dx
	cmp	cx, bx
	jne	@@1
	add	ax, word ptr es:[2]
@@1:	pop	es
	mov	cx, ax
	pop	ax
	cmp	cx, ax
	jb	L00832
L0089C:	pop	cx
	push	si
	push	di
	mov	di, es
	mov	es, bx
	push	word ptr es:[0]
	push	word ptr es:[2]
	push	ax
	mov	ax, bx
	push	cs
	call	L007A4
	pop	ax
	push	cx
	push	ds
	mov	es, di
	mov	ds, bx
	mov	cx, dx
	shl	cx, 1
	shl	cx, 1
	shl	cx, 1
	sub	cx, 2
	mov	si, 4
	mov	di, si
	cld
	rep movsw
	pop	ds
	pop	cx
	push	cs
	call	L00902
	mov	es, ax
	pop	word ptr es:[2]
	pop	word ptr es:[0]
	pop	di
	pop	si
	pop	es
	retf
	xor	ax, ax
	mov	cx, word ptr v_0AE6
@@2:	jcxz	@@3
	mov	es, cx
	cmp	ax, word ptr es:[2]
	jae	@@1
	mov	ax, word ptr es:[2]
@@1:	mov	cx, word ptr es:[0]
	jmp	short @@2
@@3:	retf
	nop
L00902:	push	bx
	push	dx
	push	es
	push	ds
@@3:	mov	bx, 0AE6h
@@1:	mov	dx, word ptr [bx]
	and	dx, dx
	je	@@2
	mov	es, dx
	cmp	word ptr es:[2], ax
	je	@@4
	jae	L0093E
	mov	ds, dx
	mov	bx, 0
	jmp	short @@1
@@2:	pop	ds
	push	ds
	call	L00ABA
	jae	@@3
	mov	byte ptr v_0696, 1
	mov	sp, word ptr v_068E
	retf
@@4:	mov	cx, ax
L00934:	mov	ax, word ptr es:[0]
	mov	word ptr [bx], ax
	mov	ax, es
	jmp	short L00965
L0093E:	cmp	word ptr es:[2], cx
	je	L00934
	jae	@@1
	mov	cx, ax
@@1:	add	dx, cx
	mov	word ptr [bx], dx
	mov	ds, dx
	mov	bx, word ptr es:[0]
	mov	word ptr ds:[0], bx
	mov	bx, word ptr es:[2]
	sub	bx, cx
	mov	word ptr v_0002, bx
	mov	ax, es
L00965:	pop	ds
	pop	es
	pop	dx
	pop	bx
	retf
L0096A:	mov	word ptr v_0AF0, 0
	mov	ax, bx
	mov	cl, 0FFh
@@1:	inc	cl
	shl	ax, 1
	jae	@@1
	mov	ax, 0FFFFh
	shr	ax, cl
	mov	word ptr v_0AEE, ax
	shl	word ptr v_0AEE, 1
	inc	ax
	mov	word ptr v_0AEA, ax
	mov	word ptr v_0AEC, ax
	shr	ax, 1
	shr	ax, 1
	shr	ax, 1
	nosmart
	call	far ptr L00749
	smart
	mov	word ptr v_0AE8, ax
	mov	cx, word ptr v_0AEA
	mov	es, ax
	xor	bx, bx
	xor	ax, ax
@@2:	mov	word ptr es:[bx], ax
	add	bx, 2
	loop	@@2
	ret
L009AE:	mov	dx, word ptr v_0AF0
	and	dx, dx
	je	@@1
	mov	ax, word ptr v_0AF2
	nosmart
	call	far ptr L007A4
	smart
	mov	word ptr v_0AF0, 0
	clc
	ret
@@1:	stc
	ret
L009C8:	mov	bx, si
	lodsb
	mov	ch, al
	xor	bp, bp
	and	al, al
	je	@@4
	mov	cl, 5
	test	byte ptr v_0690, 1
	jne	@@3
	mov	ax, ss
	mov	es, ax
	mov	di, si
@@2:	lodsb
	cmp	al, 61h
	jb	@@1
	cmp	al, 7Bh
	jae	@@1
	sub	al, 20h
@@1:	stosb
	cbw
	rol	bp, cl
	xor	bp, ax
	dec	ch
	jne	@@2
	jmp	short @@4
@@3:	lodsb
	cbw
	rol	bp, cl
	xor	bp, ax
	dec	ch
	jne	@@3
@@4:	mov	si, bx
	shl	bp, 1
@@9:	mov	es, word ptr v_0AE8
	and	bp, word ptr v_0AEE
	mov	cx, word ptr es:[bp]
	jcxz	@@10
	push	bp
	mov	es, cx
	mov	cl, byte ptr [si]
	cmp	cl, byte ptr es:[0]
	jne	@@8
	mov	ax, si
	inc	si
	xor	ch, ch
	mov	di, 1
	shr	cx, 1
	jb	@@5
	repe cmpsw
	jne	@@7
	jmp	short @@6
@@5:	repe cmpsw
	jne	@@7
	cmpsb
	jne	@@7
@@6:	pop	bp
	mov	es, word ptr v_0AE8
	mov	es, word ptr es:[bp]
	ret
@@7:	mov	si, ax
@@8:	pop	bp
	add	bp, 6
	jmp	short @@9
@@10:	mov	al, byte ptr [si]
	xor	ah, ah
	add	ax, 10h
	mov	cl, 4
	shr	ax, cl
	mov	dx, ax
	cmp	word ptr v_0AF0, ax
	jae	@@11
	mov	cx, 800h
	nosmart
	call	far ptr L00902
	smart
	mov	word ptr v_0AF2, ax
	mov	word ptr v_0AF0, cx
@@11:	mov	ax, word ptr v_0AF2
	add	word ptr v_0AF2, dx
	sub	word ptr v_0AF0, dx
	mov	word ptr es:[bp], ax
	mov	es, ax
	mov	di, 0
	mov	cl, byte ptr [si]
	xor	ch, ch
	inc	cx
	shr	cx, 1
	rep movsw
	rcl	cx, 1
	rep movsb
	dec	word ptr v_0AEC
	je	@@12
	ret
@@12:	mov	byte ptr v_0696, 4
	mov	sp, word ptr v_068E
	stc
	retf
L00AA1:	mov	si, 0
	ret
L00AA5:	push	bx
	nosmart
	call	far ptr L0002A
	smart
	call	L00637
	pop	bx
	jmp	L0096A
L00AB2:	nosmart
	call	far ptr L000D3
	smart
	jmp	L00646
L00ABA:	push	ax
	push	cx
	push	si
	push	di
	push	bp
	call	L009AE
	jae	@@1
	call	L0065B
@@1:	pop	bp
	pop	di
	pop	si
	pop	cx
	pop	ax
	ret
L00ACD:	jmp	L00673
cref:	nosmart
	call	far ptr L00031
	smart
	mov	bx, 0AF4h
	mov	ax, 100h
	call	L00FE5
	mov	bx, 0AFEh
	mov	ax, 100h
	call	L00FE5
	mov	bx, 0B08h
	mov	ax, 200h
	call	L00FE5
	mov	bx, 0B12h
	mov	ax, 80h
	call	L00FE5
	mov	bx, 0B1Ch
	mov	ax, offset s_Copyright_c_1988
	call	L00FE5
	call	@@2
	test	byte ptr v_0690, 2
	je	@@1
	call	@@21
@@1:	nosmart
	call	far ptr L000F5
	smart
	ret
@@2:	mov	si, 0B6Bh
	call	L0065D
	nosmart
	call	far ptr L000FD
	smart
	call	@@26
	nosmart
	call	far ptr L00104
	smart
	ret
	push	ax
	push	es
	mov	es, word ptr v_0B00
	mov	ax, word ptr es:[si]
	cmp	ax, word ptr es:[di]
	je	@@5
	push	si
	push	di
	push	cx
	push	ds
	mov	es, word ptr es:[di]
	call	L00AA1
	mov	ds, ax
	push	si
	call	L00AA1
	pop	di
	mov	ah, byte ptr es:[di]
	mov	cl, ah
	inc	di
	lodsb
	xor	ch, ch
	cmp	cl, al
	jb	@@3
	mov	cl, al
@@3:	repe cmpsb
	pop	ds
	pop	cx
	pop	di
	pop	si
	pop	es
	je	@@4
	pop	ax
	ret
@@4:	cmp	al, ah
	pop	ax
	ret
@@5:	cmp	si, di
	pop	es
	pop	ax
	ret
	call	L006C7
	jb	@@7
	mov	bx, word ptr v_0AFC
	mov	word ptr ds:[0C26h], bx
@@6:	call	L006E6
	jb	@@7
	cmp	al, 4
	jae	@@7
	xor	ah, ah
	shl	ax, 1
	mov	bx, ax
	call	word ptr [bx+370h]
	jmp	short @@6
@@7:	ret
	call	L009C8
	mov	ax, es
@@8:	les	di, dword ptr v_0AF4
	mov	bx, di
	add	bx, 2
	jb	@@9
	cmp	bx, -10h
	jae	@@9
	cmp	word ptr v_0AF8, bx
	jae	@@10
	mov	bx, 0AF4h
	push	ax
	push	cx
	mov	cx, 40h
	mov	ax, 2
	call	L0100B
	pop	cx
	pop	ax
	jmp	short @@8
@@9:	mov	byte ptr v_0696, 5
	stc
	mov	sp, word ptr v_068E
	retf
@@10:	mov	word ptr v_0AF4, bx
	mov	bx, word ptr v_0AFC
	inc	word ptr v_0AFC
	mov	word ptr es:[di], ax
	ret
	add	cx, si
	lodsb
	jmp	short @@11
	add	cx, si
	lodsb
	and	al, al
	jne	@@11
	ret
@@11:	push	cx
	push	ax
	call	L009C8
	pop	dx
	pop	cx
	mov	ax, es
@@12:	les	di, dword ptr v_0AFE
	mov	bx, di
	add	bx, 7
	jb	@@13
	cmp	bx, -10h
	jae	@@13
	cmp	word ptr v_0B02, bx
	jae	@@14
	mov	bx, 0AFEh
	push	ax
	push	cx
	mov	cx, 200h
	mov	ax, 7
	call	L0100B
	pop	cx
	pop	ax
	jmp	short @@12
@@13:	mov	byte ptr v_0696, 5
	stc
	mov	sp, word ptr v_068E
	retf
@@14:	mov	word ptr v_0AFE, bx
	mov	bx, word ptr v_0B06
	inc	word ptr v_0B06
	mov	byte ptr es:[di+2], dl
	mov	word ptr es:[di], ax
	mov	bx, word ptr v_0B10
	mov	word ptr es:[di+3], bx
	push	di
	push	es
@@19:	cmp	si, cx
	jae	@@20
@@15:	les	di, dword ptr v_0B08
	mov	bx, di
	add	bx, 5
	jb	@@16
	cmp	bx, -10h
	jae	@@16
	cmp	word ptr v_0B0C, bx
	jae	@@17
	mov	bx, 0B08h
	push	ax
	push	cx
	mov	cx, 200h
	mov	ax, 5
	call	L0100B
	pop	cx
	pop	ax
	jmp	short @@15
@@16:	mov	byte ptr v_0696, 5
	stc
	mov	sp, word ptr v_068E
	retf
@@17:	mov	word ptr v_0B08, bx
	mov	bx, word ptr v_0B10
	inc	word ptr v_0B10
	lodsb
	mov	byte ptr es:[di+4], al
	lodsb
	xor	ah, ah
	and	al, al
	jns	@@18
	and	al, 7Fh
	mov	ah, al
	lodsb
@@18:	add	ax, word ptr ds:[0C26h]
	dec	ax
	mov	word ptr es:[di], ax
	lodsw
	mov	word ptr es:[di+2], ax
	lodsw
	jmp	short @@19
@@20:	pop	es
	pop	di
	mov	bx, word ptr v_0B10
	sub	bx, word ptr es:[di+3]
	mov	word ptr es:[di+5], bx
	ret
	call	L009C8
	mov	word ptr ds:[0C28h], es
	ret
@@21:	or	byte ptr v_0690, 1
	mov	word ptr ds:[0C26h], 0
	mov	si, 0CC8h
	jmp	L0065D
	call	L006C7
	jb	@@25
	xor	ax, ax
	mov	word ptr v_0AF4, ax
	mov	word ptr v_0AFC, ax
	xor	ax, ax
	mov	word ptr v_0AFE, ax
	mov	word ptr v_0B06, ax
	xor	ax, ax
	mov	word ptr v_0B08, ax
	mov	word ptr v_0B10, ax
	xor	ax, ax
	mov	word ptr v_0B12, ax
	mov	word ptr v_0B1A, ax
	xor	ax, ax
	mov	word ptr v_0B1C, ax
	mov	word ptr v_0B24, ax
	mov	word ptr ds:[0C28h], 0
@@22:	call	L006E6
	jb	@@23
	cmp	al, 4
	jae	@@22
	xor	ah, ah
	shl	ax, 1
	mov	bx, ax
	call	word ptr [bx+378h]
	jmp	short @@22
@@23:	mov	dx, 0B26h
	mov	byte ptr v_0B26, 0
	mov	ax, word ptr ds:[0C28h]
	and	ax, ax
	je	@@24
	call	@@46
@@24:	nosmart
	call	far ptr L00108
	smart
	call	@@26
	nosmart
	call	far ptr L0010F
	smart
@@25:	ret
@@26:	xor	ax, ax
	mov	word ptr v_0B12, ax
	mov	word ptr v_0B1A, ax
	mov	bx, word ptr v_0B06
	mov	cx, bx
	mov	es, word ptr v_0B00
	xor	di, di
	mov	ax, di
	and	cx, cx
	jne	@@29
	ret
@@29:	les	di, dword ptr v_0B12
	mov	bx, di
	add	bx, 2
	jb	@@27
	cmp	bx, -10h
	jae	@@27
	cmp	word ptr v_0B16, bx
	jae	@@28
	mov	bx, 0B12h
	push	ax
	push	cx
	mov	cx, 40h
	mov	ax, 2
	call	L0100B
	pop	cx
	pop	ax
	jmp	short @@29
@@27:	mov	byte ptr v_0696, 5
	stc
	mov	sp, word ptr v_068E
	retf
@@28:	mov	word ptr v_0B12, bx
	mov	bx, word ptr v_0B1A
	inc	word ptr v_0B1A
	mov	word ptr es:[di], ax
	add	ax, 7
	loop	@@29
	mov	es, word ptr v_0B14
	mov	di, word ptr v_0B12
	mov	bp, 0B29h
	call	@@47
	mov	bx, word ptr v_0B1A
	mov	cx, bx
	mov	es, word ptr v_0B14
	xor	di, di
@@36:	push	cx
	push	di
	mov	di, word ptr es:[di]
	mov	si, di
	mov	es, word ptr v_0B00
	xor	ax, ax
	mov	word ptr v_0B1C, ax
	mov	word ptr v_0B24, ax
@@34:	mov	cx, word ptr es:[di+5]
	mov	bx, word ptr es:[di+3]
	mov	es, word ptr v_0B0A
	xor	di, di
	add	di, bx
	shl	bx, 1
	shl	bx, 1
	add	di, bx
	jcxz	@@33
	mov	ax, di
@@32:	les	di, dword ptr v_0B1C
	mov	bx, di
	add	bx, 2
	jb	@@30
	cmp	bx, -10h
	jae	@@30
	cmp	word ptr v_0B20, bx
	jae	@@31
	mov	bx, 0B1Ch
	push	ax
	push	cx
	mov	cx, 40h
	mov	ax, 2
	call	L0100B
	pop	cx
	pop	ax
	jmp	short @@32
@@30:	mov	byte ptr v_0696, 5
	stc
	mov	sp, word ptr v_068E
	retf
@@31:	mov	word ptr v_0B1C, bx
	mov	bx, word ptr v_0B24
	inc	word ptr v_0B24
	mov	word ptr es:[di], ax
	add	ax, 5
	loop	@@32
@@33:	pop	di
	pop	cx
	add	di, 2
	dec	cx
	push	cx
	push	di
	je	@@35
	mov	es, word ptr v_0B14
	mov	di, word ptr es:[di]
	mov	es, word ptr v_0B00
	mov	dx, word ptr es:[si]
	cmp	dx, word ptr es:[di]
	je	@@34
@@35:	mov	es, word ptr v_0B00
	mov	di, si
	call	@@38
	pop	di
	pop	cx
	mov	es, word ptr v_0B14
	and	cx, cx
	je	@@37
	jmp	@@36
@@37:	ret
@@38:	mov	ax, word ptr es:[di]
	call	@@46
	nosmart
	call	far ptr L00113
	smart
	mov	es, word ptr v_0B1E
	mov	di, word ptr v_0B1C
	mov	bp, 0F09h
	call	@@47
	mov	bx, word ptr v_0B24
	mov	cx, bx
	mov	es, word ptr v_0B1E
	xor	di, di
@@43:	mov	si, di
	xor	dl, dl
@@39:	push	di
	mov	di, word ptr es:[di]
	mov	es, word ptr v_0B0A
	or	dl, byte ptr es:[di+4]
	pop	di
	mov	es, word ptr v_0B1E
	add	di, 2
	dec	cx
	je	@@40
	push	di
	push	si
	mov	di, word ptr es:[di]
	mov	si, word ptr es:[si]
	mov	es, word ptr v_0B0A
	mov	ax, word ptr es:[si]
	cmp	ax, word ptr es:[di]
	mov	es, word ptr v_0B1E
	pop	si
	pop	di
	je	@@39
@@40:	push	cx
	push	si
	push	di
	mov	di, word ptr es:[si]
	mov	es, word ptr v_0B0A
	mov	bx, word ptr es:[di]
	mov	es, word ptr v_0AF6
	xor	di, di
	shl	bx, 1
	add	di, bx
	mov	ax, word ptr es:[di]
	push	dx
	call	@@46
	pop	ax
	nosmart
	call	far ptr L00122
	smart
	pop	di
	pop	si
	mov	es, word ptr v_0B1E
@@41:	cmp	si, di
	je	@@42
	push	si
	push	di
	mov	di, word ptr es:[si]
	mov	es, word ptr v_0B0A
	mov	dx, word ptr es:[di+2]
	mov	al, byte ptr es:[di+4]
	nosmart
	call	far ptr L00144
	smart
	pop	di
	pop	si
	add	si, 2
	mov	es, word ptr v_0B1E
	jmp	short @@41
@@42:	pop	cx
	jcxz	@@44
	jmp	@@43
@@44:	nosmart
	call	far ptr L00171
	smart
	ret
	push	ax
	push	es
	mov	es, word ptr v_0B0A
	mov	ax, word ptr es:[si]
	cmp	ax, word ptr es:[di]
	jne	@@45
	mov	ax, word ptr es:[si+2]
	cmp	ax, word ptr es:[di+2]
@@45:	pop	es
	pop	ax
	ret
@@46:	mov	ds, ax
	call	L00AA1
	mov	ax, ss
	mov	es, ax
	mov	di, 0B26h
	lodsb
	mov	cl, al
	xor	ch, ch
	rep movsb
	xor	al, al
	stosb
	mov	ax, ss
	mov	ds, ax
	mov	dx, 0B26h
	ret
@@47:	mov	cx, di
	cmp	cx, 2
	jbe	L00FC0
	mov	dx, cx
	shr	dx, 1
	and	dx, -2
@@51:	mov	ax, dx
	mov	bx, ax
@@49:	shl	bx, 1
	cmp	bx, cx
	ja	@@50
	mov	si, word ptr es:[bx-2]
	je	@@48
	mov	di, word ptr es:[bx]
	call	bp
	jae	@@48
	add	bx, 2
	mov	si, di
@@48:	mov	di, si
	mov	si, ax
	mov	si, word ptr es:[si-2]
	call	bp
	jae	@@50
	mov	word ptr es:[bx-2], si
	mov	si, ax
	mov	word ptr es:[si-2], di
	mov	ax, bx
	jmp	short @@49
@@50:	sub	dx, 2
	jne	@@51
	mov	dx, cx
	sub	dx, 2
L00F8E:	xor	bx, bx
	mov	ax, word ptr es:[bx]
	mov	di, dx
	push	word ptr es:[di]
	mov	word ptr es:[di], ax
	sub	dx, 2
@@2:	mov	ax, bx
	inc	bx
	shl	bx, 1
	cmp	bx, dx
	ja	L00FC1
	mov	si, word ptr es:[bx]
	je	@@1
	mov	di, word ptr es:[bx+2]
	call	bp
	jae	@@1
	mov	si, di
	add	bx, 2
@@1:	mov	di, ax
	mov	word ptr es:[di], si
	jmp	short @@2
L00FC0:	ret
L00FC1:	pop	di
@@1:	and	ax, ax
	je	@@2
	mov	bx, ax
	shr	bx, 1
	dec	bx
	and	bx, -2
	mov	si, word ptr es:[bx]
	call	bp
	jae	@@2
	xchg	ax, bx
	mov	word ptr es:[bx], si
	jmp	short @@1
@@2:	mov	bx, ax
	mov	word ptr es:[bx], di
	and	dx, dx
	jne	L00F8E
	ret
L00FE5:	push	dx
	mov	dx, ax
	xor	ax, ax
	mov	word ptr [bx], ax
	mov	word ptr [bx+8], ax
	mov	ax, dx
	shl	dx, 1
	shl	dx, 1
	shl	dx, 1
	shl	dx, 1
	mov	word ptr [bx+4], dx
	mov	word ptr [bx+6], ax
	mov	cx, ax
	nosmart
	call	far ptr L00749
	smart
	mov	word ptr [bx+2], ax
	pop	dx
	ret
L0100B:	push	dx
	add	ax, word ptr [bx]
	add	ax, 15
	shr	ax, 1
	shr	ax, 1
	shr	ax, 1
	shr	ax, 1
	mov	dx, word ptr [bx+6]
	add	cx, dx
	cmp	cx, 1000h
	jb	@@1
	mov	cx, 0FFFh
@@1:	push	bx
	mov	bx, word ptr [bx+2]
	nosmart
	call	far ptr L00814
	smart
	pop	bx
	mov	word ptr [bx+2], ax
	mov	word ptr [bx+6], cx
	mov	ax, cx
	mov	cl, 4
	shl	ax, cl
	mov	word ptr [bx+4], ax
	pop	dx
	ret
	mov	ax, word ptr [bx]
	add	ax, 15
	mov	cl, 4
	shr	ax, cl
	mov	dx, word ptr [bx+6]
	sub	dx, ax
	je	L01065
	mov	word ptr [bx+6], ax
	mov	word ptr [bx+4], ax
	mov	cl, 4
	shl	word ptr [bx+4], cl
	add	ax, word ptr [bx+2]
	nosmart
	jmp	far ptr L007A4
	smart
L01065:	ret
CODE	ends
	end
