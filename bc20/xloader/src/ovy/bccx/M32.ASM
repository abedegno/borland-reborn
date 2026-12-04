	.286p
	locals

G6F773	segment byte public 'CODE'
	db	0BFh, 3, 0DBh, 2, 0C0h, 2, 0A3h, 2, 10h, 2, 70h, 0, 2Bh, 0, 9Dh	;@6F773
	db	5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G6F773	ends

O162	segment para public 'CODE'
	assume	cs:O162
EMIT_FUNCTION_BODY:	push	bp	;@6F790
	mov	bp, sp	;@6F791
	push	si	;@6F793
	push	di	;@6F794
	mov	word ptr ds:[8D32h], 0	;@6F795
	mov	si, word ptr ds:[88FCh]	;@6F79B
	jmp	@@18	;@6F79F
@@1:	push	si	;@6F7A2
	call	dword ptr ds:[8A24h]	;@6F7A3
	mov	es, word ptr ds:[8870h]	;@6F7A7
	mov	ax, word ptr es:[si+0Ah]	;@6F7AB
	mov	word ptr ds:[8D34h], ax	;@6F7AF
	cmp	word ptr ds:[5CC2h], 0	;@6F7B2
	je	@@2	;@6F7B7
	db	9Ah, 0BFh, 0, 8, 0	; lcall 8, 0xbf	;@6F7B9
@@2:	mov	es, word ptr ds:[8870h]	;@6F7BE
	mov	bx, word ptr es:[si]	;@6F7C2
	cmp	bx, 5	;@6F7C5
	jbe	@@3	;@6F7C8
	jmp	@@17	;@6F7CA
@@3:	shl	bx, 1	;@6F7CD
	jmp	word ptr cs:[bx+186h]	;@6F7CF
	mov	es, word ptr ds:[8870h]	;@6F7D4
	push	word ptr es:[si+12h]	;@6F7D8
	db	9Ah, 3Eh, 0, 0C8h, 4	; lcall 0x4c8, 0x3e	;@6F7DC
	mov	es, word ptr ds:[8870h]	;@6F7E1
	test	word ptr es:[si+8], 0F8FFh	;@6F7E5
	jne	@@4	;@6F7EB
	jmp	@@17	;@6F7ED
@@4:	push	word ptr es:[si+8]	;@6F7F0
	push	word ptr es:[si+10h]	;@6F7F4
	mov	ax, word ptr es:[si+8]	;@6F7F8
	and	ax, 0F8FFh	;@6F7FC
	cmp	ax, 1	;@6F7FF
	je	@@5	;@6F802
	test	word ptr es:[si+1Ch], 100h	;@6F804
	je	@@5	;@6F80A
	mov	ax, 1	;@6F80C
	jmp	short @@6	;@6F80F
@@5:	xor	ax, ax	;@6F811
@@6:	push	ax	;@6F813
	call	dword ptr ds:[8A28h]	;@6F814
	jmp	@@17	;@6F818
	cmp	byte ptr ds:[1720h], 0	;@6F81B
	jne	@@7	;@6F820
	jmp	@@17	;@6F822
@@7:	call	dword ptr ds:[8A14h]	;@6F825
	jmp	@@17	;@6F829
	cmp	byte ptr ds:[1720h], 0	;@6F82C
	jne	@@8	;@6F831
	jmp	@@17	;@6F833
@@8:	mov	es, word ptr ds:[8870h]	;@6F836
	mov	di, word ptr es:[si+0Ch]	;@6F83A
	or	di, di	;@6F83E
	je	@@9	;@6F840
	cmp	di, 2	;@6F842
	jne	@@10	;@6F845
@@9:	mov	es, word ptr ds:[8870h]	;@6F847
	mov	bx, word ptr es:[si+10h]	;@6F84B
	mov	ax, word ptr es:[bx+12h]	;@6F84F
	mov	word ptr ds:[8D32h], ax	;@6F853
	jmp	@@17	;@6F856
@@10:	mov	es, word ptr ds:[8870h]	;@6F859
	mov	bx, word ptr es:[si+10h]	;@6F85D
	push	word ptr es:[bx+12h]	;@6F861
	call	dword ptr ds:[8A18h]	;@6F865
	jmp	@@17	;@6F869
	push	si	;@6F86C
	call	EMIT_BLOCK_INSTRUCTIONS	;@6F86D
	mov	es, word ptr ds:[8870h]	;@6F870
	test	word ptr es:[si+8], 0F8FFh	;@6F874
	jne	@@11	;@6F87A
	jmp	@@17	;@6F87C
@@11:	push	word ptr es:[si+8]	;@6F87F
	push	word ptr es:[si+10h]	;@6F883
	mov	ax, word ptr es:[si+8]	;@6F887
	and	ax, 0F8FFh	;@6F88B
	cmp	ax, 1	;@6F88E
	je	@@12	;@6F891
	test	word ptr es:[si+1Ch], 100h	;@6F893
	je	@@12	;@6F899
	mov	ax, 1	;@6F89B
	jmp	short @@13	;@6F89E
@@12:	xor	ax, ax	;@6F8A0
@@13:	push	ax	;@6F8A2
	call	dword ptr ds:[8A28h]	;@6F8A3
	jmp	short @@17	;@6F8A7
	push	si	;@6F8A9
	call	EMIT_BLOCK_INSTRUCTIONS	;@6F8AA
	mov	es, word ptr ds:[8870h]	;@6F8AD
	test	word ptr es:[si+1Ch], 2	;@6F8B1
	je	@@14	;@6F8B7
	mov	ax, 45h	;@6F8B9
	push	ax	;@6F8BC
	mov	al, 4	;@6F8BD
	push	ax	;@6F8BF
	mov	ax, 1	;@6F8C0
	push	ax	;@6F8C3
	db	9Ah, 4Dh, 0, 8, 5	; lcall 0x508, 0x4d	;@6F8C4
	mov	es, word ptr ds:[8870h]	;@6F8C9
	push	word ptr es:[si+14h]	;@6F8CD
	call	dword ptr ds:[8A34h]	;@6F8D1
	jmp	short @@17	;@6F8D5
@@14:	mov	es, word ptr ds:[8870h]	;@6F8D7
	push	word ptr es:[si+8]	;@6F8DB
	push	word ptr es:[si+10h]	;@6F8DF
	mov	ax, word ptr es:[si+8]	;@6F8E3
	and	ax, 0F8FFh	;@6F8E7
	cmp	ax, 1	;@6F8EA
	je	@@15	;@6F8ED
	test	word ptr es:[si+1Ch], 100h	;@6F8EF
	je	@@15	;@6F8F5
	mov	ax, 1	;@6F8F7
	jmp	short @@16	;@6F8FA
@@15:	xor	ax, ax	;@6F8FC
@@16:	push	ax	;@6F8FE
	call	dword ptr ds:[8A28h]	;@6F8FF
@@17:	mov	es, word ptr ds:[8870h]	;@6F903
	mov	si, word ptr es:[si+0Ch]	;@6F907
@@18:	or	si, si	;@6F90B
	je	@@19	;@6F90D
	jmp	@@1	;@6F90F
@@19:	pop	di	;@6F912
	pop	si	;@6F913
	pop	bp	;@6F914
	retf	;@6F915
	db	0DCh, 0, 8Bh, 0, 9Ch, 0, 73h, 1, 19h, 1, 44h, 0	;@6F916
EMIT_BLOCK_INSTRUCTIONS:	inc	bp	;@6F922
	push	bp	;@6F923
	mov	bp, sp	;@6F924
	sub	sp, 10h	;@6F926
	push	si	;@6F929
	push	di	;@6F92A
	mov	bx, word ptr [bp+4]	;@6F92B
	mov	es, word ptr ds:[8870h]	;@6F92E
	mov	ax, word ptr es:[bx+6]	;@6F932
	mov	word ptr [bp-2], ax	;@6F936
	mov	ax, word ptr es:[bx+4]	;@6F939
	mov	word ptr [bp-4], ax	;@6F93D
	shl	ax, 1	;@6F940
	shl	ax, 1	;@6F942
	mov	si, ax	;@6F944
	jmp	@@116	;@6F946
@@1:	mov	ax, word ptr [bp-4]	;@6F949
	mov	word ptr ds:[8938h], ax	;@6F94C
	push	word ptr [bp-4]	;@6F94F
	call	EMIT_REGISTER_HISTORY	;@6F952
	mov	es, word ptr ds:[889Ch]	;@6F955
	test	byte ptr es:[si+1], 41h	;@6F959
	je	@@3	;@6F95E
	cmp	byte ptr es:[si], 1	;@6F960
	je	@@2	;@6F964
	jmp	@@115	;@6F966
@@2:	mov	es, word ptr ds:[88B4h]	;@6F969
	push	word ptr es:[si]	;@6F96D
	push	word ptr es:[si+2]	;@6F970
	call	dword ptr ds:[8A0Ch]	;@6F974
	jmp	@@115	;@6F978
@@3:	mov	es, word ptr ds:[889Ch]	;@6F97B
	mov	al, byte ptr es:[si]	;@6F97F
	mov	ah, 0	;@6F982
	mov	dx, 13h	;@6F984
	imul	dx	;@6F987
	add	ax, 3FB8h	;@6F989
	mov	di, ax	;@6F98C
	mov	ax, word ptr [di+3]	;@6F98E
	and	ax, 2000h	;@6F991
	or	ax, 0	;@6F994
	je	@@4	;@6F997
	jmp	@@115	;@6F999
@@4:	mov	ax, word ptr [di+3]	;@6F99C
	and	ax, 1000h	;@6F99F
	or	ax, 0	;@6F9A2
	je	@@5	;@6F9A5
	push	si	;@6F9A7
	push	di	;@6F9A8
	call	EMIT_HELPER_CALL_FOR_NODE	;@6F9A9
	jmp	@@115	;@6F9AC
@@5:	mov	es, word ptr ds:[889Ch]	;@6F9AF
	mov	al, byte ptr es:[si]	;@6F9B3
	mov	ah, 0	;@6F9B6
	cmp	ax, 78h	;@6F9B8
	jne	@@6	;@6F9BB
	jmp	@@72	;@6F9BD
@@6:	jg	@@14	;@6F9C0
	cmp	ax, 1Bh	;@6F9C2
	jne	@@7	;@6F9C5
	jmp	@@49	;@6F9C7
@@7:	jg	@@9	;@6F9CA
	dec	ax	;@6F9CC
	dec	ax	;@6F9CD
	mov	bx, ax	;@6F9CE
	cmp	bx, 18h	;@6F9D0
	jbe	@@8	;@6F9D3
	jmp	@@81	;@6F9D5
@@8:	shl	bx, 1	;@6F9D8
	jmp	word ptr cs:[bx+0DB1h]	;@6F9DA
@@9:	cmp	ax, 56h	;@6F9DF
	jne	@@10	;@6F9E2
	jmp	@@73	;@6F9E4
@@10:	jg	@@12	;@6F9E7
	sub	ax, 44h	;@6F9E9
	mov	bx, ax	;@6F9EC
	cmp	bx, 11h	;@6F9EE
	jbe	@@11	;@6F9F1
	jmp	@@81	;@6F9F3
@@11:	shl	bx, 1	;@6F9F6
	jmp	word ptr cs:[bx+0D8Dh]	;@6F9F8
@@12:	sub	ax, 72h	;@6F9FD
	mov	bx, ax	;@6FA00
	cmp	bx, 5	;@6FA02
	jbe	@@13	;@6FA05
	jmp	@@81	;@6FA07
@@13:	shl	bx, 1	;@6FA0A
	jmp	word ptr cs:[bx+0D81h]	;@6FA0C
@@14:	cmp	ax, 97h	;@6FA11
	jne	@@15	;@6FA14
	jmp	@@44	;@6FA16
@@15:	jg	@@17	;@6FA19
	sub	ax, 79h	;@6FA1B
	mov	bx, ax	;@6FA1E
	cmp	bx, 1Ch	;@6FA20
	jbe	@@16	;@6FA23
	jmp	@@81	;@6FA25
@@16:	shl	bx, 1	;@6FA28
	jmp	word ptr cs:[bx+0D47h]	;@6FA2A
@@17:	cmp	ax, 0AEh	;@6FA2F
	jne	@@18	;@6FA32
	jmp	@@115	;@6FA34
@@18:	jg	@@26	;@6FA37
	cmp	ax, 0ABh	;@6FA39
	jne	@@19	;@6FA3C
	jmp	@@68	;@6FA3E
@@19:	jg	@@23	;@6FA41
	cmp	ax, 98h	;@6FA43
	jne	@@20	;@6FA46
	jmp	@@44	;@6FA48
@@20:	cmp	ax, 99h	;@6FA4B
	jne	@@21	;@6FA4E
	jmp	@@44	;@6FA50
@@21:	cmp	ax, 0AAh	;@6FA53
	jne	@@22	;@6FA56
	jmp	@@67	;@6FA58
@@22:	jmp	@@81	;@6FA5B
@@23:	cmp	ax, 0ACh	;@6FA5E
	jne	@@24	;@6FA61
	jmp	@@68	;@6FA63
@@24:	cmp	ax, 0ADh	;@6FA66
	jne	@@25	;@6FA69
	jmp	@@36	;@6FA6B
@@25:	jmp	@@81	;@6FA6E
@@26:	cmp	ax, 0B4h	;@6FA71
	jne	@@27	;@6FA74
	jmp	@@115	;@6FA76
@@27:	jg	@@30	;@6FA79
	cmp	ax, 0AFh	;@6FA7B
	je	@@35	;@6FA7E
	cmp	ax, 0B0h	;@6FA80
	jne	@@28	;@6FA83
	jmp	@@56	;@6FA85
@@28:	cmp	ax, 0B3h	;@6FA88
	jne	@@29	;@6FA8B
	jmp	@@58	;@6FA8D
@@29:	jmp	@@81	;@6FA90
@@30:	cmp	ax, 0D3h	;@6FA93
	jne	@@31	;@6FA96
	jmp	@@73	;@6FA98
@@31:	cmp	ax, 0D4h	;@6FA9B
	jne	@@32	;@6FA9E
	jmp	@@73	;@6FAA0
@@32:	jmp	@@81	;@6FAA3
	mov	es, word ptr ds:[889Ch]	;@6FAA6
	test	byte ptr es:[si+1], 8	;@6FAAA
	jne	@@33	;@6FAAF
	jmp	@@115	;@6FAB1
@@33:	mov	es, word ptr ds:[889Ch]	;@6FAB4
	mov	al, byte ptr es:[si+2]	;@6FAB8
	cbw	;@6FABC
	mov	es, word ptr ds:[88B4h]	;@6FABD
	cmp	ax, word ptr es:[si]	;@6FAC1
	jne	@@34	;@6FAC4
	jmp	@@115	;@6FAC6
@@34:	mov	es, word ptr ds:[889Ch]	;@6FAC9
	mov	al, byte ptr es:[si]	;@6FACD
	mov	ah, 0	;@6FAD0
	push	ax	;@6FAD2
	call	REG_MOVE_OPCODE	;@6FAD3
	push	ax	;@6FAD6
	mov	es, word ptr ds:[889Ch]	;@6FAD7
	mov	al, byte ptr es:[si+2]	;@6FADB
	push	ax	;@6FADF
	mov	es, word ptr ds:[88B4h]	;@6FAE0
	mov	al, byte ptr es:[si]	;@6FAE4
	push	ax	;@6FAE7
	db	9Ah, 57h, 0, 8, 5	; lcall 0x508, 0x57	;@6FAE8
	jmp	@@115	;@6FAED
@@35:	mov	es, word ptr ds:[88B4h]	;@6FAF0
	push	word ptr es:[si]	;@6FAF4
	call	dword ptr ds:[8A38h]	;@6FAF7
	jmp	@@115	;@6FAFB
@@36:	mov	es, word ptr ds:[88B4h]	;@6FAFE
	mov	ax, word ptr es:[si]	;@6FB02
	or	ax, word ptr es:[si+2]	;@6FB05
	jne	@@37	;@6FB09
	jmp	@@115	;@6FB0B
@@37:	cmp	byte ptr ds:[1722h], 0	;@6FB0E
	jne	@@38	;@6FB13
	cmp	word ptr es:[si+2], 0	;@6FB15
	jb	@@39	;@6FB1A
	ja	@@38	;@6FB1C
	cmp	word ptr es:[si], 4	;@6FB1E
	jbe	@@39	;@6FB22
@@38:	mov	ax, 1Fh	;@6FB24
	push	ax	;@6FB27
	mov	al, 0Bh	;@6FB28
	push	ax	;@6FB2A
	mov	es, word ptr ds:[88B4h]	;@6FB2B
	push	word ptr es:[si]	;@6FB2F
	db	9Ah, 4Dh, 0, 8, 5	; lcall 0x508, 0x4d	;@6FB32
	jmp	@@115	;@6FB37
@@39:	mov	es, word ptr ds:[88B4h]	;@6FB3A
	cmp	word ptr es:[si+2], 0	;@6FB3E
	jb	@@41	;@6FB43
	ja	@@40	;@6FB45
	cmp	word ptr es:[si], 2	;@6FB47
	jbe	@@41	;@6FB4B
@@40:	mov	ax, 7Fh	;@6FB4D
	push	ax	;@6FB50
	mov	al, 6	;@6FB51
	push	ax	;@6FB53
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6FB54
@@41:	mov	ax, 7Fh	;@6FB59
	push	ax	;@6FB5C
	mov	al, 6	;@6FB5D
	push	ax	;@6FB5F
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6FB60
	jmp	@@115	;@6FB65
	mov	ax, 73h	;@6FB68
	push	ax	;@6FB6B
	db	9Ah, 25h, 0, 8, 5	; lcall 0x508, 0x25	;@6FB6C
	mov	es, word ptr ds:[889Ch]	;@6FB71
	test	byte ptr es:[si+1], 8	;@6FB75
	jne	@@42	;@6FB7A
	jmp	@@115	;@6FB7C
@@42:	mov	ax, 7Fh	;@6FB7F
	push	ax	;@6FB82
	mov	al, byte ptr es:[si+2]	;@6FB83
	push	ax	;@6FB87
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6FB88
	jmp	@@115	;@6FB8D
	mov	ax, 74h	;@6FB90
	push	ax	;@6FB93
	db	9Ah, 25h, 0, 8, 5	; lcall 0x508, 0x25	;@6FB94
	mov	es, word ptr ds:[889Ch]	;@6FB99
	test	byte ptr es:[si+1], 8	;@6FB9D
	jne	@@43	;@6FBA2
	jmp	@@115	;@6FBA4
@@43:	mov	ax, 73h	;@6FBA7
	push	ax	;@6FBAA
	db	9Ah, 25h, 0, 8, 5	; lcall 0x508, 0x25	;@6FBAB
	mov	ax, 7Fh	;@6FBB0
	push	ax	;@6FBB3
	mov	es, word ptr ds:[889Ch]	;@6FBB4
	mov	al, byte ptr es:[si+2]	;@6FBB8
	push	ax	;@6FBBC
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6FBBD
	jmp	@@115	;@6FBC2
	mov	es, word ptr ds:[889Ch]	;@6FBC5
	mov	byte ptr es:[si], 0Ah	;@6FBC9
	mov	ax, 72h	;@6FBCD
	push	ax	;@6FBD0
	push	word ptr [bp-4]	;@6FBD1
	db	9Ah, 2Ah, 0, 8, 5	; lcall 0x508, 0x2a	;@6FBD4
	jmp	@@115	;@6FBD9
@@44:	mov	es, word ptr ds:[889Ch]	;@6FBDC
	test	byte ptr es:[si+1], 8	;@6FBE0
	jne	@@45	;@6FBE5
	jmp	@@115	;@6FBE7
@@45:	mov	al, byte ptr [di+7]	;@6FBEA
	mov	ah, 0	;@6FBED
	add	ax, 9Ah	;@6FBEF
	push	ax	;@6FBF2
	mov	al, byte ptr es:[si+2]	;@6FBF3
	push	ax	;@6FBF7
	mov	es, word ptr ds:[88B4h]	;@6FBF8
	push	word ptr es:[si]	;@6FBFC
	db	9Ah, 52h, 0, 8, 5	; lcall 0x508, 0x52	;@6FBFF
	jmp	@@115	;@6FC04
	mov	es, word ptr ds:[889Ch]	;@6FC07
	test	byte ptr es:[si+1], 8	;@6FC0B
	jne	@@46	;@6FC10
	jmp	@@115	;@6FC12
@@46:	mov	es, word ptr ds:[889Ch]	;@6FC15
	mov	al, byte ptr es:[si]	;@6FC19
	mov	ah, 0	;@6FC1C
	push	ax	;@6FC1E
	mov	al, byte ptr es:[si+2]	;@6FC1F
	push	ax	;@6FC23
	mov	es, word ptr ds:[88B4h]	;@6FC24
	push	word ptr es:[si]	;@6FC28
	db	9Ah, 52h, 0, 8, 5	; lcall 0x508, 0x52	;@6FC2B
	jmp	@@115	;@6FC30
	mov	es, word ptr ds:[889Ch]	;@6FC33
	test	byte ptr es:[si+1], 8	;@6FC37
	jne	@@47	;@6FC3C
	jmp	@@115	;@6FC3E
@@47:	mov	es, word ptr ds:[889Ch]	;@6FC41
	mov	al, byte ptr es:[si+2]	;@6FC45
	mov	byte ptr [bp-8], al	;@6FC49
	mov	byte ptr es:[si+2], 0FFh	;@6FC4C
	mov	ax, 95h	;@6FC51
	push	ax	;@6FC54
	mov	al, byte ptr [bp-8]	;@6FC55
	push	ax	;@6FC58
	push	word ptr [bp-4]	;@6FC59
	db	9Ah, 52h, 0, 8, 5	; lcall 0x508, 0x52	;@6FC5C
	mov	es, word ptr ds:[889Ch]	;@6FC61
	mov	al, byte ptr [bp-8]	;@6FC65
	mov	byte ptr es:[si+2], al	;@6FC68
	jmp	@@115	;@6FC6C
	mov	es, word ptr ds:[88B4h]	;@6FC6F
	mov	al, byte ptr es:[si]	;@6FC73
	push	ax	;@6FC76
	call	dword ptr ds:[89FCh]	;@6FC77
	jmp	@@115	;@6FC7B
	mov	es, word ptr ds:[88B4h]	;@6FC7E
	mov	al, byte ptr es:[si]	;@6FC82
	push	ax	;@6FC85
	call	dword ptr ds:[89FCh]	;@6FC86
	mov	es, word ptr ds:[88B4h]	;@6FC8A
	mov	dx, word ptr es:[si+2]	;@6FC8E
	mov	ax, word ptr es:[si]	;@6FC92
	mov	cl, 8	;@6FC95
	db	9Ah, 0E3h, 3, 0, 0	; lcall 0, 0x3e3	;@6FC97
	push	ax	;@6FC9C
	call	dword ptr ds:[89FCh]	;@6FC9D
	jmp	@@115	;@6FCA1
	mov	es, word ptr ds:[889Ch]	;@6FCA4
	mov	al, byte ptr es:[si]	;@6FCA8
	mov	ah, 0	;@6FCAB
	push	ax	;@6FCAD
	push	word ptr [bp-4]	;@6FCAE
	db	9Ah, 2Ah, 0, 8, 5	; lcall 0x508, 0x2a	;@6FCB1
	jmp	@@115	;@6FCB6
	mov	es, word ptr ds:[889Ch]	;@6FCB9
	test	byte ptr es:[si+1], 8	;@6FCBD
	jne	@@48	;@6FCC2
	jmp	@@115	;@6FCC4
@@48:	mov	es, word ptr ds:[889Ch]	;@6FCC7
	mov	al, byte ptr es:[si+2]	;@6FCCB
	mov	byte ptr [bp-7], al	;@6FCCF
	mov	byte ptr es:[si+2], 0FFh	;@6FCD2
	mov	ax, 9Ch	;@6FCD7
	push	ax	;@6FCDA
	mov	al, byte ptr [bp-7]	;@6FCDB
	push	ax	;@6FCDE
	push	word ptr [bp-4]	;@6FCDF
	db	9Ah, 52h, 0, 8, 5	; lcall 0x508, 0x52	;@6FCE2
	mov	es, word ptr ds:[889Ch]	;@6FCE7
	mov	al, byte ptr [bp-7]	;@6FCEB
	mov	byte ptr es:[si+2], al	;@6FCEE
	jmp	@@115	;@6FCF2
@@49:	mov	es, word ptr ds:[889Ch]	;@6FCF5
	test	byte ptr es:[si+1], 8	;@6FCF9
	jne	@@50	;@6FCFE
	jmp	@@115	;@6FD00
@@50:	mov	ax, si	;@6FD03
	add	ax, 4	;@6FD05
	mov	word ptr [bp-0Ah], ax	;@6FD08
	mov	es, word ptr ds:[889Ch]	;@6FD0B
	mov	al, byte ptr es:[si+2]	;@6FD0F
	mov	byte ptr [bp-7], al	;@6FD13
	mov	byte ptr es:[si+2], 0FFh	;@6FD16
	mov	bx, word ptr [bp-0Ah]	;@6FD1B
	mov	al, byte ptr es:[bx+1]	;@6FD1E
	mov	ah, 0	;@6FD22
	and	ax, 49h	;@6FD24
	cmp	ax, 8	;@6FD27
	jne	@@53	;@6FD2A
	cmp	byte ptr [bp-7], 0Ch	;@6FD2C
	jne	@@53	;@6FD30
	or	byte ptr es:[bx+1], 40h	;@6FD32
	mov	ax, word ptr [bp-4]	;@6FD37
	inc	ax	;@6FD3A
	push	ax	;@6FD3B
	call	EMIT_REGISTER_HISTORY	;@6FD3C
	mov	es, word ptr ds:[889Ch]	;@6FD3F
	cmp	byte ptr es:[si], 1Bh	;@6FD43
	jne	@@51	;@6FD47
	mov	byte ptr es:[si], 16h	;@6FD49
	jmp	short @@52	;@6FD4D
@@51:	mov	es, word ptr ds:[88B4h]	;@6FD4F
	sub	word ptr es:[si+2], 2	;@6FD53
@@52:	mov	ax, 96h	;@6FD58
	push	ax	;@6FD5B
	mov	bx, word ptr [bp-0Ah]	;@6FD5C
	mov	es, word ptr ds:[889Ch]	;@6FD5F
	mov	al, byte ptr es:[bx+2]	;@6FD63
	jmp	short @@54	;@6FD67
@@53:	mov	ax, 9Ch	;@6FD69
	push	ax	;@6FD6C
	mov	al, byte ptr [bp-7]	;@6FD6D
@@54:	push	ax	;@6FD70
	push	word ptr [bp-4]	;@6FD71
	db	9Ah, 52h, 0, 8, 5	; lcall 0x508, 0x52	;@6FD74
	mov	es, word ptr ds:[889Ch]	;@6FD79
	mov	al, byte ptr [bp-7]	;@6FD7D
	mov	byte ptr es:[si+2], al	;@6FD80
	jmp	@@115	;@6FD84
	mov	es, word ptr ds:[889Ch]	;@6FD87
	test	byte ptr es:[si+1], 8	;@6FD8B
	jne	@@55	;@6FD90
	jmp	@@115	;@6FD92
@@55:	mov	es, word ptr ds:[889Ch]	;@6FD95
	mov	al, byte ptr es:[si+2]	;@6FD99
	mov	byte ptr [bp-7], al	;@6FD9D
	mov	byte ptr es:[si+2], 0FFh	;@6FDA0
	mov	al, byte ptr [di+7]	;@6FDA5
	mov	ah, 0	;@6FDA8
	add	ax, 9Ah	;@6FDAA
	push	ax	;@6FDAD
	mov	al, byte ptr [bp-7]	;@6FDAE
	push	ax	;@6FDB1
	push	word ptr [bp-4]	;@6FDB2
	db	9Ah, 52h, 0, 8, 5	; lcall 0x508, 0x52	;@6FDB5
	mov	es, word ptr ds:[889Ch]	;@6FDBA
	mov	al, byte ptr [bp-7]	;@6FDBE
	mov	byte ptr es:[si+2], al	;@6FDC1
	jmp	@@115	;@6FDC5
@@56:	mov	es, word ptr ds:[88B4h]	;@6FDC8
	push	word ptr es:[si]	;@6FDCC
	call	dword ptr ds:[8A3Ch]	;@6FDCF
	jmp	@@115	;@6FDD3
	mov	es, word ptr ds:[889Ch]	;@6FDD6
	test	byte ptr es:[si+1], 8	;@6FDDA
	jne	@@57	;@6FDDF
	jmp	@@115	;@6FDE1
@@57:	mov	al, byte ptr es:[si]	;@6FDE4
	mov	ah, 0	;@6FDE7
	push	ax	;@6FDE9
	mov	es, word ptr ds:[88B4h]	;@6FDEA
	mov	al, byte ptr es:[si]	;@6FDEE
	push	ax	;@6FDF1
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6FDF2
	jmp	@@115	;@6FDF7
	mov	es, word ptr ds:[889Ch]	;@6FDFA
	mov	al, byte ptr es:[si]	;@6FDFE
	mov	ah, 0	;@6FE01
	push	ax	;@6FE03
	mov	es, word ptr ds:[88B4h]	;@6FE04
	mov	al, byte ptr es:[si]	;@6FE08
	push	ax	;@6FE0B
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6FE0C
	jmp	@@115	;@6FE11
	mov	es, word ptr ds:[889Ch]	;@6FE14
	mov	al, byte ptr es:[si]	;@6FE18
	mov	ah, 0	;@6FE1B
	push	ax	;@6FE1D
	mov	es, word ptr ds:[88B4h]	;@6FE1E
	push	word ptr es:[si]	;@6FE22
	db	9Ah, 2Ah, 0, 8, 5	; lcall 0x508, 0x2a	;@6FE25
	jmp	@@115	;@6FE2A
@@58:	mov	es, word ptr ds:[889Ch]	;@6FE2D
	test	byte ptr es:[si+1], 8	;@6FE31
	je	@@59	;@6FE36
	jmp	@@115	;@6FE38
@@59:	mov	ax, 90h	;@6FE3B
	push	ax	;@6FE3E
	db	9Ah, 25h, 0, 8, 5	; lcall 0x508, 0x25	;@6FE3F
	jmp	@@115	;@6FE44
	jmp	@@113	;@6FE47
	mov	es, word ptr ds:[889Ch]	;@6FE4A
	test	byte ptr es:[si+1], 8	;@6FE4E
	jne	@@60	;@6FE53
	mov	es, word ptr ds:[88B4h]	;@6FE55
	mov	bx, word ptr es:[si+2]	;@6FE59
	shl	bx, 1	;@6FE5D
	shl	bx, 1	;@6FE5F
	push	word ptr es:[bx]	;@6FE61
	db	9Ah, 70h, 0, 0F0h, 4	; lcall 0x4f0, 0x70	;@6FE64
	or	ax, ax	;@6FE69
	je	@@60	;@6FE6B
	mov	ax, 90h	;@6FE6D
	jmp	@@114	;@6FE70
@@60:	mov	es, word ptr ds:[889Ch]	;@6FE73
	test	byte ptr es:[si+1], 8	;@6FE77
	jne	@@61	;@6FE7C
	jmp	@@115	;@6FE7E
@@61:	mov	es, word ptr ds:[88B4h]	;@6FE81
	push	word ptr es:[si]	;@6FE85
	db	9Ah, 25h, 0, 0E8h, 4	; lcall 0x4e8, 0x25	;@6FE88
	mov	byte ptr [bp-7], al	;@6FE8D
	mov	es, word ptr ds:[889Ch]	;@6FE90
	mov	al, byte ptr es:[si+2]	;@6FE94
	cmp	al, byte ptr [bp-7]	;@6FE98
	jne	@@62	;@6FE9B
	jmp	@@115	;@6FE9D
@@62:	mov	ax, 9Ch	;@6FEA0
	push	ax	;@6FEA3
	mov	al, byte ptr es:[si+2]	;@6FEA4
	push	ax	;@6FEA8
	mov	al, byte ptr [bp-7]	;@6FEA9
	push	ax	;@6FEAC
	db	9Ah, 57h, 0, 8, 5	; lcall 0x508, 0x57	;@6FEAD
	jmp	@@115	;@6FEB2
	mov	es, word ptr ds:[889Ch]	;@6FEB5
	test	byte ptr es:[si+1], 8	;@6FEB9
	jne	@@63	;@6FEBE
	jmp	@@115	;@6FEC0
@@63:	mov	al, byte ptr [di+7]	;@6FEC3
	mov	ah, 0	;@6FEC6
	add	ax, 61h	;@6FEC8
	push	ax	;@6FECB
	push	word ptr [bp-4]	;@6FECC
	db	9Ah, 2Ah, 0, 8, 5	; lcall 0x508, 0x2a	;@6FECF
	jmp	@@115	;@6FED4
	mov	es, word ptr ds:[88B4h]	;@6FED7
	cmp	word ptr es:[si+2], 0	;@6FEDB
	je	@@64	;@6FEE0
	mov	bx, word ptr es:[si+2]	;@6FEE2
	shl	bx, 1	;@6FEE6
	shl	bx, 1	;@6FEE8
	mov	es, word ptr ds:[889Ch]	;@6FEEA
	test	byte ptr es:[bx+1], 1	;@6FEEE
	je	@@64	;@6FEF3
	mov	al, byte ptr es:[si]	;@6FEF5
	mov	ah, 0	;@6FEF8
	push	ax	;@6FEFA
	mov	es, word ptr ds:[88B4h]	;@6FEFB
	push	word ptr es:[si+2]	;@6FEFF
	db	9Ah, 2Ah, 0, 8, 5	; lcall 0x508, 0x2a	;@6FF03
	jmp	short @@66	;@6FF08
@@64:	mov	al, byte ptr ds:[8D30h]	;@6FF0A
	cbw	;@6FF0D
	or	ax, ax	;@6FF0E
	jne	@@65	;@6FF10
	mov	bx, word ptr [bp+4]	;@6FF12
	mov	es, word ptr ds:[8870h]	;@6FF15
	test	word ptr es:[bx+8], 0F8FFh	;@6FF19
	je	@@65	;@6FF1F
	push	word ptr es:[bx+8]	;@6FF21
	db	9Ah, 3Eh, 0, 0F0h, 4	; lcall 0x4f0, 0x3e	;@6FF25
	mov	bx, word ptr [bp+4]	;@6FF2A
	mov	es, word ptr ds:[8870h]	;@6FF2D
	mov	word ptr es:[bx+8], ax	;@6FF31
@@65:	mov	es, word ptr ds:[889Ch]	;@6FF35
	mov	al, byte ptr es:[si]	;@6FF39
	mov	ah, 0	;@6FF3C
	push	ax	;@6FF3E
	db	9Ah, 25h, 0, 8, 5	; lcall 0x508, 0x25	;@6FF3F
@@66:	mov	byte ptr ds:[8D30h], 0	;@6FF44
	jmp	@@115	;@6FF49
@@67:	mov	es, word ptr ds:[889Ch]	;@6FF4C
	mov	al, byte ptr es:[si+2]	;@6FF50
	mov	byte ptr [bp-7], al	;@6FF54
	inc	al	;@6FF57
	mov	byte ptr [bp-7], al	;@6FF59
	mov	ax, 9Bh	;@6FF5C
	push	ax	;@6FF5F
	mov	al, byte ptr [bp-7]	;@6FF60
	push	ax	;@6FF63
	xor	ax, ax	;@6FF64
	push	ax	;@6FF66
	db	9Ah, 4Dh, 0, 8, 5	; lcall 0x508, 0x4d	;@6FF67
	jmp	@@115	;@6FF6C
@@68:	jmp	@@113	;@6FF6F
	mov	es, word ptr ds:[889Ch]	;@6FF72
	test	byte ptr es:[si+1], 8	;@6FF76
	jne	@@69	;@6FF7B
	jmp	@@115	;@6FF7D
@@69:	mov	es, word ptr ds:[88B4h]	;@6FF80
	mov	ax, word ptr es:[si]	;@6FF84
	mov	word ptr [bp-6], ax	;@6FF87
	mov	bx, word ptr [bp-6]	;@6FF8A
	mov	es, word ptr ds:[888Ah]	;@6FF8D
	cmp	byte ptr es:[bx+0Dh], 5	;@6FF91
	je	@@70	;@6FF96
	cmp	byte ptr es:[bx+0Dh], 6	;@6FF98
	je	@@70	;@6FF9D
	jmp	@@81	;@6FF9F
@@70:	mov	es, word ptr ds:[889Ch]	;@6FFA2
	mov	al, byte ptr es:[si+2]	;@6FFA6
	mov	byte ptr [bp-8], al	;@6FFAA
	mov	byte ptr es:[si+2], 0FFh	;@6FFAD
	mov	byte ptr es:[si], 10h	;@6FFB2
	mov	ax, 95h	;@6FFB6
	push	ax	;@6FFB9
	mov	al, byte ptr [bp-8]	;@6FFBA
	push	ax	;@6FFBD
	push	word ptr [bp-4]	;@6FFBE
	db	9Ah, 52h, 0, 8, 5	; lcall 0x508, 0x52	;@6FFC1
	mov	es, word ptr ds:[889Ch]	;@6FFC6
	mov	al, byte ptr [bp-8]	;@6FFCA
	mov	byte ptr es:[si+2], al	;@6FFCD
	jmp	@@115	;@6FFD1
	mov	es, word ptr ds:[88B4h]	;@6FFD4
	mov	ax, word ptr es:[si]	;@6FFD8
	shl	ax, 1	;@6FFDB
	shl	ax, 1	;@6FFDD
	mov	word ptr [bp-0Eh], ax	;@6FFDF
	mov	bx, word ptr [bp-0Eh]	;@6FFE2
	mov	es, word ptr ds:[889Ch]	;@6FFE5
	test	byte ptr es:[bx+1], 1	;@6FFE9
	jne	@@71	;@6FFEE
	mov	ax, 94h	;@6FFF0
	push	ax	;@6FFF3
	mov	al, 0Eh	;@6FFF4
	push	ax	;@6FFF6
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6FFF7
	call	dword ptr ds:[8A40h]	;@6FFFC
	mov	ax, 94h	;@70000
	push	ax	;@70003
	mov	es, word ptr ds:[88B4h]	;@70004
	push	word ptr es:[si+2]	;@70008
	db	9Ah, 2Ah, 0, 8, 5	; lcall 0x508, 0x2a	;@7000C
	mov	ax, 94h	;@70011
	push	ax	;@70014
	mov	es, word ptr ds:[88B4h]	;@70015
	push	word ptr es:[si]	;@70019
	db	9Ah, 2Ah, 0, 8, 5	; lcall 0x508, 0x2a	;@7001C
	mov	ax, 0A1h	;@70021
	jmp	@@114	;@70024
@@71:	mov	es, word ptr ds:[889Ch]	;@70027
	mov	al, byte ptr es:[si]	;@7002B
	mov	ah, 0	;@7002E
	push	ax	;@70030
	mov	es, word ptr ds:[88B4h]	;@70031
	push	word ptr es:[si]	;@70035
	db	9Ah, 2Ah, 0, 8, 5	; lcall 0x508, 0x2a	;@70038
	jmp	@@115	;@7003D
@@72:	mov	es, word ptr ds:[889Ch]	;@70040
	mov	al, byte ptr es:[si+2]	;@70044
	mov	byte ptr [bp-8], al	;@70048
	mov	byte ptr es:[si+2], 0FFh	;@7004B
	mov	es, word ptr ds:[88B4h]	;@70050
	mov	word ptr es:[si+2], 0	;@70054
	mov	es, word ptr ds:[889Ch]	;@7005A
	mov	al, byte ptr es:[si]	;@7005E
	mov	ah, 0	;@70061
	push	ax	;@70063
	push	word ptr [bp-4]	;@70064
	db	9Ah, 2Ah, 0, 8, 5	; lcall 0x508, 0x2a	;@70067
	mov	es, word ptr ds:[889Ch]	;@7006C
	mov	al, byte ptr [bp-8]	;@70070
	mov	byte ptr es:[si+2], al	;@70073
	jmp	@@115	;@70077
@@73:	mov	es, word ptr ds:[88B4h]	;@7007A
	mov	ax, word ptr es:[si+2]	;@7007E
	shl	ax, 1	;@70082
	shl	ax, 1	;@70084
	mov	word ptr [bp-0Ch], ax	;@70086
	mov	es, word ptr ds:[889Ch]	;@70089
	mov	bx, word ptr [bp-0Ch]	;@7008D
	cmp	byte ptr es:[bx], 9	;@70090
	je	@@74	;@70094
	jmp	@@81	;@70096
@@74:	test	byte ptr es:[bx+1], 1	;@70099
	jne	@@75	;@7009E
	jmp	@@81	;@700A0
@@75:	cmp	byte ptr ds:[1710h], 0	;@700A3
	je	@@76	;@700A8
	jmp	@@81	;@700AA
@@76:	mov	es, word ptr ds:[88B4h]	;@700AD
	mov	ax, word ptr es:[bx]	;@700B1
	mov	word ptr [bp-10h], ax	;@700B4
	jmp	short @@78	;@700B7
@@77:	mov	es, word ptr ds:[889Ch]	;@700B9
	mov	al, byte ptr es:[si]	;@700BD
	mov	ah, 0	;@700C0
	push	ax	;@700C2
	mov	es, word ptr ds:[88B4h]	;@700C3
	push	word ptr es:[si]	;@700C7
	mov	ax, 1	;@700CA
	push	ax	;@700CD
	db	9Ah, 3Eh, 0, 8, 5	; lcall 0x508, 0x3e	;@700CE
	dec	word ptr [bp-10h]	;@700D3
@@78:	cmp	word ptr [bp-10h], 0	;@700D6
	ja	@@77	;@700DA
	mov	es, word ptr ds:[889Ch]	;@700DC
	mov	al, byte ptr es:[si+1]	;@700E0
	mov	ah, 0	;@700E4
	and	ax, 0Ah	;@700E6
	cmp	ax, 0Ah	;@700E9
	je	@@79	;@700EC
	jmp	@@115	;@700EE
@@79:	mov	es, word ptr ds:[88B4h]	;@700F1
	push	word ptr es:[si]	;@700F5
	db	9Ah, 25h, 0, 0E8h, 4	; lcall 0x4e8, 0x25	;@700F8
	cbw	;@700FD
	mov	word ptr [bp-10h], ax	;@700FE
	mov	es, word ptr ds:[889Ch]	;@70101
	mov	al, byte ptr es:[si+2]	;@70105
	cbw	;@70109
	cmp	ax, word ptr [bp-10h]	;@7010A
	jne	@@80	;@7010D
	jmp	@@115	;@7010F
@@80:	mov	al, byte ptr [di+7]	;@70112
	mov	ah, 0	;@70115
	add	ax, 9Ah	;@70117
	push	ax	;@7011A
	mov	al, byte ptr es:[si+2]	;@7011B
	push	ax	;@7011F
	mov	es, word ptr ds:[88B4h]	;@70120
	push	word ptr es:[si]	;@70124
	db	9Ah, 52h, 0, 8, 5	; lcall 0x508, 0x52	;@70127
	jmp	@@115	;@7012C
@@81:	mov	ax, word ptr [di+3]	;@7012F
	and	ax, 2	;@70132
	or	ax, 0	;@70135
	jne	@@82	;@70138
	jmp	@@95	;@7013A
@@82:	mov	ax, word ptr [di+3]	;@7013D
	and	ax, 1	;@70140
	or	ax, 0	;@70143
	je	@@84	;@70146
	mov	es, word ptr ds:[889Ch]	;@70148
	test	byte ptr es:[si+1], 8	;@7014C
	jne	@@83	;@70151
	jmp	@@94	;@70153
@@83:	mov	al, byte ptr [di+7]	;@70156
	mov	ah, 0	;@70159
	add	ax, 61h	;@7015B
	push	ax	;@7015E
	push	word ptr [bp-4]	;@7015F
	db	9Ah, 2Ah, 0, 8, 5	; lcall 0x508, 0x2a	;@70162
	jmp	@@94	;@70167
@@84:	mov	es, word ptr ds:[889Ch]	;@7016A
	test	byte ptr es:[si+1], 2	;@7016E
	je	@@88	;@70173
	test	byte ptr es:[si+1], 8	;@70175
	je	@@85	;@7017A
	push	si	;@7017C
	call	EMIT_EVAL_STACK_INSN	;@7017D
	jmp	@@94	;@70180
@@85:	mov	es, word ptr ds:[889Ch]	;@70183
	test	byte ptr es:[si+1], 80h	;@70187
	je	@@86	;@7018C
	jmp	@@93	;@7018E
@@86:	mov	ax, word ptr [di+3]	;@70191
	and	ax, 4	;@70194
	or	ax, 0	;@70197
	je	@@87	;@7019A
	mov	es, word ptr ds:[889Ch]	;@7019C
	mov	al, byte ptr es:[si]	;@701A0
	mov	ah, 0	;@701A3
	push	ax	;@701A5
	mov	es, word ptr ds:[88B4h]	;@701A6
	push	word ptr es:[si]	;@701AA
	db	9Ah, 2Ah, 0, 8, 5	; lcall 0x508, 0x2a	;@701AD
	jmp	@@94	;@701B2
@@87:	mov	es, word ptr ds:[889Ch]	;@701B5
	mov	al, byte ptr es:[si]	;@701B9
	mov	ah, 0	;@701BC
	push	ax	;@701BE
	mov	es, word ptr ds:[88B4h]	;@701BF
	push	word ptr es:[si]	;@701C3
	db	9Ah, 57h, 0, 0F0h, 4	; lcall 0x4f0, 0x57	;@701C6
	jmp	short @@94	;@701CB
@@88:	mov	es, word ptr ds:[88B4h]	;@701CD
	cmp	word ptr es:[si+2], 0	;@701D1
	je	@@89	;@701D6
	mov	bx, word ptr es:[si+2]	;@701D8
	shl	bx, 1	;@701DC
	shl	bx, 1	;@701DE
	mov	es, word ptr ds:[889Ch]	;@701E0
	test	byte ptr es:[bx+1], 1	;@701E4
	je	@@89	;@701E9
	mov	al, byte ptr es:[si]	;@701EB
	mov	ah, 0	;@701EE
	push	ax	;@701F0
	mov	es, word ptr ds:[88B4h]	;@701F1
	push	word ptr es:[si+2]	;@701F5
	db	9Ah, 2Ah, 0, 8, 5	; lcall 0x508, 0x2a	;@701F9
	jmp	short @@92	;@701FE
@@89:	cmp	byte ptr ds:[8D30h], 0	;@70200
	je	@@90	;@70205
	mov	es, word ptr ds:[889Ch]	;@70207
	mov	al, byte ptr es:[si]	;@7020B
	mov	ah, 0	;@7020E
	push	ax	;@70210
	db	9Ah, 5Ch, 0, 0F0h, 4	; lcall 0x4f0, 0x5c	;@70211
	jmp	short @@91	;@70216
@@90:	mov	es, word ptr ds:[889Ch]	;@70218
	mov	al, byte ptr es:[si]	;@7021C
	mov	ah, 0	;@7021F
@@91:	push	ax	;@70221
	db	9Ah, 25h, 0, 8, 5	; lcall 0x508, 0x25	;@70222
@@92:	mov	es, word ptr ds:[889Ch]	;@70227
	test	byte ptr es:[si+1], 8	;@7022B
	jne	@@94	;@70230
@@93:	mov	ax, 90h	;@70232
	push	ax	;@70235
	db	9Ah, 25h, 0, 8, 5	; lcall 0x508, 0x25	;@70236
@@94:	mov	byte ptr ds:[8D30h], 0	;@7023B
	jmp	@@115	;@70240
@@95:	mov	ax, word ptr [di+3]	;@70243
	and	ax, 9	;@70246
	or	ax, 0	;@70249
	jne	@@96	;@7024C
	jmp	@@101	;@7024E
@@96:	mov	es, word ptr ds:[889Ch]	;@70251
	test	byte ptr es:[si+1], 8	;@70255
	jne	@@100	;@7025A
	cmp	word ptr [bp-2], 1	;@7025C
	jbe	@@97	;@70260
	jmp	@@115	;@70262
@@97:	mov	bx, word ptr [bp+4]	;@70265
	mov	es, word ptr ds:[8870h]	;@70268
	mov	ax, word ptr es:[bx+8]	;@7026C
	and	ax, 0F8FFh	;@70270
	cmp	ax, 1	;@70273
	jne	@@98	;@70276
	jmp	@@115	;@70278
@@98:	test	word ptr es:[bx+8], 0F8FFh	;@7027B
	jne	@@99	;@70281
	jmp	@@115	;@70283
@@99:	mov	al, byte ptr [di+7]	;@70286
	mov	ah, 0	;@70289
	add	ax, 7Fh	;@7028B
	push	ax	;@7028E
	push	word ptr [bp-4]	;@7028F
	xor	ax, ax	;@70292
	push	ax	;@70294
	db	9Ah, 3Eh, 0, 8, 5	; lcall 0x508, 0x3e	;@70295
	jmp	@@115	;@7029A
@@100:	mov	es, word ptr ds:[889Ch]	;@7029D
	mov	al, byte ptr es:[si+2]	;@702A1
	mov	byte ptr [bp-7], al	;@702A5
	mov	byte ptr es:[si+2], 0FFh	;@702A8
	mov	al, byte ptr [di+7]	;@702AD
	mov	ah, 0	;@702B0
	add	ax, 9Ah	;@702B2
	push	ax	;@702B5
	mov	al, byte ptr [bp-7]	;@702B6
	push	ax	;@702B9
	push	word ptr [bp-4]	;@702BA
	db	9Ah, 52h, 0, 8, 5	; lcall 0x508, 0x52	;@702BD
	mov	es, word ptr ds:[889Ch]	;@702C2
	mov	al, byte ptr [bp-7]	;@702C6
	mov	byte ptr es:[si+2], al	;@702C9
	jmp	@@115	;@702CD
@@101:	mov	es, word ptr ds:[88B4h]	;@702D0
	push	word ptr es:[si]	;@702D4
	db	9Ah, 25h, 0, 0E8h, 4	; lcall 0x4e8, 0x25	;@702D7
	mov	byte ptr [bp-7], al	;@702DC
	mov	es, word ptr ds:[889Ch]	;@702DF
	test	byte ptr es:[si+1], 2	;@702E3
	je	@@102	;@702E8
	jmp	@@108	;@702EA
@@102:	test	byte ptr es:[si+1], 8	;@702ED
	je	@@105	;@702F2
	mov	es, word ptr ds:[88B4h]	;@702F4
	cmp	word ptr es:[si+2], 0	;@702F8
	je	@@103	;@702FD
	mov	es, word ptr ds:[889Ch]	;@702FF
	mov	al, byte ptr es:[si]	;@70303
	mov	ah, 0	;@70306
	push	ax	;@70308
	mov	al, byte ptr es:[si+2]	;@70309
	push	ax	;@7030D
	mov	es, word ptr ds:[88B4h]	;@7030E
	push	word ptr es:[si+2]	;@70312
	db	9Ah, 52h, 0, 8, 5	; lcall 0x508, 0x52	;@70316
	jmp	@@115	;@7031B
@@103:	mov	es, word ptr ds:[88B4h]	;@7031E
	cmp	word ptr es:[si], 0	;@70322
	je	@@104	;@70326
	mov	es, word ptr ds:[889Ch]	;@70328
	mov	al, byte ptr es:[si]	;@7032C
	mov	ah, 0	;@7032F
	push	ax	;@70331
	mov	al, byte ptr es:[si+2]	;@70332
	push	ax	;@70336
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@70337
	jmp	@@115	;@7033C
@@104:	mov	es, word ptr ds:[889Ch]	;@7033F
	mov	al, byte ptr es:[si]	;@70343
	mov	ah, 0	;@70346
	push	ax	;@70348
	db	9Ah, 25h, 0, 8, 5	; lcall 0x508, 0x25	;@70349
	jmp	@@115	;@7034E
@@105:	mov	es, word ptr ds:[88B4h]	;@70351
	cmp	word ptr es:[si+2], 0	;@70355
	je	@@106	;@7035A
	mov	es, word ptr ds:[889Ch]	;@7035C
	mov	al, byte ptr es:[si]	;@70360
	mov	ah, 0	;@70363
	push	ax	;@70365
	mov	es, word ptr ds:[88B4h]	;@70366
	push	word ptr es:[si]	;@7036A
	push	word ptr es:[si+2]	;@7036D
	db	9Ah, 43h, 0, 8, 5	; lcall 0x508, 0x43	;@70371
	jmp	@@115	;@70376
@@106:	mov	es, word ptr ds:[88B4h]	;@70379
	cmp	word ptr es:[si], 0	;@7037D
	je	@@107	;@70381
	mov	es, word ptr ds:[889Ch]	;@70383
	mov	al, byte ptr es:[si]	;@70387
	mov	ah, 0	;@7038A
	push	ax	;@7038C
	mov	es, word ptr ds:[88B4h]	;@7038D
	push	word ptr es:[si]	;@70391
	db	9Ah, 2Ah, 0, 8, 5	; lcall 0x508, 0x2a	;@70394
	jmp	@@115	;@70399
@@107:	mov	es, word ptr ds:[889Ch]	;@7039C
	mov	al, byte ptr es:[si]	;@703A0
	mov	ah, 0	;@703A3
	push	ax	;@703A5
	db	9Ah, 25h, 0, 8, 5	; lcall 0x508, 0x25	;@703A6
	jmp	@@115	;@703AB
@@108:	mov	es, word ptr ds:[889Ch]	;@703AE
	test	byte ptr es:[si+1], 8	;@703B2
	je	@@111	;@703B7
	mov	es, word ptr ds:[88B4h]	;@703B9
	cmp	word ptr es:[si+2], 0	;@703BD
	je	@@109	;@703C2
	push	si	;@703C4
	push	di	;@703C5
	call	EMIT_REG_ASSIGNED_BINARY	;@703C6
	jmp	@@115	;@703C9
@@109:	mov	es, word ptr ds:[88B4h]	;@703CC
	cmp	word ptr es:[si], 0	;@703D0
	je	@@110	;@703D4
	mov	es, word ptr ds:[889Ch]	;@703D6
	mov	al, byte ptr es:[si]	;@703DA
	mov	ah, 0	;@703DD
	push	ax	;@703DF
	mov	es, word ptr ds:[88B4h]	;@703E0
	push	word ptr es:[si]	;@703E4
	db	9Ah, 2Ah, 0, 8, 5	; lcall 0x508, 0x2a	;@703E7
	jmp	short @@115	;@703EC
@@110:	mov	es, word ptr ds:[889Ch]	;@703EE
	mov	al, byte ptr es:[si]	;@703F2
	mov	ah, 0	;@703F5
	push	ax	;@703F7
	db	9Ah, 25h, 0, 8, 5	; lcall 0x508, 0x25	;@703F8
	jmp	short @@115	;@703FD
@@111:	mov	es, word ptr ds:[889Ch]	;@703FF
	test	byte ptr es:[si+1], 80h	;@70403
	jne	@@115	;@70408
	mov	es, word ptr ds:[88B4h]	;@7040A
	cmp	word ptr es:[si+2], 0	;@7040E
	je	@@112	;@70413
	mov	es, word ptr ds:[889Ch]	;@70415
	mov	al, byte ptr es:[si]	;@70419
	mov	ah, 0	;@7041C
	push	ax	;@7041E
	mov	es, word ptr ds:[88B4h]	;@7041F
	push	word ptr es:[si]	;@70423
	push	word ptr es:[si+2]	;@70426
	db	9Ah, 43h, 0, 8, 5	; lcall 0x508, 0x43	;@7042A
	jmp	short @@115	;@7042F
@@112:	mov	es, word ptr ds:[88B4h]	;@70431
	cmp	word ptr es:[si], 0	;@70435
	je	@@113	;@70439
	mov	es, word ptr ds:[889Ch]	;@7043B
	mov	al, byte ptr es:[si]	;@7043F
	mov	ah, 0	;@70442
	push	ax	;@70444
	mov	es, word ptr ds:[88B4h]	;@70445
	push	word ptr es:[si]	;@70449
	db	9Ah, 2Ah, 0, 8, 5	; lcall 0x508, 0x2a	;@7044C
	jmp	short @@115	;@70451
@@113:	mov	es, word ptr ds:[889Ch]	;@70453
	mov	al, byte ptr es:[si]	;@70457
	mov	ah, 0	;@7045A
@@114:	push	ax	;@7045C
	db	9Ah, 25h, 0, 8, 5	; lcall 0x508, 0x25	;@7045D
@@115:	dec	word ptr [bp-2]	;@70462
	inc	word ptr [bp-4]	;@70465
	add	si, 4	;@70468
@@116:	cmp	word ptr [bp-2], 0	;@7046B
	je	@@117	;@7046F
	jmp	@@1	;@70471
@@117:	cmp	byte ptr ds:[8ACCh], 0	;@70474
	je	@@118	;@70479
	mov	word ptr ds:[8D44h], 0	;@7047B
	mov	word ptr ds:[8D4Dh], 0	;@70481
	mov	ax, 57h	;@70487
	push	ax	;@7048A
	call	dword ptr ds:[8A10h]	;@7048B
	mov	byte ptr ds:[8ACCh], 0	;@7048F
@@118:	cmp	byte ptr ds:[8ACDh], 0	;@70494
	je	@@119	;@70499
	mov	word ptr ds:[8D44h], 1	;@7049B
	mov	byte ptr ds:[8D48h], 0Ch	;@704A1
	mov	ax, 8D4Dh	;@704A6
	push	ds	;@704A9
	push	ax	;@704AA
	mov	ax, 8D3Ah	;@704AB
	push	ds	;@704AE
	push	ax	;@704AF
	mov	cx, 9	;@704B0
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@704B3
	mov	ax, 9Ch	;@704B8
	push	ax	;@704BB
	call	dword ptr ds:[8A10h]	;@704BC
	mov	byte ptr ds:[8ACDh], 0	;@704C0
@@119:	mov	ax, word ptr [bp-4]	;@704C5
	neg	ax	;@704C8
	push	ax	;@704CA
	call	EMIT_REGISTER_HISTORY	;@704CB
	pop	di	;@704CE
	pop	si	;@704CF
	mov	sp, bp	;@704D0
	pop	bp	;@704D2
	dec	bp	;@704D3
	ret	2	;@704D4
	db	0EEh, 4, 0DFh, 4, 14h, 5, 14h, 5, 9Fh, 9, 9Fh, 9, 9Fh, 9, 9Fh	;@704D7
	db	9, 9Fh, 9, 47h, 7, 47h, 7, 47h, 7, 9Fh, 9, 9Fh, 9, 9Fh, 9, 9Fh
	db	9, 9Fh, 9, 9Fh, 9, 9Fh, 9, 46h, 6, 6Ah, 6, 6Ah, 6, 84h, 6, 0B7h
	db	6, 0B7h, 6, 9Fh, 9, 9Fh, 9, 9Fh, 9, 77h, 4
	db	35h, 4, 0D8h, 3, 0, 4, 97h, 8, 44h, 8, 0B0h, 8	;@70511
	db	0EAh, 8, 0EAh, 8, 0EAh, 8, 0EAh, 8, 0EAh, 8, 0EAh, 8, 9Fh, 9, 9Fh	;@7051D
	db	9, 9Fh, 9, 9Fh, 9, 9Fh, 9, 9Fh, 9, 9Fh, 9, 9Fh, 9, 9Fh, 9, 9Fh
	db	9, 9Fh, 9, 0EAh, 8
	db	0D2h, 0Ch, 0BAh, 6, 9Fh, 9, 0D2h, 0Ch, 0D2h, 0Ch, 16h, 3, 16h	;@70541
	db	3, 9Fh, 9, 9Fh, 9, 9Fh, 9, 9Fh, 9, 0E2h, 7, 0A3h, 4, 9Fh, 9, 9Fh
	db	9, 29h, 5, 9Fh, 9, 9Fh, 9, 9Fh, 9, 0F7h, 5, 0F7h, 5, 9Fh, 9, 25h
	db	7, 25h, 7, 25h, 7
EMIT_HELPER_CALL_FOR_NODE:	inc	bp	;@70573
	push	bp	;@70574
	mov	bp, sp	;@70575
	dec	sp	;@70577
	dec	sp	;@70578
	push	si	;@70579
	push	di	;@7057A
	mov	si, word ptr [bp+6]	;@7057B
	mov	di, word ptr [bp+4]	;@7057E
	mov	es, word ptr ds:[889Ch]	;@70581
	mov	al, byte ptr es:[si+2]	;@70585
	mov	byte ptr [bp-1], al	;@70589
	mov	byte ptr es:[si], 10h	;@7058C
	mov	byte ptr es:[si+2], 0FFh	;@70590
	mov	bx, word ptr [di+0Dh]	;@70595
	shl	bx, 1	;@70598
	push	word ptr [bx+5358h]	;@7059A
	mov	ax, 1	;@7059E
	push	ax	;@705A1
	call	dword ptr ds:[8368h]	;@705A2
	push	ax	;@705A6
	mov	al, 0	;@705A7
	push	ax	;@705A9
	mov	al, 10h	;@705AA
	push	ax	;@705AC
	db	9Ah, 2Ah, 0, 0E0h, 4	; lcall 0x4e0, 0x2a	;@705AD
	mov	es, word ptr ds:[88B4h]	;@705B2
	mov	word ptr es:[si], ax	;@705B6
	mov	word ptr es:[si+2], 0	;@705B9
	cmp	byte ptr ds:[170Fh], 0	;@705BF
	jne	@@1	;@705C4
	mov	ax, 94h	;@705C6
	push	ax	;@705C9
	mov	al, 0Eh	;@705CA
	push	ax	;@705CC
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@705CD
	mov	ax, 77h	;@705D2
	jmp	short @@3	;@705D5
@@1:	cmp	byte ptr ds:[1711h], 0	;@705D7
	je	@@2	;@705DC
	mov	ax, 77h	;@705DE
	jmp	short @@3	;@705E1
@@2:	mov	ax, 78h	;@705E3
@@3:	push	ax	;@705E6
	push	word ptr ds:[8938h]	;@705E7
	db	9Ah, 2Ah, 0, 8, 5	; lcall 0x508, 0x2a	;@705EB
	mov	es, word ptr ds:[889Ch]	;@705F0
	mov	al, byte ptr [bp-1]	;@705F4
	mov	byte ptr es:[si+2], al	;@705F7
	pop	di	;@705FB
	pop	si	;@705FC
	mov	sp, bp	;@705FD
	pop	bp	;@705FF
	dec	bp	;@70600
	ret	4	;@70601
EMIT_REG_ASSIGNED_BINARY:	inc	bp	;@70604
	push	bp	;@70605
	mov	bp, sp	;@70606
	dec	sp	;@70608
	dec	sp	;@70609
	push	si	;@7060A
	push	di	;@7060B
	mov	si, word ptr [bp+6]	;@7060C
	mov	di, word ptr [bp+4]	;@7060F
	mov	es, word ptr ds:[88B4h]	;@70612
	push	word ptr es:[si+2]	;@70616
	db	9Ah, 25h, 0, 0E8h, 4	; lcall 0x4e8, 0x25	;@7061A
	mov	byte ptr [bp-1], al	;@7061F
	mov	es, word ptr ds:[88B4h]	;@70622
	push	word ptr es:[si]	;@70626
	db	9Ah, 25h, 0, 0E8h, 4	; lcall 0x4e8, 0x25	;@70629
	mov	byte ptr [bp-2], al	;@7062E
	mov	es, word ptr ds:[889Ch]	;@70631
	mov	al, byte ptr es:[si]	;@70635
	mov	ah, 0	;@70638
	mov	dx, 13h	;@7063A
	imul	dx	;@7063D
	mov	bx, ax	;@7063F
	mov	ax, word ptr [bx+3FBBh]	;@70641
	and	ax, 4	;@70645
	or	ax, 0	;@70648
	je	@@4	;@7064B
	test	byte ptr es:[si+1], 80h	;@7064D
	jne	@@1	;@70652
	mov	al, byte ptr es:[si]	;@70654
	mov	ah, 0	;@70657
	push	ax	;@70659
	mov	es, word ptr ds:[88B4h]	;@7065A
	push	word ptr es:[si]	;@7065E
	push	word ptr es:[si+2]	;@70661
	db	9Ah, 43h, 0, 8, 5	; lcall 0x508, 0x43	;@70665
@@1:	mov	es, word ptr ds:[889Ch]	;@7066A
	mov	al, byte ptr es:[si+2]	;@7066E
	cmp	al, byte ptr [bp-1]	;@70672
	jne	@@2	;@70675
	jmp	@@8	;@70677
@@2:	cmp	byte ptr [bp-1], 0FFh	;@7067A
	je	@@3	;@7067E
	mov	al, byte ptr [di+7]	;@70680
	mov	ah, 0	;@70683
	add	ax, 9Ah	;@70685
	push	ax	;@70688
	mov	al, byte ptr es:[si+2]	;@70689
	push	ax	;@7068D
	mov	al, byte ptr [bp-1]	;@7068E
	push	ax	;@70691
	db	9Ah, 57h, 0, 8, 5	; lcall 0x508, 0x57	;@70692
	jmp	@@8	;@70697
@@3:	mov	al, byte ptr [di+7]	;@7069A
	mov	ah, 0	;@7069D
	add	ax, 9Ah	;@7069F
	push	ax	;@706A2
	mov	es, word ptr ds:[889Ch]	;@706A3
	mov	al, byte ptr es:[si+2]	;@706A7
	push	ax	;@706AB
	mov	es, word ptr ds:[88B4h]	;@706AC
	push	word ptr es:[si]	;@706B0
	db	9Ah, 52h, 0, 8, 5	; lcall 0x508, 0x52	;@706B3
	jmp	@@8	;@706B8
@@4:	cmp	byte ptr [bp-2], 0FFh	;@706BB
	je	@@5	;@706BF
	mov	es, word ptr ds:[889Ch]	;@706C1
	mov	al, byte ptr es:[si]	;@706C5
	mov	ah, 0	;@706C8
	push	ax	;@706CA
	mov	al, byte ptr [bp-2]	;@706CB
	push	ax	;@706CE
	mov	es, word ptr ds:[88B4h]	;@706CF
	push	word ptr es:[si+2]	;@706D3
	db	9Ah, 52h, 0, 8, 5	; lcall 0x508, 0x52	;@706D7
	mov	es, word ptr ds:[889Ch]	;@706DC
	mov	al, byte ptr es:[si+2]	;@706E0
	cmp	al, byte ptr [bp-2]	;@706E4
	je	@@8	;@706E7
	mov	al, byte ptr [di+7]	;@706E9
	mov	ah, 0	;@706EC
	add	ax, 9Ah	;@706EE
	push	ax	;@706F1
	mov	al, byte ptr es:[si+2]	;@706F2
	push	ax	;@706F6
	mov	al, byte ptr [bp-2]	;@706F7
	push	ax	;@706FA
	db	9Ah, 57h, 0, 8, 5	; lcall 0x508, 0x57	;@706FB
	jmp	short @@8	;@70700
@@5:	mov	es, word ptr ds:[889Ch]	;@70702
	cmp	byte ptr es:[si+2], 0FFh	;@70706
	je	@@6	;@7070B
	mov	al, byte ptr es:[si]	;@7070D
	mov	ah, 0	;@70710
	push	ax	;@70712
	mov	es, word ptr ds:[88B4h]	;@70713
	push	word ptr es:[si]	;@70717
	push	word ptr es:[si+2]	;@7071A
	db	9Ah, 43h, 0, 8, 5	; lcall 0x508, 0x43	;@7071E
	mov	al, byte ptr [di+7]	;@70723
	mov	ah, 0	;@70726
	add	ax, 9Ah	;@70728
	push	ax	;@7072B
	mov	es, word ptr ds:[889Ch]	;@7072C
	mov	al, byte ptr es:[si+2]	;@70730
	push	ax	;@70734
	mov	es, word ptr ds:[88B4h]	;@70735
	push	word ptr es:[si]	;@70739
	jmp	short @@7	;@7073C
@@6:	mov	es, word ptr ds:[889Ch]	;@7073E
	mov	al, byte ptr es:[si]	;@70742
	mov	ah, 0	;@70745
	push	ax	;@70747
	mov	al, byte ptr [bp-2]	;@70748
	push	ax	;@7074B
	mov	es, word ptr ds:[88B4h]	;@7074C
	push	word ptr es:[si+2]	;@70750
@@7:	db	9Ah, 52h, 0, 8, 5	; lcall 0x508, 0x52	;@70754
@@8:	pop	di	;@70759
	pop	si	;@7075A
	mov	sp, bp	;@7075B
	pop	bp	;@7075D
	dec	bp	;@7075E
	ret	4	;@7075F
EMIT_EVAL_STACK_INSN:	inc	bp	;@70762
	push	bp	;@70763
	mov	bp, sp	;@70764
	dec	sp	;@70766
	dec	sp	;@70767
	push	si	;@70768
	push	di	;@70769
	mov	si, word ptr [bp+4]	;@7076A
	mov	es, word ptr ds:[889Ch]	;@7076D
	test	byte ptr es:[si+1], 80h	;@70771
	je	@@1	;@70776
	jmp	@@6	;@70778
@@1:	mov	es, word ptr ds:[889Ch]	;@7077B
	cmp	byte ptr es:[si], 6Ch	;@7077F
	jne	@@3	;@70783
	mov	es, word ptr ds:[88B4h]	;@70785
	mov	ax, word ptr es:[si]	;@70789
	shl	ax, 1	;@7078C
	shl	ax, 1	;@7078E
	mov	di, ax	;@70790
	mov	es, word ptr ds:[889Ch]	;@70792
	mov	al, byte ptr es:[di]	;@70796
	mov	ah, 0	;@70799
	mov	dx, 13h	;@7079B
	imul	dx	;@7079E
	mov	bx, ax	;@707A0
	mov	ax, word ptr [bx+3FBBh]	;@707A2
	and	ax, 1	;@707A6
	or	ax, 0	;@707A9
	je	@@2	;@707AC
	mov	es, word ptr ds:[88B4h]	;@707AE
	mov	ax, word ptr es:[di]	;@707B2
	mov	word ptr [bp-2], ax	;@707B5
	mov	bx, word ptr [bp-2]	;@707B8
	mov	es, word ptr ds:[888Ah]	;@707BB
	test	byte ptr es:[bx+0Eh], 2	;@707BF
	je	@@2	;@707C4
	mov	ax, 68h	;@707C6
	jmp	short @@5	;@707C9
@@2:	mov	ax, 8Ch	;@707CB
	push	ax	;@707CE
	mov	al, 0	;@707CF
	push	ax	;@707D1
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@707D2
	mov	es, word ptr ds:[889Ch]	;@707D7
	mov	al, byte ptr es:[si]	;@707DB
	mov	ah, 0	;@707DE
	jmp	short @@5	;@707E0
@@3:	cmp	byte ptr ds:[1714h], 0	;@707E2
	je	@@4	;@707E7
	mov	es, word ptr ds:[889Ch]	;@707E9
	mov	al, byte ptr es:[si]	;@707ED
	mov	ah, 0	;@707F0
	add	ax, 0FFFEh	;@707F2
	jmp	short @@5	;@707F5
@@4:	mov	es, word ptr ds:[889Ch]	;@707F7
	mov	al, byte ptr es:[si]	;@707FB
	mov	ah, 0	;@707FE
	push	ax	;@70800
	mov	es, word ptr ds:[88B4h]	;@70801
	push	word ptr es:[si]	;@70805
	db	9Ah, 2Ah, 0, 8, 5	; lcall 0x508, 0x2a	;@70808
	mov	es, word ptr ds:[889Ch]	;@7080D
	mov	al, byte ptr es:[si]	;@70811
	mov	ah, 0	;@70814
	add	ax, 0FFFBh	;@70816
@@5:	push	ax	;@70819
	mov	es, word ptr ds:[88B4h]	;@7081A
	push	word ptr es:[si]	;@7081E
	db	9Ah, 2Ah, 0, 8, 5	; lcall 0x508, 0x2a	;@70821
@@6:	pop	di	;@70826
	pop	si	;@70827
	mov	sp, bp	;@70828
	pop	bp	;@7082A
	dec	bp	;@7082B
	ret	2	;@7082C
REG_MOVE_OPCODE:	inc	bp	;@7082F
	push	bp	;@70830
	mov	bp, sp	;@70831
	mov	ax, word ptr [bp+4]	;@70833
	mov	dx, 13h	;@70836
	imul	dx	;@70839
	mov	bx, ax	;@7083B
	cmp	byte ptr [bx+3FBFh], 1	;@7083D
	je	@@1	;@70842
	mov	ax, 9Ch	;@70844
	jmp	short @@2	;@70847
@@1:	mov	ax, 9Bh	;@70849
@@2:	pop	bp	;@7084C
	dec	bp	;@7084D
	ret	2	;@7084E
EMIT_REGISTER_HISTORY:	inc	bp	;@70851
	push	bp	;@70852
	mov	bp, sp	;@70853
	dec	sp	;@70855
	dec	sp	;@70856
	push	si	;@70857
	jmp	@@6	;@70858
@@1:	mov	bx, word ptr ds:[8D34h]	;@7085B
	mov	es, word ptr ds:[8882h]	;@7085F
	mov	ax, word ptr es:[bx+5]	;@70863
	shl	ax, 1	;@70867
	shl	ax, 1	;@70869
	mov	si, ax	;@7086B
	mov	al, byte ptr es:[bx+2]	;@7086D
	mov	byte ptr [bp-1], al	;@70871
	mov	al, byte ptr es:[bx]	;@70874
	mov	ah, 0	;@70877
	dec	ax	;@70879
	mov	bx, ax	;@7087A
	cmp	bx, 5	;@7087C
	jbe	@@2	;@7087F
	jmp	@@5	;@70881
@@2:	shl	bx, 1	;@70884
	jmp	word ptr cs:[bx+11FDh]	;@70886
	mov	ax, 9Ah	;@7088B
	push	ax	;@7088E
	mov	al, byte ptr [bp-1]	;@7088F
	push	ax	;@70892
	mov	es, word ptr ds:[889Ch]	;@70893
	mov	al, byte ptr es:[si+2]	;@70897
	push	ax	;@7089B
	db	9Ah, 57h, 0, 8, 5	; lcall 0x508, 0x57	;@7089C
	mov	es, word ptr ds:[889Ch]	;@708A1
	mov	al, byte ptr es:[si+2]	;@708A5
	mov	bx, word ptr ds:[8D34h]	;@708A9
	mov	es, word ptr ds:[8882h]	;@708AD
	mov	bx, word ptr es:[bx+7]	;@708B1
	shl	bx, 1	;@708B5
	shl	bx, 1	;@708B7
	mov	es, word ptr ds:[889Ch]	;@708B9
	mov	byte ptr es:[bx+2], al	;@708BD
	mov	al, byte ptr [bp-1]	;@708C1
	mov	byte ptr es:[si+2], al	;@708C4
	jmp	@@5	;@708C8
	mov	ax, 94h	;@708CB
	push	ax	;@708CE
	mov	es, word ptr ds:[889Ch]	;@708CF
	mov	al, byte ptr es:[si+2]	;@708D3
	push	ax	;@708D7
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@708D8
	jmp	@@5	;@708DD
	mov	es, word ptr ds:[889Ch]	;@708E0
	mov	al, byte ptr [bp-1]	;@708E4
	mov	byte ptr es:[si+2], al	;@708E7
	mov	ax, 7Fh	;@708EB
	push	ax	;@708EE
	mov	al, byte ptr [bp-1]	;@708EF
	push	ax	;@708F2
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@708F3
	jmp	short @@5	;@708F8
	mov	bx, word ptr ds:[8D34h]	;@708FA
	mov	es, word ptr ds:[8882h]	;@708FE
	test	byte ptr es:[bx+1], 1	;@70902
	je	@@3	;@70907
	mov	ax, 9Ch	;@70909
	jmp	short @@4	;@7090C
@@3:	mov	ax, 9Bh	;@7090E
@@4:	push	ax	;@70911
	mov	al, byte ptr [bp-1]	;@70912
	push	ax	;@70915
	mov	es, word ptr ds:[889Ch]	;@70916
	mov	al, byte ptr es:[si+2]	;@7091A
	push	ax	;@7091E
	db	9Ah, 57h, 0, 8, 5	; lcall 0x508, 0x57	;@7091F
	mov	es, word ptr ds:[889Ch]	;@70924
	mov	al, byte ptr [bp-1]	;@70928
	mov	byte ptr es:[si+2], al	;@7092B
	jmp	short @@5	;@7092F
	mov	ax, 6Ch	;@70931
	push	ax	;@70934
	mov	bx, word ptr ds:[8D34h]	;@70935
	mov	es, word ptr ds:[8882h]	;@70939
	push	word ptr es:[bx+7]	;@7093D
	db	9Ah, 34h, 0, 8, 5	; lcall 0x508, 0x34	;@70941
	jmp	short @@5	;@70946
	mov	ax, 67h	;@70948
	push	ax	;@7094B
	mov	bx, word ptr ds:[8D34h]	;@7094C
	mov	es, word ptr ds:[8882h]	;@70950
	push	word ptr es:[bx+7]	;@70954
	db	9Ah, 34h, 0, 8, 5	; lcall 0x508, 0x34	;@70958
	mov	al, byte ptr [bp-1]	;@7095D
	mov	byte ptr ds:[8D30h], al	;@70960
@@5:	add	word ptr ds:[8D34h], 9	;@70963
@@6:	mov	ax, word ptr ds:[8D34h]	;@70968
	cmp	ax, word ptr ds:[8886h]	;@7096B
	jae	@@7	;@7096F
	mov	bx, word ptr ds:[8D34h]	;@70971
	mov	es, word ptr ds:[8882h]	;@70975
	mov	ax, word ptr es:[bx+3]	;@70979
	cmp	ax, word ptr [bp+4]	;@7097D
	jne	@@7	;@70980
	jmp	@@1	;@70982
@@7:	pop	si	;@70985
	mov	sp, bp	;@70986
	pop	bp	;@70988
	dec	bp	;@70989
	ret	2	;@7098A
	db	3Bh, 11h, 50h, 11h, 6Ah, 11h, 0A1h, 11h, 0B8h, 11h, 0FBh, 10h	;@7098D
O162	ends

G70999	segment byte public 'CODE'
	db	0FBh, 3, 0DFh, 3, 0D3h, 3, 0C7h, 3, 0A5h, 3, 5Bh, 3, 37h, 1, 4Fh	;@70999
	db	0, 2Ch, 0, 0DAh, 7, 0B2h, 7, 98h, 7, 76h, 7, 42h, 7, 20h, 7, 0FBh
	db	6, 0D7h, 6, 0B2h, 6, 98h, 6, 7Fh, 6, 65h, 6, 28h, 6, 0E7h, 5, 55h
	db	5, 24h, 5, 0Ah, 5, 0CFh, 4, 9Eh, 4, 72h, 4, 47h, 4, 30h, 4, 1Eh
	db	4, 7, 4, 0E4h, 0Bh, 0BCh, 0Bh, 0AAh, 0Bh, 89h, 0Bh, 4Ah, 0Bh, 30h
	db	0Bh, 8, 0Bh, 0A9h, 0Ah, 95h, 0Ah, 84h, 0Ah, 6Ch, 0Ah, 39h, 0Ah
	db	20h, 0Ah, 0D5h, 9, 9Ah, 9, 6Bh, 9, 41h, 9, 0DAh, 8, 0ABh, 8, 8Fh
	db	8, 7Fh, 8, 6Ah, 8, 34h, 8, 0C7h, 0Fh, 91h, 0Fh, 6Eh, 0Fh, 4Ah
	db	0Fh, 26h, 0Fh, 5, 0Fh, 0D8h, 0Eh, 9Ch, 0Eh, 8Dh, 0Eh, 5Eh, 0Eh
	db	40h, 0Eh, 20h, 0Eh, 26h, 0Dh, 0D0h, 0Ch, 0BFh, 0Ch, 9Dh, 0Ch, 6Bh
	db	0Ch, 5Ah, 0Ch, 19h, 0Ch, 7, 0Ch, 0CBh, 11h, 0B4h, 11h, 92h, 11h
	db	66h, 11h, 4Bh, 11h, 0Fh, 11h, 94h, 10h, 7Bh, 10h, 45h, 10h, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0
G70999	ends

O165	segment para public 'CODE'
	assume	cs:O165
L70A70:	push	bp	;@70A70
	mov	bp, sp	;@70A71
	sub	sp, 50h	;@70A73
	push	si	;@70A76
	mov	al, byte ptr ds:[8808h]	;@70A77
	cbw	;@70A7A
	or	ax, ax	;@70A7B
	je	@@3	;@70A7D
	push	ds	;@70A7F
	mov	ax, 87F8h	;@70A80
	push	ax	;@70A83
	push	word ptr ds:[7A62h]	;@70A84
	push	word ptr ds:[68E0h]	;@70A88
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@70A8C
	add	ax, 7	;@70A91
	push	ax	;@70A94
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@70A95
	mov	si, ax	;@70A9A
	mov	es, word ptr ds:[87F8h]	;@70A9C
	mov	word ptr es:[si], 0	;@70AA0
	push	ss	;@70AA5
	lea	ax, [bp-50h]	;@70AA6
	push	ax	;@70AA9
	push	word ptr ds:[7A62h]	;@70AAA
	push	word ptr ds:[68E0h]	;@70AAE
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@70AB2
	push	dx	;@70AB7
	push	ax	;@70AB8
	db	9Ah, 20h, 0, 80h, 3	; lcall 0x380, 0x20	;@70AB9
	mov	es, word ptr ds:[87F8h]	;@70ABE
	mov	word ptr es:[si+4], dx	;@70AC2
	mov	word ptr es:[si+2], ax	;@70AC6
	push	word ptr ds:[87F8h]	;@70ACA
	mov	ax, si	;@70ACE
	add	ax, 6	;@70AD0
	push	ax	;@70AD3
	push	word ptr ds:[7A62h]	;@70AD4
	push	word ptr ds:[68E0h]	;@70AD8
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@70ADC
	cmp	word ptr ds:[87CCh], 0	;@70AE1
	je	@@1	;@70AE6
	mov	es, word ptr ds:[87F8h]	;@70AE8
	mov	bx, word ptr ds:[874Ah]	;@70AEC
	mov	word ptr es:[bx], si	;@70AF0
	jmp	short @@2	;@70AF3
@@1:	mov	word ptr ds:[87CCh], si	;@70AF5
@@2:	mov	word ptr ds:[874Ah], si	;@70AF9
@@3:	pop	si	;@70AFD
	mov	sp, bp	;@70AFE
	pop	bp	;@70B00
	retf	;@70B01
NEW_PREAMBLE_TRIE_NODE:	inc	bp	;@70B02
	push	bp	;@70B03
	mov	bp, sp	;@70B04
	push	si	;@70B06
	push	di	;@70B07
	mov	di, word ptr [bp+4]	;@70B08
	push	ds	;@70B0B
	mov	ax, 87DCh	;@70B0C
	push	ax	;@70B0F
	push	word ptr ds:[8740h]	;@70B10
	mov	ax, di	;@70B14
	add	ax, 8	;@70B16
	push	ax	;@70B19
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@70B1A
	add	ax, 0Fh	;@70B1F
	push	ax	;@70B22
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@70B23
	mov	si, ax	;@70B28
	mov	es, word ptr ds:[87DCh]	;@70B2A
	mov	word ptr es:[si], 0	;@70B2E
	mov	word ptr es:[si+2], 0	;@70B33
	mov	word ptr es:[si+6], 0	;@70B39
	mov	word ptr es:[si+4], 0	;@70B3F
	mov	word ptr es:[si+0Ah], 0	;@70B45
	mov	word ptr es:[si+8], 0	;@70B4B
	mov	es, word ptr ds:[8740h]	;@70B51
	mov	ax, word ptr es:[di+6]	;@70B55
	mov	es, word ptr ds:[87DCh]	;@70B59
	mov	word ptr es:[si+0Ch], ax	;@70B5D
	push	word ptr ds:[87DCh]	;@70B61
	mov	ax, si	;@70B65
	add	ax, 0Eh	;@70B67
	push	ax	;@70B6A
	push	word ptr ds:[8740h]	;@70B6B
	mov	ax, di	;@70B6F
	add	ax, 8	;@70B71
	push	ax	;@70B74
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@70B75
	mov	ax, si	;@70B7A
	pop	di	;@70B7C
	pop	si	;@70B7D
	pop	bp	;@70B7E
	dec	bp	;@70B7F
	ret	2	;@70B80
FIND_OR_ADD_PREAMBLE:	inc	bp	;@70B83
	push	bp	;@70B84
	mov	bp, sp	;@70B85
	dec	sp	;@70B87
	dec	sp	;@70B88
	push	si	;@70B89
	push	di	;@70B8A
	mov	si, word ptr [bp+6]	;@70B8B
	mov	di, word ptr [bp+4]	;@70B8E
@@1:	mov	word ptr [bp-2], si	;@70B91
	cmp	si, word ptr ds:[87E0h]	;@70B94
	jne	@@2	;@70B98
	push	di	;@70B9A
	call	NEW_PREAMBLE_TRIE_NODE	;@70B9B
	mov	si, ax	;@70B9E
	jmp	@@1	;@70BA0
@@2:	mov	es, word ptr ds:[8740h]	;@70BA2
	mov	ax, word ptr es:[di+6]	;@70BA6
	mov	es, word ptr ds:[87DCh]	;@70BAA
	cmp	ax, word ptr es:[si+0Ch]	;@70BAE
	jne	@@4	;@70BB2
	push	word ptr ds:[8740h]	;@70BB4
	mov	ax, di	;@70BB8
	add	ax, 8	;@70BBA
	push	ax	;@70BBD
	push	word ptr ds:[87DCh]	;@70BBE
	mov	ax, si	;@70BC2
	add	ax, 0Eh	;@70BC4
	push	ax	;@70BC7
	db	9Ah, 9, 0, 10h, 1	; lcall 0x110, 9	;@70BC8
	or	ax, ax	;@70BCD
	jne	@@4	;@70BCF
	mov	es, word ptr ds:[87DCh]	;@70BD1
	mov	si, word ptr es:[si+2]	;@70BD5
	mov	es, word ptr ds:[8740h]	;@70BD9
	mov	di, word ptr es:[di]	;@70BDD
	or	di, di	;@70BE0
	jne	@@3	;@70BE2
	mov	ax, word ptr [bp-2]	;@70BE4
	jmp	short @@5	;@70BE7
@@3:	or	si, si	;@70BE9
	jne	@@1	;@70BEB
	push	di	;@70BED
	call	NEW_PREAMBLE_TRIE_NODE	;@70BEE
	mov	si, ax	;@70BF1
	mov	bx, word ptr [bp-2]	;@70BF3
	mov	es, word ptr ds:[87DCh]	;@70BF6
	mov	word ptr es:[bx+2], ax	;@70BFA
	jmp	@@1	;@70BFE
@@4:	mov	es, word ptr ds:[87DCh]	;@70C00
	mov	si, word ptr es:[si]	;@70C04
	or	si, si	;@70C07
	jne	@@1	;@70C09
	push	di	;@70C0B
	call	NEW_PREAMBLE_TRIE_NODE	;@70C0C
	mov	si, ax	;@70C0F
	mov	es, word ptr ds:[87DCh]	;@70C11
	mov	bx, word ptr [bp-2]	;@70C15
	mov	word ptr es:[bx], ax	;@70C18
	jmp	@@1	;@70C1B
@@5:	pop	di	;@70C1E
	pop	si	;@70C1F
	mov	sp, bp	;@70C20
	pop	bp	;@70C22
	dec	bp	;@70C23
	ret	4	;@70C24
APPEND_DIRECTIVE_LIST:	inc	bp	;@70C27
	push	bp	;@70C28
	mov	bp, sp	;@70C29
	push	si	;@70C2B
	push	di	;@70C2C
	mov	di, word ptr [bp+6]	;@70C2D
	mov	dx, word ptr [bp+4]	;@70C30
	or	di, di	;@70C33
	jne	@@1	;@70C35
	mov	ax, dx	;@70C37
	jmp	short @@4	;@70C39
@@1:	mov	si, di	;@70C3B
	jmp	short @@3	;@70C3D
@@2:	mov	es, word ptr ds:[8740h]	;@70C3F
	mov	si, word ptr es:[si]	;@70C43
@@3:	mov	es, word ptr ds:[8740h]	;@70C46
	cmp	word ptr es:[si], 0	;@70C4A
	jne	@@2	;@70C4E
	mov	ax, dx	;@70C50
	mov	word ptr es:[si], ax	;@70C52
	mov	ax, di	;@70C55
@@4:	pop	di	;@70C57
	pop	si	;@70C58
	pop	bp	;@70C59
	dec	bp	;@70C5A
	ret	4	;@70C5B
FIND_PREAMBLE:	inc	bp	;@70C5E
	push	bp	;@70C5F
	mov	bp, sp	;@70C60
	dec	sp	;@70C62
	dec	sp	;@70C63
	push	si	;@70C64
	push	di	;@70C65
	mov	si, word ptr [bp+6]	;@70C66
	mov	di, word ptr [bp+4]	;@70C69
	mov	word ptr [bp-2], 0	;@70C6C
@@1:	cmp	si, word ptr ds:[87E0h]	;@70C71
	jne	@@2	;@70C75
	jmp	short @@6	;@70C77
@@2:	mov	es, word ptr ds:[8740h]	;@70C79
	mov	ax, word ptr es:[di+6]	;@70C7D
	mov	es, word ptr ds:[87DCh]	;@70C81
	cmp	ax, word ptr es:[si+0Ch]	;@70C85
	jne	@@4	;@70C89
	push	word ptr ds:[8740h]	;@70C8B
	mov	ax, di	;@70C8F
	add	ax, 8	;@70C91
	push	ax	;@70C94
	push	word ptr ds:[87DCh]	;@70C95
	mov	ax, si	;@70C99
	add	ax, 0Eh	;@70C9B
	push	ax	;@70C9E
	db	9Ah, 9, 0, 10h, 1	; lcall 0x110, 9	;@70C9F
	or	ax, ax	;@70CA4
	jne	@@4	;@70CA6
	mov	word ptr [bp-2], si	;@70CA8
	mov	es, word ptr ds:[87DCh]	;@70CAB
	mov	si, word ptr es:[si+2]	;@70CAF
	mov	es, word ptr ds:[8740h]	;@70CB3
	mov	di, word ptr es:[di]	;@70CB7
	or	di, di	;@70CBA
	jne	@@3	;@70CBC
	jmp	short @@6	;@70CBE
@@3:	or	si, si	;@70CC0
	jne	@@1	;@70CC2
	jmp	short @@5	;@70CC4
@@4:	mov	es, word ptr ds:[87DCh]	;@70CC6
	mov	si, word ptr es:[si]	;@70CCA
	or	si, si	;@70CCD
	jne	@@1	;@70CCF
@@5:	mov	word ptr ds:[87DAh], di	;@70CD1
@@6:	mov	ax, word ptr [bp-2]	;@70CD5
	pop	di	;@70CD8
	pop	si	;@70CD9
	mov	sp, bp	;@70CDA
	pop	bp	;@70CDC
	dec	bp	;@70CDD
	ret	4	;@70CDE
COLLECT_POOL_SIZES:	inc	bp	;@70CE1
	push	bp	;@70CE2
	mov	bp, sp	;@70CE3
	sub	sp, 4	;@70CE5
	push	si	;@70CE8
	mov	word ptr [bp-2], 0	;@70CE9
	mov	word ptr [bp-4], 0	;@70CEE
	mov	si, 33A6h	;@70CF3
	jmp	short @@4	;@70CF6
@@1:	mov	bx, word ptr [si]	;@70CF8
	cmp	word ptr [bx], 0	;@70CFA
	je	@@2	;@70CFD
	mov	bx, word ptr [si]	;@70CFF
	mov	ax, word ptr [bx+4]	;@70D01
	les	bx, dword ptr [bp+4]	;@70D04
	mov	word ptr es:[bx], ax	;@70D07
	mov	bx, word ptr [si]	;@70D0A
	mov	ax, word ptr [bx+4]	;@70D0C
	add	word ptr [bp-4], ax	;@70D0F
	adc	word ptr [bp-2], 0	;@70D12
	jmp	short @@3	;@70D16
@@2:	les	bx, dword ptr [bp+4]	;@70D18
	mov	word ptr es:[bx], 0FFFFh	;@70D1B
@@3:	inc	si	;@70D20
	inc	si	;@70D21
	add	word ptr [bp+4], 2	;@70D22
@@4:	cmp	si, 33F0h	;@70D26
	jb	@@1	;@70D2A
	mov	dx, word ptr [bp-2]	;@70D2C
	mov	ax, word ptr [bp-4]	;@70D2F
	pop	si	;@70D32
	mov	sp, bp	;@70D33
	pop	bp	;@70D35
	dec	bp	;@70D36
	ret	4	;@70D37
SAVE_OPTION_FLAGS:	inc	bp	;@70D3A
	push	bp	;@70D3B
	mov	bp, sp	;@70D3C
	push	si	;@70D3E
	mov	si, 33F0h	;@70D3F
	jmp	short @@2	;@70D42
@@1:	mov	bx, word ptr [si]	;@70D44
	mov	al, byte ptr [bx]	;@70D46
	les	bx, dword ptr [bp+4]	;@70D48
	mov	byte ptr es:[bx], al	;@70D4B
	inc	si	;@70D4E
	inc	si	;@70D4F
	inc	word ptr [bp+4]	;@70D50
@@2:	cmp	si, 3406h	;@70D53
	jb	@@1	;@70D57
	pop	si	;@70D59
	pop	bp	;@70D5A
	dec	bp	;@70D5B
	ret	4	;@70D5C
OPTION_FLAGS_DIFFER:	inc	bp	;@70D5F
	push	bp	;@70D60
	mov	bp, sp	;@70D61
	push	si	;@70D63
	mov	si, 33F0h	;@70D64
	jmp	short @@3	;@70D67
@@1:	les	bx, dword ptr [bp+4]	;@70D69
	mov	al, byte ptr es:[bx]	;@70D6C
	mov	bx, word ptr [si]	;@70D6F
	cmp	al, byte ptr [bx]	;@70D71
	je	@@2	;@70D73
	mov	ax, 1	;@70D75
	jmp	short @@4	;@70D78
@@2:	inc	si	;@70D7A
	inc	si	;@70D7B
	inc	word ptr [bp+4]	;@70D7C
@@3:	cmp	si, 3406h	;@70D7F
	jb	@@1	;@70D83
	xor	ax, ax	;@70D85
@@4:	pop	si	;@70D87
	pop	bp	;@70D88
	dec	bp	;@70D89
	ret	4	;@70D8A
SAVE_MACRO_SNAPSHOT:	inc	bp	;@70D8D
	push	bp	;@70D8E
	mov	bp, sp	;@70D8F
	sub	sp, 4	;@70D91
	push	si	;@70D94
	push	di	;@70D95
	mov	si, 2	;@70D96
	jmp	@@4	;@70D99
@@1:	mov	es, word ptr ds:[7A56h]	;@70D9C
	cmp	word ptr es:[si+2], 0	;@70DA0
	jne	@@2	;@70DA5
	jmp	@@3	;@70DA7
@@2:	mov	es, word ptr ds:[7A4Eh]	;@70DAA
	mov	bx, word ptr es:[si+4]	;@70DAE
	mov	ax, word ptr [bx]	;@70DB2
	mov	dx, word ptr es:[si+2]	;@70DB4
	mov	word ptr [bp-2], ax	;@70DB8
	mov	word ptr [bp-4], dx	;@70DBB
	push	ds	;@70DBE
	mov	ax, 87D2h	;@70DBF
	push	ax	;@70DC2
	push	word ptr [bp-2]	;@70DC3
	push	word ptr [bp-4]	;@70DC6
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@70DC9
	inc	ax	;@70DCE
	push	ax	;@70DCF
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@70DD0
	mov	di, ax	;@70DD5
	push	word ptr ds:[87D2h]	;@70DD7
	push	di	;@70DDB
	push	word ptr [bp-2]	;@70DDC
	push	word ptr [bp-4]	;@70DDF
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@70DE2
	push	ds	;@70DE7
	mov	ax, 87D2h	;@70DE8
	push	ax	;@70DEB
	mov	es, word ptr ds:[7A56h]	;@70DEC
	mov	ax, word ptr es:[si+2]	;@70DF0
	inc	ax	;@70DF4
	push	word ptr ds:[88ACh]	;@70DF5
	push	ax	;@70DF9
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@70DFA
	inc	ax	;@70DFF
	inc	ax	;@70E00
	push	ax	;@70E01
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@70E02
	mov	di, ax	;@70E07
	mov	es, word ptr ds:[7A56h]	;@70E09
	mov	bx, word ptr es:[si+2]	;@70E0D
	mov	es, word ptr ds:[88ACh]	;@70E11
	mov	al, byte ptr es:[bx]	;@70E15
	mov	es, word ptr ds:[87D2h]	;@70E18
	mov	byte ptr es:[di], al	;@70E1C
	inc	di	;@70E1F
	push	word ptr ds:[87D2h]	;@70E20
	push	di	;@70E24
	mov	es, word ptr ds:[7A56h]	;@70E25
	mov	ax, word ptr es:[si+2]	;@70E29
	inc	ax	;@70E2D
	push	word ptr ds:[88ACh]	;@70E2E
	push	ax	;@70E32
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@70E33
@@3:	add	si, 6	;@70E38
@@4:	cmp	si, word ptr ds:[7A52h]	;@70E3B
	jae	@@5	;@70E3F
	jmp	@@1	;@70E41
@@5:	pop	di	;@70E44
	pop	si	;@70E45
	mov	sp, bp	;@70E46
	pop	bp	;@70E48
	dec	bp	;@70E49
	ret	;@70E4A
ALLOC_PCH_FILE_SPACE:	inc	bp	;@70E4B
	push	bp	;@70E4C
	mov	bp, sp	;@70E4D
	sub	sp, 0Ch	;@70E4F
	push	si	;@70E52
	push	di	;@70E53
	xor	si, si	;@70E54
	xor	di, di	;@70E56
	mov	ax, word ptr [bp+6]	;@70E58
	mov	dx, word ptr [bp+4]	;@70E5B
	mov	word ptr [bp-6], ax	;@70E5E
	mov	word ptr [bp-8], dx	;@70E61
	jmp	short @@3	;@70E64
@@1:	mov	es, word ptr ds:[87DCh]	;@70E66
	mov	ax, word ptr es:[si+8]	;@70E6A
	mov	dx, word ptr es:[si+6]	;@70E6E
	sub	dx, word ptr [bp+4]	;@70E72
	sbb	ax, word ptr [bp+6]	;@70E75
	mov	word ptr [bp-2], ax	;@70E78
	mov	word ptr [bp-4], dx	;@70E7B
	mov	ax, word ptr [bp-2]	;@70E7E
	cmp	ax, word ptr [bp-6]	;@70E81
	jg	@@3	;@70E84
	jl	@@2	;@70E86
	cmp	dx, word ptr [bp-8]	;@70E88
	jae	@@3	;@70E8B
@@2:	mov	ax, word ptr [bp-2]	;@70E8D
	mov	dx, word ptr [bp-4]	;@70E90
	mov	word ptr [bp-6], ax	;@70E93
	mov	word ptr [bp-8], dx	;@70E96
	mov	di, si	;@70E99
@@3:	mov	es, word ptr ds:[87DCh]	;@70E9B
	mov	si, word ptr es:[si]	;@70E9F
	or	si, si	;@70EA2
	jne	@@1	;@70EA4
	or	di, di	;@70EA6
	je	@@4	;@70EA8
	mov	es, word ptr ds:[87DCh]	;@70EAA
	mov	word ptr es:[di+8], 0	;@70EAE
	mov	word ptr es:[di+6], 0	;@70EB4
	mov	dx, word ptr es:[di+4]	;@70EBA
	mov	ax, word ptr es:[di+2]	;@70EBE
	jmp	short @@5	;@70EC2
@@4:	mov	ax, word ptr ds:[87EAh]	;@70EC4
	mov	dx, word ptr ds:[87E8h]	;@70EC7
	mov	word ptr [bp-0Ah], ax	;@70ECB
	mov	word ptr [bp-0Ch], dx	;@70ECE
	mov	ax, word ptr [bp+6]	;@70ED1
	mov	dx, word ptr [bp+4]	;@70ED4
	add	word ptr ds:[87E8h], dx	;@70ED7
	adc	word ptr ds:[87EAh], ax	;@70EDB
	mov	dx, word ptr [bp-0Ah]	;@70EDF
	mov	ax, word ptr [bp-0Ch]	;@70EE2
@@5:	pop	di	;@70EE5
	pop	si	;@70EE6
	mov	sp, bp	;@70EE7
	pop	bp	;@70EE9
	dec	bp	;@70EEA
	ret	4	;@70EEB
FREE_PCH_FILE_SPACE:	inc	bp	;@70EEE
	push	bp	;@70EEF
	mov	bp, sp	;@70EF0
	push	si	;@70EF2
	push	di	;@70EF3
	mov	ax, word ptr [bp+4]	;@70EF4
	or	ax, word ptr [bp+6]	;@70EF7
	je	@@4	;@70EFA
	xor	di, di	;@70EFC
	mov	es, word ptr ds:[87DCh]	;@70EFE
	mov	si, word ptr es:[di]	;@70F02
@@1:	or	si, si	;@70F05
	jne	@@2	;@70F07
	push	ds	;@70F09
	mov	ax, 87DCh	;@70F0A
	push	ax	;@70F0D
	mov	ax, 0Ah	;@70F0E
	push	ax	;@70F11
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@70F12
	mov	si, ax	;@70F17
	jmp	short @@3	;@70F19
@@2:	mov	es, word ptr ds:[87DCh]	;@70F1B
	mov	ax, word ptr es:[si+6]	;@70F1F
	or	ax, word ptr es:[si+8]	;@70F23
	je	@@3	;@70F27
	mov	es, word ptr ds:[87DCh]	;@70F29
	mov	si, word ptr es:[si]	;@70F2D
	jmp	@@1	;@70F30
@@3:	mov	es, word ptr ds:[87DCh]	;@70F32
	mov	word ptr es:[si], di	;@70F36
	mov	ax, word ptr [bp+0Ah]	;@70F39
	mov	dx, word ptr [bp+8]	;@70F3C
	mov	word ptr es:[si+4], ax	;@70F3F
	mov	word ptr es:[si+2], dx	;@70F43
	mov	ax, word ptr [bp+6]	;@70F47
	mov	dx, word ptr [bp+4]	;@70F4A
	mov	word ptr es:[si+8], ax	;@70F4D
	mov	word ptr es:[si+6], dx	;@70F51
	mov	di, si	;@70F55
@@4:	pop	di	;@70F57
	pop	si	;@70F58
	pop	bp	;@70F59
	dec	bp	;@70F5A
	ret	8	;@70F5B
WRITE_PCH_DATA:	inc	bp	;@70F5E
	push	bp	;@70F5F
	mov	bp, sp	;@70F60
	push	si	;@70F62
	mov	si, word ptr [bp+4]	;@70F63
	or	si, si	;@70F66
	jne	@@2	;@70F68
@@1:	xor	ax, ax	;@70F6A
	jmp	short @@4	;@70F6C
@@2:	push	word ptr ds:[87EEh]	;@70F6E
	push	word ptr [bp+8]	;@70F72
	push	word ptr [bp+6]	;@70F75
	push	si	;@70F78
	db	9Ah, 0Dh, 0, 38h, 1	; lcall 0x138, 0xd	;@70F79
	cmp	ax, si	;@70F7E
	jne	@@3	;@70F80
	jmp	@@1	;@70F82
@@3:	push	word ptr ds:[87EEh]	;@70F84
	db	9Ah, 6, 0, 0B0h, 0	; lcall 0xb0, 6	;@70F88
	mov	word ptr ds:[87EEh], 0FFFFh	;@70F8D
	push	word ptr ds:[1788h]	;@70F93
	push	word ptr ds:[1786h]	;@70F97
	db	9Ah, 7, 0, 30h, 1	; lcall 0x130, 7	;@70F9B
	mov	ax, 1	;@70FA0
@@4:	pop	si	;@70FA3
	pop	bp	;@70FA4
	dec	bp	;@70FA5
	ret	6	;@70FA6
INVALIDATE_PCH_ENTRY:	inc	bp	;@70FA9
	push	bp	;@70FAA
	mov	bp, sp	;@70FAB
	sub	sp, 70h	;@70FAD
	push	si	;@70FB0
	cmp	word ptr ds:[87EEh], 0	;@70FB1
	jge	@@1	;@70FB6
	jmp	@@3	;@70FB8
@@1:	mov	ax, 2	;@70FBB
	push	ax	;@70FBE
	push	word ptr ds:[87F6h]	;@70FBF
	call	FIND_OR_ADD_PREAMBLE	;@70FC3
	mov	si, ax	;@70FC6
	mov	es, word ptr ds:[87DCh]	;@70FC8
	mov	ax, word ptr es:[si+4]	;@70FCC
	or	ax, word ptr es:[si+6]	;@70FD0
	jne	@@2	;@70FD4
	jmp	@@3	;@70FD6
@@2:	push	word ptr ds:[87EEh]	;@70FD9
	mov	es, word ptr ds:[87DCh]	;@70FDD
	push	word ptr es:[si+6]	;@70FE1
	push	word ptr es:[si+4]	;@70FE5
	xor	ax, ax	;@70FE9
	push	ax	;@70FEB
	db	9Ah, 0, 0, 0F0h, 0	; lcall 0xf0, 0	;@70FEC
	mov	es, word ptr ds:[87DCh]	;@70FF1
	cmp	dx, word ptr es:[si+6]	;@70FF5
	jne	@@3	;@70FF9
	cmp	ax, word ptr es:[si+4]	;@70FFB
	jne	@@3	;@70FFF
	push	word ptr ds:[87EEh]	;@71001
	push	ss	;@71005
	lea	ax, [bp-70h]	;@71006
	push	ax	;@71009
	mov	ax, 70h	;@7100A
	push	ax	;@7100D
	db	9Ah, 2, 0, 0, 1	; lcall 0x100, 2	;@7100E
	cmp	ax, 70h	;@71013
	jne	@@3	;@71016
	cmp	word ptr [bp-70h], 0EDFEh	;@71018
	jne	@@3	;@7101D
	cmp	word ptr [bp-6Eh], 6	;@7101F
	jne	@@3	;@71023
	inc	word ptr [bp-70h]	;@71025
	push	word ptr ds:[87EEh]	;@71028
	mov	es, word ptr ds:[87DCh]	;@7102C
	push	word ptr es:[si+6]	;@71030
	push	word ptr es:[si+4]	;@71034
	xor	ax, ax	;@71038
	push	ax	;@7103A
	db	9Ah, 0, 0, 0F0h, 0	; lcall 0xf0, 0	;@7103B
	mov	es, word ptr ds:[87DCh]	;@71040
	cmp	dx, word ptr es:[si+6]	;@71044
	jne	@@3	;@71048
	cmp	ax, word ptr es:[si+4]	;@7104A
	jne	@@3	;@7104E
	push	ss	;@71050
	lea	ax, [bp-70h]	;@71051
	push	ax	;@71054
	mov	ax, 70h	;@71055
	push	ax	;@71058
	call	WRITE_PCH_DATA	;@71059
	or	ax, ax	;@7105C
	je	@@3	;@7105E
@@3:	pop	si	;@71060
	mov	sp, bp	;@71061
	pop	bp	;@71063
	dec	bp	;@71064
	ret	;@71065
WRITE_PCH_ENTRY:	inc	bp	;@71066
	push	bp	;@71067
	mov	bp, sp	;@71068
	sub	sp, 74h	;@7106A
	push	si	;@7106D
	push	di	;@7106E
	cmp	word ptr ds:[87EEh], 0	;@7106F
	jge	@@3	;@71074
	push	word ptr ds:[1788h]	;@71076
	push	word ptr ds:[1786h]	;@7107A
	xor	ax, ax	;@7107E
	push	ax	;@71080
	db	9Ah, 4, 0, 0B8h, 0	; lcall 0xb8, 4	;@71081
	mov	word ptr ds:[87EEh], ax	;@71086
	cmp	word ptr ds:[87EEh], 0	;@71089
	jge	@@1	;@7108E
	jmp	@@15	;@71090
@@1:	mov	word ptr ds:[87E4h], 0D03Ch	;@71093
	mov	word ptr ds:[87E6h], 2	;@71099
	mov	word ptr ds:[87EAh], 0	;@7109F
	mov	word ptr ds:[87E8h], 0Ah	;@710A5
	push	ds	;@710AB
	mov	ax, 87E4h	;@710AC
	push	ax	;@710AF
	mov	ax, 0Ah	;@710B0
	push	ax	;@710B3
	call	WRITE_PCH_DATA	;@710B4
	or	ax, ax	;@710B7
	je	@@2	;@710B9
	jmp	@@15	;@710BB
@@2:	mov	es, word ptr ds:[87DCh]	;@710BE
	mov	word ptr es:[0], 0	;@710C2
@@3:	mov	ax, 2	;@710C9
	push	ax	;@710CC
	push	word ptr ds:[87F6h]	;@710CD
	call	FIND_OR_ADD_PREAMBLE	;@710D1
	mov	si, ax	;@710D4
	mov	ax, word ptr ds:[87E0h]	;@710D6
	mov	word ptr ds:[87ECh], ax	;@710D9
	mov	word ptr [bp-74h], 0EDFEh	;@710DC
	mov	word ptr [bp-72h], 6	;@710E1
	mov	word ptr [bp-68h], 0Bh	;@710E6
	mov	ax, word ptr ds:[637Ah]	;@710EB
	mov	word ptr [bp-66h], ax	;@710EE
	mov	ax, word ptr ds:[880Eh]	;@710F1
	mov	word ptr [bp-64h], ax	;@710F4
	mov	ax, word ptr ds:[6396h]	;@710F7
	mov	word ptr [bp-62h], ax	;@710FA
	mov	ax, word ptr ds:[60DAh]	;@710FD
	mov	word ptr [bp-60h], ax	;@71100
	mov	ax, word ptr ds:[844Ch]	;@71103
	mov	word ptr [bp-5Eh], ax	;@71106
	mov	al, byte ptr ds:[8748h]	;@71109
	mov	byte ptr [bp-5Ch], al	;@7110C
	push	ss	;@7110F
	lea	ax, [bp-5Bh]	;@71110
	push	ax	;@71113
	call	SAVE_OPTION_FLAGS	;@71114
	mov	word ptr [bp-50h], 25h	;@71117
	mov	ax, word ptr ds:[87D6h]	;@7111C
	mov	word ptr [bp-70h], ax	;@7111F
	mov	ax, word ptr ds:[87FCh]	;@71122
	mov	word ptr [bp-6Eh], ax	;@71125
	mov	ax, word ptr ds:[7A66h]	;@71128
	mov	word ptr [bp-6Ch], ax	;@7112B
	mov	ax, word ptr ds:[8AB4h]	;@7112E
	mov	word ptr [bp-6Ah], ax	;@71131
	push	ss	;@71134
	lea	ax, [bp-4Eh]	;@71135
	push	ax	;@71138
	call	COLLECT_POOL_SIZES	;@71139
	mov	bx, word ptr [bp-70h]	;@7113C
	add	bx, word ptr [bp-6Eh]	;@7113F
	add	bx, word ptr [bp-6Ch]	;@71142
	add	bx, 800h	;@71145
	xor	cx, cx	;@71149
	add	bx, ax	;@7114B
	adc	cx, dx	;@7114D
	add	bx, 70h	;@7114F
	adc	cx, 0	;@71152
	mov	word ptr [bp-2], cx	;@71155
	mov	word ptr [bp-4], bx	;@71158
	mov	es, word ptr ds:[87DCh]	;@7115B
	mov	ax, word ptr es:[si+0Ah]	;@7115F
	mov	dx, word ptr es:[si+8]	;@71163
	cmp	ax, word ptr [bp-2]	;@71167
	jg	@@5	;@7116A
	jl	@@4	;@7116C
	cmp	dx, word ptr [bp-4]	;@7116E
	jae	@@5	;@71171
@@4:	mov	es, word ptr ds:[87DCh]	;@71173
	push	word ptr es:[si+6]	;@71177
	push	word ptr es:[si+4]	;@7117B
	push	word ptr es:[si+0Ah]	;@7117F
	push	word ptr es:[si+8]	;@71183
	call	FREE_PCH_FILE_SPACE	;@71187
	add	word ptr [bp-4], 800h	;@7118A
	adc	word ptr [bp-2], 0	;@7118F
	push	word ptr [bp-2]	;@71193
	push	word ptr [bp-4]	;@71196
	call	ALLOC_PCH_FILE_SPACE	;@71199
	mov	es, word ptr ds:[87DCh]	;@7119C
	mov	word ptr es:[si+6], dx	;@711A0
	mov	word ptr es:[si+4], ax	;@711A4
	mov	ax, word ptr [bp-2]	;@711A8
	mov	dx, word ptr [bp-4]	;@711AB
	mov	word ptr es:[si+0Ah], ax	;@711AE
	mov	word ptr es:[si+8], dx	;@711B2
@@5:	push	word ptr ds:[87EEh]	;@711B6
	mov	es, word ptr ds:[87DCh]	;@711BA
	push	word ptr es:[si+6]	;@711BE
	push	word ptr es:[si+4]	;@711C2
	xor	ax, ax	;@711C6
	push	ax	;@711C8
	db	9Ah, 0, 0, 0F0h, 0	; lcall 0xf0, 0	;@711C9
	mov	es, word ptr ds:[87DCh]	;@711CE
	cmp	dx, word ptr es:[si+6]	;@711D2
	je	@@6	;@711D6
	jmp	@@15	;@711D8
@@6:	cmp	ax, word ptr es:[si+4]	;@711DB
	je	@@7	;@711DF
	jmp	@@15	;@711E1
@@7:	push	ss	;@711E4
	lea	ax, [bp-74h]	;@711E5
	push	ax	;@711E8
	mov	ax, 70h	;@711E9
	push	ax	;@711EC
	call	WRITE_PCH_DATA	;@711ED
	or	ax, ax	;@711F0
	je	@@8	;@711F2
	jmp	@@15	;@711F4
@@8:	push	word ptr ds:[87D2h]	;@711F7
	xor	ax, ax	;@711FB
	push	ax	;@711FD
	push	word ptr [bp-70h]	;@711FE
	call	WRITE_PCH_DATA	;@71201
	or	ax, ax	;@71204
	je	@@9	;@71206
	jmp	@@15	;@71208
@@9:	push	word ptr ds:[87F8h]	;@7120B
	xor	ax, ax	;@7120F
	push	ax	;@71211
	push	word ptr [bp-6Eh]	;@71212
	call	WRITE_PCH_DATA	;@71215
	or	ax, ax	;@71218
	je	@@10	;@7121A
	jmp	@@15	;@7121C
@@10:	push	word ptr ds:[7A62h]	;@7121F
	xor	ax, ax	;@71223
	push	ax	;@71225
	push	word ptr [bp-6Ch]	;@71226
	call	WRITE_PCH_DATA	;@71229
	or	ax, ax	;@7122C
	je	@@11	;@7122E
	jmp	@@15	;@71230
@@11:	mov	di, 33A6h	;@71233
	jmp	short @@14	;@71236
@@12:	mov	bx, word ptr [di]	;@71238
	cmp	word ptr [bx], 0	;@7123A
	je	@@13	;@7123D
	mov	bx, word ptr [di]	;@7123F
	push	word ptr [bx]	;@71241
	xor	ax, ax	;@71243
	push	ax	;@71245
	mov	bx, word ptr [di]	;@71246
	push	word ptr [bx+4]	;@71248
	call	WRITE_PCH_DATA	;@7124B
	or	ax, ax	;@7124E
	jne	@@15	;@71250
@@13:	inc	di	;@71252
	inc	di	;@71253
@@14:	cmp	di, 33F0h	;@71254
	jb	@@12	;@71258
	push	ds	;@7125A
	mov	ax, 7AC8h	;@7125B
	push	ax	;@7125E
	mov	ax, 800h	;@7125F
	push	ax	;@71262
	call	WRITE_PCH_DATA	;@71263
	or	ax, ax	;@71266
	jne	@@15	;@71268
	push	word ptr ds:[87EEh]	;@7126A
	push	word ptr ds:[87EAh]	;@7126E
	push	word ptr ds:[87E8h]	;@71272
	xor	ax, ax	;@71276
	push	ax	;@71278
	db	9Ah, 0, 0, 0F0h, 0	; lcall 0xf0, 0	;@71279
	cmp	dx, word ptr ds:[87EAh]	;@7127E
	jne	@@15	;@71282
	cmp	ax, word ptr ds:[87E8h]	;@71284
	jne	@@15	;@71288
	push	word ptr ds:[87DCh]	;@7128A
	xor	ax, ax	;@7128E
	push	ax	;@71290
	push	word ptr ds:[87E0h]	;@71291
	call	WRITE_PCH_DATA	;@71295
	or	ax, ax	;@71298
	jne	@@15	;@7129A
	push	word ptr ds:[87EEh]	;@7129C
	xor	ax, ax	;@712A0
	xor	dx, dx	;@712A2
	push	ax	;@712A4
	push	dx	;@712A5
	push	ax	;@712A6
	db	9Ah, 0, 0, 0F0h, 0	; lcall 0xf0, 0	;@712A7
	or	ax, dx	;@712AC
	jne	@@15	;@712AE
	push	ds	;@712B0
	mov	ax, 87E4h	;@712B1
	push	ax	;@712B4
	mov	ax, 0Ah	;@712B5
	push	ax	;@712B8
	call	WRITE_PCH_DATA	;@712B9
	or	ax, ax	;@712BC
@@15:	pop	di	;@712BE
	pop	si	;@712BF
	mov	sp, bp	;@712C0
	pop	bp	;@712C2
	dec	bp	;@712C3
	ret	;@712C4
RELOCATE_NAME_BANKS:	inc	bp	;@712C5
	push	bp	;@712C6
	mov	bp, sp	;@712C7
	push	si	;@712C9
	push	di	;@712CA
	mov	si, 2	;@712CB
	mov	es, word ptr ds:[7A4Eh]	;@712CE
	mov	ax, 7A6Ah	;@712D2
	sub	ax, word ptr es:[si+4]	;@712D5
	mov	di, ax	;@712D9
	or	di, di	;@712DB
	jne	@@2	;@712DD
	jmp	short @@3	;@712DF
@@1:	mov	es, word ptr ds:[7A4Eh]	;@712E1
	mov	ax, word ptr es:[si+4]	;@712E5
	add	ax, di	;@712E9
	mov	word ptr es:[si+4], ax	;@712EB
	add	si, 6	;@712EF
@@2:	cmp	si, word ptr ds:[7A52h]	;@712F2
	jb	@@1	;@712F6
@@3:	pop	di	;@712F8
	pop	si	;@712F9
	pop	bp	;@712FA
	dec	bp	;@712FB
	ret	;@712FC
MACRO_SNAPSHOT_DIFFERS:	inc	bp	;@712FD
	push	bp	;@712FE
	mov	bp, sp	;@712FF
	push	si	;@71301
	push	di	;@71302
	mov	si, word ptr [bp+8]	;@71303
	mov	di, word ptr [bp+6]	;@71306
	mov	dx, word ptr [bp+4]	;@71309
	jmp	short @@3	;@7130C
@@1:	mov	es, word ptr ds:[87D2h]	;@7130E
	mov	al, byte ptr es:[si]	;@71312
	cmp	al, byte ptr es:[di]	;@71315
	je	@@2	;@71318
	mov	ax, 1	;@7131A
	jmp	short @@4	;@7131D
@@2:	dec	dx	;@7131F
	inc	si	;@71320
	inc	di	;@71321
@@3:	or	dx, dx	;@71322
	jne	@@1	;@71324
	xor	ax, ax	;@71326
@@4:	pop	di	;@71328
	pop	si	;@71329
	pop	bp	;@7132A
	dec	bp	;@7132B
	ret	6	;@7132C
PCH_DEPENDENCIES_CHANGED:	inc	bp	;@7132F
	push	bp	;@71330
	mov	bp, sp	;@71331
	sub	sp, 50h	;@71333
	push	si	;@71336
	mov	si, 2	;@71337
	jmp	short @@4	;@7133A
@@1:	push	ss	;@7133C
	lea	ax, [bp-50h]	;@7133D
	push	ax	;@71340
	push	word ptr ds:[87F8h]	;@71341
	mov	ax, si	;@71345
	add	ax, 6	;@71347
	push	ax	;@7134A
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@7134B
	push	dx	;@71350
	push	ax	;@71351
	db	9Ah, 20h, 0, 80h, 3	; lcall 0x380, 0x20	;@71352
	mov	es, word ptr ds:[87F8h]	;@71357
	cmp	dx, word ptr es:[si+4]	;@7135B
	jne	@@2	;@7135F
	cmp	ax, word ptr es:[si+2]	;@71361
	je	@@3	;@71365
@@2:	mov	ax, 1	;@71367
	jmp	short @@5	;@7136A
@@3:	mov	es, word ptr ds:[87F8h]	;@7136C
	mov	si, word ptr es:[si]	;@71370
@@4:	or	si, si	;@71373
	jne	@@1	;@71375
	xor	ax, ax	;@71377
@@5:	pop	si	;@71379
	mov	sp, bp	;@7137A
	pop	bp	;@7137C
	dec	bp	;@7137D
	ret	;@7137E
NOTIFY_PCH_DEPENDENCIES:	inc	bp	;@7137F
	push	bp	;@71380
	mov	bp, sp	;@71381
	sub	sp, 50h	;@71383
	push	si	;@71386
	mov	si, 2	;@71387
	jmp	short @@2	;@7138A
@@1:	push	ss	;@7138C
	lea	ax, [bp-50h]	;@7138D
	push	ax	;@71390
	push	word ptr ds:[87F8h]	;@71391
	mov	ax, si	;@71395
	add	ax, 6	;@71397
	push	ax	;@7139A
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@7139B
	push	dx	;@713A0
	push	ax	;@713A1
	call	dword ptr ds:[89E8h]	;@713A2
	mov	es, word ptr ds:[87F8h]	;@713A6
	mov	si, word ptr es:[si]	;@713AA
@@2:	or	si, si	;@713AD
	jne	@@1	;@713AF
	pop	si	;@713B1
	mov	sp, bp	;@713B2
	pop	bp	;@713B4
	dec	bp	;@713B5
	ret	;@713B6
OFFSET_SEGMENT_RECORDS:	inc	bp	;@713B7
	push	bp	;@713B8
	mov	bp, sp	;@713B9
	push	si	;@713BB
	mov	si, 2	;@713BC
	jmp	short @@3	;@713BF
@@1:	mov	es, word ptr ds:[83AAh]	;@713C1
	mov	ax, word ptr es:[si+4]	;@713C5
	cmp	ax, word ptr ds:[88E6h]	;@713C9
	jbe	@@2	;@713CD
	mov	ax, word ptr es:[si+4]	;@713CF
	mov	word ptr ds:[88E6h], ax	;@713D3
@@2:	mov	es, word ptr ds:[83AAh]	;@713D6
	mov	ax, word ptr [bp+4]	;@713DA
	add	word ptr es:[si], ax	;@713DD
@@3:	add	si, 0Eh	;@713E0
	cmp	si, word ptr ds:[83AEh]	;@713E3
	jb	@@1	;@713E7
	pop	si	;@713E9
	pop	bp	;@713EA
	dec	bp	;@713EB
	ret	2	;@713EC
REPLAY_SAVED_OPTIONS:	inc	bp	;@713EF
	push	bp	;@713F0
	mov	bp, sp	;@713F1
	sub	sp, 4	;@713F3
	push	si	;@713F6
	push	di	;@713F7
	xor	si, si	;@713F8
	jmp	@@9	;@713FA
@@1:	mov	es, word ptr ds:[8800h]	;@713FD
	cmp	byte ptr es:[si], 3Dh	;@71401
	jne	@@2	;@71405
	mov	ax, si	;@71407
	inc	ax	;@71409
	push	word ptr ds:[8800h]	;@7140A
	push	ax	;@7140E
	mov	ax, 1	;@7140F
	push	ax	;@71412
	db	9Ah, 4Dh, 0, 38h, 3	; lcall 0x338, 0x4d	;@71413
	jmp	short @@8	;@71418
@@2:	xor	di, di	;@7141A
	mov	word ptr [bp-2], ds	;@7141C
	mov	word ptr [bp-4], 8D9h	;@7141F
	jmp	short @@7	;@71424
@@3:	mov	es, word ptr ds:[8800h]	;@71426
	mov	al, byte ptr es:[si+1]	;@7142A
	les	bx, dword ptr [bp-4]	;@7142E
	cmp	al, byte ptr es:[bx]	;@71431
	jne	@@6	;@71434
	mov	es, word ptr ds:[8800h]	;@71436
	mov	al, byte ptr es:[si+2]	;@7143A
	mov	es, word ptr [bp-2]	;@7143E
	cmp	al, byte ptr es:[bx+1]	;@71441
	jne	@@6	;@71445
	mov	es, word ptr ds:[8800h]	;@71447
	mov	al, byte ptr es:[si+3]	;@7144B
	mov	es, word ptr [bp-2]	;@7144F
	cmp	al, byte ptr es:[bx+2]	;@71452
	jne	@@6	;@71456
	mov	es, word ptr ds:[8800h]	;@71458
	cmp	byte ptr es:[si], 2Eh	;@7145C
	jne	@@4	;@71460
	mov	es, word ptr [bp-2]	;@71462
	mov	al, byte ptr es:[bx+3]	;@71465
	mov	byte ptr [di+6656h], al	;@71469
	jmp	short @@6	;@7146D
@@4:	mov	es, word ptr ds:[8800h]	;@7146F
	cmp	byte ptr es:[si], 2Bh	;@71473
	jne	@@5	;@71477
	mov	byte ptr [di+6656h], 1	;@71479
	jmp	short @@6	;@7147E
@@5:	mov	byte ptr [di+6656h], 0	;@71480
@@6:	add	word ptr [bp-4], 4	;@71485
	inc	di	;@71489
@@7:	les	bx, dword ptr [bp-4]	;@7148A
	cmp	byte ptr es:[bx], 0	;@7148D
	jne	@@3	;@71491
@@8:	push	word ptr ds:[8800h]	;@71493
	push	si	;@71497
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@71498
	inc	ax	;@7149D
	add	si, ax	;@7149E
@@9:	cmp	si, word ptr ds:[8804h]	;@714A0
	jae	@@10	;@714A4
	jmp	@@1	;@714A6
@@10:	pop	di	;@714A9
	pop	si	;@714AA
	mov	sp, bp	;@714AB
	pop	bp	;@714AD
	dec	bp	;@714AE
	ret	;@714AF
LOAD_PCH_FILE:	inc	bp	;@714B0
	push	bp	;@714B1
	mov	bp, sp	;@714B2
	sub	sp, 88h	;@714B4
	push	si	;@714B8
	push	di	;@714B9
	push	word ptr ds:[1788h]	;@714BA
	push	word ptr ds:[1786h]	;@714BE
	mov	ax, 2	;@714C2
	push	ax	;@714C5
	db	9Ah, 3, 0, 0F8h, 0	; lcall 0xf8, 3	;@714C6
	mov	word ptr ds:[87EEh], ax	;@714CB
	cmp	word ptr ds:[87EEh], 0	;@714CE
	jge	@@2	;@714D3
@@1:	mov	ax, 0FFFFh	;@714D5
	jmp	@@31	;@714D8
@@2:	push	word ptr ds:[87EEh]	;@714DB
	push	ds	;@714DF
	mov	ax, 87E4h	;@714E0
	push	ax	;@714E3
	mov	ax, 0Ah	;@714E4
	push	ax	;@714E7
	db	9Ah, 2, 0, 0, 1	; lcall 0x100, 2	;@714E8
	cmp	ax, 0Ah	;@714ED
	je	@@3	;@714F0
	jmp	@@1	;@714F2
@@3:	push	word ptr ds:[87EEh]	;@714F4
	push	word ptr ds:[87EAh]	;@714F8
	push	word ptr ds:[87E8h]	;@714FC
	xor	ax, ax	;@71500
	push	ax	;@71502
	db	9Ah, 0, 0, 0F0h, 0	; lcall 0xf0, 0	;@71503
	cmp	dx, word ptr ds:[87EAh]	;@71508
	jne	@@4	;@7150C
	cmp	ax, word ptr ds:[87E8h]	;@7150E
	je	@@5	;@71512
@@4:	jmp	@@1	;@71514
@@5:	push	ds	;@71516
	mov	ax, 87DCh	;@71517
	push	ax	;@7151A
	mov	ax, word ptr ds:[87ECh]	;@7151B
	sub	ax, word ptr ds:[87E0h]	;@7151E
	push	ax	;@71522
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@71523
	push	word ptr ds:[87EEh]	;@71528
	push	word ptr ds:[87DCh]	;@7152C
	xor	ax, ax	;@71530
	push	ax	;@71532
	push	word ptr ds:[87ECh]	;@71533
	db	9Ah, 2, 0, 0, 1	; lcall 0x100, 2	;@71537
	cmp	ax, word ptr ds:[87ECh]	;@7153C
	je	@@6	;@71540
	jmp	@@1	;@71542
@@6:	cmp	byte ptr ds:[1785h], 1	;@71544
	jg	@@7	;@71549
	jmp	@@1	;@7154B
@@7:	mov	ax, 2	;@7154D
	push	ax	;@71550
	push	word ptr ds:[87F6h]	;@71551
	call	FIND_PREAMBLE	;@71555
	mov	di, ax	;@71558
	or	di, di	;@7155A
	je	@@8	;@7155C
	mov	es, word ptr ds:[87DCh]	;@7155E
	mov	ax, word ptr es:[di+4]	;@71562
	or	ax, word ptr es:[di+6]	;@71566
	jne	@@9	;@7156A
@@8:	jmp	@@1	;@7156C
@@9:	push	word ptr ds:[87EEh]	;@7156F
	mov	es, word ptr ds:[87DCh]	;@71573
	push	word ptr es:[di+6]	;@71577
	push	word ptr es:[di+4]	;@7157B
	xor	ax, ax	;@7157F
	push	ax	;@71581
	db	9Ah, 0, 0, 0F0h, 0	; lcall 0xf0, 0	;@71582
	mov	es, word ptr ds:[87DCh]	;@71587
	cmp	dx, word ptr es:[di+6]	;@7158B
	jne	@@10	;@7158F
	cmp	ax, word ptr es:[di+4]	;@71591
	je	@@11	;@71595
@@10:	jmp	@@1	;@71597
@@11:	push	word ptr ds:[87EEh]	;@7159A
	push	ss	;@7159E
	lea	ax, [bp-7Ah]	;@7159F
	push	ax	;@715A2
	mov	ax, 70h	;@715A3
	push	ax	;@715A6
	db	9Ah, 2, 0, 0, 1	; lcall 0x100, 2	;@715A7
	cmp	ax, 70h	;@715AC
	je	@@12	;@715AF
	jmp	@@1	;@715B1
@@12:	cmp	byte ptr [bp-62h], 0	;@715B4
	je	@@13	;@715B8
	mov	al, byte ptr ds:[1734h]	;@715BA
	cbw	;@715BD
	or	ax, ax	;@715BE
	jne	@@13	;@715C0
	push	word ptr ds:[87EEh]	;@715C2
	db	9Ah, 6, 0, 0B0h, 0	; lcall 0xb0, 6	;@715C6
	mov	word ptr ds:[87EEh], 0FFFFh	;@715CB
	mov	ax, 3	;@715D1
	push	ax	;@715D4
	db	9Ah, 2Fh, 0, 38h, 3	; lcall 0x338, 0x2f	;@715D5
@@13:	cmp	word ptr [bp-7Ah], 0EDFEh	;@715DA
	jne	@@14	;@715DF
	cmp	word ptr [bp-78h], 6	;@715E1
	jne	@@14	;@715E5
	cmp	word ptr [bp-6Eh], 0Bh	;@715E7
	jne	@@14	;@715EB
	push	ss	;@715ED
	lea	ax, [bp-61h]	;@715EE
	push	ax	;@715F1
	call	OPTION_FLAGS_DIFFER	;@715F2
	or	ax, ax	;@715F5
	jne	@@14	;@715F7
	cmp	word ptr [bp-56h], 25h	;@715F9
	je	@@15	;@715FD
@@14:	jmp	@@1	;@715FF
@@15:	push	ds	;@71602
	mov	ax, 87D2h	;@71603
	push	ax	;@71606
	push	word ptr [bp-76h]	;@71607
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@7160A
	mov	word ptr [bp-6], ax	;@7160F
	push	word ptr ds:[87EEh]	;@71612
	push	word ptr ds:[87D2h]	;@71616
	push	word ptr [bp-6]	;@7161A
	push	word ptr [bp-76h]	;@7161D
	db	9Ah, 2, 0, 0, 1	; lcall 0x100, 2	;@71620
	cmp	ax, word ptr [bp-76h]	;@71625
	je	@@16	;@71628
	jmp	@@1	;@7162A
@@16:	mov	ax, word ptr [bp-76h]	;@7162D
	cmp	ax, word ptr [bp-6]	;@71630
	jne	@@17	;@71633
	xor	ax, ax	;@71635
	push	ax	;@71637
	push	word ptr [bp-6]	;@71638
	push	word ptr [bp-76h]	;@7163B
	call	MACRO_SNAPSHOT_DIFFERS	;@7163E
	or	ax, ax	;@71641
	je	@@18	;@71643
@@17:	mov	word ptr ds:[87D8h], 0	;@71645
	mov	ax, word ptr [bp-6]	;@7164B
	mov	word ptr ds:[87D6h], ax	;@7164E
	jmp	@@1	;@71651
@@18:	mov	word ptr ds:[87D8h], 0	;@71654
	mov	ax, word ptr [bp-6]	;@7165A
	mov	word ptr ds:[87D6h], ax	;@7165D
	push	ds	;@71660
	mov	ax, 87F8h	;@71661
	push	ax	;@71664
	push	word ptr [bp-74h]	;@71665
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@71668
	push	word ptr ds:[87EEh]	;@7166D
	push	word ptr ds:[87F8h]	;@71671
	xor	ax, ax	;@71675
	push	ax	;@71677
	push	word ptr [bp-74h]	;@71678
	db	9Ah, 2, 0, 0, 1	; lcall 0x100, 2	;@7167B
	cmp	ax, word ptr [bp-74h]	;@71680
	je	@@19	;@71683
	jmp	@@1	;@71685
@@19:	cmp	byte ptr ds:[1785h], 2	;@71688
	jne	@@20	;@7168D
	call	PCH_DEPENDENCIES_CHANGED	;@7168F
	or	ax, ax	;@71692
	je	@@20	;@71694
	jmp	@@1	;@71696
@@20:	call	dword ptr ds:[831Ch]	;@71699
	mov	ax, word ptr ds:[7A66h]	;@7169D
	mov	word ptr [bp-8], ax	;@716A0
	push	ds	;@716A3
	mov	ax, 7A62h	;@716A4
	push	ax	;@716A7
	push	word ptr [bp-72h]	;@716A8
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@716AB
	push	word ptr ds:[87EEh]	;@716B0
	push	word ptr ds:[7A62h]	;@716B4
	push	word ptr [bp-8]	;@716B8
	push	word ptr [bp-72h]	;@716BB
	db	9Ah, 2, 0, 0, 1	; lcall 0x100, 2	;@716BE
	cmp	ax, word ptr [bp-72h]	;@716C3
	je	@@21	;@716C6
	jmp	@@1	;@716C8
@@21:	mov	ax, word ptr ds:[83AEh]	;@716CB
	mov	word ptr [bp-0Ah], ax	;@716CE
	cmp	word ptr [bp-0Ah], 2	;@716D1
	jbe	@@23	;@716D5
	lea	ax, [bp-88h]	;@716D7
	push	ss	;@716DB
	push	ax	;@716DC
	mov	ax, 2	;@716DD
	push	word ptr ds:[83AAh]	;@716E0
	push	ax	;@716E4
	mov	cx, 0Eh	;@716E5
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@716E8
	jmp	short @@23	;@716ED
@@22:	db	9Ah, 2Ah, 0, 70h, 3	; lcall 0x370, 0x2a	;@716EF
@@23:	mov	ax, word ptr ds:[8AB4h]	;@716F4
	cmp	ax, word ptr [bp-70h]	;@716F7
	jb	@@22	;@716FA
	mov	si, 33A6h	;@716FC
	lea	ax, [bp-54h]	;@716FF
	mov	word ptr [bp-2], ss	;@71702
	mov	word ptr [bp-4], ax	;@71705
	jmp	short @@27	;@71708
@@24:	les	bx, dword ptr [bp-4]	;@7170A
	cmp	word ptr es:[bx], -1	;@7170D
	je	@@26	;@71711
	mov	bx, word ptr [si]	;@71713
	cmp	word ptr [bx], 0	;@71715
	jne	@@25	;@71718
	mov	bx, word ptr [si]	;@7171A
	xor	ax, ax	;@7171C
	mov	word ptr [bx+2], ax	;@7171E
	mov	bx, word ptr [si]	;@71721
	mov	word ptr [bx+4], ax	;@71723
	mov	bx, word ptr [si]	;@71726
	mov	word ptr [bx+6], 0	;@71728
	push	ds	;@7172D
	push	word ptr [si]	;@7172E
	xor	ax, ax	;@71730
	push	ax	;@71732
	db	9Ah, 7Bh, 1Dh, 10h, 0	; lcall 0x10, 0x1d7b	;@71733
@@25:	push	ds	;@71738
	push	word ptr [si]	;@71739
	les	bx, dword ptr [bp-4]	;@7173B
	mov	ax, word ptr es:[bx]	;@7173E
	mov	bx, word ptr [si]	;@71741
	sub	ax, word ptr [bx+4]	;@71743
	push	ax	;@71746
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@71747
	push	word ptr ds:[87EEh]	;@7174C
	mov	bx, word ptr [si]	;@71750
	push	word ptr [bx]	;@71752
	xor	ax, ax	;@71754
	push	ax	;@71756
	les	bx, dword ptr [bp-4]	;@71757
	push	word ptr es:[bx]	;@7175A
	db	9Ah, 2, 0, 0, 1	; lcall 0x100, 2	;@7175D
	les	bx, dword ptr [bp-4]	;@71762
	cmp	ax, word ptr es:[bx]	;@71765
	je	@@26	;@71768
	jmp	@@1	;@7176A
@@26:	inc	si	;@7176D
	inc	si	;@7176E
	add	word ptr [bp-4], 2	;@7176F
@@27:	cmp	si, 33F0h	;@71773
	jb	@@24	;@71777
	push	word ptr ds:[87EEh]	;@71779
	push	ds	;@7177D
	mov	ax, 7AC8h	;@7177E
	push	ax	;@71781
	mov	ax, 800h	;@71782
	push	ax	;@71785
	db	9Ah, 2, 0, 0, 1	; lcall 0x100, 2	;@71786
	cmp	ax, 800h	;@7178B
	je	@@28	;@7178E
	jmp	@@1	;@71790
@@28:	call	RELOCATE_NAME_BANKS	;@71793
	call	REPLAY_SAVED_OPTIONS	;@71796
	cmp	word ptr [bp-0Ah], 2	;@71799
	jbe	@@29	;@7179D
	mov	ax, 2	;@7179F
	push	word ptr ds:[83AAh]	;@717A2
	push	ax	;@717A6
	lea	ax, [bp-88h]	;@717A7
	push	ss	;@717AB
	push	ax	;@717AC
	mov	cx, 0Eh	;@717AD
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@717B0
	push	word ptr [bp-8]	;@717B5
	call	OFFSET_SEGMENT_RECORDS	;@717B8
	jmp	short @@30	;@717BB
@@29:	mov	word ptr ds:[83B0h], 0	;@717BD
	mov	ax, word ptr [bp-0Ah]	;@717C3
	mov	word ptr ds:[83AEh], ax	;@717C6
@@30:	mov	ax, word ptr [bp-6Ch]	;@717C9
	mov	word ptr ds:[637Ah], ax	;@717CC
	mov	ax, word ptr [bp-6Ah]	;@717CF
	mov	word ptr ds:[880Eh], ax	;@717D2
	mov	ax, word ptr [bp-68h]	;@717D5
	mov	word ptr ds:[6396h], ax	;@717D8
	mov	ax, word ptr [bp-66h]	;@717DB
	mov	word ptr ds:[60DAh], ax	;@717DE
	mov	ax, word ptr [bp-64h]	;@717E1
	mov	word ptr ds:[844Ch], ax	;@717E4
	push	ds	;@717E7
	mov	ax, 342Ah	;@717E8
	push	ax	;@717EB
	db	9Ah, 0Dh, 0, 40h, 1	; lcall 0x140, 0xd	;@717EC
	pop	cx	;@717F1
	pop	cx	;@717F2
	xor	ax, ax	;@717F3
@@31:	pop	di	;@717F5
	pop	si	;@717F6
	mov	sp, bp	;@717F7
	pop	bp	;@717F9
	dec	bp	;@717FA
	ret	;@717FB
NEXT_LINE_IS_DIRECTIVE:	inc	bp	;@717FC
	push	bp	;@717FD
	mov	bp, sp	;@717FE
	dec	sp	;@71800
	dec	sp	;@71801
@@1:	mov	ax, 20h	;@71802
	push	ax	;@71805
	db	9Ah, 25h, 0, 48h, 3	; lcall 0x348, 0x25	;@71806
	mov	word ptr [bp-2], ax	;@7180B
	cmp	word ptr [bp-2], 23h	;@7180E
	jne	@@5	;@71812
	mov	ax, word ptr ds:[79EFh]	;@71814
	mov	word ptr ds:[68DAh], ax	;@71817
	mov	ax, 20h	;@7181A
	push	ax	;@7181D
	db	9Ah, 25h, 0, 48h, 3	; lcall 0x348, 0x25	;@7181E
	mov	word ptr [bp-2], ax	;@71823
	mov	bx, word ptr [bp-2]	;@71826
	cmp	byte ptr [bx+2121h], 0ECh	;@71829
	jne	@@3	;@7182E
@@2:	mov	al, byte ptr [bp-2]	;@71830
	push	ax	;@71833
	db	9Ah, 4Dh, 0, 50h, 3	; lcall 0x350, 0x4d	;@71834
	jmp	@@1	;@71839
@@3:	cmp	word ptr [bp-2], 1Ah	;@7183B
	jne	@@7	;@7183F
@@4:	xor	ax, ax	;@71841
	jmp	short @@8	;@71843
@@5:	mov	bx, word ptr [bp-2]	;@71845
	cmp	byte ptr [bx+2121h], 0ECh	;@71848
	jne	@@6	;@7184D
	jmp	@@2	;@7184F
@@6:	dec	word ptr ds:[84AEh]	;@71851
	jmp	@@4	;@71855
@@7:	dec	word ptr ds:[84AEh]	;@71857
	mov	ax, 1	;@7185B
@@8:	mov	sp, bp	;@7185E
	pop	bp	;@71860
	dec	bp	;@71861
	ret	;@71862
PUSH_BACK_DIRECTIVE:	inc	bp	;@71863
	push	bp	;@71864
	mov	bp, sp	;@71865
	push	si	;@71867
	mov	si, word ptr [bp+4]	;@71868
	push	ds	;@7186B
	mov	ax, 874Ch	;@7186C
	push	ax	;@7186F
	push	ds	;@71870
	mov	ax, 3448h	;@71871
	push	ax	;@71874
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@71875
	push	ds	;@7187A
	mov	ax, 874Ch	;@7187B
	push	ax	;@7187E
	push	ds	;@7187F
	push	word ptr [bp+6]	;@71880
	db	9Ah, 8, 0, 70h, 1	; lcall 0x170, 8	;@71883
	push	ds	;@71888
	mov	ax, 874Ch	;@71889
	push	ax	;@7188C
	push	ds	;@7188D
	mov	ax, 344Ah	;@7188E
	push	ax	;@71891
	db	9Ah, 8, 0, 70h, 1	; lcall 0x170, 8	;@71892
	dec	word ptr ds:[84AEh]	;@71897
	or	si, si	;@7189B
	je	@@1	;@7189D
	push	ds	;@7189F
	mov	ax, 874Dh	;@718A0
	push	ax	;@718A3
	db	9Ah, 57h, 0, 58h, 3	; lcall 0x358, 0x57	;@718A4
	mov	ax, 20h	;@718A9
	push	ax	;@718AC
	db	9Ah, 39h, 0, 48h, 3	; lcall 0x348, 0x39	;@718AD
	mov	byte ptr ds:[874Ch], 0	;@718B2
@@1:	mov	ax, si	;@718B7
	pop	si	;@718B9
	pop	bp	;@718BA
	dec	bp	;@718BB
	ret	4	;@718BC
PCH_DIRECTIVE_PRAGMA:	inc	bp	;@718BF
	push	bp	;@718C0
	mov	bp, sp	;@718C1
	push	si	;@718C3
	push	word ptr [bp+4]	;@718C4
	db	9Ah, 48h, 0, 48h, 3	; lcall 0x348, 0x48	;@718C7
	mov	word ptr [bp+4], ax	;@718CC
	push	ds	;@718CF
	mov	ax, 344Ch	;@718D0
	push	ax	;@718D3
	push	ds	;@718D4
	mov	ax, 79BAh	;@718D5
	push	ax	;@718D8
	db	9Ah, 9, 0, 10h, 1	; lcall 0x110, 9	;@718D9
	or	ax, ax	;@718DE
	je	@@1	;@718E0
	jmp	@@9	;@718E2
@@1:	push	word ptr [bp+4]	;@718E5
	db	9Ah, 25h, 0, 48h, 3	; lcall 0x348, 0x25	;@718E8
	mov	word ptr [bp+4], ax	;@718ED
	mov	word ptr ds:[8470h], 69BAh	;@718F0
	mov	byte ptr ds:[69BAh], 0	;@718F6
	cmp	word ptr [bp+4], 22h	;@718FB
	jne	@@4	;@718FF
	mov	si, word ptr [bp+4]	;@71901
	mov	ax, word ptr ds:[84AEh]	;@71904
	cmp	ax, word ptr ds:[84A8h]	;@71907
	jb	@@2	;@7190B
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@7190D
	jmp	short @@3	;@71912
@@2:	mov	bx, word ptr ds:[8498h]	;@71914
	mov	es, word ptr [bx]	;@71918
	mov	bx, word ptr ds:[84AEh]	;@7191A
	inc	word ptr ds:[84AEh]	;@7191E
	mov	al, byte ptr es:[bx]	;@71922
@@3:	mov	ah, 0	;@71925
	mov	word ptr [bp+4], ax	;@71927
	jmp	short @@5	;@7192A
@@4:	mov	si, 1Ah	;@7192C
@@5:	mov	al, byte ptr [bp+4]	;@7192F
	push	ax	;@71932
	db	9Ah, 52h, 0, 48h, 3	; lcall 0x348, 0x52	;@71933
	mov	ax, word ptr ds:[84AEh]	;@71938
	cmp	ax, word ptr ds:[84A8h]	;@7193B
	jb	@@6	;@7193F
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@71941
	jmp	short @@7	;@71946
@@6:	mov	bx, word ptr ds:[8498h]	;@71948
	mov	es, word ptr [bx]	;@7194C
	mov	bx, word ptr ds:[84AEh]	;@7194E
	inc	word ptr ds:[84AEh]	;@71952
	mov	al, byte ptr es:[bx]	;@71956
@@7:	mov	ah, 0	;@71959
	mov	word ptr [bp+4], ax	;@7195B
	cmp	word ptr [bp+4], 1Ah	;@7195E
	je	@@8	;@71962
	cmp	word ptr [bp+4], 0Ah	;@71964
	je	@@8	;@71968
	cmp	word ptr [bp+4], 0Dh	;@7196A
	je	@@8	;@7196E
	cmp	word ptr [bp+4], si	;@71970
	jne	@@5	;@71973
@@8:	mov	word ptr ds:[8470h], 69BAh	;@71975
	push	ds	;@7197B
	mov	ax, 69BAh	;@7197C
	push	ax	;@7197F
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@71980
	inc	ax	;@71985
	push	ax	;@71986
	db	9Ah, 0Fh, 1, 28h, 0	; lcall 0x28, 0x10f	;@71987
	mov	word ptr ds:[1788h], dx	;@7198C
	mov	word ptr ds:[1786h], ax	;@71990
	push	word ptr ds:[1788h]	;@71993
	push	word ptr ds:[1786h]	;@71997
	push	ds	;@7199B
	mov	ax, 69BAh	;@7199C
	push	ax	;@7199F
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@719A0
	push	word ptr [bp+4]	;@719A5
	db	9Ah, 3Eh, 0, 48h, 3	; lcall 0x348, 0x3e	;@719A8
	mov	ax, 1	;@719AD
	jmp	short @@13	;@719B0
@@9:	push	ds	;@719B2
	mov	ax, 3454h	;@719B3
	push	ax	;@719B6
	push	ds	;@719B7
	mov	ax, 79BAh	;@719B8
	push	ax	;@719BB
	db	9Ah, 9, 0, 10h, 1	; lcall 0x110, 9	;@719BC
	or	ax, ax	;@719C1
	jne	@@10	;@719C3
	push	word ptr [bp+4]	;@719C5
	db	9Ah, 3Eh, 0, 48h, 3	; lcall 0x348, 0x3e	;@719C8
	xor	ax, ax	;@719CD
	jmp	short @@13	;@719CF
@@10:	push	ds	;@719D1
	mov	ax, 69BAh	;@719D2
	push	ax	;@719D5
	push	ds	;@719D6
	mov	ax, 345Ch	;@719D7
	push	ax	;@719DA
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@719DB
	push	ds	;@719E0
	mov	ax, 69BAh	;@719E1
	push	ax	;@719E4
	push	ds	;@719E5
	mov	ax, 79BAh	;@719E6
	push	ax	;@719E9
	db	9Ah, 8, 0, 70h, 1	; lcall 0x170, 8	;@719EA
	mov	ax, 69BAh	;@719EF
	push	ax	;@719F2
	cmp	word ptr ds:[87F6h], 0	;@719F3
	jne	@@11	;@719F8
	mov	ax, 1	;@719FA
	jmp	short @@12	;@719FD
@@11:	xor	ax, ax	;@719FF
@@12:	push	ax	;@71A01
	call	PUSH_BACK_DIRECTIVE	;@71A02
@@13:	pop	si	;@71A05
	pop	bp	;@71A06
	dec	bp	;@71A07
	ret	2	;@71A08
ADD_PREAMBLE_ENTRY:	inc	bp	;@71A0B
	push	bp	;@71A0C
	mov	bp, sp	;@71A0D
	push	si	;@71A0F
	push	di	;@71A10
	mov	di, word ptr [bp+4]	;@71A11
	push	ds	;@71A14
	mov	ax, 8740h	;@71A15
	push	ax	;@71A18
	push	ds	;@71A19
	push	di	;@71A1A
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@71A1B
	add	ax, 9	;@71A20
	push	ax	;@71A23
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@71A24
	mov	si, ax	;@71A29
	mov	es, word ptr ds:[8740h]	;@71A2B
	mov	word ptr es:[si], 0	;@71A2F
	mov	ax, word ptr [bp+6]	;@71A34
	mov	word ptr es:[si+6], ax	;@71A37
	mov	ax, word ptr ds:[68DAh]	;@71A3B
	mov	word ptr es:[si+4], ax	;@71A3E
	push	word ptr ds:[8740h]	;@71A42
	mov	ax, si	;@71A46
	add	ax, 8	;@71A48
	push	ax	;@71A4B
	push	ds	;@71A4C
	push	di	;@71A4D
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@71A4E
	cmp	word ptr ds:[87F6h], 0	;@71A53
	je	@@1	;@71A58
	mov	es, word ptr ds:[8740h]	;@71A5A
	mov	bx, word ptr ds:[87F2h]	;@71A5E
	mov	word ptr es:[bx], si	;@71A62
	mov	ax, word ptr ds:[87F2h]	;@71A65
	mov	word ptr es:[si+2], ax	;@71A68
	jmp	short @@2	;@71A6C
@@1:	mov	word ptr ds:[87F6h], si	;@71A6E
	mov	es, word ptr ds:[8740h]	;@71A72
	mov	word ptr es:[si+2], 0	;@71A76
@@2:	mov	word ptr ds:[87F2h], si	;@71A7C
	pop	di	;@71A80
	pop	si	;@71A81
	pop	bp	;@71A82
	dec	bp	;@71A83
	ret	4	;@71A84
PCH_DIRECTIVE_INCLUDE:	inc	bp	;@71A87
	push	bp	;@71A88
	mov	bp, sp	;@71A89
	sub	sp, 4	;@71A8B
	push	si	;@71A8E
	push	di	;@71A8F
	mov	word ptr ds:[8470h], 69BAh	;@71A90
	cmp	word ptr [bp+4], 3Ch	;@71A96
	je	@@1	;@71A9A
	cmp	word ptr [bp+4], 22h	;@71A9C
	je	@@1	;@71AA0
	jmp	@@10	;@71AA2
@@1:	mov	byte ptr ds:[69BAh], 0	;@71AA5
	cmp	word ptr [bp+4], 3Ch	;@71AAA
	jne	@@2	;@71AAE
	mov	word ptr [bp-2], 3Eh	;@71AB0
	jmp	short @@3	;@71AB5
@@2:	mov	word ptr [bp-2], 22h	;@71AB7
@@3:	mov	al, byte ptr [bp+4]	;@71ABC
	push	ax	;@71ABF
	db	9Ah, 52h, 0, 48h, 3	; lcall 0x348, 0x52	;@71AC0
	mov	ax, word ptr ds:[84AEh]	;@71AC5
	cmp	ax, word ptr ds:[84A8h]	;@71AC8
	jb	@@4	;@71ACC
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@71ACE
	jmp	short @@5	;@71AD3
@@4:	mov	bx, word ptr ds:[8498h]	;@71AD5
	mov	es, word ptr [bx]	;@71AD9
	mov	bx, word ptr ds:[84AEh]	;@71ADB
	inc	word ptr ds:[84AEh]	;@71ADF
	mov	al, byte ptr es:[bx]	;@71AE3
@@5:	mov	ah, 0	;@71AE6
	mov	word ptr [bp+4], ax	;@71AE8
	cmp	word ptr [bp+4], 1Ah	;@71AEB
	je	@@6	;@71AEF
	cmp	word ptr [bp+4], 0Ah	;@71AF1
	je	@@6	;@71AF5
	cmp	word ptr [bp+4], 0Dh	;@71AF7
	je	@@6	;@71AFB
	cmp	ax, word ptr [bp-2]	;@71AFD
	jne	@@3	;@71B00
@@6:	mov	ax, word ptr [bp+4]	;@71B02
	cmp	ax, word ptr [bp-2]	;@71B05
	jne	@@7	;@71B08
	mov	al, byte ptr [bp+4]	;@71B0A
	push	ax	;@71B0D
	db	9Ah, 52h, 0, 48h, 3	; lcall 0x348, 0x52	;@71B0E
	mov	word ptr [bp+4], 20h	;@71B13
@@7:	mov	word ptr ds:[8470h], 69BAh	;@71B18
	push	word ptr [bp+4]	;@71B1E
	db	9Ah, 3Eh, 0, 48h, 3	; lcall 0x348, 0x3e	;@71B21
	db	9Ah, 4Dh, 0, 48h, 3	; lcall 0x348, 0x4d	;@71B26
	mov	si, ax	;@71B2B
	push	ds	;@71B2D
	push	si	;@71B2E
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@71B2F
	mov	dx, si	;@71B34
	add	dx, ax	;@71B36
	dec	dx	;@71B38
	mov	di, dx	;@71B39
	cmp	byte ptr [si], 22h	;@71B3B
	je	@@11	;@71B3E
	cmp	byte ptr [si], 3Ch	;@71B40
	je	@@11	;@71B43
	mov	ax, 11h	;@71B45
@@8:	push	ax	;@71B48
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@71B49
	pop	cx	;@71B4E
@@9:	xor	ax, ax	;@71B4F
	jmp	@@18	;@71B51
@@10:	dec	word ptr ds:[84AEh]	;@71B54
	push	ds	;@71B58
	mov	ax, 874Ch	;@71B59
	push	ax	;@71B5C
	push	ds	;@71B5D
	mov	ax, 3448h	;@71B5E
	push	ax	;@71B61
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@71B62
	push	ds	;@71B67
	mov	ax, 874Ch	;@71B68
	push	ax	;@71B6B
	push	ds	;@71B6C
	mov	ax, 69BAh	;@71B6D
	push	ax	;@71B70
	db	9Ah, 8, 0, 70h, 1	; lcall 0x170, 8	;@71B71
	push	ds	;@71B76
	mov	ax, 874Ch	;@71B77
	push	ax	;@71B7A
	push	ds	;@71B7B
	mov	ax, 344Ah	;@71B7C
	push	ax	;@71B7F
	db	9Ah, 8, 0, 70h, 1	; lcall 0x170, 8	;@71B80
	jmp	@@9	;@71B85
@@11:	cmp	byte ptr [si], 22h	;@71B87
	jne	@@12	;@71B8A
	cmp	byte ptr [di], 22h	;@71B8C
	jne	@@13	;@71B8F
@@12:	cmp	byte ptr [si], 3Ch	;@71B91
	jne	@@14	;@71B94
	cmp	byte ptr [di], 3Eh	;@71B96
	je	@@14	;@71B99
@@13:	mov	ax, 3Ah	;@71B9B
	jmp	@@8	;@71B9E
@@14:	mov	al, byte ptr [si]	;@71BA0
	cbw	;@71BA2
	mov	word ptr [bp-2], ax	;@71BA3
	mov	byte ptr [di], 0	;@71BA6
	inc	si	;@71BA9
	push	ds	;@71BAA
	push	si	;@71BAB
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@71BAC
	mov	word ptr [bp-4], ax	;@71BB1
	cmp	word ptr [bp-4], 50h	;@71BB4
	jle	@@15	;@71BB8
	mov	ax, 30h	;@71BBA
	jmp	@@8	;@71BBD
@@15:	cmp	word ptr [bp-2], 3Ch	;@71BBF
	jne	@@16	;@71BC3
	xor	ax, ax	;@71BC5
	jmp	short @@17	;@71BC7
@@16:	mov	ax, 1	;@71BC9
@@17:	push	ax	;@71BCC
	push	si	;@71BCD
	call	ADD_PREAMBLE_ENTRY	;@71BCE
	mov	ax, 1	;@71BD1
@@18:	pop	di	;@71BD4
	pop	si	;@71BD5
	mov	sp, bp	;@71BD6
	pop	bp	;@71BD8
	dec	bp	;@71BD9
	ret	2	;@71BDA
PCH_DIRECTIVE_ELSE:	inc	bp	;@71BDD
	push	bp	;@71BDE
	mov	bp, sp	;@71BDF
	mov	ax, 69BAh	;@71BE1
	push	ax	;@71BE4
	cmp	word ptr ds:[87F6h], 0	;@71BE5
	jne	@@1	;@71BEA
	mov	ax, 1	;@71BEC
	jmp	short @@2	;@71BEF
@@1:	xor	ax, ax	;@71BF1
@@2:	push	ax	;@71BF3
	call	PUSH_BACK_DIRECTIVE	;@71BF4
	pop	bp	;@71BF7
	dec	bp	;@71BF8
	ret	2	;@71BF9
PCH_PUSH_BACK_DIRECTIVE_NOW:	inc	bp	;@71BFC
	push	bp	;@71BFD
	mov	bp, sp	;@71BFE
	mov	ax, 69BAh	;@71C00
	push	ax	;@71C03
	mov	ax, 1	;@71C04
	push	ax	;@71C07
	call	PUSH_BACK_DIRECTIVE	;@71C08
	pop	bp	;@71C0B
	dec	bp	;@71C0C
	ret	2	;@71C0D
READ_DIRECTIVE_LINE:	inc	bp	;@71C10
	push	bp	;@71C11
	mov	bp, sp	;@71C12
	mov	word ptr ds:[8470h], 69BAh	;@71C14
	jmp	short @@4	;@71C1A
@@1:	mov	al, byte ptr [bp+4]	;@71C1C
	push	ax	;@71C1F
	db	9Ah, 52h, 0, 48h, 3	; lcall 0x348, 0x52	;@71C20
	mov	ax, word ptr ds:[84AEh]	;@71C25
	cmp	ax, word ptr ds:[84A8h]	;@71C28
	jb	@@2	;@71C2C
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@71C2E
	jmp	short @@3	;@71C33
@@2:	mov	bx, word ptr ds:[8498h]	;@71C35
	mov	es, word ptr [bx]	;@71C39
	mov	bx, word ptr ds:[84AEh]	;@71C3B
	inc	word ptr ds:[84AEh]	;@71C3F
	mov	al, byte ptr es:[bx]	;@71C43
@@3:	mov	ah, 0	;@71C46
	mov	word ptr [bp+4], ax	;@71C48
@@4:	cmp	word ptr [bp+4], 1Ah	;@71C4B
	je	@@5	;@71C4F
	cmp	word ptr [bp+4], 0Ah	;@71C51
	je	@@5	;@71C55
	cmp	word ptr [bp+4], 0Dh	;@71C57
	jne	@@1	;@71C5B
@@5:	mov	word ptr ds:[8470h], 69BAh	;@71C5D
	push	word ptr [bp+4]	;@71C63
	db	9Ah, 3Eh, 0, 48h, 3	; lcall 0x348, 0x3e	;@71C66
	db	9Ah, 4Dh, 0, 48h, 3	; lcall 0x348, 0x4d	;@71C6B
	pop	bp	;@71C70
	dec	bp	;@71C71
	ret	2	;@71C72
PCH_DIRECTIVE_DEFINE:	inc	bp	;@71C75
	push	bp	;@71C76
	mov	bp, sp	;@71C77
	cmp	word ptr ds:[87F6h], 0	;@71C79
	jne	@@1	;@71C7E
	mov	ax, 69BAh	;@71C80
	push	ax	;@71C83
	mov	ax, 1	;@71C84
	push	ax	;@71C87
	call	PUSH_BACK_DIRECTIVE	;@71C88
	jmp	short @@2	;@71C8B
@@1:	mov	ax, 2	;@71C8D
	push	ax	;@71C90
	push	word ptr [bp+4]	;@71C91
	call	READ_DIRECTIVE_LINE	;@71C94
	push	ax	;@71C97
	call	ADD_PREAMBLE_ENTRY	;@71C98
@@2:	mov	ax, 1	;@71C9B
	pop	bp	;@71C9E
	dec	bp	;@71C9F
	ret	2	;@71CA0
ADD_CONDITIONAL_ENTRY:	inc	bp	;@71CA3
	push	bp	;@71CA4
	mov	bp, sp	;@71CA5
	cmp	word ptr ds:[87F6h], 0	;@71CA7
	jne	@@1	;@71CAC
	mov	ax, 69BAh	;@71CAE
	push	ax	;@71CB1
	mov	ax, 1	;@71CB2
	push	ax	;@71CB5
	call	PUSH_BACK_DIRECTIVE	;@71CB6
	jmp	short @@2	;@71CB9
@@1:	push	word ptr [bp+4]	;@71CBB
	push	word ptr [bp+6]	;@71CBE
	call	READ_DIRECTIVE_LINE	;@71CC1
	push	ax	;@71CC4
	call	ADD_PREAMBLE_ENTRY	;@71CC5
	inc	word ptr ds:[87D0h]	;@71CC8
@@2:	mov	ax, 1	;@71CCC
	pop	bp	;@71CCF
	dec	bp	;@71CD0
	ret	4	;@71CD1
PCH_DIRECTIVE_IF:	inc	bp	;@71CD4
	push	bp	;@71CD5
	mov	bp, sp	;@71CD6
	push	word ptr [bp+4]	;@71CD8
	mov	ax, 3	;@71CDB
	push	ax	;@71CDE
	call	ADD_CONDITIONAL_ENTRY	;@71CDF
	pop	bp	;@71CE2
	dec	bp	;@71CE3
	ret	2	;@71CE4
PCH_DIRECTIVE_IFDEF:	inc	bp	;@71CE7
	push	bp	;@71CE8
	mov	bp, sp	;@71CE9
	push	word ptr [bp+4]	;@71CEB
	mov	ax, 4	;@71CEE
	push	ax	;@71CF1
	call	ADD_CONDITIONAL_ENTRY	;@71CF2
	pop	bp	;@71CF5
	dec	bp	;@71CF6
	ret	2	;@71CF7
PCH_DIRECTIVE_IFNDEF:	inc	bp	;@71CFA
	push	bp	;@71CFB
	mov	bp, sp	;@71CFC
	push	word ptr [bp+4]	;@71CFE
	mov	ax, 5	;@71D01
	push	ax	;@71D04
	call	ADD_CONDITIONAL_ENTRY	;@71D05
	pop	bp	;@71D08
	dec	bp	;@71D09
	ret	2	;@71D0A
PCH_DIRECTIVE_ENDIF:	inc	bp	;@71D0D
	push	bp	;@71D0E
	mov	bp, sp	;@71D0F
	cmp	word ptr ds:[87D0h], 0	;@71D11
	jg	@@1	;@71D16
	mov	ax, 69BAh	;@71D18
	push	ax	;@71D1B
	mov	ax, 1	;@71D1C
	push	ax	;@71D1F
	call	PUSH_BACK_DIRECTIVE	;@71D20
	jmp	short @@2	;@71D23
@@1:	mov	ax, 6	;@71D25
	push	ax	;@71D28
	push	word ptr [bp+4]	;@71D29
	call	READ_DIRECTIVE_LINE	;@71D2C
	push	ax	;@71D2F
	call	ADD_PREAMBLE_ENTRY	;@71D30
	dec	word ptr ds:[87D0h]	;@71D33
@@2:	mov	ax, 1	;@71D37
	pop	bp	;@71D3A
	dec	bp	;@71D3B
	ret	2	;@71D3C
SKIP_BLANKS_AND_NEWLINES:	inc	bp	;@71D3F
	push	bp	;@71D40
	mov	bp, sp	;@71D41
@@1:	push	word ptr [bp+4]	;@71D43
	db	9Ah, 25h, 0, 48h, 3	; lcall 0x348, 0x25	;@71D46
	mov	word ptr [bp+4], ax	;@71D4B
	mov	bx, word ptr [bp+4]	;@71D4E
	cmp	byte ptr [bx+2121h], 0ECh	;@71D51
	jne	@@4	;@71D56
	mov	al, byte ptr [bp+4]	;@71D58
	push	ax	;@71D5B
	db	9Ah, 4Dh, 0, 50h, 3	; lcall 0x350, 0x4d	;@71D5C
	mov	ax, word ptr ds:[84AEh]	;@71D61
	cmp	ax, word ptr ds:[84A8h]	;@71D64
	jb	@@2	;@71D68
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@71D6A
	jmp	short @@3	;@71D6F
@@2:	mov	bx, word ptr ds:[8498h]	;@71D71
	mov	es, word ptr [bx]	;@71D75
	mov	bx, word ptr ds:[84AEh]	;@71D77
	inc	word ptr ds:[84AEh]	;@71D7B
	mov	al, byte ptr es:[bx]	;@71D7F
@@3:	mov	ah, 0	;@71D82
	mov	word ptr [bp+4], ax	;@71D84
	jmp	@@1	;@71D87
@@4:	mov	ax, word ptr [bp+4]	;@71D89
	pop	bp	;@71D8C
	dec	bp	;@71D8D
	ret	2	;@71D8E
SCAN_EXTERN_LINKAGE:	inc	bp	;@71D91
	push	bp	;@71D92
	mov	bp, sp	;@71D93
	dec	sp	;@71D95
	dec	sp	;@71D96
	push	si	;@71D97
	mov	ax, word ptr ds:[84AEh]	;@71D98
	cmp	ax, word ptr ds:[84A8h]	;@71D9B
	jb	@@1	;@71D9F
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@71DA1
	jmp	short @@2	;@71DA6
@@1:	mov	bx, word ptr ds:[8498h]	;@71DA8
	mov	es, word ptr [bx]	;@71DAC
	mov	bx, word ptr ds:[84AEh]	;@71DAE
	inc	word ptr ds:[84AEh]	;@71DB2
	mov	al, byte ptr es:[bx]	;@71DB6
@@2:	mov	ah, 0	;@71DB9
	mov	word ptr [bp-2], ax	;@71DBB
	mov	ax, word ptr ds:[79EFh]	;@71DBE
	mov	word ptr ds:[68DAh], ax	;@71DC1
	cmp	word ptr [bp-2], 7Dh	;@71DC4
	jne	@@3	;@71DC8
	mov	ax, 8	;@71DCA
	push	ax	;@71DCD
	mov	ax, 3447h	;@71DCE
	jmp	@@22	;@71DD1
@@3:	mov	si, 69BAh	;@71DD4
	jmp	short @@7	;@71DD7
@@4:	mov	al, byte ptr [bp-2]	;@71DD9
	mov	byte ptr [si], al	;@71DDC
	inc	si	;@71DDE
	mov	ax, word ptr ds:[84AEh]	;@71DDF
	cmp	ax, word ptr ds:[84A8h]	;@71DE2
	jb	@@5	;@71DE6
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@71DE8
	jmp	short @@6	;@71DED
@@5:	mov	bx, word ptr ds:[8498h]	;@71DEF
	mov	es, word ptr [bx]	;@71DF3
	mov	bx, word ptr ds:[84AEh]	;@71DF5
	inc	word ptr ds:[84AEh]	;@71DF9
	mov	al, byte ptr es:[bx]	;@71DFD
@@6:	mov	ah, 0	;@71E00
	mov	word ptr [bp-2], ax	;@71E02
@@7:	mov	bx, word ptr [bp-2]	;@71E05
	mov	al, byte ptr [bx+5BA1h]	;@71E08
	cbw	;@71E0C
	test	ax, 0Ch	;@71E0D
	jne	@@4	;@71E10
	mov	byte ptr [si], 0	;@71E12
	push	ds	;@71E15
	mov	ax, 3464h	;@71E16
	push	ax	;@71E19
	push	ds	;@71E1A
	mov	ax, 69BAh	;@71E1B
	push	ax	;@71E1E
	db	9Ah, 9, 0, 10h, 1	; lcall 0x110, 9	;@71E1F
	or	ax, ax	;@71E24
	je	@@10	;@71E26
	push	ds	;@71E28
	mov	ax, 874Ch	;@71E29
	push	ax	;@71E2C
	push	ds	;@71E2D
	mov	ax, 69BAh	;@71E2E
@@8:	push	ax	;@71E31
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@71E32
@@9:	dec	word ptr ds:[84AEh]	;@71E37
	xor	ax, ax	;@71E3B
	jmp	@@23	;@71E3D
@@10:	push	word ptr [bp-2]	;@71E40
	call	SKIP_BLANKS_AND_NEWLINES	;@71E43
	mov	word ptr [bp-2], ax	;@71E46
	cmp	word ptr [bp-2], 22h	;@71E49
	je	@@11	;@71E4D
	push	ds	;@71E4F
	mov	ax, 874Ch	;@71E50
	push	ax	;@71E53
	push	ds	;@71E54
	mov	ax, 346Bh	;@71E55
	jmp	@@8	;@71E58
@@11:	mov	ax, word ptr ds:[84AEh]	;@71E5A
	cmp	ax, word ptr ds:[84A8h]	;@71E5D
	jb	@@12	;@71E61
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@71E63
	jmp	short @@13	;@71E68
@@12:	mov	bx, word ptr ds:[8498h]	;@71E6A
	mov	es, word ptr [bx]	;@71E6E
	mov	bx, word ptr ds:[84AEh]	;@71E70
	inc	word ptr ds:[84AEh]	;@71E74
	mov	al, byte ptr es:[bx]	;@71E78
@@13:	mov	ah, 0	;@71E7B
	mov	word ptr [bp-2], ax	;@71E7D
	mov	si, 69BAh	;@71E80
	jmp	short @@17	;@71E83
@@14:	mov	al, byte ptr [bp-2]	;@71E85
	mov	byte ptr [si], al	;@71E88
	inc	si	;@71E8A
	mov	ax, word ptr ds:[84AEh]	;@71E8B
	cmp	ax, word ptr ds:[84A8h]	;@71E8E
	jb	@@15	;@71E92
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@71E94
	jmp	short @@16	;@71E99
@@15:	mov	bx, word ptr ds:[8498h]	;@71E9B
	mov	es, word ptr [bx]	;@71E9F
	mov	bx, word ptr ds:[84AEh]	;@71EA1
	inc	word ptr ds:[84AEh]	;@71EA5
	mov	al, byte ptr es:[bx]	;@71EA9
@@16:	mov	ah, 0	;@71EAC
	mov	word ptr [bp-2], ax	;@71EAE
@@17:	cmp	word ptr [bp-2], 22h	;@71EB1
	jne	@@14	;@71EB5
	mov	byte ptr [si], 0	;@71EB7
	cmp	word ptr [bp-2], 22h	;@71EBA
	jne	@@20	;@71EBE
	mov	ax, word ptr ds:[84AEh]	;@71EC0
	cmp	ax, word ptr ds:[84A8h]	;@71EC3
	jb	@@18	;@71EC7
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@71EC9
	jmp	short @@19	;@71ECE
@@18:	mov	bx, word ptr ds:[8498h]	;@71ED0
	mov	es, word ptr [bx]	;@71ED4
	mov	bx, word ptr ds:[84AEh]	;@71ED6
	inc	word ptr ds:[84AEh]	;@71EDA
	mov	al, byte ptr es:[bx]	;@71EDE
@@19:	mov	ah, 0	;@71EE1
	mov	word ptr [bp-2], ax	;@71EE3
@@20:	push	word ptr [bp-2]	;@71EE6
	call	SKIP_BLANKS_AND_NEWLINES	;@71EE9
	mov	word ptr [bp-2], ax	;@71EEC
	cmp	word ptr [bp-2], 7Bh	;@71EEF
	je	@@21	;@71EF3
	push	ds	;@71EF5
	mov	ax, 874Ch	;@71EF6
	push	ax	;@71EF9
	push	ds	;@71EFA
	mov	ax, 3473h	;@71EFB
	push	ax	;@71EFE
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@71EFF
	push	ds	;@71F04
	mov	ax, 874Ch	;@71F05
	push	ax	;@71F08
	push	ds	;@71F09
	mov	ax, 69BAh	;@71F0A
	push	ax	;@71F0D
	db	9Ah, 8, 0, 70h, 1	; lcall 0x170, 8	;@71F0E
	push	ds	;@71F13
	mov	ax, 874Ch	;@71F14
	push	ax	;@71F17
	push	ds	;@71F18
	mov	ax, 347Ch	;@71F19
	push	ax	;@71F1C
	db	9Ah, 8, 0, 70h, 1	; lcall 0x170, 8	;@71F1D
	dec	word ptr ds:[79EFh]	;@71F22
	jmp	@@9	;@71F26
@@21:	mov	ax, 7	;@71F29
	push	ax	;@71F2C
	mov	ax, 69BAh	;@71F2D
@@22:	push	ax	;@71F30
	call	ADD_PREAMBLE_ENTRY	;@71F31
	mov	ax, 1	;@71F34
@@23:	pop	si	;@71F37
	mov	sp, bp	;@71F38
	pop	bp	;@71F3A
	dec	bp	;@71F3B
	ret	;@71F3C
SCAN_PREAMBLE_DIRECTIVE:	inc	bp	;@71F3D
	push	bp	;@71F3E
	mov	bp, sp	;@71F3F
	dec	sp	;@71F41
	dec	sp	;@71F42
	push	si	;@71F43
	push	di	;@71F44
	call	NEXT_LINE_IS_DIRECTIVE	;@71F45
	or	ax, ax	;@71F48
	jne	@@1	;@71F4A
	call	SCAN_EXTERN_LINKAGE	;@71F4C
	jmp	@@11	;@71F4F
@@1:	mov	ax, word ptr ds:[84AEh]	;@71F52
	cmp	ax, word ptr ds:[84A8h]	;@71F55
	jb	@@2	;@71F59
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@71F5B
	jmp	short @@3	;@71F60
@@2:	mov	bx, word ptr ds:[8498h]	;@71F62
	mov	es, word ptr [bx]	;@71F66
	mov	bx, word ptr ds:[84AEh]	;@71F68
	inc	word ptr ds:[84AEh]	;@71F6C
	mov	al, byte ptr es:[bx]	;@71F70
@@3:	mov	ah, 0	;@71F73
	mov	word ptr [bp-2], ax	;@71F75
	mov	ax, word ptr ds:[79EFh]	;@71F78
	mov	word ptr ds:[68DAh], ax	;@71F7B
	mov	di, 69BAh	;@71F7E
	jmp	short @@7	;@71F81
@@4:	mov	al, byte ptr [bp-2]	;@71F83
	mov	byte ptr [di], al	;@71F86
	inc	di	;@71F88
	mov	ax, word ptr ds:[84AEh]	;@71F89
	cmp	ax, word ptr ds:[84A8h]	;@71F8C
	jb	@@5	;@71F90
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@71F92
	jmp	short @@6	;@71F97
@@5:	mov	bx, word ptr ds:[8498h]	;@71F99
	mov	es, word ptr [bx]	;@71F9D
	mov	bx, word ptr ds:[84AEh]	;@71F9F
	inc	word ptr ds:[84AEh]	;@71FA3
	mov	al, byte ptr es:[bx]	;@71FA7
@@6:	mov	ah, 0	;@71FAA
	mov	word ptr [bp-2], ax	;@71FAC
@@7:	mov	bx, word ptr [bp-2]	;@71FAF
	mov	al, byte ptr [bx+5BA1h]	;@71FB2
	cbw	;@71FB6
	test	ax, 0Ch	;@71FB7
	jne	@@4	;@71FBA
	mov	byte ptr [di], 0	;@71FBC
	push	word ptr [bp-2]	;@71FBF
	db	9Ah, 25h, 0, 48h, 3	; lcall 0x348, 0x25	;@71FC2
	mov	word ptr [bp-2], ax	;@71FC7
	mov	si, 3406h	;@71FCA
	jmp	short @@10	;@71FCD
@@8:	push	ds	;@71FCF
	push	word ptr [si]	;@71FD0
	push	ds	;@71FD2
	mov	ax, 69BAh	;@71FD3
	push	ax	;@71FD6
	db	9Ah, 9, 0, 10h, 1	; lcall 0x110, 9	;@71FD7
	or	ax, ax	;@71FDC
	jne	@@9	;@71FDE
	push	word ptr [bp-2]	;@71FE0
	call	word ptr [si+2]	;@71FE3
	jmp	short @@11	;@71FE6
@@9:	add	si, 4	;@71FE8
@@10:	cmp	si, 342Ah	;@71FEB
	jb	@@8	;@71FEF
	push	ds	;@71FF1
	mov	ax, 874Ch	;@71FF2
	push	ax	;@71FF5
	push	ds	;@71FF6
	mov	ax, 3448h	;@71FF7
	push	ax	;@71FFA
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@71FFB
	push	ds	;@72000
	mov	ax, 874Ch	;@72001
	push	ax	;@72004
	push	ds	;@72005
	mov	ax, 69BAh	;@72006
	push	ax	;@72009
	db	9Ah, 8, 0, 70h, 1	; lcall 0x170, 8	;@7200A
	push	ds	;@7200F
	mov	ax, 874Ch	;@72010
	push	ax	;@72013
	push	ds	;@72014
	mov	ax, 344Ah	;@72015
	push	ax	;@72018
	db	9Ah, 8, 0, 70h, 1	; lcall 0x170, 8	;@72019
	dec	word ptr ds:[84AEh]	;@7201E
	xor	ax, ax	;@72022
@@11:	pop	di	;@72024
	pop	si	;@72025
	mov	sp, bp	;@72026
	pop	bp	;@72028
	dec	bp	;@72029
	ret	;@7202A
RESET_PCH_STATE:	inc	bp	;@7202B
	push	bp	;@7202C
	mov	bp, sp	;@7202D
	mov	word ptr ds:[8746h], 0	;@7202F
	mov	word ptr ds:[8744h], 2	;@72035
	mov	word ptr ds:[87E2h], 0	;@7203B
	mov	word ptr ds:[87E0h], 2	;@72041
	mov	word ptr ds:[87D8h], 0	;@72047
	mov	word ptr ds:[87D6h], 0	;@7204D
	mov	word ptr ds:[87FEh], 0	;@72053
	mov	word ptr ds:[87FCh], 2	;@72059
	mov	word ptr ds:[8806h], 0	;@7205F
	mov	word ptr ds:[8804h], 2	;@72065
	push	ds	;@7206B
	mov	ax, 8740h	;@7206C
	push	ax	;@7206F
	xor	ax, ax	;@72070
	push	ax	;@72072
	db	9Ah, 2Ah, 0, 0E0h, 3	; lcall 0x3e0, 0x2a	;@72073
	push	ds	;@72078
	mov	ax, 87DCh	;@72079
	push	ax	;@7207C
	xor	ax, ax	;@7207D
	push	ax	;@7207F
	db	9Ah, 2Ah, 0, 0E0h, 3	; lcall 0x3e0, 0x2a	;@72080
	push	ds	;@72085
	mov	ax, 87D2h	;@72086
	push	ax	;@72089
	xor	ax, ax	;@7208A
	push	ax	;@7208C
	db	9Ah, 2Ah, 0, 0E0h, 3	; lcall 0x3e0, 0x2a	;@7208D
	push	ds	;@72092
	mov	ax, 87F8h	;@72093
	push	ax	;@72096
	xor	ax, ax	;@72097
	push	ax	;@72099
	db	9Ah, 2Ah, 0, 0E0h, 3	; lcall 0x3e0, 0x2a	;@7209A
	push	ds	;@7209F
	mov	ax, 8800h	;@720A0
	push	ax	;@720A3
	xor	ax, ax	;@720A4
	push	ax	;@720A6
	db	9Ah, 2Ah, 0, 0E0h, 3	; lcall 0x3e0, 0x2a	;@720A7
	mov	byte ptr ds:[8748h], 0	;@720AC
	pop	bp	;@720B1
	dec	bp	;@720B2
	ret	;@720B3
FIND_MATCHING_ENDIF:	inc	bp	;@720B4
	push	bp	;@720B5
	mov	bp, sp	;@720B6
	push	si	;@720B8
	push	di	;@720B9
	mov	si, word ptr [bp+4]	;@720BA
	mov	di, 1	;@720BD
@@1:	mov	es, word ptr ds:[8740h]	;@720C0
	mov	bx, word ptr es:[si+6]	;@720C4
	sub	bx, 3	;@720C8
	cmp	bx, 3	;@720CB
	ja	@@2	;@720CE
	shl	bx, 1	;@720D0
	jmp	word ptr cs:[bx+1687h]	;@720D2
	inc	di	;@720D7
	jmp	short @@2	;@720D8
	dec	di	;@720DA
	jne	@@2	;@720DB
	jmp	short @@3	;@720DD
@@2:	mov	es, word ptr ds:[8740h]	;@720DF
	cmp	word ptr es:[si], 0	;@720E3
	je	@@3	;@720E7
	mov	si, word ptr es:[si]	;@720E9
	jmp	@@1	;@720EC
@@3:	mov	ax, si	;@720EE
	pop	di	;@720F0
	pop	si	;@720F1
	pop	bp	;@720F2
	dec	bp	;@720F3
	ret	2	;@720F4
	db	67h, 16h, 67h, 16h, 67h, 16h, 6Ah, 16h	;@720F7
FIND_BALANCED_BLOCK_END:	inc	bp	;@720FF
	push	bp	;@72100
	mov	bp, sp	;@72101
	push	si	;@72103
	push	di	;@72104
	mov	si, word ptr [bp+6]	;@72105
	jmp	short @@9	;@72108
@@1:	mov	es, word ptr ds:[8740h]	;@7210A
	mov	bx, word ptr es:[si+6]	;@7210E
	sub	bx, 3	;@72112
	cmp	bx, 5	;@72115
	ja	@@8	;@72118
	shl	bx, 1	;@7211A
	jmp	word ptr cs:[bx+1721h]	;@7211C
	mov	es, word ptr ds:[8740h]	;@72121
	push	word ptr es:[si]	;@72125
	mov	ax, 1	;@72128
	push	ax	;@7212B
	call	FIND_BALANCED_BLOCK_END	;@7212C
	mov	di, ax	;@7212F
	or	di, di	;@72131
	je	@@3	;@72133
	mov	es, word ptr ds:[8740h]	;@72135
	cmp	word ptr es:[di+6], 8	;@72139
	jne	@@3	;@7213E
@@2:	mov	si, di	;@72140
	jmp	short @@8	;@72142
@@3:	cmp	word ptr [bp+4], 0	;@72144
	je	@@5	;@72148
@@4:	xor	ax, ax	;@7214A
	jmp	short @@11	;@7214C
@@5:	jmp	short @@10	;@7214E
	jmp	short @@10	;@72150
	mov	es, word ptr ds:[8740h]	;@72152
	push	word ptr es:[si]	;@72156
	mov	ax, 1	;@72159
	push	ax	;@7215C
	call	FIND_BALANCED_BLOCK_END	;@7215D
	mov	di, ax	;@72160
	or	di, di	;@72162
	je	@@6	;@72164
	mov	es, word ptr ds:[8740h]	;@72166
	cmp	word ptr es:[di+6], 6	;@7216A
	jne	@@6	;@7216F
	jmp	@@2	;@72171
@@6:	cmp	word ptr [bp+4], 0	;@72173
	je	@@7	;@72177
	jmp	@@4	;@72179
@@7:	jmp	short @@10	;@7217B
@@8:	mov	es, word ptr ds:[8740h]	;@7217D
	mov	si, word ptr es:[si]	;@72181
@@9:	or	si, si	;@72184
	jne	@@1	;@72186
@@10:	mov	ax, si	;@72188
@@11:	pop	di	;@7218A
	pop	si	;@7218B
	pop	bp	;@7218C
	dec	bp	;@7218D
	ret	4	;@7218E
	db	0E2h, 16h, 0E2h, 16h, 0E2h, 16h, 0E0h, 16h, 0B1h, 16h, 0E0h, 16h	;@72191
FIND_PREAMBLE_END:	inc	bp	;@7219D
	push	bp	;@7219E
	mov	bp, sp	;@7219F
	push	si	;@721A1
	push	di	;@721A2
	mov	si, word ptr [bp+4]	;@721A3
	push	si	;@721A6
	xor	ax, ax	;@721A7
	push	ax	;@721A9
	call	FIND_BALANCED_BLOCK_END	;@721AA
	mov	di, ax	;@721AD
	or	di, di	;@721AF
	je	@@1	;@721B1
	mov	es, word ptr ds:[8740h]	;@721B3
	mov	si, word ptr es:[di+2]	;@721B7
	jmp	short @@3	;@721BB
@@1:	mov	si, word ptr ds:[87F2h]	;@721BD
	jmp	short @@3	;@721C1
@@2:	mov	di, si	;@721C3
	mov	es, word ptr ds:[8740h]	;@721C5
	mov	si, word ptr es:[si+2]	;@721C9
@@3:	or	si, si	;@721CD
	je	@@4	;@721CF
	mov	es, word ptr ds:[8740h]	;@721D1
	cmp	word ptr es:[si+6], 2	;@721D5
	je	@@2	;@721DA
@@4:	mov	ax, di	;@721DC
	pop	di	;@721DE
	pop	si	;@721DF
	pop	bp	;@721E0
	dec	bp	;@721E1
	ret	2	;@721E2
REBUILD_DIRECTIVE_TEXT:	inc	bp	;@721E5
	push	bp	;@721E6
	mov	bp, sp	;@721E7
	dec	sp	;@721E9
	dec	sp	;@721EA
	push	si	;@721EB
	push	di	;@721EC
	mov	si, word ptr [bp+4]	;@721ED
	mov	ax, word ptr ds:[79EFh]	;@721F0
	mov	word ptr [bp-2], ax	;@721F3
	mov	es, word ptr ds:[8740h]	;@721F6
	mov	ax, word ptr es:[si+4]	;@721FA
	dec	ax	;@721FE
	mov	di, ax	;@721FF
	mov	word ptr ds:[79EFh], ax	;@72201
	mov	word ptr ds:[68DAh], ax	;@72204
	jmp	@@7	;@72207
@@1:	push	ds	;@7220A
	mov	ax, 69BAh	;@7220B
	push	ax	;@7220E
	push	ds	;@7220F
	mov	ax, 347Dh	;@72210
	push	ax	;@72213
	db	9Ah, 8, 0, 70h, 1	; lcall 0x170, 8	;@72214
	inc	di	;@72219
@@2:	mov	es, word ptr ds:[8740h]	;@7221A
	cmp	word ptr es:[si+4], di	;@7221E
	jg	@@1	;@72222
	mov	bx, word ptr es:[si+6]	;@72224
	cmp	bx, 8	;@72228
	jbe	@@3	;@7222B
	jmp	@@6	;@7222D
@@3:	shl	bx, 1	;@72230
	jmp	word ptr cs:[bx+18DBh]	;@72232
	push	ds	;@72237
	mov	ax, 69BAh	;@72238
	push	ax	;@7223B
	push	ds	;@7223C
	mov	ax, 34B6h	;@7223D
	push	ax	;@72240
	db	9Ah, 8, 0, 70h, 1	; lcall 0x170, 8	;@72241
	push	ds	;@72246
	mov	ax, 69BAh	;@72247
	push	ax	;@7224A
	push	word ptr ds:[8740h]	;@7224B
	mov	ax, si	;@7224F
	add	ax, 8	;@72251
	push	ax	;@72254
	db	9Ah, 8, 0, 70h, 1	; lcall 0x170, 8	;@72255
	push	ds	;@7225A
	mov	ax, 69BAh	;@7225B
	push	ax	;@7225E
	push	ds	;@7225F
	mov	ax, 34C1h	;@72260
	jmp	@@5	;@72263
	push	ds	;@72266
	mov	ax, 69BAh	;@72267
	push	ax	;@7226A
	push	ds	;@7226B
	mov	ax, 34C3h	;@7226C
	push	ax	;@7226F
	db	9Ah, 8, 0, 70h, 1	; lcall 0x170, 8	;@72270
	push	ds	;@72275
	mov	ax, 69BAh	;@72276
	push	ax	;@72279
	push	word ptr ds:[8740h]	;@7227A
	mov	ax, si	;@7227E
	add	ax, 8	;@72280
	push	ax	;@72283
	db	9Ah, 8, 0, 70h, 1	; lcall 0x170, 8	;@72284
	push	ds	;@72289
	mov	ax, 69BAh	;@7228A
	push	ax	;@7228D
	push	ds	;@7228E
	mov	ax, 347Ah	;@7228F
	jmp	@@5	;@72292
	push	ds	;@72295
	mov	ax, 69BAh	;@72296
	push	ax	;@72299
	push	ds	;@7229A
	mov	ax, 34CEh	;@7229B
	jmp	short @@4	;@7229E
	push	ds	;@722A0
	mov	ax, 69BAh	;@722A1
	push	ax	;@722A4
	push	ds	;@722A5
	mov	ax, 34D7h	;@722A6
	jmp	short @@4	;@722A9
	push	ds	;@722AB
	mov	ax, 69BAh	;@722AC
	push	ax	;@722AF
	push	ds	;@722B0
	mov	ax, 34DCh	;@722B1
	jmp	short @@4	;@722B4
	push	ds	;@722B6
	mov	ax, 69BAh	;@722B7
	push	ax	;@722BA
	push	ds	;@722BB
	mov	ax, 34E4h	;@722BC
@@4:	push	ax	;@722BF
	db	9Ah, 8, 0, 70h, 1	; lcall 0x170, 8	;@722C0
	push	ds	;@722C5
	mov	ax, 69BAh	;@722C6
	push	ax	;@722C9
	push	word ptr ds:[8740h]	;@722CA
	mov	ax, si	;@722CE
	add	ax, 8	;@722D0
	jmp	short @@5	;@722D3
	push	ds	;@722D5
	mov	ax, 69BAh	;@722D6
	push	ax	;@722D9
	push	ds	;@722DA
	mov	ax, 34EDh	;@722DB
	jmp	short @@5	;@722DE
	push	ds	;@722E0
	mov	ax, 69BAh	;@722E1
	push	ax	;@722E4
	push	ds	;@722E5
	mov	ax, 3473h	;@722E6
	push	ax	;@722E9
	db	9Ah, 8, 0, 70h, 1	; lcall 0x170, 8	;@722EA
	push	ds	;@722EF
	mov	ax, 69BAh	;@722F0
	push	ax	;@722F3
	push	word ptr ds:[8740h]	;@722F4
	mov	ax, si	;@722F8
	add	ax, 8	;@722FA
	push	ax	;@722FD
	db	9Ah, 8, 0, 70h, 1	; lcall 0x170, 8	;@722FE
	push	ds	;@72303
	mov	ax, 69BAh	;@72304
	push	ax	;@72307
	push	ds	;@72308
	mov	ax, 34F5h	;@72309
	jmp	short @@5	;@7230C
	push	ds	;@7230E
	mov	ax, 69BAh	;@7230F
	push	ax	;@72312
	push	ds	;@72313
	mov	ax, 34F9h	;@72314
@@5:	push	ax	;@72317
	db	9Ah, 8, 0, 70h, 1	; lcall 0x170, 8	;@72318
@@6:	mov	es, word ptr ds:[8740h]	;@7231D
	mov	si, word ptr es:[si]	;@72321
@@7:	or	si, si	;@72324
	je	@@8	;@72326
	jmp	@@2	;@72328
@@8:	jmp	short @@10	;@7232B
@@9:	push	ds	;@7232D
	mov	ax, 69BAh	;@7232E
	push	ax	;@72331
	push	ds	;@72332
	mov	ax, 347Dh	;@72333
	push	ax	;@72336
	db	9Ah, 8, 0, 70h, 1	; lcall 0x170, 8	;@72337
	inc	di	;@7233C
@@10:	cmp	di, word ptr [bp-2]	;@7233D
	jl	@@9	;@72340
	pop	di	;@72342
	pop	si	;@72343
	mov	sp, bp	;@72344
	pop	bp	;@72346
	dec	bp	;@72347
	ret	2	;@72348
	db	0C7h, 17h, 0F6h, 17h, 25h, 18h, 30h, 18h, 3Bh, 18h, 46h, 18h, 65h	;@7234B
	db	18h, 70h, 18h, 9Eh, 18h
	push	bp	;@7235D
	mov	bp, sp	;@7235E
	push	si	;@72360
	push	ds	;@72361
	mov	ax, 8800h	;@72362
	push	ax	;@72365
	push	word ptr [bp+0Ah]	;@72366
	push	word ptr [bp+8]	;@72369
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@7236C
	inc	ax	;@72371
	inc	ax	;@72372
	push	ax	;@72373
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@72374
	mov	si, ax	;@72379
	mov	es, word ptr ds:[8800h]	;@7237B
	mov	al, byte ptr [bp+6]	;@7237F
	mov	byte ptr es:[si], al	;@72382
	inc	si	;@72385
	push	word ptr ds:[8800h]	;@72386
	push	si	;@7238A
	push	word ptr [bp+0Ah]	;@7238B
	push	word ptr [bp+8]	;@7238E
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@72391
	pop	si	;@72396
	pop	bp	;@72397
	retf	6	;@72398
	push	bp	;@7239B
	mov	bp, sp	;@7239C
	mov	byte ptr ds:[8748h], 1	;@7239E
	pop	bp	;@723A3
	retf	;@723A4
	push	bp	;@723A5
	mov	bp, sp	;@723A6
	push	si	;@723A8
	push	ds	;@723A9
	mov	ax, 8800h	;@723AA
	push	ax	;@723AD
	push	word ptr [bp+8]	;@723AE
	push	word ptr [bp+6]	;@723B1
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@723B4
	inc	ax	;@723B9
	inc	ax	;@723BA
	push	ax	;@723BB
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@723BC
	mov	si, ax	;@723C1
	mov	es, word ptr ds:[8800h]	;@723C3
	mov	byte ptr es:[si], 3Dh	;@723C7
	inc	si	;@723CB
	push	word ptr ds:[8800h]	;@723CC
	push	si	;@723D0
	push	word ptr [bp+8]	;@723D1
	push	word ptr [bp+6]	;@723D4
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@723D7
	pop	si	;@723DC
	pop	bp	;@723DD
	retf	4	;@723DE
PUSH_LANGUAGE_LINKAGE:	inc	bp	;@723E1
	push	bp	;@723E2
	mov	bp, sp	;@723E3
	push	si	;@723E5
	push	ds	;@723E6
	mov	ax, 64D0h	;@723E7
	push	ax	;@723EA
	mov	ax, 4	;@723EB
	push	ax	;@723EE
	db	9Ah, 25h, 0, 0E0h, 3	; lcall 0x3e0, 0x25	;@723EF
	mov	si, ax	;@723F4
	mov	es, word ptr ds:[64D0h]	;@723F6
	mov	ax, word ptr ds:[669Ah]	;@723FA
	mov	word ptr es:[si], ax	;@723FD
	mov	ax, word ptr ds:[65DAh]	;@72400
	mov	word ptr es:[si+2], ax	;@72403
	mov	word ptr ds:[65DAh], si	;@72407
	push	word ptr [bp+6]	;@7240B
	push	word ptr [bp+4]	;@7240E
	push	ds	;@72411
	mov	ax, 34FBh	;@72412
	push	ax	;@72415
	db	9Ah, 9, 0, 10h, 1	; lcall 0x110, 9	;@72416
	or	ax, ax	;@7241B
	jne	@@1	;@7241D
	mov	word ptr ds:[669Ah], 1	;@7241F
	jmp	short @@3	;@72425
@@1:	push	word ptr [bp+6]	;@72427
	push	word ptr [bp+4]	;@7242A
	push	ds	;@7242D
	mov	ax, 34FFh	;@7242E
	push	ax	;@72431
	db	9Ah, 9, 0, 10h, 1	; lcall 0x110, 9	;@72432
	or	ax, ax	;@72437
	jne	@@2	;@72439
	mov	word ptr ds:[669Ah], 2	;@7243B
	jmp	short @@3	;@72441
@@2:	mov	word ptr ds:[669Ah], 0	;@72443
	mov	ax, 80h	;@72449
	push	ax	;@7244C
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@7244D
@@3:	pop	si	;@72452
	pop	bp	;@72453
	dec	bp	;@72454
	ret	4	;@72455
POP_LANGUAGE_LINKAGE:	inc	bp	;@72458
	push	bp	;@72459
	mov	bp, sp	;@7245A
	push	si	;@7245C
	cmp	word ptr ds:[65DAh], 0	;@7245D
	jne	@@1	;@72462
	mov	ax, 0B5h	;@72464
	push	ax	;@72467
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@72468
	jmp	short @@2	;@7246D
@@1:	mov	si, word ptr ds:[65DAh]	;@7246F
	mov	es, word ptr ds:[64D0h]	;@72473
	mov	ax, word ptr es:[si+2]	;@72477
	mov	word ptr ds:[65DAh], ax	;@7247B
	mov	ax, word ptr es:[si]	;@7247E
	mov	word ptr ds:[669Ah], ax	;@72481
	push	ds	;@72484
	mov	ax, 64D0h	;@72485
	push	ax	;@72488
	push	si	;@72489
	db	9Ah, 34h, 0, 0E0h, 3	; lcall 0x3e0, 0x34	;@7248A
@@2:	pop	si	;@7248F
	pop	bp	;@72490
	dec	bp	;@72491
	ret	;@72492
@@3:	push	bp	;@72493
	mov	bp, sp	;@72494
	sub	sp, 100h	;@72496
	push	si	;@7249A
	push	di	;@7249B
	mov	si, word ptr ds:[87F0h]	;@7249C
	jmp	@@19	;@724A0
@@4:	push	ss	;@724A3
	lea	ax, [bp-100h]	;@724A4
	push	ax	;@724A8
	push	word ptr ds:[8740h]	;@724A9
	mov	ax, si	;@724AD
	add	ax, 8	;@724AF
	push	ax	;@724B2
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@724B3
	mov	es, word ptr ds:[8740h]	;@724B8
	mov	ax, word ptr es:[si+4]	;@724BC
	mov	word ptr ds:[68DAh], ax	;@724C0
	mov	bx, word ptr es:[si+6]	;@724C3
	cmp	bx, 8	;@724C7
	jbe	@@5	;@724CA
	jmp	@@18	;@724CC
@@5:	shl	bx, 1	;@724CF
	jmp	word ptr cs:[bx+1CE8h]	;@724D1
	mov	es, word ptr ds:[8740h]	;@724D6
	cmp	word ptr es:[si+6], 1	;@724DA
	je	@@6	;@724DF
	cmp	byte ptr [bp-0FFh], 3Ah	;@724E1
	je	@@6	;@724E6
	cmp	byte ptr [bp-100h], 2Fh	;@724E8
	je	@@6	;@724ED
	cmp	byte ptr [bp-100h], 5Ch	;@724EF
	je	@@6	;@724F4
	les	bx, dword ptr ds:[1776h]	;@724F6
	cmp	byte ptr es:[bx], 0	;@724FA
	jne	@@8	;@724FE
@@6:	push	ss	;@72500
	lea	ax, [bp-100h]	;@72501
	push	ax	;@72505
	db	9Ah, 43h, 0, 58h, 3	; lcall 0x358, 0x43	;@72506
	or	ax, ax	;@7250B
	je	@@8	;@7250D
@@7:	db	9Ah, 43h, 0, 38h, 3	; lcall 0x338, 0x43	;@7250F
	mov	es, word ptr ds:[8740h]	;@72514
	mov	ax, word ptr es:[si]	;@72518
	mov	word ptr ds:[87F0h], ax	;@7251B
	jmp	@@28	;@7251E
@@8:	push	ss	;@72521
	lea	ax, [bp-100h]	;@72522
	push	ax	;@72526
	db	9Ah, 48h, 0, 38h, 3	; lcall 0x338, 0x48	;@72527
	or	ax, ax	;@7252C
	jne	@@9	;@7252E
	push	ss	;@72530
	lea	ax, [bp-100h]	;@72531
	push	ax	;@72535
	mov	ax, 39h	;@72536
	push	ax	;@72539
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@7253A
	add	sp, 6	;@7253F
	jmp	@@7	;@72542
@@9:	jmp	@@7	;@72544
	push	ss	;@72546
	lea	ax, [bp-100h]	;@72547
	push	ax	;@7254B
	push	ds	;@7254C
	mov	ax, 34CFh	;@7254D
	push	ax	;@72550
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@72551
	push	ss	;@72556
	lea	ax, [bp-100h]	;@72557
	push	ax	;@7255B
	push	word ptr ds:[8740h]	;@7255C
	mov	ax, si	;@72560
	add	ax, 8	;@72562
	push	ax	;@72565
	db	9Ah, 8, 0, 70h, 1	; lcall 0x170, 8	;@72566
	push	ss	;@7256B
	lea	ax, [bp-100h]	;@7256C
	push	ax	;@72570
	push	ds	;@72571
	mov	ax, 3446h	;@72572
	push	ax	;@72575
	db	9Ah, 8, 0, 70h, 1	; lcall 0x170, 8	;@72576
	push	ss	;@7257B
	lea	ax, [bp-100h]	;@7257C
	push	ax	;@72580
	db	9Ah, 57h, 0, 58h, 3	; lcall 0x358, 0x57	;@72581
	mov	ax, 20h	;@72586
	push	ax	;@72589
	db	9Ah, 39h, 0, 48h, 3	; lcall 0x348, 0x39	;@7258A
	mov	ax, word ptr ds:[84AEh]	;@7258F
	cmp	ax, word ptr ds:[84A8h]	;@72592
	jb	@@10	;@72596
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@72598
	jmp	short @@11	;@7259D
@@10:	mov	bx, word ptr ds:[8498h]	;@7259F
	mov	es, word ptr [bx]	;@725A3
	mov	bx, word ptr ds:[84AEh]	;@725A5
	inc	word ptr ds:[84AEh]	;@725A9
	mov	al, byte ptr es:[bx]	;@725AD
@@11:	mov	ah, 0	;@725B0
	mov	bx, ax	;@725B2
	cmp	byte ptr [bx+2121h], 0ECh	;@725B4
	jne	@@13	;@725B9
	mov	ax, word ptr ds:[84AEh]	;@725BB
	cmp	ax, word ptr ds:[84A8h]	;@725BE
	jb	@@12	;@725C2
	jmp	short @@16	;@725C4
@@12:	mov	bx, word ptr ds:[8498h]	;@725C6
	mov	es, word ptr [bx]	;@725CA
	mov	bx, word ptr ds:[84AEh]	;@725CC
	inc	word ptr ds:[84AEh]	;@725D0
	mov	al, byte ptr es:[bx]	;@725D4
@@13:	dec	word ptr ds:[84AEh]	;@725D7
	jmp	@@18	;@725DB
	push	ss	;@725DE
	lea	ax, [bp-100h]	;@725DF
	push	ax	;@725E3
	push	ds	;@725E4
	mov	ax, 3446h	;@725E5
	push	ax	;@725E8
	db	9Ah, 8, 0, 70h, 1	; lcall 0x170, 8	;@725E9
	push	ss	;@725EE
	lea	ax, [bp-100h]	;@725EF
	push	ax	;@725F3
	db	9Ah, 57h, 0, 58h, 3	; lcall 0x358, 0x57	;@725F4
	call	dword ptr ds:[8308h]	;@725F9
	or	ax, ax	;@725FD
	je	@@14	;@725FF
	mov	ax, word ptr ds:[8485h]	;@72601
	or	ax, word ptr ds:[8487h]	;@72604
	jne	@@15	;@72608
@@14:	mov	es, word ptr ds:[8740h]	;@7260A
	push	word ptr es:[si]	;@7260E
	call	FIND_MATCHING_ENDIF	;@72611
	mov	si, ax	;@72614
@@15:	mov	ax, word ptr ds:[84AEh]	;@72616
	cmp	ax, word ptr ds:[84A8h]	;@72619
	jb	@@17	;@7261D
@@16:	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@7261F
	jmp	@@13	;@72624
@@17:	jmp	@@12	;@72626
	db	0EBh, 0ADh	;@72628
	push	ss	;@7262A
	lea	ax, [bp-100h]	;@7262B
	push	ax	;@7262F
	db	9Ah, 20h, 0, 60h, 3	; lcall 0x360, 0x20	;@72630
	or	ax, ax	;@72635
	jne	@@18	;@72637
	mov	es, word ptr ds:[8740h]	;@72639
	push	word ptr es:[si]	;@7263D
	call	FIND_MATCHING_ENDIF	;@72640
	mov	si, ax	;@72643
	jmp	short @@18	;@72645
	push	ss	;@72647
	lea	ax, [bp-100h]	;@72648
	push	ax	;@7264C
	db	9Ah, 20h, 0, 60h, 3	; lcall 0x360, 0x20	;@7264D
	or	ax, ax	;@72652
	je	@@18	;@72654
	mov	es, word ptr ds:[8740h]	;@72656
	push	word ptr es:[si]	;@7265A
	call	FIND_MATCHING_ENDIF	;@7265D
	mov	si, ax	;@72660
	jmp	short @@18	;@72662
	push	ss	;@72664
	lea	ax, [bp-100h]	;@72665
	push	ax	;@72669
	call	PUSH_LANGUAGE_LINKAGE	;@7266A
	jmp	short @@18	;@7266D
	call	POP_LANGUAGE_LINKAGE	;@7266F
@@18:	mov	es, word ptr ds:[8740h]	;@72672
	mov	si, word ptr es:[si]	;@72676
@@19:	or	si, si	;@72679
	je	@@20	;@7267B
	jmp	@@4	;@7267D
@@20:	mov	word ptr ds:[87F0h], 0	;@72680
	cmp	byte ptr ds:[87F4h], 0	;@72686
	je	@@23	;@7268B
	mov	byte ptr ds:[87F4h], 0	;@7268D
	call	dword ptr ds:[831Ch]	;@72692
	cmp	word ptr ds:[8860h], 0	;@72696
	jne	@@21	;@7269B
	db	9Ah, 57h, 0, 88h, 4	; lcall 0x488, 0x57	;@7269D
	or	ax, ax	;@726A2
	jne	@@21	;@726A4
	cmp	word ptr ds:[65DAh], 0	;@726A6
	je	@@22	;@726AB
@@21:	call	INVALIDATE_PCH_ENTRY	;@726AD
	jmp	short @@23	;@726B0
@@22:	call	WRITE_PCH_ENTRY	;@726B2
@@23:	mov	byte ptr ds:[8808h], 0	;@726B5
	cmp	word ptr ds:[87EEh], 0	;@726BA
	jl	@@24	;@726BF
	push	word ptr ds:[87EEh]	;@726C1
	db	9Ah, 6, 0, 0B0h, 0	; lcall 0xb0, 6	;@726C5
	mov	word ptr ds:[87EEh], 0FFFFh	;@726CA
@@24:	mov	byte ptr ds:[69BAh], 0	;@726D0
	cmp	word ptr ds:[87CEh], 0	;@726D5
	je	@@25	;@726DA
	push	word ptr ds:[87CEh]	;@726DC
	call	REBUILD_DIRECTIVE_TEXT	;@726E0
	mov	word ptr ds:[87CEh], 0	;@726E3
@@25:	cmp	byte ptr ds:[874Ch], 0	;@726E9
	je	@@27	;@726EE
	cmp	byte ptr ds:[69BAh], 0	;@726F0
	jne	@@26	;@726F5
	push	ds	;@726F7
	mov	ax, 69BAh	;@726F8
	push	ax	;@726FB
	push	ds	;@726FC
	mov	ax, 347Dh	;@726FD
	push	ax	;@72700
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@72701
	dec	word ptr ds:[79EFh]	;@72706
@@26:	push	ds	;@7270A
	mov	ax, 69BAh	;@7270B
	push	ax	;@7270E
	push	ds	;@7270F
	mov	ax, 874Ch	;@72710
	push	ax	;@72713
	db	9Ah, 8, 0, 70h, 1	; lcall 0x170, 8	;@72714
	mov	byte ptr ds:[874Ch], 0	;@72719
@@27:	call	RESET_PCH_STATE	;@7271E
	push	ds	;@72721
	mov	ax, 8740h	;@72722
	push	ax	;@72725
	push	ds	;@72726
	mov	ax, 69BAh	;@72727
	push	ax	;@7272A
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@7272B
	inc	ax	;@72730
	push	ax	;@72731
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@72732
	mov	di, ax	;@72737
	push	word ptr ds:[8740h]	;@72739
	push	di	;@7273D
	push	ds	;@7273E
	mov	ax, 69BAh	;@7273F
	push	ax	;@72742
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@72743
	mov	ax, 8740h	;@72748
	push	ax	;@7274B
	push	di	;@7274C
	db	9Ah, 4Dh, 0, 58h, 3	; lcall 0x358, 0x4d	;@7274D
@@28:	pop	di	;@72752
	pop	si	;@72753
	mov	sp, bp	;@72754
	pop	bp	;@72756
	retf	;@72757
	db	66h, 1Ah, 66h, 1Ah, 0D6h, 1Ah, 6Eh, 1Bh, 0BAh, 1Bh, 0D7h, 1Bh	;@72758
	db	2, 1Ch, 0F4h, 1Bh, 0FFh, 1Bh
	push	bp	;@7276A
	mov	bp, sp	;@7276B
	xor	ax, ax	;@7276D
	mov	word ptr ds:[87DAh], ax	;@7276F
	mov	word ptr ds:[87F2h], ax	;@72772
	mov	word ptr ds:[87F6h], ax	;@72775
	mov	word ptr ds:[87CEh], ax	;@72778
	mov	word ptr ds:[87F0h], ax	;@7277B
	mov	byte ptr ds:[874Ch], 0	;@7277E
	mov	byte ptr ds:[87F4h], 0	;@72783
	mov	byte ptr ds:[8808h], 0	;@72788
	mov	word ptr ds:[87EEh], 0FFFFh	;@7278D
	mov	ax, 2	;@72793
	mov	word ptr ds:[8742h], ax	;@72796
	mov	word ptr ds:[8744h], ax	;@72799
	mov	word ptr ds:[8746h], 0	;@7279C
	push	ds	;@727A2
	mov	ax, 8740h	;@727A3
	push	ax	;@727A6
	mov	ax, 2	;@727A7
	push	ax	;@727AA
	db	9Ah, 7Bh, 1Dh, 10h, 0	; lcall 0x10, 0x1d7b	;@727AB
	mov	ax, 2	;@727B0
	mov	word ptr ds:[87DEh], ax	;@727B3
	mov	word ptr ds:[87E0h], ax	;@727B6
	mov	word ptr ds:[87E2h], 0	;@727B9
	push	ds	;@727BF
	mov	ax, 87DCh	;@727C0
	push	ax	;@727C3
	mov	ax, 2	;@727C4
	push	ax	;@727C7
	db	9Ah, 7Bh, 1Dh, 10h, 0	; lcall 0x10, 0x1d7b	;@727C8
	xor	ax, ax	;@727CD
	mov	word ptr ds:[87D4h], ax	;@727CF
	mov	word ptr ds:[87D6h], ax	;@727D2
	mov	word ptr ds:[87D8h], 0	;@727D5
	push	ds	;@727DB
	mov	ax, 87D2h	;@727DC
	push	ax	;@727DF
	xor	ax, ax	;@727E0
	push	ax	;@727E2
	db	9Ah, 7Bh, 1Dh, 10h, 0	; lcall 0x10, 0x1d7b	;@727E3
	mov	ax, 2	;@727E8
	mov	word ptr ds:[87FAh], ax	;@727EB
	mov	word ptr ds:[87FCh], ax	;@727EE
	mov	word ptr ds:[87FEh], 0	;@727F1
	push	ds	;@727F7
	mov	ax, 87F8h	;@727F8
	push	ax	;@727FB
	mov	ax, 2	;@727FC
	push	ax	;@727FF
	db	9Ah, 7Bh, 1Dh, 10h, 0	; lcall 0x10, 0x1d7b	;@72800
	xor	ax, ax	;@72805
	mov	word ptr ds:[8802h], ax	;@72807
	mov	word ptr ds:[8804h], ax	;@7280A
	mov	word ptr ds:[8806h], 0	;@7280D
	push	ds	;@72813
	mov	ax, 8800h	;@72814
	push	ax	;@72817
	xor	ax, ax	;@72818
	push	ax	;@7281A
	db	9Ah, 7Bh, 1Dh, 10h, 0	; lcall 0x10, 0x1d7b	;@7281B
	xor	ax, ax	;@72820
	mov	word ptr ds:[874Ah], ax	;@72822
	mov	word ptr ds:[87CCh], ax	;@72825
	pop	bp	;@72828
	retf	;@72829
	push	bp	;@7282A
	mov	bp, sp	;@7282B
	cmp	byte ptr ds:[1785h], 0	;@7282D
	jne	@@29	;@72832
	jmp	@@35	;@72834
@@29:	mov	word ptr ds:[87D0h], 0	;@72837
@@30:	call	SCAN_PREAMBLE_DIRECTIVE	;@7283D
	or	ax, ax	;@72840
	jne	@@30	;@72842
	mov	ax, word ptr ds:[87F6h]	;@72844
	mov	word ptr ds:[87F0h], ax	;@72847
	push	word ptr ds:[87F6h]	;@7284A
	call	FIND_PREAMBLE_END	;@7284E
	mov	word ptr ds:[87CEh], ax	;@72851
	cmp	word ptr ds:[87CEh], 0	;@72854
	je	@@32	;@72859
	mov	bx, word ptr ds:[87CEh]	;@7285B
	mov	es, word ptr ds:[8740h]	;@7285F
	cmp	word ptr es:[bx+2], 0	;@72863
	je	@@31	;@72868
	mov	bx, word ptr es:[bx+2]	;@7286A
	mov	word ptr es:[bx], 0	;@7286E
	jmp	short @@32	;@72873
@@31:	mov	word ptr ds:[87F0h], 0	;@72875
@@32:	cmp	word ptr ds:[87F0h], 0	;@7287B
	je	@@34	;@72880
	call	SAVE_MACRO_SNAPSHOT	;@72882
	call	LOAD_PCH_FILE	;@72885
	or	ax, ax	;@72888
	jne	@@33	;@7288A
	call	NOTIFY_PCH_DEPENDENCIES	;@7288C
	push	word ptr ds:[87EEh]	;@7288F
	db	9Ah, 6, 0, 0B0h, 0	; lcall 0xb0, 6	;@72893
	mov	word ptr ds:[87EEh], 0FFFFh	;@72898
	mov	word ptr ds:[87F0h], 0	;@7289E
	push	word ptr ds:[87DAh]	;@728A4
	push	word ptr ds:[87CEh]	;@728A8
	call	APPEND_DIRECTIVE_LIST	;@728AC
	mov	word ptr ds:[87CEh], ax	;@728AF
	jmp	short @@34	;@728B2
@@33:	cmp	byte ptr ds:[1785h], 4	;@728B4
	je	@@34	;@728B9
	mov	byte ptr ds:[8808h], 1	;@728BB
	mov	byte ptr ds:[87F4h], 1	;@728C0
@@34:	mov	word ptr ds:[87FEh], 0	;@728C5
	mov	word ptr ds:[87FCh], 2	;@728CB
	push	cs	;@728D1
	call	@@3	;@728D2
	mov	word ptr ds:[847Ch], 82h	;@728D5
@@35:	pop	bp	;@728DB
	retf	;@728DC
O165	ends

G728DD	segment byte public 'CODE'
	db	0C6h, 3, 95h, 3, 8Dh, 3, 75h, 3, 63h, 3, 5Ch, 3, 32h, 2, 5Bh, 1	;@728DD
	db	8, 1, 0B6h, 0, 0ADh, 0, 6Fh, 0, 4Ch, 0, 45h, 0, 28h, 0, 1Fh, 0
	db	5Ch, 7, 14h, 6, 0CEh, 5, 0A1h, 5, 7Fh, 5, 2Eh, 5, 1Bh, 5, 0Ch
	db	5, 0A5h, 4, 0FBh, 0Bh, 0B3h, 0Bh, 9Dh, 0Bh, 68h, 0Bh, 59h, 0Bh
	db	3Ah, 0Bh, 15h, 0Bh, 0CAh, 0Ah, 0B6h, 0Ah, 96h, 0Ah, 7Bh, 0Ah, 59h
	db	0Ah, 2Bh, 0Ah, 0A6h, 9, 2Eh, 9, 0E5h, 8, 0DEh, 8, 3Ah, 8, 0Ch
	db	8, 0E1h, 0Fh, 0B7h, 0Fh, 0AEh, 0Fh, 7Dh, 0Fh, 6Eh, 0Fh, 5Bh, 0Fh
	db	4Fh, 0Fh, 3Bh, 0Fh, 33h, 0Fh, 1Ah, 0Fh, 13h, 0Fh, 0D4h, 0Eh, 0C6h
	db	0Eh, 0A0h, 0Eh, 7Bh, 0Eh, 6Ch, 0Eh, 5Ah, 0Eh, 40h, 0Eh, 37h, 0Eh
	db	25h, 0Eh, 16h, 0Eh, 8, 0Eh, 0C7h, 0Dh, 0B1h, 0Dh, 99h, 0Dh, 7Fh
	db	0Dh, 43h, 0Dh, 19h, 0Dh, 0F0h, 0Ch, 0DAh, 0Ch, 0C6h, 0Ch, 82h
	db	0Ch, 7Bh, 0Ch, 51h, 0Ch, 3Eh, 0Ch, 0Eh, 0Ch, 0F6h, 13h, 0C5h, 13h
	db	0B2h, 13h, 7Bh, 13h, 34h, 13h, 0FDh, 12h, 0EFh, 12h, 0D9h, 12h
	db	0FEh, 11h, 0F9h, 11h, 0C1h, 11h, 0B3h, 11h, 3Fh, 11h, 13h, 11h
	db	4, 11h, 0F5h, 10h, 0DCh, 10h, 0C2h, 10h, 0B9h, 10h, 0B4h, 10h
	db	0A1h, 10h, 61h, 10h, 53h, 10h, 0E8h, 17h, 0D4h, 17h, 0A7h, 17h
	db	3Ah, 16h, 2Dh, 16h, 20h, 16h, 13h, 16h, 6, 16h, 0ACh, 15h, 9Dh
	db	15h, 8Eh, 15h, 6Ah, 15h, 55h, 15h, 25h, 15h, 0EEh, 14h, 0B0h, 14h
	db	0A1h, 14h, 92h, 14h, 5Ch, 14h, 27h, 14h, 0E0h, 1Bh, 0C3h, 1Bh
	db	0B2h, 1Bh, 87h, 1Bh, 7Ch, 1Bh, 2Bh, 1Bh, 1Dh, 1Bh, 14h, 1Bh, 9
	db	1Bh, 0F9h, 1Ah, 0E4h, 1Ah, 0CDh, 1Ah, 0BAh, 1Ah, 0A2h, 1Ah, 99h
	db	1Ah, 46h, 1Ah, 1Dh, 1Ah, 0FBh, 19h, 0E0h, 19h, 0C5h, 19h, 0A9h
	db	19h, 82h, 19h, 6Ah, 19h, 4Fh, 19h, 47h, 19h, 24h, 19h, 7, 19h
	db	0FFh, 18h, 0CAh, 18h, 0ABh, 18h, 91h, 18h, 7Dh, 18h, 53h, 18h
	db	17h, 18h, 3, 18h, 26h, 1Eh, 0AEh, 1Dh, 93h, 1Dh, 76h, 1Dh, 5Bh
	db	1Dh, 3Eh, 1Dh, 0E0h, 1Ch, 0D6h, 1Ch, 0C5h, 1Ch, 0BEh, 1Ch, 0A7h
	db	1Ch, 94h, 1Ch, 58h, 1Ch, 30h, 1Ch, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0
G728DD	ends

O166	segment para public 'CODE'
	assume	cs:O166
STRIP_REFERENCE:	inc	bp	;@72A40
	push	bp	;@72A41
	mov	bp, sp	;@72A42
	push	si	;@72A44
	mov	si, word ptr [bp+4]	;@72A45
	mov	es, word ptr ds:[83A2h]	;@72A48
	mov	bx, word ptr es:[si+8]	;@72A4C
	mov	es, word ptr ds:[65B6h]	;@72A50
	mov	bx, word ptr es:[bx]	;@72A54
	test	byte ptr [bx+9EAh], 14h	;@72A57
	je	@@1	;@72A5C
	mov	es, word ptr ds:[83A2h]	;@72A5E
	mov	bx, word ptr es:[si+8]	;@72A62
	mov	es, word ptr ds:[65B6h]	;@72A66
	test	byte ptr es:[bx+2], 20h	;@72A6A
	je	@@1	;@72A6F
	mov	es, word ptr ds:[83A2h]	;@72A71
	mov	bx, word ptr es:[si+8]	;@72A75
	mov	es, word ptr ds:[65B6h]	;@72A79
	push	word ptr es:[bx+7]	;@72A7D
	mov	es, word ptr ds:[83A2h]	;@72A81
	mov	bx, word ptr es:[si+8]	;@72A85
	mov	es, word ptr ds:[65B6h]	;@72A89
	push	word ptr es:[bx]	;@72A8D
	mov	al, 0	;@72A90
	push	ax	;@72A92
	db	9Ah, 25h, 0, 10h, 2	; lcall 0x210, 0x25	;@72A93
	mov	es, word ptr ds:[83A2h]	;@72A98
	mov	word ptr es:[si+8], ax	;@72A9C
@@1:	mov	ax, si	;@72AA0
	pop	si	;@72AA2
	pop	bp	;@72AA3
	dec	bp	;@72AA4
	ret	2	;@72AA5
L72AA8:	push	bp	;@72AA8
	mov	bp, sp	;@72AA9
	push	si	;@72AAB
	push	di	;@72AAC
	mov	si, word ptr [bp+6]	;@72AAD
	mov	es, word ptr ds:[83A2h]	;@72AB0
	mov	bx, word ptr es:[si+8]	;@72AB4
	mov	es, word ptr ds:[65B6h]	;@72AB8
	mov	bx, word ptr es:[bx]	;@72ABC
	test	byte ptr [bx+9EAh], 14h	;@72ABF
	je	@@1	;@72AC4
	mov	es, word ptr ds:[83A2h]	;@72AC6
	mov	bx, word ptr es:[si+8]	;@72ACA
	mov	es, word ptr ds:[65B6h]	;@72ACE
	mov	al, byte ptr es:[bx+2]	;@72AD2
	mov	ah, 0	;@72AD6
	test	ax, 20h	;@72AD8
	jne	@@1	;@72ADB
	mov	es, word ptr ds:[83A2h]	;@72ADD
	mov	di, word ptr es:[si+8]	;@72AE1
	mov	es, word ptr ds:[65B6h]	;@72AE5
	push	word ptr es:[di+7]	;@72AE9
	push	word ptr es:[di]	;@72AED
	mov	al, 1	;@72AF0
	push	ax	;@72AF2
	db	9Ah, 25h, 0, 10h, 2	; lcall 0x210, 0x25	;@72AF3
	mov	es, word ptr ds:[83A2h]	;@72AF8
	mov	word ptr es:[si+8], ax	;@72AFC
	mov	es, word ptr ds:[65B6h]	;@72B00
	mov	al, byte ptr es:[di+0Dh]	;@72B04
	mov	es, word ptr ds:[83A2h]	;@72B08
	mov	bx, word ptr es:[si+8]	;@72B0C
	mov	es, word ptr ds:[65B6h]	;@72B10
	mov	byte ptr es:[bx+0Dh], al	;@72B14
	mov	ax, word ptr es:[di+9]	;@72B18
	mov	es, word ptr ds:[83A2h]	;@72B1C
	mov	bx, word ptr es:[si+8]	;@72B20
	mov	es, word ptr ds:[65B6h]	;@72B24
	mov	word ptr es:[bx+9], ax	;@72B28
@@1:	mov	ax, si	;@72B2C
	pop	di	;@72B2E
	pop	si	;@72B2F
	pop	bp	;@72B30
	retf	2	;@72B31
	push	bp	;@72B34
	mov	bp, sp	;@72B35
	dec	sp	;@72B37
	dec	sp	;@72B38
	push	si	;@72B39
	mov	si, word ptr [bp+6]	;@72B3A
	or	si, si	;@72B3D
	jne	@@2	;@72B3F
	jmp	@@6	;@72B41
@@2:	mov	es, word ptr ds:[83A2h]	;@72B44
	cmp	word ptr es:[si], 1	;@72B48
	jne	@@3	;@72B4C
	mov	bx, word ptr es:[si+0Ah]	;@72B4E
	mov	es, word ptr ds:[662Ch]	;@72B52
	mov	al, byte ptr es:[bx+7]	;@72B56
	mov	ah, 0	;@72B5A
	sar	ax, 1	;@72B5C
	sar	ax, 1	;@72B5E
	sar	ax, 1	;@72B60
	cmp	ax, 0Eh	;@72B62
	jne	@@3	;@72B65
	mov	ax, 54h	;@72B67
	push	ax	;@72B6A
	push	si	;@72B6B
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@72B6C
	jmp	@@7	;@72B71
@@3:	mov	es, word ptr ds:[83A2h]	;@72B74
	mov	bx, word ptr es:[si+8]	;@72B78
	mov	es, word ptr ds:[65B6h]	;@72B7C
	mov	bx, word ptr es:[bx]	;@72B80
	test	byte ptr [bx+9EAh], 14h	;@72B83
	je	@@6	;@72B88
	mov	es, word ptr ds:[83A2h]	;@72B8A
	mov	bx, word ptr es:[si+8]	;@72B8E
	mov	es, word ptr ds:[65B6h]	;@72B92
	test	byte ptr es:[bx+2], 20h	;@72B96
	je	@@6	;@72B9B
	mov	es, word ptr ds:[83A2h]	;@72B9D
	mov	bx, word ptr es:[si+8]	;@72BA1
	mov	es, word ptr ds:[65B6h]	;@72BA5
	mov	bx, word ptr es:[bx]	;@72BA9
	test	byte ptr [bx+9EAh], 14h	;@72BAC
	je	@@4	;@72BB1
	mov	es, word ptr ds:[83A2h]	;@72BB3
	mov	bx, word ptr es:[si+8]	;@72BB7
	mov	es, word ptr ds:[65B6h]	;@72BBB
	mov	bx, word ptr es:[bx+7]	;@72BBF
	cmp	word ptr es:[bx], 12h	;@72BC3
	je	@@6	;@72BC7
@@4:	mov	es, word ptr ds:[83A2h]	;@72BC9
	cmp	word ptr es:[si], 32h	;@72BCD
	jne	@@5	;@72BD1
	mov	bx, word ptr es:[si+8]	;@72BD3
	mov	es, word ptr ds:[65B6h]	;@72BD7
	mov	ax, word ptr es:[bx+7]	;@72BDB
	mov	es, word ptr ds:[83A2h]	;@72BDF
	mov	bx, word ptr es:[si+0Ah]	;@72BE3
	cmp	ax, word ptr es:[bx+8]	;@72BE7
	jne	@@5	;@72BEB
	mov	ax, word ptr es:[si+0Ah]	;@72BED
	mov	word ptr [bp-2], ax	;@72BF1
	push	si	;@72BF4
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@72BF5
	mov	si, word ptr [bp-2]	;@72BFA
	jmp	short @@6	;@72BFD
@@5:	push	si	;@72BFF
	db	9Ah, 61h, 0, 0F8h, 1	; lcall 0x1f8, 0x61	;@72C00
	mov	si, ax	;@72C05
@@6:	mov	ax, si	;@72C07
@@7:	pop	si	;@72C09
	mov	sp, bp	;@72C0A
	pop	bp	;@72C0C
	retf	2	;@72C0D
MAKE_VBASE_POINTER_EXPR:	push	bp	;@72C10
	mov	bp, sp	;@72C11
	dec	sp	;@72C13
	dec	sp	;@72C14
	push	word ptr [bp+6]	;@72C15
	xor	ax, ax	;@72C18
	push	ax	;@72C1A
	mov	al, 0	;@72C1B
	push	ax	;@72C1D
	db	9Ah, 25h, 0, 10h, 2	; lcall 0x210, 0x25	;@72C1E
	push	ax	;@72C23
	xor	ax, ax	;@72C24
	push	ax	;@72C26
	mov	al, 0	;@72C27
	push	ax	;@72C29
	db	9Ah, 25h, 0, 10h, 2	; lcall 0x210, 0x25	;@72C2A
	mov	word ptr [bp-2], ax	;@72C2F
	mov	ax, 18h	;@72C32
	push	ax	;@72C35
	push	word ptr [bp-2]	;@72C36
	xor	ax, ax	;@72C39
	push	ax	;@72C3B
	db	9Ah, 84h, 0, 0D8h, 2	; lcall 0x2d8, 0x84	;@72C3C
	push	ax	;@72C41
	db	9Ah, 2Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x2f	;@72C42
	mov	sp, bp	;@72C47
	pop	bp	;@72C49
	retf	2	;@72C4A
BUILD_BASE_ADJUST_EXPR:	push	bp	;@72C4D
	mov	bp, sp	;@72C4E
	dec	sp	;@72C50
	dec	sp	;@72C51
	push	si	;@72C52
	push	di	;@72C53
	mov	si, word ptr [bp+0Ah]	;@72C54
	mov	di, word ptr [bp+6]	;@72C57
	push	word ptr ds:[6618h]	;@72C5A
	push	di	;@72C5E
	db	9Ah, 84h, 0, 0D8h, 2	; lcall 0x2d8, 0x84	;@72C5F
	mov	di, ax	;@72C64
	cmp	word ptr [bp+8], 0	;@72C66
	je	@@1	;@72C6A
	mov	ax, 16h	;@72C6C
	push	ax	;@72C6F
	push	di	;@72C70
	push	word ptr ds:[60E4h]	;@72C71
	mov	ax, word ptr [bp+8]	;@72C75
	cwd	;@72C78
	push	dx	;@72C79
	push	ax	;@72C7A
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@72C7B
	push	ax	;@72C80
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@72C81
	mov	di, ax	;@72C86
@@1:	or	si, si	;@72C88
	jne	@@2	;@72C8A
	mov	ax, di	;@72C8C
	jmp	short @@5	;@72C8E
@@2:	mov	word ptr [bp-2], si	;@72C90
	jmp	short @@4	;@72C93
@@3:	mov	es, word ptr ds:[83A2h]	;@72C95
	mov	si, word ptr es:[si+0Ah]	;@72C99
@@4:	mov	es, word ptr ds:[83A2h]	;@72C9D
	cmp	word ptr es:[si], 35h	;@72CA1
	jne	@@3	;@72CA5
	cmp	word ptr es:[si+0Ah], 0	;@72CA7
	jne	@@3	;@72CAC
	mov	word ptr es:[si+0Ah], di	;@72CAE
	mov	ax, word ptr [bp-2]	;@72CB2
@@5:	pop	di	;@72CB5
	pop	si	;@72CB6
	mov	sp, bp	;@72CB7
	pop	bp	;@72CB9
	retf	6	;@72CBA
ACCUMULATE_BASE_OFFSET:	push	bp	;@72CBD
	mov	bp, sp	;@72CBE
	push	si	;@72CC0
	push	di	;@72CC1
	mov	di, word ptr [bp+14h]	;@72CC2
	les	bx, dword ptr [bp+6]	;@72CC5
	mov	byte ptr es:[bx], 0	;@72CC8
	cmp	word ptr [bp+12h], di	;@72CCC
	jne	@@1	;@72CCF
	jmp	@@7	;@72CD1
@@1:	mov	bx, word ptr [bp+12h]	;@72CD4
	mov	es, word ptr ds:[65B6h]	;@72CD7
	mov	bx, word ptr es:[bx+5]	;@72CDB
	mov	es, word ptr ds:[615Ah]	;@72CDF
	mov	si, word ptr es:[bx+0Ch]	;@72CE3
	mov	es, word ptr ds:[6624h]	;@72CE7
	mov	word ptr es:[2], di	;@72CEB
	jmp	short @@3	;@72CF0
@@2:	push	di	;@72CF2
	mov	es, word ptr ds:[6624h]	;@72CF3
	push	word ptr es:[si+2]	;@72CF7
	push	word ptr [bp+10h]	;@72CFB
	push	word ptr [bp+0Eh]	;@72CFE
	push	word ptr [bp+0Ch]	;@72D01
	push	word ptr [bp+0Ah]	;@72D04
	push	word ptr [bp+8]	;@72D07
	push	word ptr [bp+6]	;@72D0A
	push	cs	;@72D0D
	call	ACCUMULATE_BASE_OFFSET	;@72D0E
	les	bx, dword ptr [bp+6]	;@72D11
	cmp	byte ptr es:[bx], 0	;@72D14
	jne	@@4	;@72D18
	mov	es, word ptr ds:[6624h]	;@72D1A
	mov	si, word ptr es:[si]	;@72D1E
@@3:	mov	es, word ptr ds:[6624h]	;@72D21
	mov	bx, word ptr es:[si+2]	;@72D25
	mov	es, word ptr ds:[65B6h]	;@72D29
	mov	ax, word ptr es:[bx+5]	;@72D2D
	cmp	ax, word ptr es:[di+5]	;@72D31
	jne	@@2	;@72D35
@@4:	or	si, si	;@72D37
	jne	@@5	;@72D39
	les	bx, dword ptr [bp+6]	;@72D3B
	mov	byte ptr es:[bx], 0	;@72D3E
	jmp	short @@8	;@72D42
@@5:	mov	es, word ptr ds:[6624h]	;@72D44
	cmp	byte ptr es:[si+7], 0	;@72D48
	je	@@6	;@72D4D
	les	bx, dword ptr [bp+0Ah]	;@72D4F
	push	word ptr es:[bx]	;@72D52
	les	bx, dword ptr [bp+0Eh]	;@72D55
	push	word ptr es:[bx]	;@72D58
	mov	es, word ptr ds:[6624h]	;@72D5B
	push	word ptr es:[si+2]	;@72D5F
	push	cs	;@72D63
	call	MAKE_VBASE_POINTER_EXPR	;@72D64
	push	ax	;@72D67
	push	cs	;@72D68
	call	BUILD_BASE_ADJUST_EXPR	;@72D69
	les	bx, dword ptr [bp+0Ah]	;@72D6C
	mov	word ptr es:[bx], ax	;@72D6F
	les	bx, dword ptr [bp+0Eh]	;@72D72
	mov	word ptr es:[bx], 0	;@72D75
@@6:	mov	es, word ptr ds:[6624h]	;@72D7A
	push	es	;@72D7E
	les	bx, dword ptr [bp+0Eh]	;@72D7F
	mov	ax, word ptr es:[bx]	;@72D82
	pop	es	;@72D85
	add	ax, word ptr es:[si+4]	;@72D86
	mov	es, word ptr [bp+10h]	;@72D8A
	mov	word ptr es:[bx], ax	;@72D8D
@@7:	les	bx, dword ptr [bp+6]	;@72D90
	mov	byte ptr es:[bx], 1	;@72D93
@@8:	pop	di	;@72D97
	pop	si	;@72D98
	pop	bp	;@72D99
	retf	10h	;@72D9A
	push	bp	;@72D9D
	mov	bp, sp	;@72D9E
	sub	sp, 0Ah	;@72DA0
	push	si	;@72DA3
	push	di	;@72DA4
	mov	si, word ptr [bp+0Ch]	;@72DA5
	mov	di, word ptr [bp+0Ah]	;@72DA8
	cmp	di, word ptr [bp+0Eh]	;@72DAB
	jne	@@9	;@72DAE
	jmp	@@18	;@72DB0
@@9:	cmp	byte ptr [bp+8], 0	;@72DB3
	je	@@10	;@72DB7
	mov	byte ptr [bp+6], 0	;@72DB9
@@10:	mov	word ptr [bp-2], 0	;@72DBD
	mov	word ptr [bp-4], 0	;@72DC2
	push	di	;@72DC7
	or	si, si	;@72DC8
	jne	@@11	;@72DCA
	mov	ax, word ptr [bp+0Eh]	;@72DCC
	jmp	short @@12	;@72DCF
@@11:	mov	ax, si	;@72DD1
@@12:	push	ax	;@72DD3
	push	ss	;@72DD4
	lea	ax, [bp-2]	;@72DD5
	push	ax	;@72DD8
	push	ss	;@72DD9
	lea	ax, [bp-4]	;@72DDA
	push	ax	;@72DDD
	push	ss	;@72DDE
	lea	ax, [bp-5]	;@72DDF
	push	ax	;@72DE2
	push	cs	;@72DE3
	call	ACCUMULATE_BASE_OFFSET	;@72DE4
	or	si, si	;@72DE7
	je	@@13	;@72DE9
	push	si	;@72DEB
	push	word ptr [bp+0Eh]	;@72DEC
	push	ss	;@72DEF
	lea	ax, [bp-2]	;@72DF0
	push	ax	;@72DF3
	push	ss	;@72DF4
	lea	ax, [bp-4]	;@72DF5
	push	ax	;@72DF8
	push	ss	;@72DF9
	lea	ax, [bp-5]	;@72DFA
	push	ax	;@72DFD
	push	cs	;@72DFE
	call	ACCUMULATE_BASE_OFFSET	;@72DFF
@@13:	cmp	word ptr [bp-2], 0	;@72E02
	jne	@@14	;@72E06
	cmp	word ptr [bp-4], 0	;@72E08
	jne	@@14	;@72E0C
	jmp	@@17	;@72E0E
@@14:	push	word ptr [bp+10h]	;@72E11
	call	STRIP_REFERENCE	;@72E14
	mov	word ptr [bp+10h], ax	;@72E17
	mov	word ptr [bp-0Ah], 0	;@72E1A
	cmp	byte ptr [bp+6], 0	;@72E1F
	je	@@15	;@72E23
	push	ss	;@72E25
	lea	ax, [bp+10h]	;@72E26
	push	ax	;@72E29
	push	ss	;@72E2A
	lea	ax, [bp-0Ah]	;@72E2B
	push	ax	;@72E2E
	db	9Ah, 61h, 0, 0D8h, 2	; lcall 0x2d8, 0x61	;@72E2F
@@15:	push	word ptr [bp-4]	;@72E34
	push	word ptr [bp-2]	;@72E37
	push	word ptr [bp+10h]	;@72E3A
	push	cs	;@72E3D
	call	BUILD_BASE_ADJUST_EXPR	;@72E3E
	mov	word ptr [bp-8], ax	;@72E41
	cmp	byte ptr [bp+6], 0	;@72E44
	je	@@16	;@72E48
	mov	ax, 20h	;@72E4A
	push	ax	;@72E4D
	push	word ptr [bp+10h]	;@72E4E
	db	9Ah, 66h, 0, 0D8h, 2	; lcall 0x2d8, 0x66	;@72E51
	push	ax	;@72E56
	push	word ptr [bp-8]	;@72E57
	push	word ptr ds:[6618h]	;@72E5A
	push	word ptr [bp+10h]	;@72E5E
	db	9Ah, 66h, 0, 0D8h, 2	; lcall 0x2d8, 0x66	;@72E61
	push	ax	;@72E66
	db	9Ah, 84h, 0, 0D8h, 2	; lcall 0x2d8, 0x84	;@72E67
	push	ax	;@72E6C
	db	9Ah, 39h, 0, 0D8h, 2	; lcall 0x2d8, 0x39	;@72E6D
	mov	word ptr [bp-8], ax	;@72E72
@@16:	push	word ptr [bp-0Ah]	;@72E75
	push	di	;@72E78
	xor	ax, ax	;@72E79
	push	ax	;@72E7B
	mov	al, 0	;@72E7C
	push	ax	;@72E7E
	db	9Ah, 25h, 0, 10h, 2	; lcall 0x210, 0x25	;@72E7F
	push	ax	;@72E84
	push	word ptr [bp-8]	;@72E85
	db	9Ah, 84h, 0, 0D8h, 2	; lcall 0x2d8, 0x84	;@72E88
	push	ax	;@72E8D
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@72E8E
	mov	word ptr [bp+10h], ax	;@72E93
	push	word ptr [bp+10h]	;@72E96
	xor	ax, ax	;@72E99
	push	ax	;@72E9B
	push	ax	;@72E9C
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@72E9D
	mov	word ptr [bp+10h], ax	;@72EA2
	cmp	byte ptr [bp+8], 0	;@72EA5
	je	@@18	;@72EA9
	push	word ptr [bp+10h]	;@72EAB
	push	cs	;@72EAE
	call	L72AA8	;@72EAF
	mov	word ptr [bp+10h], ax	;@72EB2
	jmp	short @@18	;@72EB5
@@17:	push	di	;@72EB7
	xor	ax, ax	;@72EB8
	push	ax	;@72EBA
	mov	al, byte ptr [bp+8]	;@72EBB
	push	ax	;@72EBE
	db	9Ah, 25h, 0, 10h, 2	; lcall 0x210, 0x25	;@72EBF
	push	ax	;@72EC4
	push	word ptr [bp+10h]	;@72EC5
	db	9Ah, 84h, 0, 0D8h, 2	; lcall 0x2d8, 0x84	;@72EC8
	push	ax	;@72ECD
	db	9Ah, 25h, 0, 0F8h, 1	; lcall 0x1f8, 0x25	;@72ECE
	mov	word ptr [bp+10h], ax	;@72ED3
@@18:	mov	ax, word ptr [bp+10h]	;@72ED6
	pop	di	;@72ED9
	pop	si	;@72EDA
	mov	sp, bp	;@72EDB
	pop	bp	;@72EDD
	retf	0Ch	;@72EDE
	push	bp	;@72EE1
	mov	bp, sp	;@72EE2
	sub	sp, 8	;@72EE4
	push	si	;@72EE7
	push	di	;@72EE8
	mov	si, word ptr [bp+8]	;@72EE9
	mov	word ptr [bp-2], 0	;@72EEC
	mov	word ptr [bp-4], 0	;@72EF1
	push	word ptr [bp+0Ah]	;@72EF6
	push	si	;@72EF9
	push	ss	;@72EFA
	lea	ax, [bp-2]	;@72EFB
	push	ax	;@72EFE
	push	ss	;@72EFF
	lea	ax, [bp-4]	;@72F00
	push	ax	;@72F03
	push	ss	;@72F04
	lea	ax, [bp-5]	;@72F05
	push	ax	;@72F08
	push	cs	;@72F09
	call	ACCUMULATE_BASE_OFFSET	;@72F0A
	cmp	word ptr [bp-2], 0	;@72F0D
	jne	@@19	;@72F11
	jmp	@@21	;@72F13
@@19:	push	word ptr [bp+0Ch]	;@72F16
	call	STRIP_REFERENCE	;@72F19
	mov	word ptr [bp+0Ch], ax	;@72F1C
	push	ss	;@72F1F
	lea	ax, [bp+0Ch]	;@72F20
	push	ax	;@72F23
	push	ss	;@72F24
	lea	ax, [bp-8]	;@72F25
	push	ax	;@72F28
	db	9Ah, 61h, 0, 0D8h, 2	; lcall 0x2d8, 0x61	;@72F29
	xor	ax, ax	;@72F2E
	push	ax	;@72F30
	mov	ax, word ptr [bp-2]	;@72F31
	neg	ax	;@72F34
	push	ax	;@72F36
	push	word ptr [bp+0Ch]	;@72F37
	push	cs	;@72F3A
	call	BUILD_BASE_ADJUST_EXPR	;@72F3B
	mov	di, ax	;@72F3E
	mov	al, byte ptr [bp+6]	;@72F40
	mov	ah, 0	;@72F43
	or	ax, ax	;@72F45
	jne	@@20	;@72F47
	mov	ax, 20h	;@72F49
	push	ax	;@72F4C
	push	word ptr [bp+0Ch]	;@72F4D
	db	9Ah, 66h, 0, 0D8h, 2	; lcall 0x2d8, 0x66	;@72F50
	push	ax	;@72F55
	push	di	;@72F56
	push	word ptr ds:[6618h]	;@72F57
	push	word ptr [bp+0Ch]	;@72F5B
	db	9Ah, 66h, 0, 0D8h, 2	; lcall 0x2d8, 0x66	;@72F5E
	push	ax	;@72F63
	db	9Ah, 84h, 0, 0D8h, 2	; lcall 0x2d8, 0x84	;@72F64
	push	ax	;@72F69
	db	9Ah, 39h, 0, 0D8h, 2	; lcall 0x2d8, 0x39	;@72F6A
	mov	di, ax	;@72F6F
@@20:	push	word ptr [bp-8]	;@72F71
	push	si	;@72F74
	xor	ax, ax	;@72F75
	push	ax	;@72F77
	mov	al, 0	;@72F78
	push	ax	;@72F7A
	db	9Ah, 25h, 0, 10h, 2	; lcall 0x210, 0x25	;@72F7B
	push	ax	;@72F80
	push	di	;@72F81
	db	9Ah, 84h, 0, 0D8h, 2	; lcall 0x2d8, 0x84	;@72F82
	push	ax	;@72F87
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@72F88
	mov	word ptr [bp+0Ch], ax	;@72F8D
	push	word ptr [bp+0Ch]	;@72F90
	xor	ax, ax	;@72F93
	push	ax	;@72F95
	push	ax	;@72F96
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@72F97
	mov	word ptr [bp+0Ch], ax	;@72F9C
	cmp	byte ptr [bp+6], 0	;@72F9F
	je	@@22	;@72FA3
	push	word ptr [bp+0Ch]	;@72FA5
	push	cs	;@72FA8
	call	L72AA8	;@72FA9
	mov	word ptr [bp+0Ch], ax	;@72FAC
	jmp	short @@22	;@72FAF
@@21:	push	si	;@72FB1
	xor	ax, ax	;@72FB2
	push	ax	;@72FB4
	mov	al, byte ptr [bp+6]	;@72FB5
	push	ax	;@72FB8
	db	9Ah, 25h, 0, 10h, 2	; lcall 0x210, 0x25	;@72FB9
	push	ax	;@72FBE
	push	word ptr [bp+0Ch]	;@72FBF
	db	9Ah, 84h, 0, 0D8h, 2	; lcall 0x2d8, 0x84	;@72FC2
	push	ax	;@72FC7
	db	9Ah, 25h, 0, 0F8h, 1	; lcall 0x1f8, 0x25	;@72FC8
	mov	word ptr [bp+0Ch], ax	;@72FCD
@@22:	mov	ax, word ptr [bp+0Ch]	;@72FD0
	pop	di	;@72FD3
	pop	si	;@72FD4
	mov	sp, bp	;@72FD5
	pop	bp	;@72FD7
	retf	8	;@72FD8
	push	bp	;@72FDB
	mov	bp, sp	;@72FDC
	sub	sp, 0Ah	;@72FDE
	push	si	;@72FE1
	push	di	;@72FE2
	mov	si, word ptr [bp+0Ch]	;@72FE3
	mov	word ptr [bp-4], 0	;@72FE6
	mov	word ptr [bp-6], 0	;@72FEB
	mov	byte ptr [bp-7], 0	;@72FF0
	mov	es, word ptr ds:[83A2h]	;@72FF4
	mov	ax, word ptr es:[si+8]	;@72FF8
	mov	word ptr [bp-2], ax	;@72FFC
	mov	di, si	;@72FFF
	mov	si, word ptr es:[di+0Ah]	;@73001
	push	di	;@73005
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@73006
	push	word ptr [bp+0Ah]	;@7300B
	push	word ptr [bp+8]	;@7300E
	mov	al, 0	;@73011
	push	ax	;@73013
	db	9Ah, 0A2h, 0, 38h, 2	; lcall 0x238, 0xa2	;@73014
	or	al, al	;@73019
	je	@@23	;@7301B
	push	word ptr [bp+0Ah]	;@7301D
	push	word ptr [bp+8]	;@73020
	push	ss	;@73023
	lea	ax, [bp-4]	;@73024
	push	ax	;@73027
	push	ss	;@73028
	lea	ax, [bp-6]	;@73029
	push	ax	;@7302C
	push	ss	;@7302D
	lea	ax, [bp-7]	;@7302E
	push	ax	;@73031
	push	cs	;@73032
	call	ACCUMULATE_BASE_OFFSET	;@73033
	jmp	short @@24	;@73036
@@23:	push	word ptr [bp+8]	;@73038
	push	word ptr [bp+0Ah]	;@7303B
	push	ss	;@7303E
	lea	ax, [bp-4]	;@7303F
	push	ax	;@73042
	push	ss	;@73043
	lea	ax, [bp-6]	;@73044
	push	ax	;@73047
	push	ss	;@73048
	lea	ax, [bp-7]	;@73049
	push	ax	;@7304C
	push	cs	;@7304D
	call	ACCUMULATE_BASE_OFFSET	;@7304E
	mov	ax, word ptr [bp-4]	;@73051
	neg	ax	;@73054
	mov	word ptr [bp-4], ax	;@73056
@@24:	cmp	word ptr [bp-4], 0	;@73059
	jne	@@25	;@7305D
	jmp	@@29	;@7305F
@@25:	mov	es, word ptr ds:[83A2h]	;@73062
	cmp	word ptr es:[si], 48h	;@73066
	jne	@@26	;@7306A
	mov	ax, word ptr [bp-4]	;@7306C
	add	word ptr es:[si+0Ah], ax	;@7306F
	jmp	@@29	;@73073
@@26:	cmp	word ptr [bp+6], 0	;@73076
	je	@@27	;@7307A
	push	word ptr [bp+6]	;@7307C
	db	9Ah, 0ACh, 0, 0D8h, 2	; lcall 0x2d8, 0xac	;@7307F
	mov	ah, 0	;@73084
	or	ax, ax	;@73086
	jne	@@28	;@73088
@@27:	push	word ptr [bp-2]	;@7308A
	db	9Ah, 0C0h, 0, 0D8h, 2	; lcall 0x2d8, 0xc0	;@7308D
	push	ax	;@73092
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@73093
	push	ax	;@73098
	xor	ax, ax	;@73099
	push	ax	;@7309B
	push	ax	;@7309C
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@7309D
	mov	word ptr [bp+6], ax	;@730A2
@@28:	push	word ptr [bp+6]	;@730A5
	db	9Ah, 66h, 0, 0D8h, 2	; lcall 0x2d8, 0x66	;@730A8
	mov	di, ax	;@730AD
	mov	es, word ptr ds:[83A2h]	;@730AF
	mov	ax, word ptr es:[si+8]	;@730B3
	mov	word ptr es:[di+8], ax	;@730B7
	mov	ax, 0Bh	;@730BB
	push	ax	;@730BE
	push	di	;@730BF
	push	si	;@730C0
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@730C1
	mov	si, ax	;@730C6
	push	word ptr [bp+6]	;@730C8
	db	9Ah, 66h, 0, 0D8h, 2	; lcall 0x2d8, 0x66	;@730CB
	mov	di, ax	;@730D0
	mov	es, word ptr ds:[83A2h]	;@730D2
	mov	ax, word ptr ds:[6378h]	;@730D6
	mov	word ptr es:[di+8], ax	;@730D9
	mov	ax, 2Fh	;@730DD
	push	ax	;@730E0
	push	di	;@730E1
	push	word ptr ds:[64A4h]	;@730E2
	db	9Ah, 7Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x7f	;@730E6
	push	ax	;@730EB
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@730EC
	mov	di, ax	;@730F1
	mov	ax, 20h	;@730F3
	push	ax	;@730F6
	push	word ptr [bp+6]	;@730F7
	db	9Ah, 66h, 0, 0D8h, 2	; lcall 0x2d8, 0x66	;@730FA
	push	ax	;@730FF
	push	word ptr ds:[60E4h]	;@73100
	mov	ax, word ptr [bp-4]	;@73104
	cwd	;@73107
	push	dx	;@73108
	push	ax	;@73109
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@7310A
	push	ax	;@7310F
	push	word ptr ds:[60E4h]	;@73110
	xor	ax, ax	;@73114
	xor	dx, dx	;@73116
	push	ax	;@73118
	push	dx	;@73119
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@7311A
	push	ax	;@7311F
	db	9Ah, 39h, 0, 0D8h, 2	; lcall 0x2d8, 0x39	;@73120
	mov	word ptr [bp-0Ah], ax	;@73125
	mov	ax, 0Ch	;@73128
	push	ax	;@7312B
	push	di	;@7312C
	push	word ptr [bp-0Ah]	;@7312D
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@73130
	mov	di, ax	;@73135
	push	si	;@73137
	push	di	;@73138
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@73139
	mov	si, ax	;@7313E
	push	si	;@73140
	push	word ptr [bp+6]	;@73141
	db	9Ah, 66h, 0, 0D8h, 2	; lcall 0x2d8, 0x66	;@73144
	push	ax	;@73149
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@7314A
	push	ax	;@7314F
	xor	ax, ax	;@73150
	push	ax	;@73152
	push	ax	;@73153
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@73154
	mov	si, ax	;@73159
@@29:	mov	es, word ptr ds:[83A2h]	;@7315B
	mov	ax, word ptr [bp-2]	;@7315F
	mov	word ptr es:[si+8], ax	;@73162
	mov	ax, si	;@73166
	pop	di	;@73168
	pop	si	;@73169
	mov	sp, bp	;@7316A
	pop	bp	;@7316C
	retf	8	;@7316D
	push	bp	;@73170
	mov	bp, sp	;@73171
	sub	sp, 8	;@73173
	push	si	;@73176
	push	di	;@73177
	mov	si, word ptr [bp+0Ah]	;@73178
	mov	word ptr [bp-2], 0	;@7317B
	mov	word ptr [bp-4], 0	;@73180
	mov	byte ptr [bp-5], 0	;@73185
	mov	es, word ptr ds:[83A2h]	;@73189
	mov	di, word ptr es:[si+8]	;@7318D
	mov	word ptr [bp-8], si	;@73191
	mov	bx, word ptr [bp-8]	;@73194
	mov	si, word ptr es:[bx+0Ah]	;@73197
	push	word ptr [bp-8]	;@7319B
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@7319E
	push	word ptr [bp+8]	;@731A3
	push	word ptr [bp+6]	;@731A6
	mov	al, 0	;@731A9
	push	ax	;@731AB
	db	9Ah, 0A2h, 0, 38h, 2	; lcall 0x238, 0xa2	;@731AC
	or	al, al	;@731B1
	je	@@30	;@731B3
	push	word ptr [bp+8]	;@731B5
	push	word ptr [bp+6]	;@731B8
	push	ss	;@731BB
	lea	ax, [bp-2]	;@731BC
	push	ax	;@731BF
	push	ss	;@731C0
	lea	ax, [bp-4]	;@731C1
	push	ax	;@731C4
	push	ss	;@731C5
	lea	ax, [bp-5]	;@731C6
	push	ax	;@731C9
	push	cs	;@731CA
	call	ACCUMULATE_BASE_OFFSET	;@731CB
	jmp	short @@31	;@731CE
@@30:	push	word ptr [bp+6]	;@731D0
	push	word ptr [bp+8]	;@731D3
	push	ss	;@731D6
	lea	ax, [bp-2]	;@731D7
	push	ax	;@731DA
	push	ss	;@731DB
	lea	ax, [bp-4]	;@731DC
	push	ax	;@731DF
	push	ss	;@731E0
	lea	ax, [bp-5]	;@731E1
	push	ax	;@731E4
	push	cs	;@731E5
	call	ACCUMULATE_BASE_OFFSET	;@731E6
	mov	ax, word ptr [bp-2]	;@731E9
	neg	ax	;@731EC
	mov	word ptr [bp-2], ax	;@731EE
@@31:	cmp	word ptr [bp-2], 0	;@731F1
	jne	@@33	;@731F5
@@32:	mov	es, word ptr ds:[83A2h]	;@731F7
	mov	word ptr es:[si+8], di	;@731FB
	mov	ax, si	;@731FF
	jmp	short @@35	;@73201
@@33:	mov	es, word ptr ds:[83A2h]	;@73203
	cmp	word ptr es:[si], 2	;@73207
	jne	@@34	;@7320B
	mov	ax, word ptr [bp-2]	;@7320D
	cwd	;@73210
	add	word ptr es:[si+0Ah], ax	;@73211
	adc	word ptr es:[si+0Ch], dx	;@73215
	jmp	@@32	;@73219
@@34:	push	word ptr ds:[60E4h]	;@7321B
	push	si	;@7321F
	db	9Ah, 84h, 0, 0D8h, 2	; lcall 0x2d8, 0x84	;@73220
	mov	si, ax	;@73225
	mov	ax, 16h	;@73227
	push	ax	;@7322A
	push	si	;@7322B
	push	word ptr ds:[60E4h]	;@7322C
	mov	ax, word ptr [bp-2]	;@73230
	cwd	;@73233
	push	dx	;@73234
	push	ax	;@73235
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@73236
	push	ax	;@7323B
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@7323C
	mov	si, ax	;@73241
	push	di	;@73243
	push	si	;@73244
	db	9Ah, 84h, 0, 0D8h, 2	; lcall 0x2d8, 0x84	;@73245
	mov	si, ax	;@7324A
	push	si	;@7324C
	push	di	;@7324D
	xor	ax, ax	;@7324E
	push	ax	;@73250
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@73251
@@35:	pop	di	;@73256
	pop	si	;@73257
	mov	sp, bp	;@73258
	pop	bp	;@7325A
	retf	6	;@7325B
	push	bp	;@7325E
	mov	bp, sp	;@7325F
	sub	sp, 8	;@73261
	push	si	;@73264
	push	di	;@73265
	mov	word ptr [bp-2], 0	;@73266
	mov	word ptr [bp-4], 0	;@7326B
	mov	byte ptr [bp-5], 0	;@73270
	push	word ptr [bp+8]	;@73274
	push	word ptr [bp+6]	;@73277
	push	ss	;@7327A
	lea	ax, [bp-2]	;@7327B
	push	ax	;@7327E
	push	ss	;@7327F
	lea	ax, [bp-4]	;@73280
	push	ax	;@73283
	push	ss	;@73284
	lea	ax, [bp-5]	;@73285
	push	ax	;@73288
	push	cs	;@73289
	call	ACCUMULATE_BASE_OFFSET	;@7328A
	mov	al, byte ptr [bp-5]	;@7328D
	mov	ah, 0	;@73290
	or	ax, ax	;@73292
	jne	@@36	;@73294
	xor	ax, ax	;@73296
	jmp	short @@41	;@73298
@@36:	cmp	word ptr [bp-4], 0	;@7329A
	jne	@@37	;@7329E
	mov	ax, word ptr [bp-2]	;@732A0
	jmp	short @@41	;@732A3
@@37:	push	word ptr [bp-4]	;@732A5
	db	9Ah, 43h, 0, 0D8h, 2	; lcall 0x2d8, 0x43	;@732A8
	push	word ptr [bp+6]	;@732AD
	db	9Ah, 0CAh, 0, 38h, 2	; lcall 0x238, 0xca	;@732B0
	mov	si, ax	;@732B5
	mov	word ptr [bp-8], 0	;@732B7
	jmp	short @@40	;@732BC
@@38:	mov	es, word ptr ds:[6624h]	;@732BE
	mov	bx, word ptr es:[si+2]	;@732C2
	mov	es, word ptr ds:[65B6h]	;@732C6
	mov	ax, word ptr es:[bx+5]	;@732CA
	mov	bx, word ptr [bp+8]	;@732CE
	cmp	ax, word ptr es:[bx+5]	;@732D1
	jne	@@39	;@732D5
	mov	es, word ptr ds:[6624h]	;@732D7
	mov	ax, word ptr es:[si+4]	;@732DB
	mov	word ptr [bp-8], ax	;@732DF
@@39:	mov	di, si	;@732E2
	mov	es, word ptr ds:[6624h]	;@732E4
	mov	si, word ptr es:[si]	;@732E8
	push	di	;@732EB
	db	9Ah, 0DEh, 0, 38h, 2	; lcall 0x238, 0xde	;@732EC
@@40:	or	si, si	;@732F1
	jne	@@38	;@732F3
	mov	ax, word ptr [bp-8]	;@732F5
@@41:	pop	di	;@732F8
	pop	si	;@732F9
	mov	sp, bp	;@732FA
	pop	bp	;@732FC
	retf	4	;@732FD
	push	bp	;@73300
	mov	bp, sp	;@73301
	dec	sp	;@73303
	dec	sp	;@73304
	push	si	;@73305
	push	di	;@73306
	mov	si, word ptr [bp+6]	;@73307
	or	si, si	;@7330A
	je	@@43	;@7330C
	mov	es, word ptr ds:[83A2h]	;@7330E
	push	word ptr es:[si+8]	;@73312
	push	word ptr [bp+0Ah]	;@73316
	mov	ax, 1	;@73319
	push	ax	;@7331C
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@7331D
	mov	ah, 0	;@73322
	or	ax, ax	;@73324
	je	@@42	;@73326
	push	si	;@73328
	db	9Ah, 0ACh, 0, 0D8h, 2	; lcall 0x2d8, 0xac	;@73329
	mov	ah, 0	;@7332E
	or	ax, ax	;@73330
	jne	@@43	;@73332
@@42:	xor	si, si	;@73334
@@43:	or	si, si	;@73336
	jne	@@44	;@73338
	push	word ptr [bp+0Ah]	;@7333A
	db	9Ah, 0C0h, 0, 0D8h, 2	; lcall 0x2d8, 0xc0	;@7333D
	push	ax	;@73342
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@73343
	jmp	short @@45	;@73348
@@44:	push	si	;@7334A
	db	9Ah, 66h, 0, 0D8h, 2	; lcall 0x2d8, 0x66	;@7334B
@@45:	mov	word ptr [bp-2], ax	;@73350
	push	word ptr [bp-2]	;@73353
	db	9Ah, 66h, 0, 0D8h, 2	; lcall 0x2d8, 0x66	;@73356
	mov	di, ax	;@7335B
	or	si, si	;@7335D
	jne	@@46	;@7335F
	mov	ax, 1Dh	;@73361
	push	ax	;@73364
	push	di	;@73365
	db	9Ah, 2Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x2f	;@73366
	mov	di, ax	;@7336B
@@46:	push	word ptr [bp-2]	;@7336D
	push	word ptr [bp+0Ah]	;@73370
	push	word ptr [bp+8]	;@73373
	db	9Ah, 5Ch, 0, 38h, 2	; lcall 0x238, 0x5c	;@73376
	push	ax	;@7337B
	push	di	;@7337C
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@7337D
	mov	di, ax	;@73382
	or	si, si	;@73384
	jne	@@47	;@73386
	mov	ax, 18h	;@73388
	push	ax	;@7338B
	push	di	;@7338C
	db	9Ah, 2Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x2f	;@7338D
	mov	di, ax	;@73392
	push	word ptr [bp-2]	;@73394
	db	9Ah, 66h, 0, 0D8h, 2	; lcall 0x2d8, 0x66	;@73397
	push	ax	;@7339C
	push	word ptr [bp+0Ah]	;@7339D
	mov	bx, word ptr ds:[65B4h]	;@733A0
	mov	es, word ptr ds:[7A46h]	;@733A4
	push	word ptr es:[bx+10h]	;@733A8
	db	9Ah, 84h, 0, 38h, 2	; lcall 0x238, 0x84	;@733AC
	mov	bx, word ptr ds:[65B4h]	;@733B1
	mov	es, word ptr ds:[7A46h]	;@733B5
	mov	word ptr es:[bx+10h], ax	;@733B9
@@47:	push	di	;@733BD
	xor	ax, ax	;@733BE
	push	ax	;@733C0
	push	ax	;@733C1
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@733C2
	pop	di	;@733C7
	pop	si	;@733C8
	mov	sp, bp	;@733C9
	pop	bp	;@733CB
	retf	6	;@733CC
@@48:	push	bp	;@733CF
	mov	bp, sp	;@733D0
	dec	sp	;@733D2
	dec	sp	;@733D3
	push	si	;@733D4
	push	di	;@733D5
	mov	si, word ptr [bp+6]	;@733D6
	mov	es, word ptr ds:[83A2h]	;@733D9
	mov	ax, word ptr es:[si]	;@733DD
	mov	word ptr [bp-2], ax	;@733E0
	mov	cx, 0Fh	;@733E3
	mov	bx, 0A54h	;@733E6
@@49:	mov	ax, word ptr cs:[bx]	;@733E9
	cmp	ax, word ptr [bp-2]	;@733EC
	je	@@50	;@733EF
	inc	bx	;@733F1
	inc	bx	;@733F2
	loop	@@49	;@733F3
	jmp	@@51	;@733F5
@@50:	jmp	word ptr cs:[bx+1Eh]	;@733F8
	db	8Eh, 6, 0A2h, 83h, 26h, 8Ah, 44h, 6, 0B4h, 0, 25h, 2, 0, 0F7h	;@733FC
	db	0D8h, 1Bh, 0C0h, 40h, 0EBh, 7Ch, 8Eh, 6, 0A2h, 83h, 26h, 0FFh
	db	74h, 0Ch, 9Ah, 0CAh, 0, 0D8h, 2, 0Ah, 0C0h, 75h, 10h, 8Eh, 6, 0A2h
	db	83h, 26h, 0FFh, 74h, 0Ch, 0Eh, 0E8h, 0A2h, 0FFh, 0Ah, 0C0h, 74h
	db	5, 0B8h, 1, 0, 0EBh, 4Eh, 0EBh, 4Ah, 0EBh, 4Ah, 8Eh, 6, 0A2h, 83h
	db	26h, 8Bh, 7Ch, 0Ch, 26h, 0FFh, 75h, 0Ah, 9Ah, 0CAh, 0, 0D8h, 2
	db	0Ah, 0C0h, 75h, 10h, 8Eh, 6, 0A2h, 83h, 26h, 0FFh, 75h, 0Ah, 0Eh
	db	0E8h, 74h, 0FFh, 0Ah, 0C0h, 74h, 23h, 8Eh, 6, 0A2h, 83h, 26h, 0FFh
	db	75h, 0Ch, 9Ah, 0CAh, 0, 0D8h, 2, 0Ah, 0C0h, 75h, 10h, 8Eh, 6, 0A2h
	db	83h, 26h, 0FFh, 75h, 0Ch, 0Eh, 0E8h, 53h, 0FFh, 0Ah, 0C0h, 74h
	db	2, 0EBh, 0AFh, 33h, 0C0h, 0EBh, 6, 0B0h, 1, 0EBh, 2
@@51:	mov	al, 0	;@7348A
	pop	di	;@7348C
	pop	si	;@7348D
	mov	sp, bp	;@7348E
	pop	bp	;@73490
	retf	2	;@73491
	db	12h, 0, 13h, 0, 14h, 0, 15h, 0, 16h, 0, 17h, 0, 18h, 0, 19h, 0	;@73494
	db	1Ah, 0, 1Bh, 0, 1Ch, 0, 25h, 0, 2Ah, 0, 3Fh, 0, 40h, 0, 46h, 0Ah
	db	46h, 0Ah, 46h, 0Ah, 46h, 0Ah, 46h, 0Ah, 46h, 0Ah, 46h, 0Ah, 46h
	db	0Ah, 46h, 0Ah, 46h, 0Ah, 46h, 0Ah, 0FAh, 9, 0D0h, 9, 0BCh, 9, 0BCh
	db	9
@@52:	push	bp	;@734D0
	mov	bp, sp	;@734D1
	sub	sp, 6	;@734D3
	push	si	;@734D6
	push	di	;@734D7
	mov	si, word ptr [bp+6]	;@734D8
	mov	es, word ptr ds:[83A2h]	;@734DB
	mov	ax, word ptr es:[si]	;@734DF
	mov	word ptr [bp-2], ax	;@734E2
	mov	bx, word ptr es:[si+8]	;@734E5
	mov	es, word ptr ds:[65B6h]	;@734E9
	mov	bx, word ptr es:[bx]	;@734ED
	test	byte ptr [bx+9EAh], 14h	;@734F0
	je	@@53	;@734F5
	mov	es, word ptr ds:[83A2h]	;@734F7
	mov	bx, word ptr es:[si+8]	;@734FB
	mov	es, word ptr ds:[65B6h]	;@734FF
	test	byte ptr es:[bx+2], 20h	;@73503
	jne	@@54	;@73508
@@53:	push	si	;@7350A
	db	9Ah, 0CAh, 0, 0D8h, 2	; lcall 0x2d8, 0xca	;@7350B
	or	al, al	;@73510
	jne	@@54	;@73512
	push	si	;@73514
	push	cs	;@73515
	call	@@48	;@73516
	mov	ah, 0	;@73519
	or	ax, ax	;@7351B
	jne	@@55	;@7351D
@@54:	mov	ax, si	;@7351F
	jmp	@@59	;@73521
@@55:	cmp	word ptr [bp-2], 2Ah	;@73524
	jne	@@56	;@73528
	mov	es, word ptr ds:[83A2h]	;@7352A
	push	word ptr es:[si+0Ch]	;@7352E
	push	cs	;@73532
	call	@@52	;@73533
	push	ax	;@73536
	db	9Ah, 2Ah, 0, 0F8h, 1	; lcall 0x1f8, 0x2a	;@73537
	mov	es, word ptr ds:[83A2h]	;@7353C
	mov	word ptr es:[si+0Ch], ax	;@73540
	jmp	@@58	;@73544
@@56:	cmp	word ptr [bp-2], 25h	;@73547
	jne	@@57	;@7354B
	mov	es, word ptr ds:[83A2h]	;@7354D
	mov	di, word ptr es:[si+0Ch]	;@73551
	push	word ptr es:[di+0Ah]	;@73555
	push	cs	;@73559
	call	@@52	;@7355A
	push	ax	;@7355D
	db	9Ah, 2Ah, 0, 0F8h, 1	; lcall 0x1f8, 0x2a	;@7355E
	mov	es, word ptr ds:[83A2h]	;@73563
	mov	word ptr es:[di+0Ah], ax	;@73567
	push	word ptr es:[di+0Ch]	;@7356B
	push	cs	;@7356F
	call	@@52	;@73570
	push	ax	;@73573
	db	9Ah, 2Ah, 0, 0F8h, 1	; lcall 0x1f8, 0x2a	;@73574
	mov	es, word ptr ds:[83A2h]	;@73579
	mov	word ptr es:[di+0Ch], ax	;@7357D
	jmp	short @@58	;@73581
@@57:	mov	es, word ptr ds:[83A2h]	;@73583
	mov	ax, word ptr es:[si+0Ah]	;@73587
	mov	word ptr [bp-4], ax	;@7358B
	mov	word ptr [bp-6], 0	;@7358E
	push	ss	;@73593
	lea	ax, [bp-4]	;@73594
	push	ax	;@73597
	push	ss	;@73598
	lea	ax, [bp-6]	;@73599
	push	ax	;@7359C
	db	9Ah, 61h, 0, 0D8h, 2	; lcall 0x2d8, 0x61	;@7359D
	push	word ptr [bp-4]	;@735A2
	xor	ax, ax	;@735A5
	push	ax	;@735A7
	push	ax	;@735A8
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@735A9
	mov	word ptr [bp-4], ax	;@735AE
	mov	es, word ptr ds:[83A2h]	;@735B1
	mov	word ptr es:[si+0Ah], ax	;@735B5
	push	word ptr [bp-6]	;@735B9
	push	si	;@735BC
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@735BD
	push	ax	;@735C2
	push	word ptr [bp-4]	;@735C3
	db	9Ah, 66h, 0, 0D8h, 2	; lcall 0x2d8, 0x66	;@735C6
	push	ax	;@735CB
	db	9Ah, 2Ah, 0, 0F8h, 1	; lcall 0x1f8, 0x2a	;@735CC
	push	ax	;@735D1
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@735D2
	mov	si, ax	;@735D7
@@58:	mov	es, word ptr ds:[83A2h]	;@735D9
	and	byte ptr es:[si+6], 0FEh	;@735DD
	mov	ax, 18h	;@735E2
	push	ax	;@735E5
	push	si	;@735E6
	db	9Ah, 2Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x2f	;@735E7
	push	ax	;@735EC
	xor	ax, ax	;@735ED
	push	ax	;@735EF
	push	ax	;@735F0
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@735F1
@@59:	pop	di	;@735F6
	pop	si	;@735F7
	mov	sp, bp	;@735F8
	pop	bp	;@735FA
	retf	2	;@735FB
O166	ends

G735FE	segment byte public 'CODE'
	db	0F2h, 3, 44h, 2, 3Eh, 2, 22h, 2, 5, 2, 0FFh, 1, 0EDh, 1, 0E1h	;@735FE
	db	1, 0C3h, 1, 0B8h, 1, 2Fh, 1, 0B6h, 0, 56h, 0, 0F9h, 7, 0E3h, 7
	db	6Fh, 7, 61h, 7, 17h, 7, 0Dh, 7, 7, 7, 0FCh, 6, 0F3h, 6, 0E3h, 6
	db	0DDh, 6, 0CDh, 6, 0BDh, 6, 0AFh, 6, 0A9h, 6, 8Eh, 6, 84h, 6, 6Bh
	db	6, 60h, 6, 56h, 6, 50h, 6, 42h, 6, 0D7h, 5, 0C9h, 5, 8Bh, 5, 85h
	db	5, 7Ch, 5, 5Ah, 5, 4Bh, 5, 45h, 5, 3Eh, 5, 2Dh, 5, 27h, 5, 21h
	db	5, 13h, 5, 0ECh, 4, 91h, 4, 8Bh, 4, 82h, 4, 60h, 4, 51h, 4, 4Bh
	db	4, 42h, 4, 30h, 4, 2Ah, 4, 24h, 4, 14h, 4, 0B4h, 0Bh, 0AAh, 0Bh
	db	95h, 0Bh, 8Fh, 0Bh, 89h, 0Bh, 80h, 0Bh, 6Ch, 0Bh, 60h, 0Bh, 37h
	db	0Bh, 21h, 0Bh, 0FAh, 0Ah, 0CEh, 0Ah, 2Ah, 0Ah, 9, 0Ah, 0DBh, 9
	db	85h, 9, 6Fh, 9, 5Ah, 9, 50h, 9, 40h, 9, 39h, 9, 29h, 9, 19h, 9
	db	0Eh, 9, 6, 9, 0, 9, 0ECh, 8, 0E0h, 8, 0AFh, 8, 73h, 8, 6Bh, 8
	db	14h, 8, 8, 8, 0FFh, 7, 0, 0, 0, 0, 0, 0
G735FE	ends

O167	segment para public 'CODE'
	assume	cs:O167
CHECK_MEMBER_CLASS_CALLABLE:	inc	bp	;@736C0
	push	bp	;@736C1
	mov	bp, sp	;@736C2
	push	si	;@736C4
	push	di	;@736C5
	mov	si, word ptr [bp+0Ah]	;@736C6
	mov	es, word ptr ds:[65B6h]	;@736C9
	mov	al, byte ptr es:[si+2]	;@736CD
	mov	ah, 0	;@736D1
	test	ax, 4	;@736D3
	jne	@@1	;@736D6
	jmp	short @@8	;@736D8
@@1:	mov	es, word ptr ds:[65B6h]	;@736DA
	cmp	word ptr es:[si], 11h	;@736DE
	jne	@@6	;@736E2
	jmp	short @@3	;@736E4
@@2:	mov	es, word ptr ds:[65B6h]	;@736E6
	mov	si, word ptr es:[si+7]	;@736EA
@@3:	mov	es, word ptr ds:[65B6h]	;@736EE
	cmp	word ptr es:[si], 11h	;@736F2
	je	@@2	;@736F6
	push	si	;@736F8
	mov	al, 1	;@736F9
	push	ax	;@736FB
	call	dword ptr [bp+4]	;@736FC
	mov	di, ax	;@736FF
	or	di, di	;@73701
	jne	@@5	;@73703
	mov	ax, 0CCh	;@73705
	push	ax	;@73708
	push	word ptr [bp+8]	;@73709
	mov	ax, 1	;@7370C
	push	ax	;@7370F
	push	si	;@73710
	db	9Ah, 20h, 0, 0C8h, 2	; lcall 0x2c8, 0x20	;@73711
@@4:	push	dx	;@73716
	push	ax	;@73717
	xor	ax, ax	;@73718
	xor	dx, dx	;@7371A
	push	ax	;@7371C
	push	dx	;@7371D
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@7371E
@@5:	mov	al, 0	;@73723
	jmp	short @@9	;@73725
@@6:	push	si	;@73727
	mov	al, 0	;@73728
	push	ax	;@7372A
	call	dword ptr [bp+4]	;@7372B
	mov	di, ax	;@7372E
	or	di, di	;@73730
	jne	@@7	;@73732
	jmp	short @@8	;@73734
@@7:	push	di	;@73736
	push	word ptr ds:[6654h]	;@73737
	db	9Ah, 2Fh, 0, 40h, 5	; lcall 0x540, 0x2f	;@7373B
	mov	ah, 0	;@73740
	or	ax, ax	;@73742
	jne	@@8	;@73744
	mov	ax, 0B6h	;@73746
	push	ax	;@73749
	push	di	;@7374A
	db	9Ah, 39h, 0, 0C8h, 2	; lcall 0x2c8, 0x39	;@7374B
	jmp	@@4	;@73750
@@8:	mov	al, 1	;@73752
@@9:	pop	di	;@73754
	pop	si	;@73755
	pop	bp	;@73756
	dec	bp	;@73757
	ret	8	;@73758
CHECK_COPY_CTOR_MEMBERS:	inc	bp	;@7375B
	push	bp	;@7375C
	mov	bp, sp	;@7375D
	dec	sp	;@7375F
	dec	sp	;@73760
	push	si	;@73761
	push	di	;@73762
	mov	byte ptr [bp-1], 1	;@73763
	mov	bx, word ptr [bp+4]	;@73767
	mov	es, word ptr ds:[65B6h]	;@7376A
	mov	bx, word ptr es:[bx+5]	;@7376E
	mov	es, word ptr ds:[615Ah]	;@73772
	mov	di, word ptr es:[bx+0Ch]	;@73776
	jmp	short @@2	;@7377A
@@1:	mov	es, word ptr ds:[6624h]	;@7377C
	push	word ptr es:[di+2]	;@73780
	mov	ax, 5	;@73784
	push	ax	;@73787
	mov	ax, 238h	;@73788
	push	ax	;@7378B
	mov	ax, 3Eh	;@7378C
	push	ax	;@7378F
	call	CHECK_MEMBER_CLASS_CALLABLE	;@73790
	mov	dl, byte ptr [bp-1]	;@73793
	and	dl, al	;@73796
	mov	byte ptr [bp-1], dl	;@73798
	mov	es, word ptr ds:[6624h]	;@7379B
	mov	di, word ptr es:[di]	;@7379F
@@2:	or	di, di	;@737A2
	jne	@@1	;@737A4
	mov	bx, word ptr [bp+4]	;@737A6
	mov	es, word ptr ds:[65B6h]	;@737A9
	mov	bx, word ptr es:[bx+5]	;@737AD
	mov	es, word ptr ds:[615Ah]	;@737B1
	mov	si, word ptr es:[bx+2]	;@737B5
	jmp	short @@5	;@737B9
@@3:	mov	es, word ptr ds:[7AC0h]	;@737BB
	test	byte ptr es:[si+4], 3	;@737BF
	jne	@@4	;@737C4
	push	word ptr es:[si+8]	;@737C6
	mov	ax, 5	;@737CA
	push	ax	;@737CD
	mov	ax, 238h	;@737CE
	push	ax	;@737D1
	mov	ax, 3Eh	;@737D2
	push	ax	;@737D5
	call	CHECK_MEMBER_CLASS_CALLABLE	;@737D6
	mov	dl, byte ptr [bp-1]	;@737D9
	and	dl, al	;@737DC
	mov	byte ptr [bp-1], dl	;@737DE
@@4:	mov	es, word ptr ds:[7AC0h]	;@737E1
	mov	si, word ptr es:[si]	;@737E5
@@5:	or	si, si	;@737E8
	jne	@@3	;@737EA
	mov	al, byte ptr [bp-1]	;@737EC
	pop	di	;@737EF
	pop	si	;@737F0
	mov	sp, bp	;@737F1
	pop	bp	;@737F3
	dec	bp	;@737F4
	ret	2	;@737F5
CHECK_ASSIGN_MEMBERS:	inc	bp	;@737F8
	push	bp	;@737F9
	mov	bp, sp	;@737FA
	dec	sp	;@737FC
	dec	sp	;@737FD
	push	si	;@737FE
	push	di	;@737FF
	mov	byte ptr [bp-1], 1	;@73800
	mov	bx, word ptr [bp+4]	;@73804
	mov	es, word ptr ds:[65B6h]	;@73807
	mov	bx, word ptr es:[bx+5]	;@7380B
	mov	es, word ptr ds:[615Ah]	;@7380F
	mov	di, word ptr es:[bx+0Ch]	;@73813
	jmp	short @@2	;@73817
@@1:	mov	es, word ptr ds:[6624h]	;@73819
	push	word ptr es:[di+2]	;@7381D
	mov	ax, 0Bh	;@73821
	push	ax	;@73824
	mov	ax, 238h	;@73825
	push	ax	;@73828
	mov	ax, 70h	;@73829
	push	ax	;@7382C
	call	CHECK_MEMBER_CLASS_CALLABLE	;@7382D
	mov	dl, byte ptr [bp-1]	;@73830
	and	dl, al	;@73833
	mov	byte ptr [bp-1], dl	;@73835
	mov	es, word ptr ds:[6624h]	;@73838
	mov	di, word ptr es:[di]	;@7383C
@@2:	or	di, di	;@7383F
	jne	@@1	;@73841
	mov	bx, word ptr [bp+4]	;@73843
	mov	es, word ptr ds:[65B6h]	;@73846
	mov	bx, word ptr es:[bx+5]	;@7384A
	mov	es, word ptr ds:[615Ah]	;@7384E
	mov	si, word ptr es:[bx+2]	;@73852
	jmp	short @@5	;@73856
@@3:	mov	es, word ptr ds:[7AC0h]	;@73858
	test	byte ptr es:[si+4], 3	;@7385C
	jne	@@4	;@73861
	push	word ptr es:[si+8]	;@73863
	mov	ax, 0Bh	;@73867
	push	ax	;@7386A
	mov	ax, 238h	;@7386B
	push	ax	;@7386E
	mov	ax, 70h	;@7386F
	push	ax	;@73872
	call	CHECK_MEMBER_CLASS_CALLABLE	;@73873
	mov	dl, byte ptr [bp-1]	;@73876
	and	dl, al	;@73879
	mov	byte ptr [bp-1], dl	;@7387B
@@4:	mov	es, word ptr ds:[7AC0h]	;@7387E
	mov	si, word ptr es:[si]	;@73882
@@5:	or	si, si	;@73885
	jne	@@3	;@73887
	mov	al, byte ptr [bp-1]	;@73889
	pop	di	;@7388C
	pop	si	;@7388D
	mov	sp, bp	;@7388E
	pop	bp	;@73890
	dec	bp	;@73891
	ret	2	;@73892
MAKE_MEMBER_ACCESS:	inc	bp	;@73895
	push	bp	;@73896
	mov	bp, sp	;@73897
	mov	ax, 2Fh	;@73899
	push	ax	;@7389C
	push	word ptr [bp+4]	;@7389D
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@738A0
	push	ax	;@738A5
	push	word ptr [bp+6]	;@738A6
	db	9Ah, 7Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x7f	;@738A9
	push	ax	;@738AE
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@738AF
	pop	bp	;@738B4
	dec	bp	;@738B5
	ret	4	;@738B6
	push	bp	;@738B9
	mov	bp, sp	;@738BA
	sub	sp, 0Ah	;@738BC
	push	si	;@738BF
	push	di	;@738C0
	mov	si, word ptr [bp+6]	;@738C1
	mov	word ptr [bp-2], 0	;@738C4
	mov	word ptr [bp-4], 1	;@738C9
	jmp	short @@2	;@738CE
@@1:	mov	es, word ptr ds:[65B6h]	;@738D0
	mov	cx, word ptr es:[si+0Bh]	;@738D4
	mov	bx, word ptr es:[si+9]	;@738D8
	mov	dx, word ptr [bp-2]	;@738DC
	mov	ax, word ptr [bp-4]	;@738DF
	db	9Ah, 0A9h, 3, 0, 0	; lcall 0, 0x3a9	;@738E2
	mov	word ptr [bp-2], dx	;@738E7
	mov	word ptr [bp-4], ax	;@738EA
	mov	es, word ptr ds:[65B6h]	;@738ED
	mov	si, word ptr es:[si+7]	;@738F1
@@2:	mov	es, word ptr ds:[65B6h]	;@738F5
	cmp	word ptr es:[si], 11h	;@738F9
	je	@@1	;@738FD
	mov	bx, word ptr es:[si+5]	;@738FF
	mov	es, word ptr ds:[615Ah]	;@73903
	test	word ptr es:[bx+18h], 4	;@73907
	je	@@3	;@7390D
	mov	ax, 1	;@7390F
	jmp	short @@4	;@73912
@@3:	xor	ax, ax	;@73914
@@4:	mov	byte ptr [bp-7], al	;@73916
	push	word ptr ds:[63A8h]	;@73919
	push	si	;@7391D
	db	9Ah, 0C5h, 0, 28h, 3	; lcall 0x328, 0xc5	;@7391E
	mov	word ptr [bp-6], ax	;@73923
	cmp	word ptr [bp-6], 0	;@73926
	jne	@@5	;@7392A
	xor	ax, ax	;@7392C
	jmp	short @@6	;@7392E
@@5:	mov	bx, word ptr [bp-6]	;@73930
	mov	es, word ptr ds:[7AC0h]	;@73933
	mov	ax, word ptr es:[bx+6]	;@73937
@@6:	mov	di, ax	;@7393B
	jmp	short @@9	;@7393D
@@7:	mov	es, word ptr ds:[662Ch]	;@7393F
	mov	bx, word ptr es:[di+4]	;@73943
	mov	es, word ptr ds:[65B6h]	;@73947
	mov	ax, word ptr es:[bx+9]	;@7394B
	mov	word ptr [bp-0Ah], ax	;@7394F
	cmp	byte ptr [bp-7], 0	;@73952
	je	@@8	;@73956
	mov	es, word ptr ds:[6644h]	;@73958
	mov	bx, word ptr [bp-0Ah]	;@7395C
	mov	ax, word ptr es:[bx]	;@7395F
	mov	word ptr [bp-0Ah], ax	;@73962
@@8:	mov	es, word ptr ds:[6644h]	;@73965
	mov	bx, word ptr [bp-0Ah]	;@73969
	cmp	word ptr es:[bx], 0	;@7396C
	je	@@10	;@73970
	mov	es, word ptr ds:[662Ch]	;@73972
	mov	di, word ptr es:[di+13h]	;@73976
@@9:	or	di, di	;@7397A
	jne	@@7	;@7397C
@@10:	or	di, di	;@7397E
	jne	@@11	;@73980
	mov	ax, 0E1h	;@73982
	push	ax	;@73985
	mov	ax, 5	;@73986
	push	ax	;@73989
	xor	ax, ax	;@7398A
	push	ax	;@7398C
	push	si	;@7398D
	db	9Ah, 20h, 0, 0C8h, 2	; lcall 0x2c8, 0x20	;@7398E
	push	dx	;@73993
	push	ax	;@73994
	xor	ax, ax	;@73995
	xor	dx, dx	;@73997
	push	ax	;@73999
	push	dx	;@7399A
	push	ax	;@7399B
	db	9Ah, 3Eh, 0, 0D8h, 2	; lcall 0x2d8, 0x3e	;@7399C
	jmp	short @@14	;@739A1
@@11:	cmp	byte ptr [bp-7], 0	;@739A3
	je	@@12	;@739A7
	mov	ax, word ptr ds:[6158h]	;@739A9
	jmp	short @@13	;@739AC
@@12:	mov	ax, word ptr ds:[60E0h]	;@739AE
@@13:	push	ax	;@739B1
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@739B2
	push	ax	;@739B7
	push	word ptr ds:[64B4h]	;@739B8
	mov	ax, 1Dh	;@739BC
	push	ax	;@739BF
	push	word ptr [bp+8]	;@739C0
	db	9Ah, 2Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x2f	;@739C3
	push	ax	;@739C8
	db	9Ah, 84h, 0, 0D8h, 2	; lcall 0x2d8, 0x84	;@739C9
	push	ax	;@739CE
	push	word ptr ds:[66B4h]	;@739CF
	push	si	;@739D3
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@739D4
	push	dx	;@739D9
	push	ax	;@739DA
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@739DB
	push	ax	;@739E0
	push	word ptr ds:[60E4h]	;@739E1
	push	word ptr [bp-2]	;@739E5
	push	word ptr [bp-4]	;@739E8
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@739EB
	push	ax	;@739F0
	push	word ptr ds:[60E4h]	;@739F1
	push	si	;@739F5
	push	di	;@739F6
	db	9Ah, 4Dh, 0, 38h, 2	; lcall 0x238, 0x4d	;@739F7
	cwd	;@739FC
	push	dx	;@739FD
	push	ax	;@739FE
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@739FF
	push	ax	;@73A04
	mov	ax, 1Dh	;@73A05
	push	ax	;@73A08
	push	di	;@73A09
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@73A0A
	push	ax	;@73A0F
	db	9Ah, 2Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x2f	;@73A10
	push	ax	;@73A15
	db	9Ah, 8Eh, 0, 0D8h, 2	; lcall 0x2d8, 0x8e	;@73A16
@@14:	pop	di	;@73A1B
	pop	si	;@73A1C
	mov	sp, bp	;@73A1D
	pop	bp	;@73A1F
	retf	4	;@73A20
COPY_VECTOR_ELEMENTS:	inc	bp	;@73A23
	push	bp	;@73A24
	mov	bp, sp	;@73A25
	sub	sp, 10h	;@73A27
	push	si	;@73A2A
	push	di	;@73A2B
	mov	si, word ptr [bp+4]	;@73A2C
	mov	word ptr [bp-2], 0	;@73A2F
	mov	word ptr [bp-4], 1	;@73A34
	jmp	short @@2	;@73A39
@@1:	mov	es, word ptr ds:[65B6h]	;@73A3B
	mov	cx, word ptr es:[si+0Bh]	;@73A3F
	mov	bx, word ptr es:[si+9]	;@73A43
	mov	dx, word ptr [bp-2]	;@73A47
	mov	ax, word ptr [bp-4]	;@73A4A
	db	9Ah, 0A9h, 3, 0, 0	; lcall 0, 0x3a9	;@73A4D
	mov	word ptr [bp-2], dx	;@73A52
	mov	word ptr [bp-4], ax	;@73A55
	mov	es, word ptr ds:[65B6h]	;@73A58
	mov	si, word ptr es:[si+7]	;@73A5C
@@2:	mov	es, word ptr ds:[65B6h]	;@73A60
	cmp	word ptr es:[si], 11h	;@73A64
	je	@@1	;@73A68
	mov	bx, word ptr es:[si+5]	;@73A6A
	mov	es, word ptr ds:[615Ah]	;@73A6E
	test	word ptr es:[bx+18h], 4	;@73A72
	je	@@3	;@73A78
	cmp	word ptr [bp+0Ah], 5	;@73A7A
	jne	@@3	;@73A7E
	mov	ax, 1	;@73A80
	jmp	short @@4	;@73A83
@@3:	xor	ax, ax	;@73A85
@@4:	mov	byte ptr [bp-5], al	;@73A87
	mov	bx, word ptr [bp+0Ah]	;@73A8A
	shl	bx, 1	;@73A8D
	push	word ptr [bx+639Eh]	;@73A8F
	push	si	;@73A93
	db	9Ah, 0C5h, 0, 28h, 3	; lcall 0x328, 0xc5	;@73A94
	mov	word ptr [bp-0Ah], ax	;@73A99
	mov	bx, word ptr [bp-0Ah]	;@73A9C
	mov	es, word ptr ds:[7AC0h]	;@73A9F
	mov	di, word ptr es:[bx+6]	;@73AA3
	jmp	@@8	;@73AA7
@@5:	mov	es, word ptr ds:[662Ch]	;@73AAA
	mov	ax, word ptr es:[di+4]	;@73AAE
	mov	word ptr [bp-8], ax	;@73AB2
	mov	bx, word ptr [bp-8]	;@73AB5
	mov	es, word ptr ds:[65B6h]	;@73AB8
	mov	bx, word ptr es:[bx+9]	;@73ABC
	mov	es, word ptr ds:[6644h]	;@73AC0
	mov	ax, word ptr es:[bx]	;@73AC4
	mov	word ptr [bp-10h], ax	;@73AC7
	cmp	byte ptr [bp-5], 0	;@73ACA
	je	@@6	;@73ACE
	mov	bx, word ptr [bp-10h]	;@73AD0
	mov	ax, word ptr es:[bx]	;@73AD3
	mov	word ptr [bp-10h], ax	;@73AD6
@@6:	mov	bx, word ptr [bp-10h]	;@73AD9
	mov	es, word ptr ds:[6644h]	;@73ADC
	mov	ax, word ptr es:[bx+2]	;@73AE0
	mov	word ptr [bp-0Ch], ax	;@73AE4
	mov	es, word ptr ds:[65B6h]	;@73AE7
	mov	bx, word ptr [bp-0Ch]	;@73AEB
	mov	bx, word ptr es:[bx]	;@73AEE
	test	byte ptr [bx+9EAh], 14h	;@73AF1
	je	@@7	;@73AF6
	mov	bx, word ptr [bp-0Ch]	;@73AF8
	test	byte ptr es:[bx+2], 20h	;@73AFB
	je	@@7	;@73B00
	mov	es, word ptr ds:[6644h]	;@73B02
	mov	bx, word ptr [bp-10h]	;@73B06
	cmp	word ptr es:[bx], 0	;@73B09
	jne	@@7	;@73B0D
	mov	bx, word ptr [bp-0Ch]	;@73B0F
	mov	es, word ptr ds:[65B6h]	;@73B12
	push	word ptr es:[bx+7]	;@73B16
	push	si	;@73B1A
	mov	ax, 2	;@73B1B
	push	ax	;@73B1E
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@73B1F
	or	al, al	;@73B24
	jne	@@9	;@73B26
@@7:	mov	es, word ptr ds:[662Ch]	;@73B28
	mov	di, word ptr es:[di+13h]	;@73B2C
@@8:	or	di, di	;@73B30
	je	@@9	;@73B32
	jmp	@@5	;@73B34
@@9:	or	di, di	;@73B37
	jne	@@10	;@73B39
	mov	ax, 0CCh	;@73B3B
	push	ax	;@73B3E
	push	word ptr [bp+0Ah]	;@73B3F
	mov	ax, 1	;@73B42
	push	ax	;@73B45
	push	si	;@73B46
	db	9Ah, 20h, 0, 0C8h, 2	; lcall 0x2c8, 0x20	;@73B47
	push	dx	;@73B4C
	push	ax	;@73B4D
	xor	ax, ax	;@73B4E
	xor	dx, dx	;@73B50
	push	ax	;@73B52
	push	dx	;@73B53
	push	ax	;@73B54
	db	9Ah, 3Eh, 0, 0D8h, 2	; lcall 0x2d8, 0x3e	;@73B55
	jmp	@@13	;@73B5A
@@10:	push	word ptr ds:[64B4h]	;@73B5D
	mov	ax, 1Dh	;@73B61
	push	ax	;@73B64
	push	word ptr [bp+8]	;@73B65
	db	9Ah, 2Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x2f	;@73B68
	push	ax	;@73B6D
	db	9Ah, 84h, 0, 0D8h, 2	; lcall 0x2d8, 0x84	;@73B6E
	push	ax	;@73B73
	push	word ptr ds:[64B4h]	;@73B74
	mov	ax, 1Dh	;@73B78
	push	ax	;@73B7B
	push	word ptr [bp+6]	;@73B7C
	db	9Ah, 2Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x2f	;@73B7F
	push	ax	;@73B84
	db	9Ah, 84h, 0, 0D8h, 2	; lcall 0x2d8, 0x84	;@73B85
	push	ax	;@73B8A
	push	word ptr ds:[66B4h]	;@73B8B
	push	si	;@73B8F
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@73B90
	push	dx	;@73B95
	push	ax	;@73B96
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@73B97
	push	ax	;@73B9C
	push	word ptr ds:[60E4h]	;@73B9D
	push	word ptr [bp-2]	;@73BA1
	push	word ptr [bp-4]	;@73BA4
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@73BA7
	push	ax	;@73BAC
	push	word ptr ds:[60E4h]	;@73BAD
	push	si	;@73BB1
	push	di	;@73BB2
	db	9Ah, 4Dh, 0, 38h, 2	; lcall 0x238, 0x4d	;@73BB3
	cwd	;@73BB8
	push	dx	;@73BB9
	push	ax	;@73BBA
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@73BBB
	push	ax	;@73BC0
	mov	ax, 1Dh	;@73BC1
	push	ax	;@73BC4
	push	di	;@73BC5
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@73BC6
	push	ax	;@73BCB
	db	9Ah, 2Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x2f	;@73BCC
	push	ax	;@73BD1
	db	9Ah, 8Eh, 0, 0D8h, 2	; lcall 0x2d8, 0x8e	;@73BD2
	mov	word ptr [bp-0Eh], ax	;@73BD7
	cmp	byte ptr [bp-5], 0	;@73BDA
	je	@@11	;@73BDE
	mov	ax, word ptr ds:[639Ah]	;@73BE0
	jmp	short @@12	;@73BE3
@@11:	mov	ax, word ptr ds:[637Eh]	;@73BE5
@@12:	push	ax	;@73BE8
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@73BE9
	push	ax	;@73BEE
	mov	bx, word ptr [bp-0Eh]	;@73BEF
	mov	es, word ptr ds:[83A2h]	;@73BF2
	push	word ptr es:[bx+0Ch]	;@73BF6
	db	9Ah, 0B6h, 0, 0D8h, 2	; lcall 0x2d8, 0xb6	;@73BFA
	mov	bx, word ptr [bp-0Eh]	;@73BFF
	mov	es, word ptr ds:[83A2h]	;@73C02
	mov	word ptr es:[bx+0Ch], ax	;@73C06
	mov	ax, word ptr [bp-0Eh]	;@73C0A
@@13:	pop	di	;@73C0D
	pop	si	;@73C0E
	mov	sp, bp	;@73C0F
	pop	bp	;@73C11
	dec	bp	;@73C12
	ret	8	;@73C13
BUILD_ASSIGN_BODY:	push	bp	;@73C16
	mov	bp, sp	;@73C17
	sub	sp, 10h	;@73C19
	push	si	;@73C1C
	push	di	;@73C1D
	mov	byte ptr [bp-0Fh], 0A0h	;@73C1E
	mov	bx, word ptr [bp+6]	;@73C22
	mov	es, word ptr ds:[65B6h]	;@73C25
	mov	ax, word ptr es:[bx+9]	;@73C29
	mov	word ptr [bp-0Eh], ax	;@73C2D
	mov	bx, word ptr [bp-0Eh]	;@73C30
	mov	es, word ptr ds:[6644h]	;@73C33
	push	word ptr es:[bx+4]	;@73C37
	mov	bx, word ptr ds:[65B4h]	;@73C3B
	mov	es, word ptr ds:[7A46h]	;@73C3F
	push	word ptr es:[bx+4]	;@73C43
	db	9Ah, 7Fh, 0, 28h, 3	; lcall 0x328, 0x7f	;@73C47
	mov	word ptr [bp-4], ax	;@73C4C
	mov	es, word ptr ds:[6644h]	;@73C4F
	mov	bx, word ptr [bp-0Eh]	;@73C53
	mov	bx, word ptr es:[bx]	;@73C56
	push	word ptr es:[bx+4]	;@73C59
	mov	bx, word ptr ds:[65B4h]	;@73C5D
	mov	es, word ptr ds:[7A46h]	;@73C61
	push	word ptr es:[bx+4]	;@73C65
	db	9Ah, 7Fh, 0, 28h, 3	; lcall 0x328, 0x7f	;@73C69
	mov	word ptr [bp-2], ax	;@73C6E
	mov	word ptr [bp-6], 0	;@73C71
	mov	word ptr [bp-8], 0	;@73C76
	mov	bx, word ptr [bp+8]	;@73C7B
	mov	es, word ptr ds:[65B6h]	;@73C7E
	mov	bx, word ptr es:[bx+5]	;@73C82
	mov	es, word ptr ds:[615Ah]	;@73C86
	mov	si, word ptr es:[bx+0Ch]	;@73C8A
	jmp	@@6	;@73C8E
@@1:	mov	es, word ptr ds:[6624h]	;@73C91
	cmp	byte ptr es:[si+7], 0	;@73C95
	je	@@2	;@73C9A
	push	word ptr [bp-4]	;@73C9C
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@73C9F
	push	ax	;@73CA4
	mov	es, word ptr ds:[6624h]	;@73CA5
	push	word ptr es:[si+4]	;@73CA9
	push	word ptr es:[si+2]	;@73CAD
	db	9Ah, 25h, 0, 38h, 2	; lcall 0x238, 0x25	;@73CB1
	mov	word ptr [bp-0Ch], ax	;@73CB6
	mov	ax, 18h	;@73CB9
	push	ax	;@73CBC
	push	word ptr [bp-0Ch]	;@73CBD
	db	9Ah, 2Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x2f	;@73CC0
	mov	word ptr [bp-0Ch], ax	;@73CC5
	push	word ptr [bp-2]	;@73CC8
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@73CCB
	push	ax	;@73CD0
	mov	es, word ptr ds:[6624h]	;@73CD1
	push	word ptr es:[si+4]	;@73CD5
	push	word ptr es:[si+2]	;@73CD9
	db	9Ah, 25h, 0, 38h, 2	; lcall 0x238, 0x25	;@73CDD
	mov	word ptr [bp-0Ah], ax	;@73CE2
	mov	ax, 18h	;@73CE5
	push	ax	;@73CE8
	push	word ptr [bp-0Ah]	;@73CE9
	db	9Ah, 2Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x2f	;@73CEC
	jmp	short @@3	;@73CF1
@@2:	push	word ptr [bp-4]	;@73CF3
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@73CF6
	push	ax	;@73CFB
	mov	es, word ptr ds:[6624h]	;@73CFC
	push	word ptr es:[si+4]	;@73D00
	push	word ptr es:[si+2]	;@73D04
	db	9Ah, 0B6h, 0, 38h, 2	; lcall 0x238, 0xb6	;@73D08
	mov	word ptr [bp-0Ch], ax	;@73D0D
	push	word ptr [bp-2]	;@73D10
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@73D13
	push	ax	;@73D18
	mov	es, word ptr ds:[6624h]	;@73D19
	push	word ptr es:[si+4]	;@73D1D
	push	word ptr es:[si+2]	;@73D21
	db	9Ah, 0B6h, 0, 38h, 2	; lcall 0x238, 0xb6	;@73D25
@@3:	mov	word ptr [bp-0Ah], ax	;@73D2A
	mov	es, word ptr ds:[6624h]	;@73D2D
	mov	bx, word ptr es:[si+2]	;@73D31
	mov	es, word ptr ds:[65B6h]	;@73D35
	test	byte ptr es:[bx+2], 10h	;@73D39
	je	@@4	;@73D3E
	push	word ptr [bp-8]	;@73D40
	mov	ax, 0Bh	;@73D43
	push	ax	;@73D46
	push	word ptr [bp-0Ch]	;@73D47
	push	word ptr [bp-0Ah]	;@73D4A
	xor	ax, ax	;@73D4D
	push	ax	;@73D4F
	db	9Ah, 0B6h, 0, 0D8h, 2	; lcall 0x2d8, 0xb6	;@73D50
	push	ax	;@73D55
	db	9Ah, 98h, 0, 38h, 2	; lcall 0x238, 0x98	;@73D56
	push	ax	;@73D5B
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@73D5C
	mov	word ptr [bp-8], ax	;@73D61
	jmp	short @@5	;@73D64
@@4:	push	word ptr [bp-6]	;@73D66
	mov	ax, 0Bh	;@73D69
	push	ax	;@73D6C
	push	word ptr [bp-0Ch]	;@73D6D
	push	word ptr [bp-0Ah]	;@73D70
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@73D73
	push	ax	;@73D78
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@73D79
	mov	word ptr [bp-6], ax	;@73D7E
@@5:	mov	es, word ptr ds:[6624h]	;@73D81
	mov	si, word ptr es:[si]	;@73D85
@@6:	or	si, si	;@73D88
	je	@@7	;@73D8A
	jmp	@@1	;@73D8C
@@7:	mov	bx, word ptr [bp+8]	;@73D8F
	mov	es, word ptr ds:[65B6h]	;@73D92
	mov	bx, word ptr es:[bx+5]	;@73D96
	mov	es, word ptr ds:[615Ah]	;@73D9A
	mov	di, word ptr es:[bx+2]	;@73D9E
	jmp	@@16	;@73DA2
@@8:	mov	es, word ptr ds:[7AC0h]	;@73DA5
	test	byte ptr es:[di+4], 3	;@73DA9
	je	@@9	;@73DAE
	jmp	@@15	;@73DB0
@@9:	mov	al, byte ptr es:[di+4]	;@73DB3
	and	al, byte ptr [bp-0Fh]	;@73DB7
	mov	ah, 0	;@73DBA
	or	ax, ax	;@73DBC
	je	@@10	;@73DBE
	mov	al, byte ptr es:[di+4]	;@73DC0
	and	al, byte ptr [bp-0Fh]	;@73DC4
	cmp	al, byte ptr [bp-0Fh]	;@73DC7
	je	@@10	;@73DCA
	jmp	@@15	;@73DCC
@@10:	push	di	;@73DCF
	push	word ptr [bp-4]	;@73DD0
	call	MAKE_MEMBER_ACCESS	;@73DD3
	mov	word ptr [bp-0Ch], ax	;@73DD6
	push	di	;@73DD9
	push	word ptr [bp-2]	;@73DDA
	call	MAKE_MEMBER_ACCESS	;@73DDD
	mov	word ptr [bp-0Ah], ax	;@73DE0
	mov	es, word ptr ds:[7AC0h]	;@73DE3
	mov	bx, word ptr es:[di+8]	;@73DE7
	mov	es, word ptr ds:[65B6h]	;@73DEB
	cmp	word ptr es:[bx], 11h	;@73DEF
	jne	@@13	;@73DF3
	mov	es, word ptr ds:[7AC0h]	;@73DF5
	mov	bx, word ptr es:[di+8]	;@73DF9
	mov	es, word ptr ds:[65B6h]	;@73DFD
	test	byte ptr es:[bx+2], 10h	;@73E01
	je	@@12	;@73E06
	push	word ptr [bp-8]	;@73E08
	mov	ax, 0Bh	;@73E0B
	push	ax	;@73E0E
	push	word ptr [bp-0Ch]	;@73E0F
	push	word ptr [bp-0Ah]	;@73E12
	mov	es, word ptr ds:[7AC0h]	;@73E15
	push	word ptr es:[di+8]	;@73E19
	call	COPY_VECTOR_ELEMENTS	;@73E1D
@@11:	push	ax	;@73E20
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@73E21
	mov	word ptr [bp-8], ax	;@73E26
	jmp	short @@15	;@73E29
@@12:	push	word ptr [bp-6]	;@73E2B
	mov	ax, 5	;@73E2E
	push	ax	;@73E31
	push	word ptr [bp-0Ch]	;@73E32
	push	word ptr [bp-0Ah]	;@73E35
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@73E38
	push	ax	;@73E3D
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@73E3E
	mov	word ptr [bp-6], ax	;@73E43
	jmp	short @@15	;@73E46
@@13:	mov	es, word ptr ds:[7AC0h]	;@73E48
	mov	bx, word ptr es:[di+8]	;@73E4C
	mov	es, word ptr ds:[65B6h]	;@73E50
	test	byte ptr es:[bx+2], 10h	;@73E54
	je	@@14	;@73E59
	push	word ptr [bp-8]	;@73E5B
	mov	ax, 0Bh	;@73E5E
	push	ax	;@73E61
	push	word ptr [bp-0Ch]	;@73E62
	push	word ptr [bp-0Ah]	;@73E65
	xor	ax, ax	;@73E68
	push	ax	;@73E6A
	db	9Ah, 0B6h, 0, 0D8h, 2	; lcall 0x2d8, 0xb6	;@73E6B
	push	ax	;@73E70
	db	9Ah, 98h, 0, 38h, 2	; lcall 0x238, 0x98	;@73E71
	jmp	@@11	;@73E76
@@14:	push	word ptr [bp-6]	;@73E78
	mov	ax, 0Bh	;@73E7B
	push	ax	;@73E7E
	push	word ptr [bp-0Ch]	;@73E7F
	push	word ptr [bp-0Ah]	;@73E82
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@73E85
	push	ax	;@73E8A
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@73E8B
	mov	word ptr [bp-6], ax	;@73E90
@@15:	mov	es, word ptr ds:[7AC0h]	;@73E93
	mov	di, word ptr es:[di]	;@73E97
@@16:	or	di, di	;@73E9A
	je	@@17	;@73E9C
	jmp	@@8	;@73E9E
@@17:	push	word ptr [bp-6]	;@73EA1
	push	word ptr [bp-8]	;@73EA4
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@73EA7
	push	ax	;@73EAC
	mov	ax, 1Dh	;@73EAD
	push	ax	;@73EB0
	push	word ptr [bp-4]	;@73EB1
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@73EB4
	push	ax	;@73EB9
	db	9Ah, 2Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x2f	;@73EBA
	push	ax	;@73EBF
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@73EC0
	pop	di	;@73EC5
	pop	si	;@73EC6
	mov	sp, bp	;@73EC7
	pop	bp	;@73EC9
	retf	4	;@73ECA
BUILD_COPY_CTOR_BODY:	push	bp	;@73ECD
	mov	bp, sp	;@73ECE
	sub	sp, 12h	;@73ED0
	push	si	;@73ED3
	push	di	;@73ED4
	mov	bx, word ptr [bp+6]	;@73ED5
	mov	es, word ptr ds:[65B6h]	;@73ED8
	mov	ax, word ptr es:[bx+9]	;@73EDC
	mov	word ptr [bp-12h], ax	;@73EE0
	mov	bx, word ptr [bp-12h]	;@73EE3
	mov	es, word ptr ds:[6644h]	;@73EE6
	push	word ptr es:[bx+4]	;@73EEA
	mov	bx, word ptr ds:[65B4h]	;@73EEE
	mov	es, word ptr ds:[7A46h]	;@73EF2
	push	word ptr es:[bx+4]	;@73EF6
	db	9Ah, 7Fh, 0, 28h, 3	; lcall 0x328, 0x7f	;@73EFA
	mov	word ptr [bp-6], ax	;@73EFF
	mov	es, word ptr ds:[6644h]	;@73F02
	mov	bx, word ptr [bp-12h]	;@73F06
	mov	ax, word ptr es:[bx]	;@73F09
	mov	word ptr [bp-12h], ax	;@73F0C
	mov	bx, word ptr [bp-12h]	;@73F0F
	push	word ptr es:[bx+4]	;@73F12
	mov	bx, word ptr ds:[65B4h]	;@73F16
	mov	es, word ptr ds:[7A46h]	;@73F1A
	push	word ptr es:[bx+4]	;@73F1E
	db	9Ah, 7Fh, 0, 28h, 3	; lcall 0x328, 0x7f	;@73F22
	mov	word ptr [bp-2], ax	;@73F27
	mov	bx, word ptr [bp+8]	;@73F2A
	mov	es, word ptr ds:[65B6h]	;@73F2D
	mov	bx, word ptr es:[bx+5]	;@73F31
	mov	es, word ptr ds:[615Ah]	;@73F35
	test	word ptr es:[bx+18h], 4	;@73F39
	je	@@1	;@73F3F
	mov	word ptr [bp-4], ax	;@73F41
	mov	es, word ptr ds:[6644h]	;@73F44
	mov	bx, word ptr [bp-12h]	;@73F48
	mov	bx, word ptr es:[bx]	;@73F4B
	push	word ptr es:[bx+4]	;@73F4E
	mov	bx, word ptr ds:[65B4h]	;@73F52
	mov	es, word ptr ds:[7A46h]	;@73F56
	push	word ptr es:[bx+4]	;@73F5A
	db	9Ah, 7Fh, 0, 28h, 3	; lcall 0x328, 0x7f	;@73F5E
	mov	word ptr [bp-2], ax	;@73F63
	jmp	short @@2	;@73F66
@@1:	mov	word ptr [bp-4], 0	;@73F68
@@2:	push	word ptr [bp-4]	;@73F6D
	xor	ax, ax	;@73F70
	push	ax	;@73F72
	db	9Ah, 43h, 0, 38h, 2	; lcall 0x238, 0x43	;@73F73
	mov	di, ax	;@73F78
	mov	bx, word ptr [bp+8]	;@73F7A
	mov	es, word ptr ds:[65B6h]	;@73F7D
	mov	bx, word ptr es:[bx+5]	;@73F81
	mov	es, word ptr ds:[615Ah]	;@73F85
	mov	si, word ptr es:[bx+0Ch]	;@73F89
	jmp	@@8	;@73F8D
@@3:	mov	es, word ptr ds:[6624h]	;@73F90
	mov	al, byte ptr es:[si+7]	;@73F94
	mov	ah, 0	;@73F98
	or	ax, ax	;@73F9A
	je	@@4	;@73F9C
	jmp	@@7	;@73F9E
@@4:	mov	bx, word ptr es:[si+2]	;@73FA1
	mov	es, word ptr ds:[65B6h]	;@73FA5
	test	byte ptr es:[bx+2], 4	;@73FA9
	je	@@5	;@73FAE
	push	word ptr [bp-6]	;@73FB0
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@73FB3
	jmp	short @@6	;@73FB8
@@5:	push	word ptr [bp-6]	;@73FBA
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@73FBD
	push	ax	;@73FC2
	mov	es, word ptr ds:[6624h]	;@73FC3
	push	word ptr es:[si+4]	;@73FC7
	push	word ptr es:[si+2]	;@73FCB
	db	9Ah, 0B6h, 0, 38h, 2	; lcall 0x238, 0xb6	;@73FCF
@@6:	mov	word ptr [bp-10h], ax	;@73FD4
	push	word ptr [bp-2]	;@73FD7
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@73FDA
	push	ax	;@73FDF
	mov	es, word ptr ds:[6624h]	;@73FE0
	push	word ptr es:[si+4]	;@73FE4
	push	word ptr es:[si+2]	;@73FE8
	db	9Ah, 0B6h, 0, 38h, 2	; lcall 0x238, 0xb6	;@73FEC
	mov	word ptr [bp-0Eh], ax	;@73FF1
	push	word ptr [bp-10h]	;@73FF4
	mov	es, word ptr ds:[6624h]	;@73FF7
	push	word ptr es:[si+2]	;@73FFB
	push	word ptr [bp-0Eh]	;@73FFF
	xor	ax, ax	;@74002
	push	ax	;@74004
	db	9Ah, 0B6h, 0, 0D8h, 2	; lcall 0x2d8, 0xb6	;@74005
	push	ax	;@7400A
	mov	al, 0	;@7400B
	push	ax	;@7400D
	mov	al, 1	;@7400E
	push	ax	;@74010
	db	9Ah, 0C0h, 0, 38h, 2	; lcall 0x238, 0xc0	;@74011
	mov	word ptr [bp-8], ax	;@74016
	push	di	;@74019
	push	word ptr [bp-8]	;@7401A
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@7401D
	mov	di, ax	;@74022
@@7:	mov	es, word ptr ds:[6624h]	;@74024
	mov	si, word ptr es:[si]	;@74028
@@8:	or	si, si	;@7402B
	je	@@9	;@7402D
	jmp	@@3	;@7402F
@@9:	mov	bx, word ptr [bp+8]	;@74032
	mov	es, word ptr ds:[65B6h]	;@74035
	mov	bx, word ptr es:[bx+5]	;@74039
	mov	es, word ptr ds:[615Ah]	;@7403D
	mov	ax, word ptr es:[bx+2]	;@74041
	jmp	@@14	;@74045
@@10:	mov	bx, word ptr [bp-0Ah]	;@74048
	mov	es, word ptr ds:[7AC0h]	;@7404B
	test	byte ptr es:[bx+4], 3	;@7404F
	jne	@@13	;@74054
	mov	al, byte ptr es:[bx+4]	;@74056
	mov	ah, 0	;@7405A
	test	ax, 0A0h	;@7405C
	jne	@@13	;@7405F
	push	word ptr [bp-0Ah]	;@74061
	push	word ptr [bp-6]	;@74064
	call	MAKE_MEMBER_ACCESS	;@74067
	mov	word ptr [bp-10h], ax	;@7406A
	push	word ptr [bp-0Ah]	;@7406D
	push	word ptr [bp-2]	;@74070
	call	MAKE_MEMBER_ACCESS	;@74073
	mov	word ptr [bp-0Eh], ax	;@74076
	mov	bx, word ptr [bp-0Ah]	;@74079
	mov	es, word ptr ds:[7AC0h]	;@7407C
	mov	ax, word ptr es:[bx+8]	;@74080
	mov	word ptr [bp-0Ch], ax	;@74084
	mov	bx, word ptr [bp-0Ch]	;@74087
	mov	es, word ptr ds:[65B6h]	;@7408A
	test	byte ptr es:[bx+2], 4	;@7408E
	je	@@11	;@74093
	cmp	word ptr es:[bx], 11h	;@74095
	jne	@@11	;@74099
	push	di	;@7409B
	mov	ax, 5	;@7409C
	push	ax	;@7409F
	push	word ptr [bp-10h]	;@740A0
	push	word ptr [bp-0Eh]	;@740A3
	push	word ptr [bp-0Ch]	;@740A6
	call	COPY_VECTOR_ELEMENTS	;@740A9
	jmp	short @@12	;@740AC
@@11:	push	di	;@740AE
	push	word ptr [bp-10h]	;@740AF
	push	word ptr [bp-0Ch]	;@740B2
	push	word ptr [bp-0Eh]	;@740B5
	xor	ax, ax	;@740B8
	push	ax	;@740BA
	db	9Ah, 0B6h, 0, 0D8h, 2	; lcall 0x2d8, 0xb6	;@740BB
	push	ax	;@740C0
	mov	al, 0	;@740C1
	push	ax	;@740C3
	push	ax	;@740C4
	db	9Ah, 0C0h, 0, 38h, 2	; lcall 0x238, 0xc0	;@740C5
@@12:	push	ax	;@740CA
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@740CB
	mov	di, ax	;@740D0
@@13:	mov	es, word ptr ds:[7AC0h]	;@740D2
	mov	bx, word ptr [bp-0Ah]	;@740D6
	mov	ax, word ptr es:[bx]	;@740D9
@@14:	mov	word ptr [bp-0Ah], ax	;@740DC
	cmp	word ptr [bp-0Ah], 0	;@740DF
	je	@@15	;@740E3
	jmp	@@10	;@740E5
@@15:	push	di	;@740E8
	push	word ptr [bp-6]	;@740E9
	push	word ptr [bp+8]	;@740EC
	db	9Ah, 0EDh, 0, 38h, 2	; lcall 0x238, 0xed	;@740EF
	push	ax	;@740F4
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@740F5
	mov	di, ax	;@740FA
	push	di	;@740FC
	mov	ax, 1Dh	;@740FD
	push	ax	;@74100
	push	word ptr [bp-6]	;@74101
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@74104
	push	ax	;@74109
	db	9Ah, 2Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x2f	;@7410A
	push	ax	;@7410F
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@74110
	mov	di, ax	;@74115
	pop	di	;@74117
	pop	si	;@74118
	mov	sp, bp	;@74119
	pop	bp	;@7411B
	retf	4	;@7411C
BUILD_DEFAULT_CTOR_BODY:	push	bp	;@7411F
	mov	bp, sp	;@74120
	sub	sp, 4	;@74122
	push	si	;@74125
	push	di	;@74126
	mov	bx, word ptr [bp+6]	;@74127
	mov	es, word ptr ds:[65B6h]	;@7412A
	mov	di, word ptr es:[bx+9]	;@7412E
	mov	es, word ptr ds:[6644h]	;@74132
	push	word ptr es:[di+4]	;@74136
	mov	bx, word ptr ds:[65B4h]	;@7413A
	mov	es, word ptr ds:[7A46h]	;@7413E
	push	word ptr es:[bx+4]	;@74142
	db	9Ah, 7Fh, 0, 28h, 3	; lcall 0x328, 0x7f	;@74146
	mov	word ptr [bp-2], ax	;@7414B
	mov	bx, word ptr [bp+8]	;@7414E
	mov	es, word ptr ds:[65B6h]	;@74151
	mov	bx, word ptr es:[bx+5]	;@74155
	mov	es, word ptr ds:[615Ah]	;@74159
	test	word ptr es:[bx+18h], 4	;@7415D
	je	@@1	;@74163
	mov	es, word ptr ds:[6644h]	;@74165
	mov	bx, word ptr es:[di]	;@74169
	push	word ptr es:[bx+4]	;@7416C
	mov	bx, word ptr ds:[65B4h]	;@74170
	mov	es, word ptr ds:[7A46h]	;@74174
	push	word ptr es:[bx+4]	;@74178
	db	9Ah, 7Fh, 0, 28h, 3	; lcall 0x328, 0x7f	;@7417C
	mov	word ptr [bp-4], ax	;@74181
	jmp	short @@2	;@74184
@@1:	mov	word ptr [bp-4], 0	;@74186
@@2:	push	word ptr [bp-4]	;@7418B
	xor	ax, ax	;@7418E
	push	ax	;@74190
	db	9Ah, 43h, 0, 38h, 2	; lcall 0x238, 0x43	;@74191
	mov	si, ax	;@74196
	or	si, si	;@74198
	je	@@3	;@7419A
	mov	ax, 6Bh	;@7419C
	push	ax	;@7419F
	push	word ptr [bp-4]	;@741A0
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@741A3
	push	ax	;@741A8
	push	word ptr ds:[60E4h]	;@741A9
	xor	ax, ax	;@741AD
	xor	dx, dx	;@741AF
	push	ax	;@741B1
	push	dx	;@741B2
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@741B3
	push	ax	;@741B8
	push	si	;@741B9
	db	9Ah, 39h, 0, 0D8h, 2	; lcall 0x2d8, 0x39	;@741BA
	mov	si, ax	;@741BF
@@3:	push	si	;@741C1
	mov	al, 0	;@741C2
	push	ax	;@741C4
	xor	ax, ax	;@741C5
	push	ax	;@741C7
	db	9Ah, 2Fh, 0, 38h, 2	; lcall 0x238, 0x2f	;@741C8
	push	ax	;@741CD
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@741CE
	mov	si, ax	;@741D3
	push	si	;@741D5
	xor	ax, ax	;@741D6
	push	ax	;@741D8
	db	9Ah, 0C5h, 0, 38h, 2	; lcall 0x238, 0xc5	;@741D9
	push	ax	;@741DE
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@741DF
	mov	si, ax	;@741E4
	push	si	;@741E6
	push	word ptr [bp-2]	;@741E7
	push	word ptr [bp+8]	;@741EA
	db	9Ah, 0EDh, 0, 38h, 2	; lcall 0x238, 0xed	;@741ED
	push	ax	;@741F2
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@741F3
	mov	si, ax	;@741F8
	push	si	;@741FA
	mov	ax, 1Dh	;@741FB
	push	ax	;@741FE
	push	word ptr [bp-2]	;@741FF
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@74202
	push	ax	;@74207
	db	9Ah, 2Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x2f	;@74208
	push	ax	;@7420D
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@7420E
	mov	si, ax	;@74213
	pop	di	;@74215
	pop	si	;@74216
	mov	sp, bp	;@74217
	pop	bp	;@74219
	retf	4	;@7421A
BUILD_IMPLICIT_DESTRUCTOR:	push	bp	;@7421D
	mov	bp, sp	;@7421E
	sub	sp, 4	;@74220
	push	si	;@74223
	mov	bx, word ptr [bp+6]	;@74224
	mov	es, word ptr ds:[65B6h]	;@74227
	mov	si, word ptr es:[bx+9]	;@7422B
	mov	es, word ptr ds:[6644h]	;@7422F
	push	word ptr es:[si+4]	;@74233
	mov	bx, word ptr ds:[65B4h]	;@74237
	mov	es, word ptr ds:[7A46h]	;@7423B
	push	word ptr es:[bx+4]	;@7423F
	db	9Ah, 7Fh, 0, 28h, 3	; lcall 0x328, 0x7f	;@74243
	mov	word ptr [bp-2], ax	;@74248
	mov	es, word ptr ds:[6644h]	;@7424B
	mov	bx, word ptr es:[si]	;@7424F
	push	word ptr es:[bx+4]	;@74252
	mov	bx, word ptr ds:[65B4h]	;@74256
	mov	es, word ptr ds:[7A46h]	;@7425A
	push	word ptr es:[bx+4]	;@7425E
	db	9Ah, 7Fh, 0, 28h, 3	; lcall 0x328, 0x7f	;@74262
	mov	word ptr [bp-4], ax	;@74267
	push	word ptr [bp+8]	;@7426A
	push	word ptr [bp-2]	;@7426D
	mov	al, 1	;@74270
	push	ax	;@74272
	push	word ptr [bp-4]	;@74273
	db	9Ah, 34h, 0, 38h, 2	; lcall 0x238, 0x34	;@74276
	pop	si	;@7427B
	mov	sp, bp	;@7427C
	pop	bp	;@7427E
	retf	4	;@7427F
	push	bp	;@74282
	mov	bp, sp	;@74283
	push	si	;@74285
	push	di	;@74286
	mov	si, word ptr [bp+6]	;@74287
	mov	es, word ptr ds:[662Ch]	;@7428A
	mov	bx, word ptr es:[si]	;@7428E
	mov	di, word ptr es:[bx+4]	;@74291
	mov	bx, word ptr es:[si+0Dh]	;@74295
	cmp	bx, 3	;@74299
	ja	@@6	;@7429C
	shl	bx, 1	;@7429E
	jmp	word ptr cs:[bx+0C48h]	;@742A0
	push	di	;@742A5
	call	CHECK_ASSIGN_MEMBERS	;@742A6
	or	al, al	;@742A9
	je	@@1	;@742AB
	push	di	;@742AD
	mov	es, word ptr ds:[662Ch]	;@742AE
	push	word ptr es:[si+4]	;@742B2
	push	cs	;@742B6
	call	BUILD_ASSIGN_BODY	;@742B7
	jmp	short @@3	;@742BA
@@1:	xor	ax, ax	;@742BC
	push	ax	;@742BE
	push	ax	;@742BF
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@742C0
@@2:	jmp	short @@7	;@742C5
	push	di	;@742C7
	call	CHECK_COPY_CTOR_MEMBERS	;@742C8
	or	al, al	;@742CB
	je	@@4	;@742CD
	push	di	;@742CF
	mov	es, word ptr ds:[662Ch]	;@742D0
	push	word ptr es:[si+4]	;@742D4
	push	cs	;@742D8
	call	BUILD_COPY_CTOR_BODY	;@742D9
@@3:	jmp	@@2	;@742DC
@@4:	jmp	@@1	;@742DE
	db	0EBh, 0E3h	;@742E0
	push	di	;@742E2
	mov	es, word ptr ds:[662Ch]	;@742E3
	push	word ptr es:[si+4]	;@742E7
	push	cs	;@742EB
	call	BUILD_DEFAULT_CTOR_BODY	;@742EC
	jmp	short @@5	;@742EF
	push	di	;@742F1
	mov	es, word ptr ds:[662Ch]	;@742F2
	push	word ptr es:[si+4]	;@742F6
	push	cs	;@742FA
	call	BUILD_IMPLICIT_DESTRUCTOR	;@742FB
@@5:	jmp	short @@7	;@742FE
@@6:	xor	ax, ax	;@74300
@@7:	pop	di	;@74302
	pop	si	;@74303
	pop	bp	;@74304
	retf	2	;@74305
	db	0E5h, 0Bh, 7, 0Ch, 22h, 0Ch, 31h, 0Ch	;@74308
O167	ends

G74310	segment byte public 'CODE'
	db	0D7h, 3, 90h, 3, 59h, 3, 53h, 3, 4Dh, 3, 42h, 3, 3Ah, 3, 2Eh, 3	;@74310
	db	1Eh, 3, 17h, 3, 0Ch, 3, 6, 3, 0F5h, 2, 0DFh, 2, 0D1h, 2, 61h, 2
	db	25h, 2, 0F2h, 1, 0ECh, 1, 0E3h, 1, 0ACh, 1, 66h, 1, 0Fh, 1, 0C9h
	db	0, 8Eh, 0, 7Eh, 0, 61h, 0, 54h, 0, 0FDh, 7, 0F7h, 7, 0EAh, 7, 0CEh
	db	7, 0C8h, 7, 0B4h, 7, 0AEh, 7, 81h, 7, 7Bh, 7, 64h, 7, 0BCh, 6
	db	0B6h, 6, 9Fh, 6, 99h, 6, 93h, 6, 68h, 6, 56h, 6, 4Bh, 6, 39h, 6
	db	2Fh, 6, 20h, 6, 0Eh, 6, 3, 6, 0F4h, 5, 0E2h, 5, 0ACh, 5, 8Ah, 5
	db	3Dh, 5, 2Ch, 5, 15h, 5, 0Fh, 5, 9, 5, 0FEh, 4, 0F6h, 4, 0EAh, 4
	db	0DAh, 4, 0D3h, 4, 0C8h, 4, 0C2h, 4, 0B1h, 4, 0ABh, 4, 98h, 4, 8Ah
	db	4, 62h, 4, 0B9h, 0Bh, 0A5h, 0Bh, 86h, 0Bh, 51h, 0Bh, 4Bh, 0Bh
	db	45h, 0Bh, 36h, 0Bh, 30h, 0Bh, 22h, 0Bh, 1Ch, 0Bh, 11h, 0Bh, 0Bh
	db	0Bh, 0FDh, 0Ah, 0F6h, 0Ah, 0E6h, 0Ah, 0D4h, 0Ah, 0BFh, 0Ah, 89h
	db	0Ah, 53h, 0Ah, 4Dh, 0Ah, 47h, 0Ah, 38h, 0Ah, 32h, 0Ah, 0Eh, 0Ah
	db	8, 0Ah, 0FEh, 9, 60h, 9, 54h, 9, 48h, 9, 2Fh, 9, 1Dh, 9, 12h, 9
	db	0, 9, 0F6h, 8, 0B6h, 8, 0A1h, 8, 65h, 8, 3Dh, 8, 3, 8, 3, 0Ch
G74310	ends

O168	segment para public 'CODE'
	assume	cs:O168
MEMBER_RESULT_TYPE:	inc	bp	;@743F0
	push	bp	;@743F1
	mov	bp, sp	;@743F2
	push	si	;@743F4
	mov	si, word ptr [bp+4]	;@743F5
	mov	es, word ptr ds:[7AC0h]	;@743F8
	mov	al, byte ptr es:[si+4]	;@743FC
	mov	ah, 0	;@74400
	and	ax, 3	;@74402
	or	ax, ax	;@74405
	je	@@1	;@74407
	cmp	ax, 1	;@74409
	je	@@2	;@7440C
	jmp	short @@3	;@7440E
@@1:	mov	es, word ptr ds:[7AC0h]	;@74410
	mov	ax, word ptr es:[si+0Ah]	;@74414
	jmp	short @@4	;@74418
@@2:	jmp	@@1	;@7441A
@@3:	mov	es, word ptr ds:[7AC0h]	;@7441C
	mov	bx, word ptr es:[si+6]	;@74420
	mov	es, word ptr ds:[662Ch]	;@74424
	mov	bx, word ptr es:[bx]	;@74428
	mov	ax, word ptr es:[bx+4]	;@7442B
@@4:	pop	si	;@7442F
	pop	bp	;@74430
	dec	bp	;@74431
	ret	2	;@74432
@@5:	push	bp	;@74435
	mov	bp, sp	;@74436
	sub	sp, 0Ch	;@74438
	push	si	;@7443B
	push	di	;@7443C
	mov	word ptr [bp-2], 0	;@7443D
	push	word ptr [bp+14h]	;@74442
	push	word ptr [bp+12h]	;@74445
	db	9Ah, 0C5h, 0, 28h, 3	; lcall 0x328, 0xc5	;@74448
	mov	si, ax	;@7444D
	mov	word ptr [bp-4], 0	;@7444F
	cmp	byte ptr ds:[64BCh], 0	;@74454
	jne	@@6	;@74459
	jmp	@@17	;@7445B
@@6:	or	si, si	;@7445E
	je	@@7	;@74460
	jmp	@@17	;@74462
@@7:	mov	bx, word ptr [bp+12h]	;@74465
	mov	es, word ptr ds:[65B6h]	;@74468
	mov	bx, word ptr es:[bx+5]	;@7446C
	mov	es, word ptr ds:[615Ah]	;@74470
	mov	di, word ptr es:[bx+0Ch]	;@74474
	jmp	@@16	;@74478
@@8:	push	word ptr [bp+14h]	;@7447B
	mov	es, word ptr ds:[6624h]	;@7447E
	push	word ptr es:[di+2]	;@74482
	push	ss	;@74486
	lea	ax, [bp-2]	;@74487
	push	ax	;@7448A
	push	ss	;@7448B
	lea	ax, [bp-6]	;@7448C
	push	ax	;@7448F
	push	ss	;@74490
	lea	ax, [bp-8]	;@74491
	push	ax	;@74494
	push	cs	;@74495
	call	@@5	;@74496
	cmp	word ptr [bp-2], 0	;@74499
	je	@@9	;@7449D
	mov	si, word ptr [bp-6]	;@7449F
	jmp	@@17	;@744A2
@@9:	cmp	word ptr [bp-6], 0	;@744A5
	jne	@@10	;@744A9
	jmp	@@15	;@744AB
@@10:	mov	es, word ptr ds:[6624h]	;@744AE
	mov	al, byte ptr es:[di+7]	;@744B2
	mov	ah, 0	;@744B6
	or	word ptr [bp-8], ax	;@744B8
	or	si, si	;@744BB
	jne	@@11	;@744BD
	mov	si, word ptr [bp-6]	;@744BF
	mov	ax, word ptr [bp-8]	;@744C2
	mov	word ptr [bp-4], ax	;@744C5
	jmp	@@15	;@744C8
@@11:	cmp	word ptr [bp-4], 0	;@744CB
	je	@@12	;@744CF
	cmp	si, word ptr [bp-6]	;@744D1
	je	@@15	;@744D4
@@12:	mov	ax, word ptr [bp-4]	;@744D6
	cmp	ax, word ptr [bp-8]	;@744D9
	je	@@14	;@744DC
	mov	es, word ptr ds:[7AC0h]	;@744DE
	mov	al, byte ptr es:[si+4]	;@744E2
	mov	ah, 0	;@744E6
	and	ax, 3	;@744E8
	cmp	ax, 3	;@744EB
	jne	@@14	;@744EE
	mov	bx, word ptr [bp-6]	;@744F0
	mov	al, byte ptr es:[bx+4]	;@744F3
	mov	ah, 0	;@744F7
	and	ax, 3	;@744F9
	cmp	ax, 3	;@744FC
	jne	@@14	;@744FF
	push	si	;@74501
	call	MEMBER_RESULT_TYPE	;@74502
	mov	word ptr [bp-0Ah], ax	;@74505
	push	word ptr [bp-6]	;@74508
	call	MEMBER_RESULT_TYPE	;@7450B
	mov	word ptr [bp-0Ch], ax	;@7450E
	cmp	word ptr [bp-8], 0	;@74511
	je	@@13	;@74515
	push	word ptr [bp-0Ch]	;@74517
	push	word ptr [bp-0Ah]	;@7451A
	mov	al, 0	;@7451D
	push	ax	;@7451F
	db	9Ah, 0A2h, 0, 38h, 2	; lcall 0x238, 0xa2	;@74520
	or	al, al	;@74525
	jne	@@15	;@74527
@@13:	cmp	word ptr [bp-4], 0	;@74529
	je	@@14	;@7452D
	push	word ptr [bp-0Ah]	;@7452F
	push	word ptr [bp-0Ch]	;@74532
	mov	al, 0	;@74535
	push	ax	;@74537
	db	9Ah, 0A2h, 0, 38h, 2	; lcall 0x238, 0xa2	;@74538
	or	al, al	;@7453D
	je	@@14	;@7453F
	mov	si, word ptr [bp-6]	;@74541
	mov	word ptr [bp-4], 0	;@74544
	jmp	short @@15	;@74549
@@14:	mov	ax, word ptr [bp+12h]	;@7454B
	mov	word ptr [bp-2], ax	;@7454E
	jmp	short @@17	;@74551
@@15:	mov	es, word ptr ds:[6624h]	;@74553
	mov	di, word ptr es:[di]	;@74557
@@16:	or	di, di	;@7455A
	je	@@17	;@7455C
	jmp	@@8	;@7455E
@@17:	les	bx, dword ptr [bp+0Ah]	;@74561
	mov	word ptr es:[bx], si	;@74564
	les	bx, dword ptr [bp+0Eh]	;@74567
	mov	ax, word ptr [bp-2]	;@7456A
	mov	word ptr es:[bx], ax	;@7456D
	les	bx, dword ptr [bp+6]	;@74570
	mov	ax, word ptr [bp-4]	;@74573
	mov	word ptr es:[bx], ax	;@74576
	pop	di	;@74579
	pop	si	;@7457A
	mov	sp, bp	;@7457B
	pop	bp	;@7457D
	retf	10h	;@7457E
	push	bp	;@74581
	mov	bp, sp	;@74582
	sub	sp, 6	;@74584
	push	word ptr [bp+8]	;@74587
	push	word ptr [bp+6]	;@7458A
	push	ss	;@7458D
	lea	ax, [bp-4]	;@7458E
	push	ax	;@74591
	push	ss	;@74592
	lea	ax, [bp-2]	;@74593
	push	ax	;@74596
	push	ss	;@74597
	lea	ax, [bp-6]	;@74598
	push	ax	;@7459B
	push	cs	;@7459C
	call	@@5	;@7459D
	cmp	word ptr [bp-4], 0	;@745A0
	je	@@18	;@745A4
	mov	ax, 65h	;@745A6
	push	ax	;@745A9
	push	word ptr [bp-2]	;@745AA
	db	9Ah, 48h, 0, 88h, 2	; lcall 0x288, 0x48	;@745AD
	push	dx	;@745B2
	push	ax	;@745B3
	push	word ptr [bp-4]	;@745B4
	db	9Ah, 48h, 0, 0C8h, 2	; lcall 0x2c8, 0x48	;@745B7
	push	dx	;@745BC
	push	ax	;@745BD
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@745BE
@@18:	mov	ax, word ptr [bp-2]	;@745C3
	mov	sp, bp	;@745C6
	pop	bp	;@745C8
	retf	4	;@745C9
	push	bp	;@745CC
	mov	bp, sp	;@745CD
	sub	sp, 6	;@745CF
	push	word ptr [bp+8]	;@745D2
	push	word ptr [bp+6]	;@745D5
	push	ss	;@745D8
	lea	ax, [bp-4]	;@745D9
	push	ax	;@745DC
	push	ss	;@745DD
	lea	ax, [bp-2]	;@745DE
	push	ax	;@745E1
	push	ss	;@745E2
	lea	ax, [bp-6]	;@745E3
	push	ax	;@745E6
	push	cs	;@745E7
	call	@@5	;@745E8
	mov	ax, word ptr [bp-2]	;@745EB
	mov	sp, bp	;@745EE
	pop	bp	;@745F0
	retf	4	;@745F1
ACCESS_MODE_VIA_BASES:	push	bp	;@745F4
	mov	bp, sp	;@745F5
	sub	sp, 6	;@745F7
	push	si	;@745FA
	push	di	;@745FB
	mov	di, word ptr [bp+6]	;@745FC
	push	di	;@745FF
	push	word ptr [bp+8]	;@74600
	mov	ax, 1	;@74603
	push	ax	;@74606
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@74607
	or	al, al	;@7460C
	jne	@@1	;@7460E
	push	word ptr [bp+8]	;@74610
	push	di	;@74613
	mov	al, 0	;@74614
	push	ax	;@74616
	db	9Ah, 0A2h, 0, 38h, 2	; lcall 0x238, 0xa2	;@74617
	mov	ah, 0	;@7461C
	or	ax, ax	;@7461E
	jne	@@2	;@74620
@@1:	mov	ax, word ptr [bp+0Ch]	;@74622
	jmp	@@12	;@74625
@@2:	mov	es, word ptr ds:[65B6h]	;@74628
	mov	bx, word ptr es:[di+5]	;@7462C
	mov	es, word ptr ds:[615Ah]	;@74630
	mov	ax, word ptr es:[bx+0Eh]	;@74634
	mov	word ptr [bp-6], ax	;@74638
	mov	es, word ptr ds:[65FEh]	;@7463B
	mov	ax, word ptr [bp+0Ah]	;@7463F
	mov	word ptr es:[2], ax	;@74642
	jmp	short @@4	;@74646
@@3:	mov	es, word ptr ds:[65FEh]	;@74648
	mov	bx, word ptr [bp-6]	;@7464C
	mov	ax, word ptr es:[bx]	;@7464F
	mov	word ptr [bp-6], ax	;@74652
@@4:	mov	bx, word ptr [bp-6]	;@74655
	mov	es, word ptr ds:[65FEh]	;@74658
	mov	ax, word ptr es:[bx+2]	;@7465C
	cmp	ax, word ptr [bp+0Ah]	;@74660
	jne	@@3	;@74663
	cmp	word ptr [bp-6], 0	;@74665
	je	@@5	;@74669
	jmp	@@1	;@7466B
@@5:	mov	word ptr [bp-2], 3	;@7466D
	mov	es, word ptr ds:[65B6h]	;@74672
	mov	bx, word ptr es:[di+5]	;@74676
	mov	es, word ptr ds:[615Ah]	;@7467A
	mov	si, word ptr es:[bx+0Ch]	;@7467E
	jmp	short @@10	;@74682
@@6:	push	word ptr [bp+0Ch]	;@74684
	push	word ptr [bp+0Ah]	;@74687
	push	word ptr [bp+8]	;@7468A
	mov	es, word ptr ds:[6624h]	;@7468D
	push	word ptr es:[si+2]	;@74691
	push	cs	;@74695
	call	ACCESS_MODE_VIA_BASES	;@74696
	mov	word ptr [bp-4], ax	;@74699
	cmp	word ptr [bp-4], 1	;@7469C
	jle	@@7	;@746A0
	mov	word ptr [bp-4], 3	;@746A2
	jmp	short @@8	;@746A7
@@7:	mov	es, word ptr ds:[6624h]	;@746A9
	mov	al, byte ptr es:[si+6]	;@746AD
	mov	ah, 0	;@746B1
	or	ax, ax	;@746B3
	jne	@@8	;@746B5
	mov	word ptr [bp-4], 2	;@746B7
@@8:	mov	ax, word ptr [bp-4]	;@746BC
	cmp	ax, word ptr [bp-2]	;@746BF
	jge	@@9	;@746C2
	mov	word ptr [bp-2], ax	;@746C4
@@9:	mov	es, word ptr ds:[6624h]	;@746C7
	mov	si, word ptr es:[si]	;@746CB
@@10:	or	si, si	;@746CE
	je	@@11	;@746D0
	cmp	word ptr [bp-2], 0	;@746D2
	jg	@@6	;@746D6
@@11:	mov	ax, word ptr [bp-2]	;@746D8
@@12:	pop	di	;@746DB
	pop	si	;@746DC
	mov	sp, bp	;@746DD
	pop	bp	;@746DF
	retf	8	;@746E0
L746E3:	push	bp	;@746E3
	mov	bp, sp	;@746E4
	push	si	;@746E6
	push	di	;@746E7
	mov	di, word ptr [bp+6]	;@746E8
	mov	si, word ptr ds:[60FCh]	;@746EB
	mov	es, word ptr ds:[6606h]	;@746EF
	mov	word ptr es:[2], di	;@746F3
	mov	si, word ptr ds:[60FCh]	;@746F8
	jmp	short @@2	;@746FC
@@1:	mov	es, word ptr ds:[6606h]	;@746FE
	mov	si, word ptr es:[si]	;@74702
@@2:	mov	es, word ptr ds:[6606h]	;@74705
	cmp	word ptr es:[si+2], di	;@74709
	jne	@@1	;@7470D
	or	si, si	;@7470F
	jne	@@5	;@74711
	cmp	word ptr ds:[6654h], 0	;@74713
	je	@@5	;@74718
	mov	bx, word ptr ds:[6654h]	;@7471A
	mov	es, word ptr ds:[65B6h]	;@7471E
	mov	bx, word ptr es:[bx+5]	;@74722
	mov	es, word ptr ds:[615Ah]	;@74726
	mov	si, word ptr es:[bx+0Ah]	;@7472A
	jmp	short @@4	;@7472E
@@3:	mov	es, word ptr ds:[6606h]	;@74730
	mov	si, word ptr es:[si]	;@74734
@@4:	mov	es, word ptr ds:[6606h]	;@74737
	cmp	word ptr es:[si+2], di	;@7473B
	jne	@@3	;@7473F
@@5:	or	si, si	;@74741
	je	@@6	;@74743
	mov	ax, 1	;@74745
	jmp	short @@7	;@74748
@@6:	xor	ax, ax	;@7474A
@@7:	pop	di	;@7474C
	pop	si	;@7474D
	pop	bp	;@7474E
	retf	2	;@7474F
ACCESS_ALLOWED:	push	bp	;@74752
	mov	bp, sp	;@74753
	push	si	;@74755
	push	di	;@74756
	mov	si, word ptr [bp+0Ah]	;@74757
	mov	di, word ptr [bp+8]	;@7475A
	or	di, di	;@7475D
	je	@@1	;@7475F
	cmp	si, 4	;@74761
	jne	@@2	;@74764
@@1:	mov	al, 1	;@74766
	jmp	@@17	;@74768
@@2:	mov	es, word ptr ds:[65B6h]	;@7476B
	mov	bx, word ptr es:[di+5]	;@7476F
	mov	es, word ptr ds:[615Ah]	;@74773
	push	word ptr es:[bx+6]	;@74777
	push	cs	;@7477B
	call	L746E3	;@7477C
	or	al, al	;@7477F
	je	@@6	;@74781
	cmp	word ptr [bp+6], 0	;@74783
	je	@@3	;@74787
	push	di	;@74789
	push	word ptr [bp+6]	;@7478A
	mov	al, 0	;@7478D
	push	ax	;@7478F
	db	9Ah, 0A2h, 0, 38h, 2	; lcall 0x238, 0xa2	;@74790
	or	al, al	;@74795
	je	@@6	;@74797
@@3:	cmp	si, 3	;@74799
	je	@@5	;@7479C
@@4:	mov	ax, 1	;@7479E
	jmp	@@15	;@747A1
@@5:	jmp	@@14	;@747A4
	db	0E9h, 0A1h, 0	;@747A7
@@6:	push	si	;@747AA
	push	word ptr [bp+0Ch]	;@747AB
	push	di	;@747AE
	push	word ptr [bp+6]	;@747AF
	push	cs	;@747B2
	call	ACCESS_MODE_VIA_BASES	;@747B3
	mov	si, ax	;@747B6
	or	si, si	;@747B8
	jne	@@7	;@747BA
	jmp	@@1	;@747BC
@@7:	cmp	word ptr ds:[6654h], 0	;@747BE
	je	@@13	;@747C3
	push	word ptr ds:[6654h]	;@747C5
	push	di	;@747C9
	mov	ax, 1	;@747CA
	push	ax	;@747CD
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@747CE
	or	al, al	;@747D3
	jne	@@8	;@747D5
	push	word ptr ds:[6654h]	;@747D7
	push	word ptr [bp+6]	;@747DB
	mov	ax, 1	;@747DE
	push	ax	;@747E1
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@747E2
	or	al, al	;@747E7
	je	@@11	;@747E9
@@8:	cmp	si, 3	;@747EB
	je	@@10	;@747EE
@@9:	jmp	@@4	;@747F0
@@10:	jmp	short @@14	;@747F2
	db	0EBh, 55h	;@747F4
@@11:	push	di	;@747F6
	push	word ptr ds:[6654h]	;@747F7
	mov	al, 0	;@747FB
	push	ax	;@747FD
	db	9Ah, 0A2h, 0, 38h, 2	; lcall 0x238, 0xa2	;@747FE
	or	al, al	;@74803
	je	@@13	;@74805
	push	word ptr ds:[6654h]	;@74807
	push	word ptr [bp+6]	;@7480B
	mov	ax, 1	;@7480E
	push	ax	;@74811
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@74812
	or	al, al	;@74817
	je	@@13	;@74819
	cmp	si, 1	;@7481B
	jg	@@12	;@7481E
	jmp	@@4	;@74820
@@12:	jmp	short @@14	;@74823
	db	0EBh, 24h	;@74825
@@13:	mov	bx, word ptr [bp+6]	;@74827
	mov	es, word ptr ds:[65B6h]	;@7482A
	mov	bx, word ptr es:[bx+5]	;@7482E
	mov	es, word ptr ds:[615Ah]	;@74832
	push	word ptr es:[bx+6]	;@74836
	push	cs	;@7483A
	call	L746E3	;@7483B
	or	al, al	;@7483E
	je	@@16	;@74840
	cmp	si, 3	;@74842
	je	@@14	;@74845
	jmp	@@9	;@74847
@@14:	xor	ax, ax	;@74849
@@15:	jmp	short @@17	;@7484B
@@16:	mov	al, 0	;@7484D
@@17:	pop	di	;@7484F
	pop	si	;@74850
	pop	bp	;@74851
	retf	8	;@74852
	push	bp	;@74855
	mov	bp, sp	;@74856
	push	si	;@74858
	push	di	;@74859
	mov	si, word ptr [bp+8]	;@7485A
	mov	es, word ptr ds:[7AC0h]	;@7485D
	mov	al, byte ptr es:[si+4]	;@74861
	mov	ah, 0	;@74865
	and	ax, 3	;@74867
	mov	bx, ax	;@7486A
	cmp	bx, 3	;@7486C
	ja	@@19	;@7486F
	shl	bx, 1	;@74871
	jmp	word ptr cs:[bx+4C8h]	;@74873
@@18:	mov	es, word ptr ds:[7AC0h]	;@74878
	mov	di, word ptr es:[si+0Ah]	;@7487C
	jmp	short @@19	;@74880
	jmp	@@18	;@74882
	mov	es, word ptr ds:[7AC0h]	;@74884
	mov	bx, word ptr es:[si+6]	;@74888
	mov	es, word ptr ds:[662Ch]	;@7488C
	mov	bx, word ptr es:[bx]	;@74890
	mov	di, word ptr es:[bx+4]	;@74893
@@19:	push	si	;@74897
	mov	es, word ptr ds:[7AC0h]	;@74898
	mov	al, byte ptr es:[si+4]	;@7489C
	mov	ah, 0	;@748A0
	sar	ax, 1	;@748A2
	sar	ax, 1	;@748A4
	and	ax, 7	;@748A6
	push	ax	;@748A9
	push	di	;@748AA
	push	word ptr [bp+6]	;@748AB
	push	cs	;@748AE
	call	ACCESS_ALLOWED	;@748AF
	pop	di	;@748B2
	pop	si	;@748B3
	pop	bp	;@748B4
	retf	4	;@748B5
	db	88h, 4, 92h, 4, 94h, 4, 94h, 4	;@748B8
	push	bp	;@748C0
	mov	bp, sp	;@748C1
	dec	sp	;@748C3
	dec	sp	;@748C4
	push	si	;@748C5
	mov	si, word ptr [bp+8]	;@748C6
	mov	es, word ptr ds:[662Ch]	;@748C9
	push	word ptr es:[si+2]	;@748CD
	mov	bx, word ptr es:[si]	;@748D1
	push	word ptr es:[bx+4]	;@748D4
	db	9Ah, 0C5h, 0, 28h, 3	; lcall 0x328, 0xc5	;@748D8
	mov	word ptr [bp-2], ax	;@748DD
	push	word ptr [bp-2]	;@748E0
	mov	es, word ptr ds:[662Ch]	;@748E3
	mov	al, byte ptr es:[si+0Ch]	;@748E7
	mov	ah, 0	;@748EB
	sar	ax, 1	;@748ED
	sar	ax, 1	;@748EF
	push	ax	;@748F1
	mov	bx, word ptr es:[si]	;@748F2
	push	word ptr es:[bx+4]	;@748F5
	push	word ptr [bp+6]	;@748F9
	push	cs	;@748FC
	call	ACCESS_ALLOWED	;@748FD
	pop	si	;@74900
	mov	sp, bp	;@74901
	pop	bp	;@74903
	retf	4	;@74904
O168	ends

G74907	segment byte public 'CODE'
	db	0F5h, 3, 0E1h, 3, 0A3h, 3, 2Ah, 2, 1Ah, 2, 0D1h, 1, 0CAh, 1, 0C0h	;@74907
	db	1, 4Bh, 1, 33h, 1, 5Bh, 0, 0EBh, 4, 25h, 4, 11h, 4, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0
G74907	ends

O169	segment para public 'CODE'
	assume	cs:O169
L74930:	push	bp	;@74930
	mov	bp, sp	;@74931
	dec	sp	;@74933
	dec	sp	;@74934
	push	si	;@74935
	push	di	;@74936
	mov	ax, word ptr ds:[5944h]	;@74937
	mov	word ptr [bp-2], ax	;@7493A
	db	9Ah, 52h, 0, 80h, 4	; lcall 0x480, 0x52	;@7493D
	inc	ax	;@74942
	mov	si, ax	;@74943
	cmp	byte ptr [si], 0E6h	;@74945
	je	@@1	;@74948
	mov	word ptr ds:[5944h], 0FFFFh	;@7494A
@@1:	push	ds	;@74950
	mov	ax, 383Ah	;@74951
@@2:	push	ax	;@74954
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@74955
	xor	di, di	;@7495A
@@3:	mov	al, byte ptr [si]	;@7495C
	cbw	;@7495E
	push	ax	;@7495F
	db	9Ah, 39h, 0, 98h, 5	; lcall 0x598, 0x39	;@74960
	inc	di	;@74965
	inc	si	;@74966
	dec	word ptr [bp+6]	;@74967
	cmp	word ptr [bp+6], 1	;@7496A
	jle	@@4	;@7496E
	cmp	di, 14h	;@74970
	jl	@@3	;@74973
	push	ds	;@74975
	mov	ax, 3845h	;@74976
	jmp	@@2	;@74979
@@4:	push	ds	;@7497B
	mov	ax, 3853h	;@7497C
	push	ax	;@7497F
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@74980
	mov	ax, word ptr [bp-2]	;@74985
	mov	word ptr ds:[5944h], ax	;@74988
	pop	di	;@7498B
	pop	si	;@7498C
	mov	sp, bp	;@7498D
	pop	bp	;@7498F
	retf	2	;@74990
	push	bp	;@74993
	mov	bp, sp	;@74994
	sub	sp, 0Ch	;@74996
	push	si	;@74999
	push	di	;@7499A
	mov	bx, word ptr ds:[8810h]	;@7499B
	mov	es, word ptr ds:[7A46h]	;@7499F
	mov	ax, word ptr es:[bx+6]	;@749A3
	mov	word ptr [bp-8], ax	;@749A7
	mov	si, word ptr [bp-8]	;@749AA
	jmp	@@31	;@749AD
@@5:	mov	es, word ptr ds:[65DEh]	;@749B0
	test	word ptr es:[si+6], 0C0h	;@749B4
	jne	@@6	;@749BA
	jmp	@@30	;@749BC
@@6:	mov	es, word ptr ds:[65DEh]	;@749BF
	mov	al, byte ptr es:[si+5]	;@749C3
	mov	ah, 0	;@749C7
	cmp	ax, 1	;@749C9
	jne	@@7	;@749CC
	jmp	@@17	;@749CE
@@7:	cmp	ax, 2	;@749D1
	je	@@9	;@749D4
	cmp	ax, 3	;@749D6
	jne	@@8	;@749D9
	jmp	@@20	;@749DB
@@8:	jmp	@@22	;@749DE
@@9:	mov	es, word ptr ds:[65DEh]	;@749E1
	test	word ptr es:[si+6], 800h	;@749E5
	je	@@14	;@749EB
	mov	di, word ptr es:[si+8]	;@749ED
	mov	word ptr [bp-4], 0	;@749F1
	mov	word ptr [bp-6], 1	;@749F6
	jmp	short @@11	;@749FB
@@10:	mov	es, word ptr ds:[65B6h]	;@749FD
	mov	cx, word ptr es:[di+5]	;@74A01
	mov	bx, word ptr es:[di+3]	;@74A05
	mov	dx, word ptr [bp-4]	;@74A09
	mov	ax, word ptr [bp-6]	;@74A0C
	db	9Ah, 0A9h, 3, 0, 0	; lcall 0, 0x3a9	;@74A0F
	mov	word ptr [bp-4], dx	;@74A14
	mov	word ptr [bp-6], ax	;@74A17
	mov	es, word ptr ds:[65B6h]	;@74A1A
	mov	di, word ptr es:[di+7]	;@74A1E
@@11:	mov	es, word ptr ds:[65B6h]	;@74A22
	cmp	byte ptr es:[di], 11h	;@74A26
	je	@@10	;@74A2A
	push	si	;@74A2C
	mov	es, word ptr ds:[65DEh]	;@74A2D
	mov	ax, word ptr es:[si+0Ch]	;@74A31
	cmp	ax, word ptr ds:[886Eh]	;@74A35
	je	@@12	;@74A39
	mov	ax, 1	;@74A3B
	jmp	short @@13	;@74A3E
@@12:	xor	ax, ax	;@74A40
@@13:	push	ax	;@74A42
	push	di	;@74A43
	call	dword ptr ds:[8380h]	;@74A44
	push	ax	;@74A48
	push	word ptr [bp-4]	;@74A49
	push	word ptr [bp-6]	;@74A4C
	db	9Ah, 3Eh, 0, 98h, 5	; lcall 0x598, 0x3e	;@74A4F
	jmp	@@21	;@74A54
@@14:	push	ds	;@74A57
	mov	ax, 3856h	;@74A58
	push	ax	;@74A5B
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@74A5C
	push	si	;@74A61
	call	dword ptr ds:[82DCh]	;@74A62
	mov	ax, 3Ah	;@74A66
	push	ax	;@74A69
	db	9Ah, 43h, 0, 0C8h, 4	; lcall 0x4c8, 0x43	;@74A6A
	push	si	;@74A6F
	call	dword ptr ds:[837Ch]	;@74A70
	mov	ah, 0	;@74A74
	mov	word ptr [bp-2], ax	;@74A76
	cmp	word ptr [bp-2], 12h	;@74A79
	jne	@@15	;@74A7D
	mov	es, word ptr ds:[65DEh]	;@74A7F
	cmp	word ptr es:[si+0Ch], -1	;@74A83
	je	@@15	;@74A88
	push	ds	;@74A8A
	mov	ax, 385Eh	;@74A8B
	push	ax	;@74A8E
	jmp	short @@16	;@74A8F
@@15:	mov	bx, word ptr [bp-2]	;@74A91
	shl	bx, 1	;@74A94
	shl	bx, 1	;@74A96
	push	word ptr [bx+5944h]	;@74A98
	push	word ptr [bx+5942h]	;@74A9C
@@16:	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@74AA0
	jmp	@@21	;@74AA5
	db	0EBh, 7Dh	;@74AA8
@@17:	mov	es, word ptr ds:[65DEh]	;@74AAA
	mov	bx, word ptr es:[si+8]	;@74AAE
	mov	es, word ptr ds:[65B6h]	;@74AB2
	cmp	byte ptr es:[bx], 12h	;@74AB6
	jne	@@18	;@74ABA
	mov	es, word ptr ds:[65DEh]	;@74ABC
	mov	bx, word ptr es:[si+8]	;@74AC0
	mov	es, word ptr ds:[65B6h]	;@74AC4
	test	byte ptr es:[bx+8], 80h	;@74AC8
	je	@@18	;@74ACD
	push	ds	;@74ACF
	mov	ax, 3863h	;@74AD0
	jmp	short @@19	;@74AD3
@@18:	push	ds	;@74AD5
	mov	ax, 386Fh	;@74AD6
@@19:	push	ax	;@74AD9
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@74ADA
	push	si	;@74ADF
	call	dword ptr ds:[82DCh]	;@74AE0
	push	ds	;@74AE4
	mov	ax, 3853h	;@74AE5
	push	ax	;@74AE8
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@74AE9
@@20:	mov	es, word ptr ds:[65DEh]	;@74AEE
	cmp	word ptr es:[si+0Ch], 0	;@74AF2
	jne	@@22	;@74AF7
	mov	es, word ptr ds:[65DEh]	;@74AF9
	mov	bx, word ptr es:[si+8]	;@74AFD
	mov	es, word ptr ds:[65B6h]	;@74B01
	cmp	byte ptr es:[bx], 12h	;@74B05
	je	@@22	;@74B09
	push	si	;@74B0B
	call	dword ptr ds:[82DCh]	;@74B0C
	push	ds	;@74B10
	mov	ax, 3878h	;@74B11
	push	ax	;@74B14
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@74B15
	mov	es, word ptr ds:[65DEh]	;@74B1A
	push	word ptr es:[si+0Eh]	;@74B1E
	db	9Ah, 25h, 0, 0A0h, 5	; lcall 0x5a0, 0x25	;@74B22
@@21:	push	ds	;@74B27
	mov	ax, 3853h	;@74B28
	push	ax	;@74B2B
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@74B2C
@@22:	mov	es, word ptr ds:[65DEh]	;@74B31
	cmp	byte ptr es:[si+5], 3	;@74B35
	je	@@23	;@74B3A
	jmp	@@30	;@74B3C
@@23:	cmp	word ptr es:[si+0Ch], 0	;@74B3F
	jne	@@24	;@74B44
	jmp	@@30	;@74B46
@@24:	test	word ptr es:[si+6], 400h	;@74B49
	je	@@28	;@74B4F
	mov	bx, word ptr es:[si+2]	;@74B51
	mov	es, word ptr ds:[7A4Eh]	;@74B55
	mov	bx, word ptr es:[bx+4]	;@74B59
	mov	ax, word ptr [bx]	;@74B5D
	mov	es, word ptr ds:[65DEh]	;@74B5F
	mov	bx, word ptr es:[si+2]	;@74B63
	mov	es, word ptr ds:[7A4Eh]	;@74B67
	mov	dx, word ptr es:[bx+2]	;@74B6B
	mov	word ptr [bp-0Ah], ax	;@74B6F
	mov	word ptr [bp-0Ch], dx	;@74B72
	jmp	short @@26	;@74B75
@@25:	les	bx, dword ptr [bp-0Ch]	;@74B77
	mov	al, byte ptr es:[bx]	;@74B7A
	cbw	;@74B7D
	mov	bx, ax	;@74B7E
	test	byte ptr [bx+5BA1h], 8	;@74B80
	jne	@@27	;@74B85
	inc	word ptr [bp-0Ch]	;@74B87
@@26:	les	bx, dword ptr [bp-0Ch]	;@74B8A
	cmp	byte ptr es:[bx], 0	;@74B8D
	jne	@@25	;@74B91
@@27:	les	bx, dword ptr [bp-0Ch]	;@74B93
	cmp	byte ptr es:[bx], 0	;@74B96
	jne	@@29	;@74B9A
	jmp	short @@30	;@74B9C
@@28:	cmp	byte ptr ds:[1736h], 0	;@74B9E
	je	@@30	;@74BA3
@@29:	mov	es, word ptr ds:[65DEh]	;@74BA5
	mov	byte ptr es:[si+5], 1	;@74BA9
	push	si	;@74BAE
	call	dword ptr ds:[82DCh]	;@74BAF
	push	ds	;@74BB3
	mov	ax, 3881h	;@74BB4
	push	ax	;@74BB7
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@74BB8
	mov	es, word ptr ds:[65DEh]	;@74BBD
	mov	byte ptr es:[si+5], 3	;@74BC1
	push	si	;@74BC6
	call	dword ptr ds:[82DCh]	;@74BC7
	push	ds	;@74BCB
	mov	ax, 3853h	;@74BCC
	push	ax	;@74BCF
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@74BD0
@@30:	mov	es, word ptr ds:[65DEh]	;@74BD5
	mov	si, word ptr es:[si]	;@74BD9
@@31:	or	si, si	;@74BDC
	je	@@32	;@74BDE
	jmp	@@5	;@74BE0
@@32:	cmp	byte ptr ds:[1720h], 0	;@74BE3
	je	@@33	;@74BE8
	push	word ptr [bp-8]	;@74BEA
	call	EMIT_ASM_FUNCTION_DEBUG	;@74BED
@@33:	pop	di	;@74BF0
	pop	si	;@74BF1
	mov	sp, bp	;@74BF2
	pop	bp	;@74BF4
	retf	;@74BF5
EMIT_ASM_FUNCTION_DEBUG:	inc	bp	;@74BF6
	push	bp	;@74BF7
	mov	bp, sp	;@74BF8
	dec	sp	;@74BFA
	dec	sp	;@74BFB
	push	si	;@74BFC
	push	ds	;@74BFD
	mov	ax, 383Ah	;@74BFE
	push	ax	;@74C01
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@74C02
	mov	ax, 0EAh	;@74C07
	push	ax	;@74C0A
	db	9Ah, 39h, 0, 98h, 5	; lcall 0x598, 0x39	;@74C0B
	push	ds	;@74C10
	mov	ax, 3887h	;@74C11
	push	ax	;@74C14
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@74C15
	mov	al, byte ptr ds:[1736h]	;@74C1A
	cbw	;@74C1D
	shl	ax, 1	;@74C1E
	shl	ax, 1	;@74C20
	shl	ax, 1	;@74C22
	push	ax	;@74C24
	mov	al, byte ptr ds:[170Fh]	;@74C25
	cbw	;@74C28
	pop	dx	;@74C29
	or	ax, dx	;@74C2A
	push	ax	;@74C2C
	db	9Ah, 39h, 0, 98h, 5	; lcall 0x598, 0x39	;@74C2D
	push	ds	;@74C32
	mov	ax, 3853h	;@74C33
	push	ax	;@74C36
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@74C37
	call	dword ptr ds:[8328h]	;@74C3C
	mov	si, word ptr [bp+4]	;@74C40
	jmp	@@8	;@74C43
@@1:	mov	es, word ptr ds:[65DEh]	;@74C46
	cmp	byte ptr es:[si+5], 3	;@74C4A
	je	@@2	;@74C4F
	jmp	@@7	;@74C51
@@2:	mov	es, word ptr ds:[65DEh]	;@74C54
	mov	bx, word ptr es:[si+8]	;@74C58
	mov	es, word ptr ds:[65B6h]	;@74C5C
	cmp	byte ptr es:[bx], 12h	;@74C60
	je	@@3	;@74C64
	jmp	@@7	;@74C66
@@3:	mov	byte ptr [bp-1], 0	;@74C69
	mov	es, word ptr ds:[65DEh]	;@74C6D
	test	word ptr es:[si+6], 20h	;@74C71
	je	@@6	;@74C77
	mov	bx, word ptr es:[si+8]	;@74C79
	mov	es, word ptr ds:[65B6h]	;@74C7D
	cmp	byte ptr es:[bx+7], 4	;@74C81
	jne	@@4	;@74C86
	mov	al, 98h	;@74C88
	jmp	short @@5	;@74C8A
@@4:	mov	al, 18h	;@74C8C
@@5:	or	byte ptr [bp-1], al	;@74C8E
@@6:	push	ds	;@74C91
	mov	ax, 388Ah	;@74C92
	push	ax	;@74C95
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@74C96
	mov	es, word ptr ds:[65DEh]	;@74C9B
	push	word ptr es:[si+2]	;@74C9F
	db	9Ah, 2Ah, 0, 88h, 2	; lcall 0x288, 0x2a	;@74CA3
	push	dx	;@74CA8
	push	ax	;@74CA9
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@74CAA
	mov	ax, 20h	;@74CAF
	push	ax	;@74CB2
	db	9Ah, 43h, 0, 0C8h, 4	; lcall 0x4c8, 0x43	;@74CB3
	mov	es, word ptr ds:[65DEh]	;@74CB8
	mov	bx, word ptr es:[si+8]	;@74CBC
	mov	es, word ptr ds:[65B6h]	;@74CC0
	push	word ptr es:[bx+1]	;@74CC4
	db	9Ah, 34h, 0, 0A0h, 5	; lcall 0x5a0, 0x34	;@74CC8
	mov	ax, 20h	;@74CCD
	push	ax	;@74CD0
	db	9Ah, 43h, 0, 0C8h, 4	; lcall 0x4c8, 0x43	;@74CD1
	mov	al, byte ptr [bp-1]	;@74CD6
	mov	ah, 0	;@74CD9
	push	ax	;@74CDB
	db	9Ah, 34h, 0, 0A0h, 5	; lcall 0x5a0, 0x34	;@74CDC
	push	ds	;@74CE1
	mov	ax, 3853h	;@74CE2
	push	ax	;@74CE5
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@74CE6
@@7:	mov	es, word ptr ds:[65DEh]	;@74CEB
	mov	si, word ptr es:[si]	;@74CEF
@@8:	or	si, si	;@74CF2
	je	@@9	;@74CF4
	jmp	@@1	;@74CF6
@@9:	pop	si	;@74CF9
	mov	sp, bp	;@74CFA
	pop	bp	;@74CFC
	dec	bp	;@74CFD
	ret	2	;@74CFE
	push	bp	;@74D01
	mov	bp, sp	;@74D02
	sub	sp, 4	;@74D04
	push	si	;@74D07
	mov	si, word ptr [bp+6]	;@74D08
	mov	es, word ptr ds:[65DEh]	;@74D0B
	cmp	byte ptr es:[si+5], 4	;@74D0F
	jne	@@13	;@74D14
	mov	ax, word ptr es:[si+0Ch]	;@74D16
	cmp	ax, word ptr ds:[88E4h]	;@74D1A
	jne	@@10	;@74D1E
	push	ds	;@74D20
	mov	ax, 3895h	;@74D21
	jmp	short @@11	;@74D24
@@10:	push	ds	;@74D26
	mov	ax, 3898h	;@74D27
@@11:	push	ax	;@74D2A
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@74D2B
	push	si	;@74D30
	call	dword ptr ds:[837Ch]	;@74D31
	cmp	al, 2	;@74D35
	jbe	@@12	;@74D37
	mov	ax, 77h	;@74D39
	push	ax	;@74D3C
	db	9Ah, 43h, 0, 0C8h, 4	; lcall 0x4c8, 0x43	;@74D3D
@@12:	mov	ax, 2Bh	;@74D42
	push	ax	;@74D45
	db	9Ah, 43h, 0, 0C8h, 4	; lcall 0x4c8, 0x43	;@74D46
	mov	es, word ptr ds:[65DEh]	;@74D4B
	push	word ptr es:[si+0Eh]	;@74D4F
	db	9Ah, 34h, 0, 0A0h, 5	; lcall 0x5a0, 0x34	;@74D53
	jmp	@@21	;@74D58
@@13:	push	ds	;@74D5B
	mov	ax, 616Ch	;@74D5C
	push	ax	;@74D5F
	mov	es, word ptr ds:[65DEh]	;@74D60
	mov	bx, word ptr es:[si+2]	;@74D64
	mov	es, word ptr ds:[7A4Eh]	;@74D68
	mov	bx, word ptr es:[bx+4]	;@74D6C
	push	word ptr [bx]	;@74D70
	mov	es, word ptr ds:[65DEh]	;@74D72
	mov	bx, word ptr es:[si+2]	;@74D76
	mov	es, word ptr ds:[7A4Eh]	;@74D7A
	push	word ptr es:[bx+2]	;@74D7E
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@74D82
	mov	word ptr [bp-2], dx	;@74D87
	mov	word ptr [bp-4], ax	;@74D8A
	mov	es, word ptr ds:[65DEh]	;@74D8D
	cmp	byte ptr es:[si+5], 3	;@74D91
	jne	@@14	;@74D96
	jmp	short @@20	;@74D98
@@14:	mov	es, word ptr ds:[65DEh]	;@74D9A
	test	word ptr es:[si+6], 400h	;@74D9E
	je	@@17	;@74DA4
	jmp	short @@16	;@74DA6
@@15:	les	bx, dword ptr [bp-4]	;@74DA8
	mov	al, byte ptr es:[bx]	;@74DAB
	cbw	;@74DAE
	push	ax	;@74DAF
	db	9Ah, 33h, 0, 28h, 1	; lcall 0x128, 0x33	;@74DB0
	push	ax	;@74DB5
	db	9Ah, 43h, 0, 0C8h, 4	; lcall 0x4c8, 0x43	;@74DB6
	inc	word ptr [bp-4]	;@74DBB
@@16:	les	bx, dword ptr [bp-4]	;@74DBE
	cmp	byte ptr es:[bx], 0	;@74DC1
	jne	@@15	;@74DC5
	jmp	short @@21	;@74DC7
@@17:	mov	es, word ptr ds:[65DEh]	;@74DC9
	test	word ptr es:[si+6], 2000h	;@74DCD
	je	@@18	;@74DD3
	mov	ax, 40h	;@74DD5
	jmp	short @@19	;@74DD8
@@18:	cmp	byte ptr ds:[1736h], 0	;@74DDA
	je	@@20	;@74DDF
	mov	ax, 5Fh	;@74DE1
@@19:	push	ax	;@74DE4
	db	9Ah, 43h, 0, 0C8h, 4	; lcall 0x4c8, 0x43	;@74DE5
@@20:	push	word ptr [bp-2]	;@74DEA
	push	word ptr [bp-4]	;@74DED
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@74DF0
@@21:	pop	si	;@74DF5
	mov	sp, bp	;@74DF6
	pop	bp	;@74DF8
	retf	2	;@74DF9
O169	ends
	end
