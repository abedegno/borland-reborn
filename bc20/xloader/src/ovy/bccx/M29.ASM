	.286p
	locals

G6263B	segment byte public 'CODE'
	db	0F5h, 1, 0E8h, 1, 0B9h, 1, 0A2h, 1, 87h, 1, 6Ah, 1, 4Fh, 1, 34h	;@6263B
	db	1, 19h, 1, 0FEh, 0, 0E3h, 0, 0C8h, 0, 0ADh, 0, 90h, 0, 73h, 0
	db	56h, 0, 39h, 0, 1Ch, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0
G6263B	ends

O142	segment para public 'CODE'
	assume	cs:O142
L62670:	push	bp	;@62670
	mov	bp, sp	;@62671
	mov	ax, word ptr ds:[8A5Ch]	;@62673
	cmp	ax, word ptr ds:[8A5Ah]	;@62676
	jb	@@1	;@6267A
	push	ds	;@6267C
	mov	ax, 8A58h	;@6267D
	push	ax	;@62680
	mov	ax, 1	;@62681
	push	ax	;@62684
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@62685
	mov	es, word ptr ds:[8A58h]	;@6268A
	mov	dl, byte ptr [bp+6]	;@6268E
	mov	bx, ax	;@62691
	mov	byte ptr es:[bx], dl	;@62693
	jmp	short @@2	;@62696
@@1:	mov	es, word ptr ds:[8A58h]	;@62698
	mov	bx, word ptr ds:[8A5Ch]	;@6269C
	mov	al, byte ptr [bp+6]	;@626A0
	mov	byte ptr es:[bx], al	;@626A3
	inc	word ptr ds:[8A5Ch]	;@626A6
@@2:	mov	bx, word ptr ds:[8ABEh]	;@626AA
	mov	es, word ptr ds:[8AB0h]	;@626AE
	add	word ptr es:[bx+0Ch], 1	;@626B2
	adc	word ptr es:[bx+0Eh], 0	;@626B7
	pop	bp	;@626BC
	retf	2	;@626BD
L626C0:	push	bp	;@626C0
	mov	bp, sp	;@626C1
	push	si	;@626C3
	mov	si, word ptr [bp+6]	;@626C4
	mov	ax, word ptr ds:[8A5Ch]	;@626C7
	inc	ax	;@626CA
	cmp	ax, word ptr ds:[8A5Ah]	;@626CB
	jb	@@1	;@626CF
	push	ds	;@626D1
	mov	ax, 8A58h	;@626D2
	push	ax	;@626D5
	mov	ax, 2	;@626D6
	push	ax	;@626D9
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@626DA
	mov	es, word ptr ds:[8A58h]	;@626DF
	mov	bx, ax	;@626E3
	mov	word ptr es:[bx], si	;@626E5
	jmp	short @@2	;@626E8
@@1:	mov	es, word ptr ds:[8A58h]	;@626EA
	mov	bx, word ptr ds:[8A5Ch]	;@626EE
	mov	word ptr es:[bx], si	;@626F2
	add	word ptr ds:[8A5Ch], 2	;@626F5
@@2:	mov	bx, word ptr ds:[8ABEh]	;@626FA
	mov	es, word ptr ds:[8AB0h]	;@626FE
	add	word ptr es:[bx+0Ch], 2	;@62702
	adc	word ptr es:[bx+0Eh], 0	;@62707
	pop	si	;@6270C
	pop	bp	;@6270D
	retf	2	;@6270E
REGISTER_ENCODING:	inc	bp	;@62711
	push	bp	;@62712
	mov	bp, sp	;@62713
	mov	al, byte ptr [bp+4]	;@62715
	cbw	;@62718
	mov	bx, ax	;@62719
	mov	al, byte ptr [bx+54EEh]	;@6271B
	cbw	;@6271F
	pop	bp	;@62720
	dec	bp	;@62721
	ret	2	;@62722
	push	bp	;@62725
	mov	bp, sp	;@62726
	push	word ptr [bp+6]	;@62728
	db	9Ah, 4Dh, 0, 0C8h, 4	; lcall 0x4c8, 0x4d	;@6272B
	pop	bp	;@62730
	retf	2	;@62731
	push	bp	;@62734
	mov	bp, sp	;@62735
	push	word ptr [bp+0Ah]	;@62737
	push	word ptr [bp+8]	;@6273A
	push	word ptr [bp+6]	;@6273D
	db	9Ah, 2Ah, 0, 0C8h, 4	; lcall 0x4c8, 0x2a	;@62740
	pop	bp	;@62745
	retf	6	;@62746
ADD_OFFSET_FIXUP:	inc	bp	;@62749
	push	bp	;@6274A
	mov	bp, sp	;@6274B
	mov	al, 1	;@6274D
	push	ax	;@6274F
	push	word ptr [bp+4]	;@62750
	call	ADD_FIXUP_KIND	;@62753
	pop	bp	;@62756
	dec	bp	;@62757
	ret	2	;@62758
ADD_FAR_CALL_FIXUP:	inc	bp	;@6275B
	push	bp	;@6275C
	mov	bp, sp	;@6275D
	mov	al, 7	;@6275F
	push	ax	;@62761
	push	word ptr [bp+4]	;@62762
	call	ADD_FIXUP_KIND	;@62765
	pop	bp	;@62768
	dec	bp	;@62769
	ret	2	;@6276A
ADD_NEAR_CALL_FIXUP:	inc	bp	;@6276D
	push	bp	;@6276E
	mov	bp, sp	;@6276F
	mov	al, 6	;@62771
	push	ax	;@62773
	push	word ptr [bp+4]	;@62774
	call	ADD_FIXUP_KIND	;@62777
	pop	bp	;@6277A
	dec	bp	;@6277B
	ret	2	;@6277C
ADD_FIXUP_KIND_3:	inc	bp	;@6277F
	push	bp	;@62780
	mov	bp, sp	;@62781
	mov	al, 3	;@62783
	push	ax	;@62785
	push	word ptr [bp+4]	;@62786
	call	ADD_FIXUP_KIND	;@62789
	pop	bp	;@6278C
	dec	bp	;@6278D
	ret	2	;@6278E
ADD_FIXUP_KIND:	inc	bp	;@62791
	push	bp	;@62792
	mov	bp, sp	;@62793
	mov	al, byte ptr [bp+6]	;@62795
	cbw	;@62798
	push	ax	;@62799
	push	word ptr [bp+4]	;@6279A
	db	9Ah, 2Fh, 0, 0C8h, 4	; lcall 0x4c8, 0x2f	;@6279D
	pop	bp	;@627A2
	dec	bp	;@627A3
	ret	4	;@627A4
	push	bp	;@627A7
	mov	bp, sp	;@627A8
	push	si	;@627AA
	push	di	;@627AB
	mov	si, word ptr [bp+0Ch]	;@627AC
	mov	di, word ptr [bp+8]	;@627AF
	mov	al, 8Bh	;@627B2
	push	ax	;@627B4
	db	9Ah, 2Fh, 0, 88h, 4	; lcall 0x488, 0x2f	;@627B5
	mov	al, 0DCh	;@627BA
	push	ax	;@627BC
	db	9Ah, 2Fh, 0, 88h, 4	; lcall 0x488, 0x2f	;@627BD
	mov	al, 36h	;@627C2
	push	ax	;@627C4
	db	9Ah, 2Fh, 0, 88h, 4	; lcall 0x488, 0x2f	;@627C5
	cmp	word ptr [bp+0Ah], 7Fh	;@627CA
	jg	@@1	;@627CE
	cmp	word ptr [bp+0Ah], -80h	;@627D0
	jge	@@2	;@627D4
@@1:	mov	al, 81h	;@627D6
	jmp	short @@3	;@627D8
@@2:	mov	al, 83h	;@627DA
@@3:	push	ax	;@627DC
	db	9Ah, 2Fh, 0, 88h, 4	; lcall 0x488, 0x2f	;@627DD
	or	di, di	;@627E2
	je	@@4	;@627E4
	mov	ax, 4	;@627E6
	jmp	short @@5	;@627E9
@@4:	mov	ax, 2	;@627EB
@@5:	add	word ptr [bp+6], ax	;@627EE
	cmp	word ptr [bp+6], 7Fh	;@627F1
	jle	@@6	;@627F5
	mov	al, 87h	;@627F7
	push	ax	;@627F9
	db	9Ah, 2Fh, 0, 88h, 4	; lcall 0x488, 0x2f	;@627FA
	mov	al, byte ptr [bp+6]	;@627FF
	push	ax	;@62802
	db	9Ah, 2Fh, 0, 88h, 4	; lcall 0x488, 0x2f	;@62803
	mov	ax, word ptr [bp+6]	;@62808
	mov	cl, 8	;@6280B
	sar	ax, cl	;@6280D
	jmp	short @@7	;@6280F
@@6:	mov	al, 47h	;@62811
	push	ax	;@62813
	db	9Ah, 2Fh, 0, 88h, 4	; lcall 0x488, 0x2f	;@62814
	mov	al, byte ptr [bp+6]	;@62819
@@7:	push	ax	;@6281C
	db	9Ah, 2Fh, 0, 88h, 4	; lcall 0x488, 0x2f	;@6281D
	cmp	word ptr [bp+0Ah], 7Fh	;@62822
	jg	@@8	;@62826
	cmp	word ptr [bp+0Ah], -80h	;@62828
	jge	@@9	;@6282C
@@8:	mov	al, byte ptr [bp+0Ah]	;@6282E
	push	ax	;@62831
	db	9Ah, 2Fh, 0, 88h, 4	; lcall 0x488, 0x2f	;@62832
	mov	ax, word ptr [bp+0Ah]	;@62837
	mov	cl, 8	;@6283A
	sar	ax, cl	;@6283C
	jmp	short @@10	;@6283E
@@9:	mov	al, byte ptr [bp+0Ah]	;@62840
@@10:	push	ax	;@62843
	db	9Ah, 2Fh, 0, 88h, 4	; lcall 0x488, 0x2f	;@62844
	or	di, di	;@62849
	je	@@11	;@6284B
	mov	al, 0EAh	;@6284D
	push	ax	;@6284F
	db	9Ah, 2Fh, 0, 88h, 4	; lcall 0x488, 0x2f	;@62850
	push	si	;@62855
	xor	ax, ax	;@62856
	push	ax	;@62858
	db	9Ah, 4Dh, 0, 88h, 4	; lcall 0x488, 0x4d	;@62859
	jmp	short @@12	;@6285E
@@11:	mov	al, 0E9h	;@62860
	push	ax	;@62862
	db	9Ah, 2Fh, 0, 88h, 4	; lcall 0x488, 0x2f	;@62863
	mov	ax, 6	;@62868
	push	ax	;@6286B
	push	si	;@6286C
	db	9Ah, 20h, 0, 88h, 4	; lcall 0x488, 0x20	;@6286D
	mov	al, 0	;@62872
	push	ax	;@62874
	db	9Ah, 2Fh, 0, 88h, 4	; lcall 0x488, 0x2f	;@62875
	mov	al, 0	;@6287A
	push	ax	;@6287C
	db	9Ah, 2Fh, 0, 88h, 4	; lcall 0x488, 0x2f	;@6287D
@@12:	pop	di	;@62882
	pop	si	;@62883
	pop	bp	;@62884
	retf	8	;@62885
	push	bp	;@62888
	mov	bp, sp	;@62889
	sub	sp, 50h	;@6288B
	push	ss	;@6288E
	lea	ax, [bp-50h]	;@6288F
	push	ax	;@62892
	push	word ptr ds:[7A62h]	;@62893
	push	word ptr ds:[8862h]	;@62897
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@6289B
	mov	ax, 89E8h	;@628A0
	push	ds	;@628A3
	push	ax	;@628A4
	mov	ax, 548Eh	;@628A5
	push	ds	;@628A8
	push	ax	;@628A9
	mov	cx, 60h	;@628AA
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@628AD
	test	word ptr ds:[88EEh], 1	;@628B2
	jne	@@13	;@628B8
	push	ss	;@628BA
	lea	ax, [bp-50h]	;@628BB
	push	ax	;@628BE
	push	ds	;@628BF
	mov	ax, 54FAh	;@628C0
	push	ax	;@628C3
	db	9Ah, 8, 0, 70h, 1	; lcall 0x170, 8	;@628C4
@@13:	push	ss	;@628C9
	lea	ax, [bp-50h]	;@628CA
	push	ax	;@628CD
	db	9Ah, 4, 0, 30h, 0	; lcall 0x30, 4	;@628CE
	cmp	ax, 0FFFFh	;@628D3
	jne	@@14	;@628D6
	push	ss	;@628D8
	lea	ax, [bp-50h]	;@628D9
	push	ax	;@628DC
	mov	ax, 5	;@628DD
	push	ax	;@628E0
	db	9Ah, 0C6h, 0, 20h, 0	; lcall 0x20, 0xc6	;@628E1
	add	sp, 6	;@628E6
@@14:	push	word ptr ds:[7A62h]	;@628E9
	push	word ptr ds:[8862h]	;@628ED
	push	ss	;@628F1
	lea	ax, [bp-50h]	;@628F2
	push	ax	;@628F5
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@628F6
	push	word ptr [bp+8]	;@628FB
	push	word ptr [bp+6]	;@628FE
	db	9Ah, 5Ch, 0, 80h, 4	; lcall 0x480, 0x5c	;@62901
	mov	sp, bp	;@62906
	pop	bp	;@62908
	retf	4	;@62909
	push	bp	;@6290C
	mov	bp, sp	;@6290D
	mov	al, 2Eh	;@6290F
	push	ax	;@62911
	push	cs	;@62912
	call	L62670	;@62913
	mov	al, 0FFh	;@62916
	push	ax	;@62918
	push	cs	;@62919
	call	L62670	;@6291A
	mov	al, 0A7h	;@6291D
	push	ax	;@6291F
	push	cs	;@62920
	call	L62670	;@62921
	mov	al, 5	;@62924
	push	ax	;@62926
	push	word ptr [bp+6]	;@62927
	call	ADD_FIXUP_KIND	;@6292A
	xor	ax, ax	;@6292D
	push	ax	;@6292F
	push	cs	;@62930
	call	L626C0	;@62931
	pop	bp	;@62934
	retf	2	;@62935
	push	bp	;@62938
	mov	bp, sp	;@62939
	mov	al, 0BBh	;@6293B
	push	ax	;@6293D
	push	cs	;@6293E
	call	L62670	;@6293F
	mov	al, 5	;@62942
	push	ax	;@62944
	push	word ptr [bp+6]	;@62945
	call	ADD_FIXUP_KIND	;@62948
	xor	ax, ax	;@6294B
	push	ax	;@6294D
	push	cs	;@6294E
	call	L626C0	;@6294F
	pop	bp	;@62952
	retf	2	;@62953
	push	bp	;@62956
	mov	bp, sp	;@62957
	cmp	byte ptr ds:[170Fh], 0	;@62959
	jne	@@17	;@6295E
	mov	al, 2Eh	;@62960
	push	ax	;@62962
	push	cs	;@62963
	call	L62670	;@62964
	mov	al, 8Bh	;@62967
	push	ax	;@62969
	push	cs	;@6296A
	call	L62670	;@6296B
	cmp	byte ptr [bp+6], 0Ah	;@6296E
	jne	@@15	;@62972
	mov	al, 28h	;@62974
	jmp	short @@16	;@62976
@@15:	mov	al, 0	;@62978
@@16:	add	al, 6	;@6297A
	push	ax	;@6297C
	push	cs	;@6297D
	call	L62670	;@6297E
	mov	ax, 54FFh	;@62981
	push	ax	;@62984
	mov	ax, 1	;@62985
	push	ax	;@62988
	call	dword ptr ds:[8368h]	;@62989
	push	ax	;@6298D
	call	ADD_OFFSET_FIXUP	;@6298E
	jmp	short @@20	;@62991
@@17:	cmp	byte ptr [bp+6], 0Ah	;@62993
	jne	@@18	;@62997
	mov	al, 0BDh	;@62999
	jmp	short @@19	;@6299B
@@18:	mov	al, 0B8h	;@6299D
@@19:	push	ax	;@6299F
	push	cs	;@629A0
	call	L62670	;@629A1
	mov	al, 0Ah	;@629A4
	push	ax	;@629A6
	xor	ax, ax	;@629A7
	push	ax	;@629A9
	call	ADD_FIXUP_KIND	;@629AA
@@20:	xor	ax, ax	;@629AD
	push	ax	;@629AF
	push	cs	;@629B0
	call	L626C0	;@629B1
	pop	bp	;@629B4
	retf	2	;@629B5
	push	bp	;@629B8
	mov	bp, sp	;@629B9
	cmp	byte ptr ds:[1710h], 0	;@629BB
	jne	@@21	;@629C0
	mov	al, 0B9h	;@629C2
	push	ax	;@629C4
	push	cs	;@629C5
	call	L62670	;@629C6
	mov	al, 10h	;@629C9
	push	ax	;@629CB
	xor	ax, ax	;@629CC
	push	ax	;@629CE
	call	ADD_FIXUP_KIND	;@629CF
	mov	ax, 6	;@629D2
	push	ax	;@629D5
	push	cs	;@629D6
	call	L626C0	;@629D7
	mov	ax, 94h	;@629DA
	push	ax	;@629DD
	mov	al, 6	;@629DE
	push	ax	;@629E0
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@629E1
	jmp	short @@22	;@629E6
@@21:	mov	al, 68h	;@629E8
	push	ax	;@629EA
	push	cs	;@629EB
	call	L62670	;@629EC
	mov	al, 10h	;@629EF
	push	ax	;@629F1
	xor	ax, ax	;@629F2
	push	ax	;@629F4
	call	ADD_FIXUP_KIND	;@629F5
	mov	ax, 5	;@629F8
	push	ax	;@629FB
	push	cs	;@629FC
	call	L626C0	;@629FD
@@22:	pop	bp	;@62A00
	retf	;@62A01
	push	bp	;@62A02
	mov	bp, sp	;@62A03
	mov	al, 2Eh	;@62A05
	push	ax	;@62A07
	push	cs	;@62A08
	call	L62670	;@62A09
	mov	al, 0FFh	;@62A0C
	push	ax	;@62A0E
	push	cs	;@62A0F
	call	L62670	;@62A10
	cmp	word ptr [bp+6], 80h	;@62A13
	jge	@@23	;@62A18
	mov	al, 67h	;@62A1A
	push	ax	;@62A1C
	push	cs	;@62A1D
	call	L62670	;@62A1E
	mov	al, byte ptr [bp+6]	;@62A21
	push	ax	;@62A24
	push	cs	;@62A25
	call	L62670	;@62A26
	jmp	short @@24	;@62A29
@@23:	mov	al, 0A7h	;@62A2B
	push	ax	;@62A2D
	push	cs	;@62A2E
	call	L62670	;@62A2F
	push	word ptr [bp+6]	;@62A32
	push	cs	;@62A35
	call	L626C0	;@62A36
@@24:	pop	bp	;@62A39
	retf	2	;@62A3A
	push	bp	;@62A3D
	mov	bp, sp	;@62A3E
	mov	al, 0Bh	;@62A40
	push	ax	;@62A42
	push	word ptr [bp+6]	;@62A43
	mov	ax, 1	;@62A46
	push	ax	;@62A49
	call	dword ptr ds:[8368h]	;@62A4A
	push	ax	;@62A4E
	call	ADD_FIXUP_KIND	;@62A4F
	pop	bp	;@62A52
	retf	2	;@62A53
	push	bp	;@62A56
	mov	bp, sp	;@62A57
	sub	sp, 8	;@62A59
	push	si	;@62A5C
	push	di	;@62A5D
	mov	di, word ptr [bp+6]	;@62A5E
	mov	ax, di	;@62A61
	mov	dx, 13h	;@62A63
	imul	dx	;@62A66
	add	ax, 3FB8h	;@62A68
	mov	si, ax	;@62A6B
	mov	ax, 8D44h	;@62A6D
	push	ax	;@62A70
	call	OPERAND_SEGMENT_OVERRIDE	;@62A71
	mov	byte ptr [bp-7], al	;@62A74
	cmp	byte ptr [bp-7], 0FFh	;@62A77
	jne	@@25	;@62A7B
	mov	ax, 8D4Dh	;@62A7D
	push	ax	;@62A80
	call	OPERAND_SEGMENT_OVERRIDE	;@62A81
	mov	byte ptr [bp-7], al	;@62A84
@@25:	mov	ax, word ptr [si+3]	;@62A87
	and	ax, 2	;@62A8A
	or	ax, 0	;@62A8D
	jne	@@27	;@62A90
	cmp	byte ptr [bp-7], 0FFh	;@62A92
	je	@@26	;@62A96
	mov	al, byte ptr [bp-7]	;@62A98
	push	ax	;@62A9B
	call	SEGMENT_PREFIX_OFFSET	;@62A9C
	add	al, 26h	;@62A9F
	push	ax	;@62AA1
	push	cs	;@62AA2
	call	L62670	;@62AA3
@@26:	cmp	word ptr [si+0Dh], 0	;@62AA6
	je	@@27	;@62AAA
	mov	al, byte ptr [si+0Dh]	;@62AAC
	push	ax	;@62AAF
	push	cs	;@62AB0
	call	L62670	;@62AB1
@@27:	mov	bx, di	;@62AB4
	cmp	bx, 0D5h	;@62AB6
	jbe	@@28	;@62ABA
	jmp	@@29	;@62ABC
@@28:	shl	bx, 1	;@62ABF
	jmp	word ptr cs:[bx+0CABh]	;@62AC1
	db	0B0h, 90h, 50h, 0Eh, 0E8h, 0A3h, 0FBh, 0E9h, 3Bh, 8, 0B8h, 1, 0	;@62AC6
	db	50h, 0E8h, 20h, 0Bh, 0E9h, 31h, 8, 0FFh, 36h, 4Bh, 8Dh, 0FFh, 36h
	db	49h, 8Dh, 9Ah, 43h, 0, 88h, 4, 0E9h, 21h, 8, 0FFh, 36h, 4Bh, 8Dh
	db	0FFh, 36h, 49h, 8Dh, 9Ah, 4Dh, 0, 88h, 4, 0E9h, 11h, 8, 0A0h, 49h
	db	8Dh, 50h, 0Eh, 0E8h, 6Eh, 0FBh, 0E9h, 6, 8, 83h, 3Eh, 49h, 8Dh
	db	3, 75h, 0Ah, 0B0h, 0CCh, 50h, 0Eh, 0E8h, 5Dh, 0FBh, 0E9h, 0F5h
	db	7, 0B0h, 0CDh, 50h, 0Eh, 0E8h, 53h, 0FBh, 0A0h, 49h, 8Dh, 50h
	db	0Eh, 0E8h, 4Bh, 0FBh, 0E9h, 0E3h, 7, 83h, 3Eh, 4Dh, 8Dh, 4, 75h
	db	1Bh, 83h, 0FFh, 70h, 75h, 4, 0B0h, 0E4h, 0EBh, 2, 0B0h, 0E5h, 50h
	db	0Eh, 0E8h, 31h, 0FBh, 0A0h, 52h, 8Dh, 50h, 0Eh, 0E8h, 29h, 0FBh
	db	0E9h, 0C1h, 7, 83h, 0FFh, 70h, 75h, 4, 0B0h, 0ECh, 0EBh, 2, 0B0h
	db	0EDh, 50h, 0Eh, 0E8h, 16h, 0FBh, 0E9h, 0AEh, 7, 83h, 3Eh, 44h
	db	8Dh, 1, 74h, 1Bh, 83h, 0FFh, 6Eh, 75h, 4, 0B0h, 0E6h, 0EBh, 2
	db	0B0h, 0E7h, 50h, 0Eh, 0E8h, 0FCh, 0FAh, 0A0h, 49h, 8Dh, 50h, 0Eh
	db	0E8h, 0F4h, 0FAh, 0E9h, 8Ch, 7, 83h, 0FFh, 6Eh, 75h, 4, 0B0h, 0EEh
	db	0EBh, 2, 0B0h, 0EFh, 50h, 0Eh, 0E8h, 0E1h, 0FAh, 0E9h, 79h, 7
	db	8Ah, 46h, 0F9h, 98h, 2Dh, 0Ch, 0, 8Bh, 0D8h, 83h, 0FBh, 3, 77h
	db	6Bh, 0D1h, 0E3h, 2Eh, 0FFh, 0A7h, 0A3h, 0Ch, 0B8h, 7, 55h, 50h
	db	0Eh, 0E8h, 8Eh, 0FEh, 0B0h, 9Bh, 50h, 0Eh, 0E8h, 0BAh, 0FAh, 0B8h
	db	0Eh, 55h, 50h, 0Eh, 0E8h, 7Fh, 0FEh, 0B0h, 3Eh, 0EBh, 53h, 0B8h
	db	15h, 55h, 50h, 0Eh, 0E8h, 73h, 0FEh, 0B0h, 9Bh, 50h, 0Eh, 0E8h
	db	9Fh, 0FAh, 0B0h, 26h, 0EBh, 40h, 0B8h, 1Ch, 55h, 50h, 0Eh, 0E8h
	db	60h, 0FEh, 0B0h, 9Bh, 50h, 0Eh, 0E8h, 8Ch, 0FAh, 0B8h, '#UP', 0Eh
	db	0E8h, 51h, 0FEh, 0B0h, 36h, 0EBh, 25h, 0B8h, '*UP', 0Eh, 0E8h
	db	45h, 0FEh, 0B0h, 9Bh, 50h, 0Eh, 0E8h, 71h, 0FAh, 0B8h, '1UP', 0Eh
	db	0E8h, 36h, 0FEh, 0B0h, 2Eh, 0EBh, 0Ah, 0B8h, '8UP', 0Eh, 0E8h
	db	2Ah, 0FEh, 0B0h, 9Bh, 50h, 0Eh, 0E8h, 56h, 0FAh, 83h, 3Eh, 44h
	db	8Dh, 0, 75h, 0Ah, 0FFh, 74h, 0Dh, 0Eh, 0E8h, 98h, 0FAh, 0E9h, 0E0h
	db	6, 83h, 3Eh, 44h, 8Dh, 1, 75h, 35h, 83h, 3Eh, 4Dh, 8Dh, 1, 75h
	db	19h, 0A0h, 48h, 8Dh, 98h, 0B1h, 8, 0D3h, 0E0h, 8Bh, 54h, 0Dh, 81h
	db	0EAh, 0, 1, 3, 0D0h, 52h, 0Eh, 0E8h, 71h, 0FAh, 0E9h, 0B9h, 6
	db	0A0h, 48h, 8Dh, 98h, 0B1h, 8, 0D3h, 0E0h, 8Bh, 54h, 0Fh, 3, 0D0h
	db	52h, 0Eh, 0E8h, 5Ch, 0FAh, 0E9h, 0A4h, 6, 8Ah, 44h, 11h, 50h, 0Eh
	db	0E8h, 1, 0FAh, 0B8h, 44h, 8Dh, 50h, 8Bh, 44h, 11h, 0B1h, 8, 0D3h
	db	0E8h, 50h, 0E8h, 0E3h, 9, 0E9h, 8Ah, 6, 0B8h, '?UP', 0Eh, 0E8h
	db	0B4h, 0FDh, 0B8h, 90h, 9Bh, 50h, 0Eh, 0E8h, 2Fh, 0FAh, 0E9h, 77h
	db	6, 0FFh, 36h, 52h, 8Dh, 0Eh, 0E8h, 24h, 0FAh, 0B0h, 0, 50h, 0Eh
	db	0E8h, 0CDh, 0F9h, 0E9h, 65h, 6, 0B0h, 0FEh, 50h, 0Eh, 0E8h, 0C3h
	db	0F9h, 0B8h, 44h, 8Dh, 50h, 0B8h, 8, 0, 50h, 0E8h, 0A9h, 9, 0E9h
	db	50h, 6, 83h, 3Eh, 44h, 8Dh, 1, 75h, 11h, 0A0h, 48h, 8Dh, 50h, 0E8h
	db	48h, 0FAh, 4, 48h, 50h, 0Eh, 0E8h, 0A0h, 0F9h, 0E9h, 38h, 6, 0B0h
	db	0FFh, 50h, 0Eh, 0E8h, 96h, 0F9h, 0B8h, 44h, 8Dh, 50h, 0B8h, 8
	db	0, 50h, 0E8h, 7Ch, 9, 0E9h, 23h, 6, 0B0h, 0FEh, 50h, 0Eh, 0E8h
	db	81h, 0F9h, 0B8h, 44h, 8Dh, 50h, 33h, 0C0h, 50h, 0E8h, 68h, 9, 0E9h
	db	0Fh, 6, 83h, 3Eh, 44h, 8Dh, 1, 75h, 11h, 0A0h, 48h, 8Dh, 50h, 0E8h
	db	7, 0FAh, 4, 40h, 50h, 0Eh, 0E8h, 5Fh, 0F9h, 0E9h, 0F7h, 5, 0B0h
	db	0FFh, 50h, 0Eh, 0E8h, 55h, 0F9h, 0B8h, 44h, 8Dh, 50h, 33h, 0C0h
	db	50h, 0E8h, 3Ch, 9, 0E9h, 0E3h, 5, 83h, 3Eh, 44h, 8Dh, 1, 75h, 30h
	db	80h, 3Eh, 48h, 8Dh, 0Ch, 7Ch, 18h, 80h, 3Eh, 48h, 8Dh, 0Fh, 7Fh
	db	11h, 0A0h, 48h, 8Dh, 50h, 0E8h, 9Dh, 7, 4, 7, 50h, 0Eh, 0E8h, 25h
	db	0F9h, 0E9h, 0BDh, 5, 0A0h, 48h, 8Dh, 50h, 0E8h, 0BCh, 0F9h, 4
	db	58h, 50h, 0Eh, 0E8h, 14h, 0F9h, 0E9h, 0ACh, 5, 0B0h, 8Fh, 50h
	db	0Eh, 0E8h, 0Ah, 0F9h, 0B8h, 44h, 8Dh, 50h, 33h, 0C0h, 50h, 0E8h
	db	0F1h, 8, 0E9h, 98h, 5, 83h, 3Eh, 44h, 8Dh, 1, 75h, 30h, 80h, 3Eh
	db	48h, 8Dh, 0Ch, 7Ch, 18h, 80h, 3Eh, 48h, 8Dh, 0Fh, 7Fh, 11h, 0A0h
	db	48h, 8Dh, 50h, 0E8h, 52h, 7, 4, 6, 50h, 0Eh, 0E8h, 0DAh, 0F8h
	db	0E9h, 72h, 5, 0A0h, 48h, 8Dh, 50h, 0E8h, 71h, 0F9h, 4, 50h, 50h
	db	0Eh, 0E8h, 0C9h, 0F8h, 0E9h, 61h, 5, 83h, 3Eh, 44h, 8Dh, 4, 75h
	db	37h, 0A1h, 49h, 8Dh, 89h, 46h, 0FCh, 83h, 7Eh, 0FCh, 7Fh, 7Fh
	db	1Ah, 83h, 7Eh, 0FCh, 80h, 7Ch, 14h, 0B0h, 6Ah, 50h, 0Eh, 0E8h
	db	0A6h, 0F8h, 8Ah, 46h, 0FCh, 24h, 0FFh, 50h, 0Eh, 0E8h, 9Ch, 0F8h
	db	0E9h, 34h, 5, 0B0h, 68h, 50h, 0Eh, 0E8h, 92h, 0F8h, 0FFh, 76h
	db	0FCh, 0Eh, 0E8h, 0DBh, 0F8h, 0E9h, 23h, 5, 83h, 3Eh, 44h, 8Dh
	db	2, 74h, 7, 83h, 3Eh, 44h, 8Dh, 3, 75h, 22h, 0B0h, 68h, 50h, 0Eh
	db	0E8h, 73h, 0F8h, 0B8h, 4Dh, 8Dh, 1Eh, 50h, 0B8h, 44h, 8Dh, 1Eh
	db	50h, 0B9h, 9, 0, 9Ah, 2, 4, 0, 0, 33h, 0C0h, 50h, 0E8h, 0E2h, 7
	db	0E9h, 0F3h, 4, 0B0h, 0FFh, 50h, 0Eh, 0E8h, 51h, 0F8h, 0B8h, 44h
	db	8Dh, 50h, 0B8h, 30h, 0, 50h, 0E8h, 37h, 8, 0E9h, 0DEh, 4, 0B8h
	db	44h, 8Dh, 50h, 0FFh, 74h, 0Fh, 0E8h, 2Ah, 8, 0E9h, 0D1h, 4, 0B8h
	db	4Dh, 8Dh, 50h, 0FFh, 74h, 0Fh, 0E8h, 1Dh, 8, 0E9h, 0C4h, 4, 83h
	db	3Eh, 44h, 8Dh, 4, 75h, 45h, 0A1h, 49h, 8Dh, 89h, 46h, 0FCh, 83h
	db	7Eh, 0FCh, 7Fh, 7Fh, 21h, 83h, 7Eh, 0FCh, 80h, 7Ch, 1Bh, 0B0h
	db	6Bh, 50h, 0Eh, 0E8h, 9, 0F8h, 0B0h, 0C0h, 50h, 0Eh, 0E8h, 2, 0F8h
	db	8Ah, 46h, 0FCh, 24h, 0FFh, 50h, 0Eh, 0E8h, 0F8h, 0F7h, 0E9h, 90h
	db	4, 0B0h, 69h, 50h, 0Eh, 0E8h, 0EEh, 0F7h, 0B0h, 0C0h, 50h, 0Eh
	db	0E8h, 0E7h, 0F7h, 0FFh, 76h, 0FCh, 0Eh, 0E8h, 30h, 0F8h, 0E9h
	db	78h, 4, 0B0h, 0F7h, 50h, 0Eh, 0E8h, 0D6h, 0F7h, 0B8h, 4Dh, 8Dh
	db	50h, 0FFh, 74h, 0Fh, 0E8h, 0BDh, 7, 0E9h, 64h, 4, 83h, 3Eh, 4Dh
	db	8Dh, 4, 75h, 31h, 83h, 3Eh, 44h, 8Dh, 1, 75h, 10h, 0A0h, 48h, 8Dh
	db	50h, 0E8h, 55h, 0F8h, 4, 0B0h, 50h, 0Eh, 0E8h, 0ADh, 0F7h, 0EBh
	db	11h, 0B0h, 0C6h, 50h, 0Eh, 0E8h, 0A4h, 0F7h, 0B8h, 44h, 8Dh, 50h
	db	33h, 0C0h, 50h, 0E8h, 8Bh, 7, 33h, 0C0h, 50h, 0E8h, 1Bh, 7, 0E9h
	db	2Ch, 4, 0C7h, 46h, 0FCh, 88h, 0, 83h, 3Eh, 44h, 8Dh, 1, 75h, 6Eh
	db	83h, 3Eh, 4Dh, 8Dh, 1, 75h, 27h, 80h, 3Eh, 51h, 8Dh, 0Ch, 7Ch
	db	20h, 80h, 3Eh, 51h, 8Dh, 0Fh, 7Fh, 19h, 0B0h, 8Ch, 50h, 0Eh, 0E8h
	db	69h, 0F7h, 0B8h, 44h, 8Dh, 50h, 0A0h, 51h, 8Dh, 50h, 0E8h, 0CFh
	db	5, 50h, 0E8h, 4Bh, 7, 0E9h, 0F2h, 3, 80h, 3Eh, 48h, 8Dh, 0, 75h
	db	23h, 83h, 3Eh, 4Dh, 8Dh, 1, 74h, 1Ch, 80h, 3Eh, 51h, 8Dh, 0FFh
	db	75h, 15h, 80h, 3Eh, 50h, 8Dh, 0FFh, 75h, 0Eh, 0B8h, 4Dh, 8Dh, 50h
	db	0B8h, 9Ah, 0, 50h, 0E8h, 21h, 7, 0E9h, 0C8h, 3, 83h, 46h, 0FCh
	db	2, 0A0h, 48h, 8Dh, 50h, 0E8h, 0C3h, 0F7h, 0D1h, 0E0h, 0D1h, 0E0h
	db	0D1h, 0E0h, 89h, 46h, 0FAh, 0EBh, 45h, 80h, 3Eh, 51h, 8Dh, 0, 75h
	db	1Ch, 80h, 3Eh, 48h, 8Dh, 0FFh, 75h, 15h, 80h, 3Eh, 47h, 8Dh, 0FFh
	db	75h, 0Eh, 0B8h, 44h, 8Dh, 50h, 0B8h, 9Ch, 0, 50h, 0E8h, 0E8h, 6
	db	0E9h, 8Fh, 3, 0A0h, 51h, 8Dh, 50h, 0E8h, 8Eh, 0F7h, 0D1h, 0E0h
	db	0D1h, 0E0h, 0D1h, 0E0h, 89h, 46h, 0FAh, 0B8h, 4Dh, 8Dh, 1Eh, 50h
	db	0B8h, 44h, 8Dh, 1Eh, 50h, 0B9h, 9, 0, 9Ah, 2, 4, 0, 0, 8Ah, 46h
	db	0FCh, 50h, 0Eh, 0E8h, 0CAh, 0F6h, 0B8h, 4Dh, 8Dh, 50h, 0FFh, 76h
	db	0FAh, 0E8h, 0B1h, 6, 0E9h, 58h, 3, 83h, 3Eh, 4Dh, 8Dh, 4, 74h
	db	0Eh, 83h, 3Eh, 4Dh, 8Dh, 2, 74h, 7, 83h, 3Eh, 4Dh, 8Dh, 3, 75h
	db	39h, 83h, 3Eh, 44h, 8Dh, 1, 75h, 17h, 0A0h, 48h, 8Dh, 50h, 0E8h
	db	3Bh, 0F7h, 5, 0B8h, 0, 89h, 46h, 0FCh, 8Ah, 46h, 0FCh, 50h, 0Eh
	db	0E8h, 8Ch, 0F6h, 0EBh, 11h, 0B0h, 0C7h, 50h, 0Eh, 0E8h, 83h, 0F6h
	db	0B8h, 44h, 8Dh, 50h, 33h, 0C0h, 50h, 0E8h, 6Ah, 6, 0B8h, 1, 0
	db	50h, 0E8h, 0F9h, 5, 0E9h, 0Ah, 3, 0C7h, 46h, 0FCh, 89h, 0, 83h
	db	3Eh, 44h, 8Dh, 1, 74h, 3, 0E9h, 95h, 0, 80h, 3Eh, 48h, 8Dh, 0Ch
	db	7Ch, 20h, 80h, 3Eh, 48h, 8Dh, 0Fh, 7Fh, 19h, 0B0h, 8Eh, 50h, 0Eh
	db	0E8h, 4Bh, 0F6h, 0B8h, 4Dh, 8Dh, 50h, 0A0h, 48h, 8Dh, 50h, 0E8h
	db	0B1h, 4, 50h, 0E8h, 2Dh, 6, 0E9h, 0D4h, 2, 83h, 3Eh, 4Dh, 8Dh
	db	1, 75h, 27h, 80h, 3Eh, 51h, 8Dh, 0Ch, 7Ch, 20h, 80h, 3Eh, 51h
	db	8Dh, 0Fh, 7Fh, 19h, 0B0h, 8Ch, 50h, 0Eh, 0E8h, 1Dh, 0F6h, 0B8h
	db	44h, 8Dh, 50h, 0A0h, 51h, 8Dh, 50h, 0E8h, 83h, 4, 50h, 0E8h, 0FFh
	db	5, 0E9h, 0A6h, 2, 80h, 3Eh, 48h, 8Dh, 0, 75h, 23h, 83h, 3Eh, 4Dh
	db	8Dh, 1, 74h, 1Ch, 80h, 3Eh, 51h, 8Dh, 0FFh, 75h, 15h, 80h, 3Eh
	db	50h, 8Dh, 0FFh, 75h, 0Eh, 0B8h, 4Dh, 8Dh, 50h, 0B8h, 9Bh, 0, 50h
	db	0E8h, 0D5h, 5, 0E9h, 7Ch, 2, 83h, 46h, 0FCh, 2, 0A0h, 48h, 8Dh
	db	50h, 0E8h, 77h, 0F6h, 0D1h, 0E0h, 0D1h, 0E0h, 0D1h, 0E0h, 89h
	db	46h, 0FAh, 0EBh, 6Ch, 80h, 3Eh, 51h, 8Dh, 0Ch, 7Ch, 20h, 80h, 3Eh
	db	51h, 8Dh, 0Fh, 7Fh, 19h, 0B0h, 8Ch, 50h, 0Eh, 0E8h, 0B6h, 0F5h
	db	0B8h, 44h, 8Dh, 50h, 0A0h, 51h, 8Dh, 50h, 0E8h, 1Ch, 4, 50h, 0E8h
	db	98h, 5, 0E9h, 3Fh, 2, 80h, 3Eh, 51h, 8Dh, 0, 75h, 1Ch, 80h, 3Eh
	db	48h, 8Dh, 0FFh, 75h, 15h, 80h, 3Eh, 47h, 8Dh, 0FFh, 75h, 0Eh, 0B8h
	db	44h, 8Dh, 50h, 0B8h, 9Dh, 0, 50h, 0E8h, 75h, 5, 0E9h, 1Ch, 2, 0A0h
	db	51h, 8Dh, 50h, 0E8h, 1Bh, 0F6h, 0D1h, 0E0h, 0D1h, 0E0h, 0D1h, 0E0h
	db	89h, 46h, 0FAh, 0B8h, 4Dh, 8Dh, 1Eh, 50h, 0B8h, 44h, 8Dh, 1Eh
	db	50h, 0B9h, 9, 0, 9Ah, 2, 4, 0, 0, 8Ah, 46h, 0FCh, 50h, 0Eh, 0E8h
	db	57h, 0F5h, 0B8h, 4Dh, 8Dh, 50h, 0FFh, 76h, 0FAh, 0E8h, 3Eh, 5
	db	0E9h, 0E5h, 1, 57h, 1Eh, 56h, 0E8h, 0EEh, 3, 0Bh, 0C0h, 74h, 3
	db	0E9h, 0D8h, 1, 8Ah, 44h, 0Fh, 50h, 0Eh, 0E8h, 35h, 0F5h, 83h, 3Eh
	db	44h, 8Dh, 1, 75h, 18h, 0B8h, 4Dh, 8Dh, 50h, 0A0h, 48h, 8Dh, 50h
	db	0E8h, 0C4h, 0F5h, 0D1h, 0E0h, 0D1h, 0E0h, 0D1h, 0E0h, 50h, 0E8h
	db	0Ah, 5, 0E9h, 0B1h, 1, 0B8h, 44h, 8Dh, 50h, 0A0h, 51h, 8Dh, 50h
	db	0E8h, 0ACh, 0F5h, 0D1h, 0E0h, 0D1h, 0E0h, 0D1h, 0E0h, 50h, 0E8h
	db	0F2h, 4, 0E9h, 99h, 1, 57h, 1Eh, 56h, 0E8h, 0A2h, 3, 0Bh, 0C0h
	db	74h, 3, 0E9h, 8Ch, 1, 8Bh, 44h, 0Fh, 89h, 46h, 0FCh, 83h, 3Eh
	db	44h, 8Dh, 1, 75h, 22h, 8Ah, 46h, 0FCh, 4, 2, 50h, 0Eh, 0E8h, 0DAh
	db	0F4h, 0B8h, 4Dh, 8Dh, 50h, 0A0h, 48h, 8Dh, 50h, 0E8h, 70h, 0F5h
	db	0D1h, 0E0h, 0D1h, 0E0h, 0D1h, 0E0h, 50h, 0E8h, 0B6h, 4, 0E9h, 5Dh
	db	1, 8Ah, 46h, 0FCh, 50h, 0Eh, 0E8h, 0BAh, 0F4h, 0B8h, 44h, 8Dh
	db	50h, 0A0h, 51h, 8Dh, 50h, 0E8h, 50h, 0F5h, 0D1h, 0E0h, 0D1h, 0E0h
	db	0D1h, 0E0h, 50h, 0E8h, 96h, 4, 0E9h, 3Dh, 1, 0B8h, 4Dh, 8Dh, 50h
	db	0A0h, 48h, 8Dh, 50h, 0E8h, 38h, 0F5h, 0D1h, 0E0h, 0D1h, 0E0h, 0D1h
	db	0E0h, 50h, 0E8h, 7Eh, 4, 0E9h, 25h, 1, 83h, 3Eh, 4Dh, 8Dh, 4, 75h
	db	0Eh, 83h, 3Eh, 52h, 8Dh, 1, 74h, 7, 0C7h, 46h, 0FCh, 0C0h, 0, 0EBh
	db	10h, 0C7h, 46h, 0FCh, 0D0h, 0, 83h, 3Eh, 4Dh, 8Dh, 4, 74h, 4, 83h
	db	46h, 0FCh, 2, 8Ah, 46h, 0FCh, 2, 44h, 0Fh, 50h, 0Eh, 0E8h, 5Ah
	db	0F4h, 0B8h, 44h, 8Dh, 50h, 0FFh, 74h, 11h, 0E8h, 41h, 4, 83h, 3Eh
	db	4Dh, 8Dh, 4, 74h, 3, 0E9h, 0E1h, 0, 83h, 3Eh, 52h, 8Dh, 1, 75h
	db	3, 0E9h, 0D7h, 0, 0A0h, 52h, 8Dh, 24h, 0FFh, 50h, 0Eh, 0E8h, 32h
	db	0F4h, 0E9h, 0CAh, 0, 83h, 3Eh, 4Dh, 8Dh, 0, 74h, 13h, 8Ah, 44h
	db	0Fh, 50h, 0Eh, 0E8h, 20h, 0F4h, 0FFh, 36h, 52h, 8Dh, 0Eh, 0E8h
	db	68h, 0F4h, 0E9h, 0B0h, 0, 8Ah, 44h, 11h, 50h, 0Eh, 0E8h, 0Dh, 0F4h
	db	0E9h, 0A5h, 0, 83h, 3Eh, 44h, 8Dh, 1, 75h, 11h, 0A0h, 48h, 8Dh
	db	50h, 0E8h, 9Dh, 0F4h, 4, 0D0h, 50h, 0Eh, 0E8h, 0F5h, 0F3h, 0E9h
	db	8Dh, 0, 0B8h, 44h, 8Dh, 50h, 0FFh, 74h, 0Fh, 0E8h, 0D9h, 3, 0E9h
	db	80h, 0, 0A1h, 4Bh, 8Dh, 89h, 46h, 0FEh, 0B0h, 0E8h, 50h, 0Eh, 0E8h
	db	0D8h, 0F3h, 0FFh, 76h, 0FEh, 0E8h, 0CFh, 0F4h, 33h, 0C0h, 50h
	db	0Eh, 0E8h, 1Bh, 0F4h, 0EBh, 64h, 0A1h, 4Bh, 8Dh, 89h, 46h, 0FEh
	db	80h, 3Eh, 0Fh, 17h, 0, 74h, 3Ch, 83h, 7Eh, 0FEh, 0, 74h, 19h, 0FFh
	db	76h, 0FEh, 0FFh, 1Eh, 6Ch, 83h, 3Dh, 2, 0, 74h, 0Dh, 0FFh, 76h
	db	0FEh, 0FFh, 1Eh, 50h, 83h, 3Bh, 6, 0F2h, 88h, 74h, 1Dh, 0B0h, 9Ah
	db	50h, 0Eh, 0E8h, 96h, 0F3h, 0FFh, 76h, 0FEh, 0E8h, 7Bh, 0F4h, 33h
	db	0C0h, 50h, 0Eh, 0E8h, 0D9h, 0F3h, 33h, 0C0h, 50h, 0Eh, 0E8h, 0D2h
	db	0F3h, 0EBh, 1Bh, 0B0h, 0Eh, 50h, 0Eh, 0E8h, 79h, 0F3h, 0B0h, 0E8h
	db	50h, 0Eh, 0E8h, 72h, 0F3h, 0FFh, 76h, 0FEh, 0E8h, 69h, 0F4h, 33h
	db	0C0h, 50h, 0Eh, 0E8h, 0B5h, 0F3h
@@29:	pop	di	;@6330B
	pop	si	;@6330C
	mov	sp, bp	;@6330D
	pop	bp	;@6330F
	retf	2	;@63310
	db	52h, 5, 37h, 5, 80h, 5, 65h, 5, 56h, 4, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh	;@63313
	db	0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch
	db	9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh
	db	0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch
	db	9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 2, 0Bh, 2, 0Bh
	db	2, 0Bh, 2, 0Bh, 22h, 5, 22h, 5, 22h, 5, 2, 0Bh, 2, 0Bh, 2, 0Bh
	db	2, 0Bh, 2, 0Bh, 2, 0Bh, 22h, 5, 22h, 5, 22h, 5, 22h, 5, 22h, 5
	db	22h, 5, 2, 0Bh, 2, 0Bh, 0CAh, 7, 0D7h, 7, 22h, 5, 22h, 5, 22h
	db	5, 0CAh, 7, 0CAh, 7, 22h, 5, 22h, 5, 22h, 5, 22h, 5, 22h, 5, 22h
	db	5, 0CAh, 7, 0CAh, 7, 0CAh, 7, 0CAh, 7, 0CAh, 7, 0CAh, 7, 76h, 0Bh
	db	76h, 0Bh, 76h, 0Bh, 76h, 0Bh, 76h, 0Bh, 76h, 0Bh, 2, 0Bh, 2, 0Bh
	db	2, 0Bh, 2, 0Bh, 2, 0Bh, 2, 0Bh, 0BDh, 7, 0BDh, 7, 22h, 5, 0BDh
	db	7, 0BDh, 7, 76h, 0Bh, 76h, 0Bh, 11h, 6, 78h, 6, 8Ch, 6, 36h, 6
	db	4Bh, 6, 22h, 5, 22h, 5, 22h, 5, 22h, 5, 22h, 5, 22h, 5, 22h, 5
	db	22h, 5, 22h, 5, 22h, 5, 22h, 5, 22h, 5, 22h, 5, 22h, 5, 22h, 5
	db	22h, 5, 22h, 5, 9Bh, 0Ch, 0EDh, 4, 0EDh, 4, 0B8h, 4, 0B8h, 4, 95h
	db	4, 9Bh, 0Ch, 9Bh, 0Ch, 0F6h, 0Bh, 0F6h, 0Bh, 1Bh, 0Ch, 37h, 0Ch
	db	9Bh, 0Ch, 8Ah, 4, 60h, 4, 60h, 4, 9Bh, 0Ch, 9Bh, 0Ch, 0B8h, 6
	db	2, 0Bh, 2, 0Bh, 22h, 5, 22h, 5, 22h, 5, 0B6h, 0Ah, 0B6h, 0Ah, 22h
	db	5, 22h, 5, 22h, 5, 22h, 5, 22h, 5, 22h, 5, 22h, 5, 22h, 5, 22h
	db	5, 22h, 5, 22h, 5, 24h, 6, 9Bh, 0Ch, 3, 7, 5Eh, 0Bh, 5Eh, 0Bh
	db	9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 2, 0Bh, 37h, 8, 43h, 9, 9Bh, 0Ch
	db	9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 0D1h, 0Bh, 0D1h, 0Bh, 9Bh, 0Ch, 6Ah
	db	4, 7Ah, 4, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh
	db	0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch
	db	9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh
	db	0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch
	db	9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh
	db	0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch
	db	9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh
	db	0Ch, 76h, 0Bh, 76h, 0Bh, 22h, 5
OPERAND_SEGMENT_OVERRIDE:	inc	bp	;@634C7
	push	bp	;@634C8
	mov	bp, sp	;@634C9
	push	si	;@634CB
	mov	si, word ptr [bp+4]	;@634CC
	cmp	word ptr [si], 5	;@634CF
	jne	@@1	;@634D2
	mov	al, byte ptr [si+2]	;@634D4
	jmp	short @@2	;@634D7
@@1:	mov	al, 0FFh	;@634D9
@@2:	pop	si	;@634DB
	pop	bp	;@634DC
	dec	bp	;@634DD
	ret	2	;@634DE
SEGMENT_PREFIX_OFFSET:	inc	bp	;@634E1
	push	bp	;@634E2
	mov	bp, sp	;@634E3
	mov	al, byte ptr [bp+4]	;@634E5
	cbw	;@634E8
	sub	ax, 0Ch	;@634E9
	mov	bx, ax	;@634EC
	cmp	bx, 3	;@634EE
	ja	@@1	;@634F1
	shl	bx, 1	;@634F3
	jmp	word ptr cs:[bx+0EA2h]	;@634F5
	db	33h, 0C0h, 0EBh, 0Fh, 0B8h, 10h, 0, 0EBh, 0Ah, 0B8h, 18h, 0, 0EBh	;@634FA
	db	5, 0EBh, 0
@@1:	mov	ax, 8	;@6350A
	pop	bp	;@6350D
	dec	bp	;@6350E
	ret	2	;@6350F
	db	8Ah, 0Eh, 93h, 0Eh, 98h, 0Eh, 8Eh, 0Eh	;@63512
ENCODE_IMMEDIATE_FORM:	inc	bp	;@6351A
	push	bp	;@6351B
	mov	bp, sp	;@6351C
	dec	sp	;@6351E
	dec	sp	;@6351F
	mov	ax, word ptr ds:[8D4Dh]	;@63520
	cmp	ax, 2	;@63523
	je	@@1	;@63526
	cmp	ax, 3	;@63528
	je	@@1	;@6352B
	cmp	ax, 4	;@6352D
	je	@@1	;@63530
	jmp	@@10	;@63532
@@1:	cmp	word ptr ds:[8D44h], 1	;@63535
	jne	@@3	;@6353A
	cmp	byte ptr ds:[8D48h], 0	;@6353C
	je	@@2	;@63541
	cmp	byte ptr ds:[8D48h], 0	;@63543
	jne	@@3	;@63548
@@2:	les	bx, dword ptr [bp+4]	;@6354A
	mov	al, byte ptr es:[bx+11h]	;@6354D
	push	ax	;@63551
	push	cs	;@63552
	call	L62670	;@63553
	les	bx, dword ptr [bp+4]	;@63556
	mov	ax, word ptr es:[bx+0Fh]	;@63559
	and	ax, 1	;@6355D
	mov	word ptr [bp-2], ax	;@63560
	jmp	short @@9	;@63563
@@3:	mov	ax, word ptr ds:[8D52h]	;@63565
	and	ax, 0FF80h	;@63568
	mov	word ptr [bp-2], ax	;@6356B
	cmp	word ptr ds:[8D4Dh], 4	;@6356E
	jne	@@5	;@63573
	les	bx, dword ptr [bp+4]	;@63575
	mov	ax, word ptr es:[bx+3]	;@63578
	and	ax, 8000h	;@6357C
	or	ax, 0	;@6357F
	je	@@5	;@63582
	cmp	word ptr [bp-2], 0	;@63584
	je	@@4	;@63588
	cmp	word ptr [bp-2], -80h	;@6358A
	jne	@@5	;@6358E
@@4:	mov	word ptr [bp-2], 2	;@63590
	jmp	short @@6	;@63595
@@5:	mov	word ptr [bp-2], 0	;@63597
@@6:	les	bx, dword ptr [bp+4]	;@6359C
	mov	ax, word ptr es:[bx+0Fh]	;@6359F
	and	ax, 1	;@635A3
	mov	dx, word ptr [bp-2]	;@635A6
	add	dx, ax	;@635A9
	mov	word ptr [bp-2], dx	;@635AB
	cmp	word ptr [bp+8], 85h	;@635AE
	jl	@@7	;@635B3
	mov	al, byte ptr [bp-2]	;@635B5
	add	al, 0F6h	;@635B8
	push	ax	;@635BA
	push	cs	;@635BB
	call	L62670	;@635BC
	mov	ax, 8D44h	;@635BF
	push	ax	;@635C2
	xor	ax, ax	;@635C3
	jmp	short @@8	;@635C5
@@7:	mov	al, byte ptr [bp-2]	;@635C7
	add	al, 80h	;@635CA
	push	ax	;@635CC
	push	cs	;@635CD
	call	L62670	;@635CE
	mov	ax, 8D44h	;@635D1
	push	ax	;@635D4
	les	bx, dword ptr [bp+4]	;@635D5
	mov	ax, word ptr es:[bx+0Fh]	;@635D8
	and	ax, 0FFFEh	;@635DC
@@8:	push	ax	;@635DF
	call	EMIT_MODRM	;@635E0
@@9:	push	word ptr [bp-2]	;@635E3
	call	EMIT_IMMEDIATE_OPERAND	;@635E6
	mov	ax, 1	;@635E9
	jmp	short @@11	;@635EC
@@10:	xor	ax, ax	;@635EE
@@11:	mov	sp, bp	;@635F0
	pop	bp	;@635F2
	dec	bp	;@635F3
	ret	6	;@635F4
EMIT_IMMEDIATE_OPERAND:	inc	bp	;@635F7
	push	bp	;@635F8
	mov	bp, sp	;@635F9
	mov	ax, word ptr ds:[8D4Dh]	;@635FB
	cmp	ax, 2	;@635FE
	je	@@2	;@63601
	cmp	ax, 4	;@63603
	je	@@1	;@63606
	cmp	ax, 5	;@63608
	je	@@3	;@6360B
	jmp	short @@5	;@6360D
@@1:	mov	al, byte ptr ds:[8D52h]	;@6360F
	and	al, 0FFh	;@63612
	push	ax	;@63614
	push	cs	;@63615
	call	L62670	;@63616
	cmp	word ptr [bp+4], 1	;@63619
	jne	@@7	;@6361D
	mov	ax, word ptr ds:[8D52h]	;@6361F
	mov	cl, 8	;@63622
	sar	ax, cl	;@63624
	push	ax	;@63626
	push	cs	;@63627
	call	L62670	;@63628
	jmp	short @@7	;@6362B
@@2:	push	word ptr ds:[8D54h]	;@6362D
	call	ADD_OFFSET_FIXUP	;@63631
	push	word ptr ds:[8D52h]	;@63634
	jmp	short @@6	;@63638
@@3:	cmp	word ptr ds:[8D54h], 0	;@6363A
	je	@@4	;@6363F
	push	word ptr ds:[8D54h]	;@63641
	call	ADD_OFFSET_FIXUP	;@63645
@@4:	push	word ptr ds:[8D52h]	;@63648
	jmp	short @@6	;@6364C
@@5:	push	word ptr ds:[8D54h]	;@6364E
	call	ADD_FIXUP_KIND_3	;@63652
	xor	ax, ax	;@63655
	push	ax	;@63657
@@6:	push	cs	;@63658
	call	L626C0	;@63659
@@7:	pop	bp	;@6365C
	dec	bp	;@6365D
	ret	2	;@6365E
EMIT_MODRM:	inc	bp	;@63661
	push	bp	;@63662
	mov	bp, sp	;@63663
	push	si	;@63665
	push	di	;@63666
	mov	si, word ptr [bp+6]	;@63667
	cmp	word ptr [si], 1	;@6366A
	jne	@@1	;@6366D
	mov	al, byte ptr [si+4]	;@6366F
	push	ax	;@63672
	call	REGISTER_ENCODING	;@63673
	add	al, byte ptr [bp+4]	;@63676
	add	al, 0C0h	;@63679
	db	0E9h, 0AAh, 0	; jmp @@14	;@6367B
@@1:	cmp	byte ptr [si+4], 0FFh	;@6367E
	jne	@@2	;@63682
	cmp	byte ptr [si+3], 0FFh	;@63684
	jne	@@2	;@63688
	add	word ptr [bp+4], 6	;@6368A
	mov	di, 80h	;@6368E
	db	0EBh, 6Ah	; jmp short @@11	;@63691
@@2:	cmp	word ptr [si+7], 0	;@63693
	jne	@@3	;@63697
	cmp	word ptr [si+5], 7Fh	;@63699
	jg	@@3	;@6369D
	cmp	word ptr [si+5], -80h	;@6369F
	jge	@@4	;@636A3
@@3:	mov	di, 80h	;@636A5
	jmp	short @@7	;@636A8
@@4:	cmp	word ptr [si+5], 0	;@636AA
	je	@@5	;@636AE
	mov	di, 40h	;@636B0
	jmp	short @@7	;@636B3
@@5:	cmp	byte ptr [si+4], 0Ah	;@636B5
	jne	@@6	;@636B9
	cmp	byte ptr [si+3], 0FFh	;@636BB
	jne	@@6	;@636BF
	mov	di, 40h	;@636C1
	jmp	short @@7	;@636C4
@@6:	xor	di, di	;@636C6
@@7:	or	word ptr [bp+4], di	;@636C8
	cmp	byte ptr [si+3], 9	;@636CB
	db	75h, 5	; jne @@8	;@636CF
	db	81h, 4Eh, 4, 1, 0	; or word ptr [bp+4], 1	;@636D1
@@8:	db	80h, 7Ch, 4, 0Ah	; cmp byte ptr [si+4], 0Ah	;@636D6
	db	75h, 5	; jne @@9	;@636DA
	db	81h, 4Eh, 4, 2, 0	; or word ptr [bp+4], 2	;@636DC
@@9:	db	80h, 7Ch, 3, 0FFh	; cmp byte ptr [si+3], 0FFh	;@636E1
	je	@@10	;@636E5
	cmp	byte ptr [si+4], 0FFh	;@636E7
	db	75h, 10h	; jne @@11	;@636EB
@@10:	db	81h, 4Eh, 4, 4, 0	; or word ptr [bp+4], 4	;@636ED
	db	80h, 7Ch, 4, 4	; cmp byte ptr [si+4], 4	;@636F2
	db	75h, 5	; jne @@11	;@636F6
	db	81h, 4Eh, 4, 3, 0	; or word ptr [bp+4], 3	;@636F8
@@11:	db	8Ah, 46h, 4	; mov al, byte ptr [bp+4]	;@636FD
	push	ax	;@63700
	push	cs	;@63701
	call	L62670	;@63702
	cmp	di, 80h	;@63705
	jne	@@13	;@63709
	cmp	word ptr [si+7], 0	;@6370B
	je	@@12	;@6370F
	push	word ptr [si+7]	;@63711
	call	ADD_OFFSET_FIXUP	;@63714
@@12:	push	word ptr [si+5]	;@63717
	push	cs	;@6371A
	call	L626C0	;@6371B
	jmp	short @@15	;@6371E
@@13:	cmp	di, 40h	;@63720
	jne	@@15	;@63723
	mov	al, byte ptr [si+5]	;@63725
@@14:	push	ax	;@63728
	push	cs	;@63729
	call	L62670	;@6372A
@@15:	pop	di	;@6372D
	pop	si	;@6372E
	pop	bp	;@6372F
	dec	bp	;@63730
	ret	4	;@63731
O142	ends

G63734	segment byte public 'CODE'
	db	74h, 3, 94h, 2, 89h, 2, 74h, 2, 61h, 2, 57h, 2, 40h, 2, 2Eh, 2	;@63734
	db	10h, 2, 8, 2, 0, 2, 0F6h, 1, 0ECh, 1, 0E3h, 1, 0D7h, 1, 0C5h, 1
	db	0B0h, 1, 0A7h, 1, 96h, 1, 8Dh, 1, 70h, 1, 58h, 1, 50h, 1, 48h
	db	1, 30h, 1, 0D3h, 0, 0BEh, 0, 6Dh, 0, 18h, 0, 9Dh, 7, 85h, 4, 75h
	db	4, 9Fh, 0Ah, 2Ch, 9, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G63734	ends

O144	segment para public 'CODE'
	assume	cs:O144
L63790:	push	bp	;@63790
	mov	bp, sp	;@63791
	mov	word ptr ds:[8D60h], 69BAh	;@63793
	pop	bp	;@63799
	retf	;@6379A
L6379B:	push	bp	;@6379B
	mov	bp, sp	;@6379C
	mov	bx, word ptr ds:[8D60h]	;@6379E
	mov	al, byte ptr [bp+6]	;@637A2
	mov	byte ptr [bx], al	;@637A5
	inc	word ptr ds:[8D60h]	;@637A7
	pop	bp	;@637AB
	retf	2	;@637AC
L637AF:	push	bp	;@637AF
	mov	bp, sp	;@637B0
	cmp	word ptr [bp+6], 7Fh	;@637B2
	jbe	@@1	;@637B6
	mov	ax, word ptr [bp+6]	;@637B8
	mov	cl, 8	;@637BB
	shr	ax, cl	;@637BD
	mov	dl, 80h	;@637BF
	or	dl, al	;@637C1
	push	dx	;@637C3
	push	cs	;@637C4
	call	L6379B	;@637C5
	and	word ptr [bp+6], 0FFh	;@637C8
@@1:	mov	al, byte ptr [bp+6]	;@637CD
	push	ax	;@637D0
	push	cs	;@637D1
	call	L6379B	;@637D2
	pop	bp	;@637D5
	retf	2	;@637D6
	push	bp	;@637D9
	mov	bp, sp	;@637DA
	mov	ax, word ptr ds:[8D60h]	;@637DC
	sub	ax, 69BAh	;@637DF
	pop	bp	;@637E2
	retf	;@637E3
L637E4:	push	bp	;@637E4
	mov	bp, sp	;@637E5
	push	word ptr [bp+8]	;@637E7
	push	word ptr [bp+6]	;@637EA
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@637ED
	jmp	short @@2	;@637F2
@@1:	les	bx, dword ptr [bp+6]	;@637F4
	inc	word ptr [bp+6]	;@637F7
	mov	al, byte ptr es:[bx]	;@637FA
@@2:	push	ax	;@637FD
	push	cs	;@637FE
	call	L6379B	;@637FF
	les	bx, dword ptr [bp+6]	;@63802
	cmp	byte ptr es:[bx], 0	;@63805
	jne	@@1	;@63809
	pop	bp	;@6380B
	retf	4	;@6380C
	push	bp	;@6380F
	mov	bp, sp	;@63810
	mov	al, byte ptr [bp+6]	;@63812
	push	ax	;@63815
	push	cs	;@63816
	call	L6379B	;@63817
	mov	ax, word ptr [bp+6]	;@6381A
	mov	cl, 8	;@6381D
	shr	ax, cl	;@6381F
	push	ax	;@63821
	push	cs	;@63822
	call	L6379B	;@63823
	pop	bp	;@63826
	retf	2	;@63827
L6382A:	push	bp	;@6382A
	mov	bp, sp	;@6382B
	sub	sp, 4	;@6382D
	push	si	;@63830
	mov	ax, word ptr ds:[8D60h]	;@63831
	sub	ax, 69BAh	;@63834
	mov	si, ax	;@63837
	or	si, si	;@63839
	jle	@@4	;@6383B
	cmp	byte ptr ds:[1734h], 0	;@6383D
	je	@@1	;@63842
	push	si	;@63844
	call	dword ptr ds:[82C8h]	;@63845
	jmp	short @@4	;@63849
@@1:	mov	al, byte ptr [bp+6]	;@6384B
	push	ax	;@6384E
	mov	ax, si	;@6384F
	inc	ax	;@63851
	push	ax	;@63852
	call	OBJ_BEGIN_RECORD	;@63853
	mov	word ptr [bp-2], ds	;@63856
	mov	word ptr [bp-4], 69BAh	;@63859
	jmp	short @@3	;@6385E
@@2:	les	bx, dword ptr [bp-4]	;@63860
	mov	al, byte ptr es:[bx]	;@63863
	push	ax	;@63866
	call	OBJ_OUT_BYTE	;@63867
	inc	word ptr [bp-4]	;@6386A
@@3:	mov	ax, word ptr ds:[8D60h]	;@6386D
	cmp	ax, word ptr [bp-4]	;@63870
	ja	@@2	;@63873
	call	OBJ_END_RECORD	;@63875
@@4:	pop	si	;@63878
	mov	sp, bp	;@63879
	pop	bp	;@6387B
	retf	2	;@6387C
	push	bp	;@6387F
	mov	bp, sp	;@63880
	push	si	;@63882
	push	ds	;@63883
	mov	ax, 8A68h	;@63884
	push	ax	;@63887
	mov	ax, 2	;@63888
	push	ax	;@6388B
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@6388C
	mov	si, ax	;@63891
	mov	es, word ptr ds:[8A68h]	;@63893
	mov	ax, word ptr [bp+6]	;@63897
	mov	word ptr es:[si], ax	;@6389A
	pop	si	;@6389D
	pop	bp	;@6389E
	retf	2	;@6389F
	push	bp	;@638A2
	mov	bp, sp	;@638A3
	push	si	;@638A5
	push	di	;@638A6
	cmp	word ptr ds:[8A6Ch], 0	;@638A7
	jne	@@5	;@638AC
	jmp	@@9	;@638AE
@@5:	mov	word ptr ds:[8D60h], 69BAh	;@638B1
	mov	bx, word ptr ds:[8D60h]	;@638B7
	mov	word ptr [bx], 0EE00h	;@638BB
	add	word ptr ds:[8D60h], 2	;@638BF
	mov	bx, word ptr ds:[8ABEh]	;@638C4
	mov	es, word ptr ds:[8AB0h]	;@638C8
	push	word ptr es:[bx+4]	;@638CC
	push	cs	;@638D0
	call	L637AF	;@638D1
	xor	di, di	;@638D4
	xor	si, si	;@638D6
	jmp	short @@8	;@638D8
@@6:	cmp	di, 3FFh	;@638DA
	jle	@@7	;@638DE
	mov	al, 88h	;@638E0
	push	ax	;@638E2
	push	cs	;@638E3
	call	L6382A	;@638E4
	mov	word ptr ds:[8D60h], 69BAh	;@638E7
	mov	bx, word ptr ds:[8D60h]	;@638ED
	mov	word ptr [bx], 0EE00h	;@638F1
	add	word ptr ds:[8D60h], 2	;@638F5
	mov	bx, word ptr ds:[8ABEh]	;@638FA
	mov	es, word ptr ds:[8AB0h]	;@638FE
	push	word ptr es:[bx+4]	;@63902
	push	cs	;@63906
	call	L637AF	;@63907
	xor	di, di	;@6390A
@@7:	mov	es, word ptr ds:[8A68h]	;@6390C
	mov	ax, word ptr es:[si]	;@63910
	mov	bx, word ptr ds:[8D60h]	;@63913
	mov	word ptr [bx], ax	;@63917
	add	word ptr ds:[8D60h], 2	;@63919
	inc	di	;@6391E
	inc	si	;@6391F
	inc	si	;@63920
@@8:	cmp	si, word ptr ds:[8A6Ch]	;@63921
	jb	@@6	;@63925
	mov	al, 88h	;@63927
	push	ax	;@63929
	push	cs	;@6392A
	call	L6382A	;@6392B
	mov	word ptr ds:[8A6Eh], 0	;@6392E
	mov	word ptr ds:[8A6Ch], 0	;@63934
@@9:	pop	di	;@6393A
	pop	si	;@6393B
	pop	bp	;@6393C
	retf	;@6393D
L6393E:	push	bp	;@6393E
	mov	bp, sp	;@6393F
	sub	sp, 56h	;@63941
	push	si	;@63944
	push	di	;@63945
	mov	di, word ptr [bp+6]	;@63946
	mov	word ptr [bp-6], 0	;@63949
	mov	word ptr ds:[8D60h], 69BAh	;@6394E
	mov	bx, word ptr ds:[8D60h]	;@63954
	mov	word ptr [bx], 0E800h	;@63958
	add	word ptr ds:[8D60h], 2	;@6395C
	mov	es, word ptr ds:[83AAh]	;@63961
	cmp	word ptr es:[di+0Ah], 0	;@63965
	je	@@1	;@6396A
	mov	di, word ptr es:[di+0Ah]	;@6396C
@@1:	mov	es, word ptr ds:[83AAh]	;@63970
	cmp	word ptr es:[di+6], 0	;@63974
	je	@@2	;@63979
	jmp	@@6	;@6397B
@@2:	mov	bx, word ptr ds:[8D60h]	;@6397E
	mov	byte ptr [bx], 0	;@63982
	inc	word ptr ds:[8D60h]	;@63985
	push	word ptr ds:[7A62h]	;@63989
	push	word ptr es:[di]	;@6398D
	push	cs	;@63990
	call	L637E4	;@63991
	push	ss	;@63994
	lea	ax, [bp-56h]	;@63995
	push	ax	;@63998
	mov	es, word ptr ds:[83AAh]	;@63999
	push	word ptr ds:[7A62h]	;@6399D
	push	word ptr es:[di]	;@639A1
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@639A4
	push	ss	;@639A9
	lea	ax, [bp-56h]	;@639AA
	push	ax	;@639AD
	db	9Ah, 20h, 0, 80h, 3	; lcall 0x380, 0x20	;@639AE
	mov	word ptr [bp-2], dx	;@639B3
	mov	word ptr [bp-4], ax	;@639B6
	mov	bx, word ptr ds:[8D60h]	;@639B9
	mov	al, byte ptr [bp-4]	;@639BD
	mov	byte ptr [bx], al	;@639C0
	inc	word ptr ds:[8D60h]	;@639C2
	mov	bx, word ptr ds:[8D60h]	;@639C6
	mov	al, byte ptr [bp-3]	;@639CA
	mov	byte ptr [bx], al	;@639CD
	inc	word ptr ds:[8D60h]	;@639CF
	mov	bx, word ptr ds:[8D60h]	;@639D3
	mov	al, byte ptr [bp-2]	;@639D7
	mov	byte ptr [bx], al	;@639DA
	inc	word ptr ds:[8D60h]	;@639DC
	mov	bx, word ptr ds:[8D60h]	;@639E0
	mov	al, byte ptr [bp-1]	;@639E4
	mov	byte ptr [bx], al	;@639E7
	inc	word ptr ds:[8D60h]	;@639E9
	mov	si, 2	;@639ED
	jmp	short @@5	;@639F0
@@3:	mov	es, word ptr ds:[83AAh]	;@639F2
	mov	ax, word ptr es:[si+6]	;@639F6
	cmp	ax, word ptr [bp-6]	;@639FA
	jbe	@@4	;@639FD
	mov	ax, word ptr es:[si+6]	;@639FF
	mov	word ptr [bp-6], ax	;@63A03
@@4:	add	si, 0Eh	;@63A06
@@5:	cmp	si, word ptr ds:[83AEh]	;@63A09
	jb	@@3	;@63A0D
	mov	es, word ptr ds:[83AAh]	;@63A0F
	mov	ax, word ptr [bp-6]	;@63A13
	inc	ax	;@63A16
	mov	word ptr es:[di+6], ax	;@63A17
	jmp	short @@7	;@63A1B
@@6:	mov	es, word ptr ds:[83AAh]	;@63A1D
	push	word ptr es:[di+6]	;@63A21
	push	cs	;@63A25
	call	L637AF	;@63A26
@@7:	mov	al, 88h	;@63A29
	push	ax	;@63A2B
	push	cs	;@63A2C
	call	L6382A	;@63A2D
	pop	di	;@63A30
	pop	si	;@63A31
	mov	sp, bp	;@63A32
	pop	bp	;@63A34
	retf	2	;@63A35
OBJ_WRITE_LINE_NUMBERS:	inc	bp	;@63A38
	push	bp	;@63A39
	mov	bp, sp	;@63A3A
	sub	sp, 0Ch	;@63A3C
	push	si	;@63A3F
	push	di	;@63A40
	mov	word ptr [bp-2], 0	;@63A41
	mov	word ptr ds:[88E6h], 0	;@63A46
	mov	si, 2	;@63A4C
	jmp	short @@3	;@63A4F
@@1:	mov	es, word ptr ds:[83AAh]	;@63A51
	cmp	word ptr es:[si+2], 0	;@63A55
	je	@@2	;@63A5A
	mov	word ptr [bp-2], 1	;@63A5C
	jmp	short @@4	;@63A61
@@2:	mov	es, word ptr ds:[83AAh]	;@63A63
	mov	word ptr es:[si+4], 0	;@63A67
	add	si, 0Eh	;@63A6D
@@3:	cmp	si, word ptr ds:[83AEh]	;@63A70
	jb	@@1	;@63A74
@@4:	cmp	word ptr [bp-2], 0	;@63A76
	jne	@@5	;@63A7A
	cmp	word ptr ds:[83AEh], 2	;@63A7C
	jbe	@@5	;@63A81
	mov	ax, 2	;@63A83
	push	ax	;@63A86
	push	cs	;@63A87
	call	L6393E	;@63A88
	jmp	@@21	;@63A8B
@@5:	mov	word ptr [bp-0Ah], 0FFFFh	;@63A8E
	xor	si, si	;@63A93
	mov	word ptr [bp-0Ch], 2	;@63A95
	jmp	short @@8	;@63A9A
@@6:	mov	bx, word ptr [bp-0Ch]	;@63A9C
	mov	es, word ptr ds:[83AAh]	;@63A9F
	cmp	word ptr es:[bx+2], 0	;@63AA3
	je	@@7	;@63AA8
	mov	ax, word ptr es:[bx+8]	;@63AAA
	cmp	ax, word ptr [bp-0Ah]	;@63AAE
	jae	@@7	;@63AB1
	mov	si, word ptr [bp-0Ch]	;@63AB3
	mov	ax, word ptr es:[bx+8]	;@63AB6
	mov	word ptr [bp-0Ah], ax	;@63ABA
@@7:	add	word ptr [bp-0Ch], 0Eh	;@63ABD
@@8:	mov	ax, word ptr [bp-0Ch]	;@63AC1
	cmp	ax, word ptr ds:[83AEh]	;@63AC4
	jb	@@6	;@63AC8
	or	si, si	;@63ACA
	je	@@9	;@63ACC
	jmp	@@19	;@63ACE
@@9:	jmp	@@21	;@63AD1
@@10:	mov	es, word ptr ds:[83AAh]	;@63AD4
	cmp	word ptr es:[si+2], 0	;@63AD8
	jne	@@11	;@63ADD
	jmp	@@18	;@63ADF
@@11:	mov	ax, word ptr es:[si+8]	;@63AE2
	cmp	ax, word ptr [bp-0Ah]	;@63AE6
	je	@@12	;@63AE9
	jmp	@@18	;@63AEB
@@12:	mov	es, word ptr ds:[83AAh]	;@63AEE
	mov	ax, word ptr es:[si+2]	;@63AF2
	mov	word ptr [bp-4], ax	;@63AF6
	mov	word ptr es:[si+2], 0	;@63AF9
	push	si	;@63AFF
	push	cs	;@63B00
	call	L6393E	;@63B01
	mov	word ptr [bp-2], 0	;@63B04
	mov	es, word ptr ds:[83AAh]	;@63B09
	push	word ptr es:[si+8]	;@63B0D
	db	9Ah, 61h, 0, 88h, 4	; lcall 0x488, 0x61	;@63B11
	mov	word ptr [bp-8], ax	;@63B16
	cmp	word ptr [bp-8], 0	;@63B19
	je	@@13	;@63B1D
	mov	bx, word ptr [bp-8]	;@63B1F
	mov	es, word ptr ds:[8AB0h]	;@63B22
	cmp	word ptr es:[bx+2], 0	;@63B26
	je	@@13	;@63B2B
	mov	bx, word ptr es:[bx+2]	;@63B2D
	mov	ax, word ptr es:[bx+2]	;@63B31
	mov	word ptr [bp-6], ax	;@63B35
	jmp	short @@14	;@63B38
@@13:	mov	word ptr [bp-6], 0	;@63B3A
@@14:	mov	word ptr ds:[8D60h], 69BAh	;@63B3F
	push	word ptr [bp-6]	;@63B45
	push	cs	;@63B48
	call	L637AF	;@63B49
	mov	es, word ptr ds:[83AAh]	;@63B4C
	push	word ptr es:[si+8]	;@63B50
	push	cs	;@63B54
	call	L637AF	;@63B55
	mov	es, word ptr ds:[83AAh]	;@63B58
	mov	di, word ptr es:[si+0Ch]	;@63B5C
	jmp	short @@17	;@63B60
@@15:	cmp	word ptr [bp-2], 3E8h	;@63B62
	jl	@@16	;@63B67
	mov	al, 94h	;@63B69
	push	ax	;@63B6B
	push	cs	;@63B6C
	call	L6382A	;@63B6D
	mov	word ptr ds:[8D60h], 69BAh	;@63B70
	push	word ptr [bp-6]	;@63B76
	push	cs	;@63B79
	call	L637AF	;@63B7A
	mov	es, word ptr ds:[83AAh]	;@63B7D
	push	word ptr es:[si+8]	;@63B81
	push	cs	;@63B85
	call	L637AF	;@63B86
	mov	word ptr [bp-2], 0	;@63B89
@@16:	mov	es, word ptr ds:[88D4h]	;@63B8E
	mov	ax, word ptr es:[di]	;@63B92
	mov	bx, word ptr ds:[8D60h]	;@63B95
	mov	word ptr [bx], ax	;@63B99
	add	word ptr ds:[8D60h], 2	;@63B9B
	mov	ax, word ptr es:[di+2]	;@63BA0
	mov	bx, word ptr ds:[8D60h]	;@63BA4
	mov	word ptr [bx], ax	;@63BA8
	add	word ptr ds:[8D60h], 2	;@63BAA
	add	di, 4	;@63BAF
	inc	word ptr [bp-2]	;@63BB2
@@17:	dec	word ptr [bp-4]	;@63BB5
	jge	@@15	;@63BB8
	mov	al, 94h	;@63BBA
	push	ax	;@63BBC
	push	cs	;@63BBD
	call	L6382A	;@63BBE
@@18:	add	si, 0Eh	;@63BC1
@@19:	cmp	si, word ptr ds:[83AEh]	;@63BC4
	jae	@@20	;@63BC8
	jmp	@@10	;@63BCA
@@20:	jmp	@@5	;@63BCD
@@21:	pop	di	;@63BD0
	pop	si	;@63BD1
	mov	sp, bp	;@63BD2
	pop	bp	;@63BD4
	dec	bp	;@63BD5
	ret	;@63BD6
	push	bp	;@63BD7
	mov	bp, sp	;@63BD8
	mov	word ptr ds:[8D60h], 69BAh	;@63BDA
	push	word ptr [bp+8]	;@63BE0
	push	word ptr [bp+6]	;@63BE3
	push	cs	;@63BE6
	call	L637E4	;@63BE7
	mov	al, 80h	;@63BEA
	push	ax	;@63BEC
	push	cs	;@63BED
	call	L6382A	;@63BEE
	mov	word ptr ds:[8D60h], 69BAh	;@63BF1
	mov	bx, word ptr ds:[8D60h]	;@63BF7
	mov	word ptr [bx], 0	;@63BFB
	add	word ptr ds:[8D60h], 2	;@63BFF
	push	ds	;@63C04
	mov	ax, 5557h	;@63C05
	push	ax	;@63C08
	push	cs	;@63C09
	call	L637E4	;@63C0A
	mov	al, 88h	;@63C0D
	push	ax	;@63C0F
	push	cs	;@63C10
	call	L6382A	;@63C11
	cmp	byte ptr ds:[1729h], 0	;@63C14
	je	@@22	;@63C19
	mov	word ptr ds:[8D60h], 69BAh	;@63C1B
	mov	bx, word ptr ds:[8D60h]	;@63C21
	mov	word ptr [bx], 0A100h	;@63C25
	add	word ptr ds:[8D60h], 2	;@63C29
	mov	bx, word ptr ds:[8D60h]	;@63C2E
	mov	byte ptr [bx], 1	;@63C32
	inc	word ptr ds:[8D60h]	;@63C35
	mov	bx, word ptr ds:[8D60h]	;@63C39
	mov	word ptr [bx], 4454h	;@63C3D
	add	word ptr ds:[8D60h], 2	;@63C41
	mov	al, 88h	;@63C46
	push	ax	;@63C48
	push	cs	;@63C49
	call	L6382A	;@63C4A
@@22:	pop	bp	;@63C4D
	retf	4	;@63C4E
	push	bp	;@63C51
	mov	bp, sp	;@63C52
	sub	sp, 0Ah	;@63C54
	cmp	byte ptr ds:[171Eh], 0	;@63C57
	je	@@23	;@63C5C
	jmp	@@26	;@63C5E
@@23:	push	word ptr [bp+8]	;@63C61
	push	word ptr [bp+6]	;@63C64
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@63C67
	mov	word ptr [bp-2], ax	;@63C6C
	mov	al, 88h	;@63C6F
	push	ax	;@63C71
	mov	ax, word ptr [bp-2]	;@63C72
	add	ax, 8	;@63C75
	push	ax	;@63C78
	call	OBJ_BEGIN_RECORD	;@63C79
	mov	al, 0	;@63C7C
	push	ax	;@63C7E
	call	OBJ_OUT_BYTE	;@63C7F
	mov	al, 0E9h	;@63C82
	push	ax	;@63C84
	call	OBJ_OUT_BYTE	;@63C85
	push	word ptr [bp+8]	;@63C88
	push	word ptr [bp+6]	;@63C8B
	db	9Ah, 20h, 0, 80h, 3	; lcall 0x380, 0x20	;@63C8E
	mov	word ptr [bp-8], dx	;@63C93
	mov	word ptr [bp-0Ah], ax	;@63C96
	mov	al, byte ptr [bp-0Ah]	;@63C99
	push	ax	;@63C9C
	call	OBJ_OUT_BYTE	;@63C9D
	mov	al, byte ptr [bp-9]	;@63CA0
	push	ax	;@63CA3
	call	OBJ_OUT_BYTE	;@63CA4
	mov	al, byte ptr [bp-8]	;@63CA7
	push	ax	;@63CAA
	call	OBJ_OUT_BYTE	;@63CAB
	mov	al, byte ptr [bp-7]	;@63CAE
	push	ax	;@63CB1
	call	OBJ_OUT_BYTE	;@63CB2
	mov	al, byte ptr [bp-2]	;@63CB5
	push	ax	;@63CB8
	call	OBJ_OUT_BYTE	;@63CB9
	mov	ax, word ptr [bp+8]	;@63CBC
	mov	dx, word ptr [bp+6]	;@63CBF
	mov	word ptr [bp-4], ax	;@63CC2
	mov	word ptr [bp-6], dx	;@63CC5
	jmp	short @@25	;@63CC8
@@24:	les	bx, dword ptr [bp-6]	;@63CCA
	mov	al, byte ptr es:[bx]	;@63CCD
	push	ax	;@63CD0
	call	OBJ_OUT_BYTE	;@63CD1
	inc	word ptr [bp-6]	;@63CD4
@@25:	les	bx, dword ptr [bp-6]	;@63CD7
	cmp	byte ptr es:[bx], 0	;@63CDA
	jne	@@24	;@63CDE
	call	OBJ_END_RECORD	;@63CE0
@@26:	mov	sp, bp	;@63CE3
	pop	bp	;@63CE5
	retf	4	;@63CE6
	push	bp	;@63CE9
	mov	bp, sp	;@63CEA
	sub	sp, 4Ch	;@63CEC
	push	si	;@63CEF
	push	di	;@63CF0
	push	word ptr ds:[88E4h]	;@63CF1
	db	9Ah, 39h, 0, 88h, 4	; lcall 0x488, 0x39	;@63CF5
	call	dword ptr ds:[8370h]	;@63CFA
	push	ax	;@63CFE
	db	9Ah, 34h, 0, 88h, 4	; lcall 0x488, 0x34	;@63CFF
	mov	bx, word ptr ds:[8ABEh]	;@63D04
	mov	es, word ptr ds:[8AB0h]	;@63D08
	mov	ax, word ptr es:[bx+0Ch]	;@63D0C
	mov	word ptr [bp-0Ch], ax	;@63D10
	mov	word ptr [bp-0Ah], 0	;@63D13
	mov	word ptr [bp-8], 0	;@63D18
	jmp	short @@28	;@63D1D
@@27:	mov	es, word ptr ds:[88CCh]	;@63D1F
	mov	bx, word ptr [bp-0Ah]	;@63D23
	mov	al, byte ptr es:[bx]	;@63D26
	push	ax	;@63D29
	db	9Ah, 2Fh, 0, 88h, 4	; lcall 0x488, 0x2f	;@63D2A
	inc	word ptr [bp-0Ah]	;@63D2F
	inc	word ptr [bp-8]	;@63D32
@@28:	mov	ax, word ptr [bp-8]	;@63D35
	cmp	ax, word ptr ds:[88D0h]	;@63D38
	jb	@@27	;@63D3C
	mov	al, byte ptr ds:[171Eh]	;@63D3E
	cbw	;@63D41
	or	ax, ax	;@63D42
	jne	@@29	;@63D44
	mov	word ptr ds:[8D60h], 69BAh	;@63D46
	mov	bx, word ptr ds:[8D60h]	;@63D4C
	mov	word ptr [bx], 0E900h	;@63D50
	add	word ptr ds:[8D60h], 2	;@63D54
	mov	al, 88h	;@63D59
	push	ax	;@63D5B
	push	cs	;@63D5C
	call	L6382A	;@63D5D
@@29:	mov	word ptr ds:[8D60h], 69BAh	;@63D60
	mov	bx, word ptr ds:[8D60h]	;@63D66
	mov	word ptr [bx], 0EA00h	;@63D6A
	add	word ptr ds:[8D60h], 2	;@63D6E
	cmp	byte ptr ds:[1782h], 0	;@63D73
	je	@@30	;@63D78
	mov	al, 5	;@63D7A
	jmp	short @@31	;@63D7C
@@30:	mov	al, 1	;@63D7E
@@31:	mov	bx, word ptr ds:[8D60h]	;@63D80
	mov	byte ptr [bx], al	;@63D84
	inc	word ptr ds:[8D60h]	;@63D86
	mov	al, byte ptr ds:[1736h]	;@63D8A
	shl	al, 1	;@63D8D
	shl	al, 1	;@63D8F
	shl	al, 1	;@63D91
	mov	dl, byte ptr ds:[170Fh]	;@63D93
	or	dl, al	;@63D97
	mov	bx, word ptr ds:[8D60h]	;@63D99
	mov	byte ptr [bx], dl	;@63D9D
	inc	word ptr ds:[8D60h]	;@63D9F
	mov	al, 88h	;@63DA3
	push	ax	;@63DA5
	push	cs	;@63DA6
	call	L6382A	;@63DA7
	mov	word ptr ds:[8D60h], 69BAh	;@63DAA
	mov	bx, word ptr ds:[8D60h]	;@63DB0
	mov	byte ptr [bx], 0	;@63DB4
	inc	word ptr ds:[8D60h]	;@63DB7
	mov	si, word ptr ds:[8ABAh]	;@63DBB
	jmp	short @@34	;@63DBF
@@32:	mov	es, word ptr ds:[8AB0h]	;@63DC1
	cmp	word ptr es:[si+19h], 0	;@63DC5
	jne	@@33	;@63DCA
	mov	es, word ptr ds:[8AB0h]	;@63DCC
	push	word ptr ds:[7A62h]	;@63DD0
	push	word ptr es:[si+11h]	;@63DD4
	push	cs	;@63DD8
	call	L637E4	;@63DD9
	mov	es, word ptr ds:[8AB0h]	;@63DDC
	push	word ptr ds:[7A62h]	;@63DE0
	push	word ptr es:[si+0Ah]	;@63DE4
	push	cs	;@63DE8
	call	L637E4	;@63DE9
@@33:	mov	es, word ptr ds:[8AB0h]	;@63DEC
	mov	si, word ptr es:[si]	;@63DF0
@@34:	or	si, si	;@63DF3
	jne	@@32	;@63DF5
	mov	di, word ptr ds:[8AC2h]	;@63DF7
	jmp	short @@36	;@63DFB
@@35:	mov	es, word ptr ds:[8AB0h]	;@63DFD
	push	word ptr ds:[7A62h]	;@63E01
	push	word ptr es:[di+4]	;@63E05
	push	cs	;@63E09
	call	L637E4	;@63E0A
	mov	es, word ptr ds:[8AB0h]	;@63E0D
	mov	di, word ptr es:[di]	;@63E11
@@36:	or	di, di	;@63E14
	jne	@@35	;@63E16
	mov	al, 96h	;@63E18
	push	ax	;@63E1A
	push	cs	;@63E1B
	call	L6382A	;@63E1C
	mov	word ptr [bp-6], 2	;@63E1F
	mov	si, word ptr ds:[8ABAh]	;@63E24
	jmp	@@43	;@63E28
@@37:	mov	es, word ptr ds:[8AB0h]	;@63E2B
	cmp	word ptr es:[si+19h], 0	;@63E2F
	je	@@38	;@63E34
	jmp	@@42	;@63E36
@@38:	mov	word ptr ds:[8D60h], 69BAh	;@63E39
	mov	es, word ptr ds:[8AB0h]	;@63E3F
	cmp	byte ptr es:[si+10h], 10h	;@63E43
	jne	@@39	;@63E48
	mov	byte ptr es:[si+10h], 3	;@63E4A
@@39:	mov	es, word ptr ds:[8AB0h]	;@63E4F
	mov	al, byte ptr es:[si+10h]	;@63E53
	mov	cl, 5	;@63E57
	shl	al, cl	;@63E59
	push	ax	;@63E5B
	cmp	word ptr es:[si+0Eh], 1	;@63E5C
	jne	@@40	;@63E61
	cmp	word ptr es:[si+0Ch], 0	;@63E63
	jne	@@40	;@63E68
	mov	al, 2	;@63E6A
	jmp	short @@41	;@63E6C
@@40:	mov	al, 0	;@63E6E
@@41:	pop	dx	;@63E70
	add	dl, al	;@63E71
	add	dl, 8	;@63E73
	mov	bx, word ptr ds:[8D60h]	;@63E76
	mov	byte ptr [bx], dl	;@63E7A
	inc	word ptr ds:[8D60h]	;@63E7C
	mov	es, word ptr ds:[8AB0h]	;@63E80
	mov	ax, word ptr es:[si+0Ch]	;@63E84
	mov	bx, word ptr ds:[8D60h]	;@63E88
	mov	word ptr [bx], ax	;@63E8C
	add	word ptr ds:[8D60h], 2	;@63E8E
	push	word ptr [bp-6]	;@63E93
	push	cs	;@63E96
	call	L637AF	;@63E97
	mov	ax, word ptr [bp-6]	;@63E9A
	inc	ax	;@63E9D
	push	ax	;@63E9E
	push	cs	;@63E9F
	call	L637AF	;@63EA0
	mov	bx, word ptr ds:[8D60h]	;@63EA3
	mov	byte ptr [bx], 1	;@63EA7
	inc	word ptr ds:[8D60h]	;@63EAA
	mov	al, 98h	;@63EAE
	push	ax	;@63EB0
	push	cs	;@63EB1
	call	L6382A	;@63EB2
	add	word ptr [bp-6], 2	;@63EB5
@@42:	mov	es, word ptr ds:[8AB0h]	;@63EB9
	mov	si, word ptr es:[si]	;@63EBD
@@43:	or	si, si	;@63EC0
	je	@@44	;@63EC2
	jmp	@@37	;@63EC4
@@44:	mov	si, word ptr ds:[8ABAh]	;@63EC7
	jmp	@@51	;@63ECB
@@45:	mov	es, word ptr ds:[8AB0h]	;@63ECE
	cmp	word ptr es:[si+19h], 0	;@63ED2
	jne	@@46	;@63ED7
	jmp	@@50	;@63ED9
@@46:	mov	word ptr ds:[8D60h], 69BAh	;@63EDC
	mov	es, word ptr ds:[8AB0h]	;@63EE2
	push	word ptr ds:[7A62h]	;@63EE6
	push	word ptr es:[si+11h]	;@63EEA
	push	cs	;@63EEE
	call	L637E4	;@63EEF
	mov	bx, word ptr ds:[8D60h]	;@63EF2
	mov	byte ptr [bx], 0	;@63EF6
	inc	word ptr ds:[8D60h]	;@63EF9
	mov	es, word ptr ds:[8AB0h]	;@63EFD
	mov	ax, word ptr es:[si+19h]	;@63F01
	and	ax, 7FFFh	;@63F05
	push	ax	;@63F08
	push	cs	;@63F09
	call	L637AF	;@63F0A
	mov	es, word ptr ds:[8AB0h]	;@63F0D
	cmp	word ptr es:[si+0Eh], 0	;@63F11
	jg	@@48	;@63F16
	jne	@@47	;@63F18
	cmp	word ptr es:[si+0Ch], 80h	;@63F1A
	ja	@@48	;@63F20
@@47:	mov	es, word ptr ds:[8AB0h]	;@63F22
	mov	al, byte ptr es:[si+0Ch]	;@63F26
	mov	bx, word ptr ds:[8D60h]	;@63F2A
	mov	byte ptr [bx], al	;@63F2E
	inc	word ptr ds:[8D60h]	;@63F30
	jmp	short @@49	;@63F34
@@48:	mov	bx, word ptr ds:[8D60h]	;@63F36
	mov	byte ptr [bx], 81h	;@63F3A
	inc	word ptr ds:[8D60h]	;@63F3D
	mov	es, word ptr ds:[8AB0h]	;@63F41
	mov	ax, word ptr es:[si+0Ch]	;@63F45
	mov	bx, word ptr ds:[8D60h]	;@63F49
	mov	word ptr [bx], ax	;@63F4D
	add	word ptr ds:[8D60h], 2	;@63F4F
@@49:	mov	al, 0B0h	;@63F54
	push	ax	;@63F56
	push	cs	;@63F57
	call	L6382A	;@63F58
@@50:	mov	es, word ptr ds:[8AB0h]	;@63F5B
	mov	si, word ptr es:[si]	;@63F5F
@@51:	or	si, si	;@63F62
	je	@@52	;@63F64
	jmp	@@45	;@63F66
@@52:	mov	di, word ptr ds:[8AC2h]	;@63F69
	jmp	@@59	;@63F6D
@@53:	mov	word ptr ds:[8D60h], 69BAh	;@63F70
	push	word ptr [bp-6]	;@63F76
	push	cs	;@63F79
	call	L637AF	;@63F7A
	mov	word ptr [bp-2], 0	;@63F7D
	mov	word ptr [bp-4], 0	;@63F82
	mov	si, word ptr ds:[8ABAh]	;@63F87
	jmp	short @@56	;@63F8B
@@54:	mov	es, word ptr ds:[8AB0h]	;@63F8D
	cmp	word ptr es:[si+2], di	;@63F91
	jne	@@55	;@63F95
	mov	ax, word ptr es:[si+0Eh]	;@63F97
	mov	dx, word ptr es:[si+0Ch]	;@63F9B
	add	word ptr [bp-4], dx	;@63F9F
	adc	word ptr [bp-2], ax	;@63FA2
	mov	bx, word ptr ds:[8D60h]	;@63FA5
	mov	byte ptr [bx], 0FFh	;@63FA9
	inc	word ptr ds:[8D60h]	;@63FAC
	push	word ptr es:[si+4]	;@63FB0
	push	cs	;@63FB4
	call	L637AF	;@63FB5
@@55:	mov	es, word ptr ds:[8AB0h]	;@63FB8
	mov	si, word ptr es:[si]	;@63FBC
@@56:	or	si, si	;@63FBF
	jne	@@54	;@63FC1
	cmp	word ptr [bp-2], 1	;@63FC3
	jl	@@58	;@63FC7
	jg	@@57	;@63FC9
	cmp	word ptr [bp-4], 0	;@63FCB
	jbe	@@58	;@63FCF
@@57:	push	ss	;@63FD1
	lea	ax, [bp-4Ch]	;@63FD2
	push	ax	;@63FD5
	mov	es, word ptr ds:[8AB0h]	;@63FD6
	push	word ptr ds:[7A62h]	;@63FDA
	push	word ptr es:[di+4]	;@63FDE
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@63FE2
	push	ss	;@63FE7
	lea	ax, [bp-4Ch]	;@63FE8
	push	ax	;@63FEB
	mov	ax, 34h	;@63FEC
	push	ax	;@63FEF
	db	9Ah, 0C6h, 0, 20h, 0	; lcall 0x20, 0xc6	;@63FF0
	add	sp, 6	;@63FF5
@@58:	mov	al, 9Ah	;@63FF8
	push	ax	;@63FFA
	push	cs	;@63FFB
	call	L6382A	;@63FFC
	mov	es, word ptr ds:[8AB0h]	;@63FFF
	mov	di, word ptr es:[di]	;@64003
	inc	word ptr [bp-6]	;@64006
@@59:	or	di, di	;@64009
	je	@@60	;@6400B
	jmp	@@53	;@6400D
@@60:	push	word ptr [bp-0Ch]	;@64010
	call	dword ptr ds:[833Ch]	;@64013
	mov	si, word ptr ds:[8ABAh]	;@64017
	jmp	short @@62	;@6401B
@@61:	push	si	;@6401D
	call	OBJ_WRITE_SEGMENT_DATA	;@6401E
	mov	es, word ptr ds:[8AB0h]	;@64021
	mov	si, word ptr es:[si]	;@64025
@@62:	or	si, si	;@64028
	jne	@@61	;@6402A
	call	OBJ_WRITE_LINE_NUMBERS	;@6402C
	mov	word ptr ds:[8D60h], 69BAh	;@6402F
	mov	bx, word ptr ds:[8D60h]	;@64035
	mov	byte ptr [bx], 0	;@64039
	inc	word ptr ds:[8D60h]	;@6403C
	mov	al, 8Ah	;@64040
	push	ax	;@64042
	push	cs	;@64043
	call	L6382A	;@64044
	pop	di	;@64047
	pop	si	;@64048
	mov	sp, bp	;@64049
	pop	bp	;@6404B
	retf	;@6404C
	push	bp	;@6404D
	mov	bp, sp	;@6404E
	pop	bp	;@64050
	retf	;@64051
OBJ_WRITE_SEGMENT_DATA:	inc	bp	;@64052
	push	bp	;@64053
	mov	bp, sp	;@64054
	sub	sp, 0Ch	;@64056
	push	si	;@64059
	push	di	;@6405A
	mov	si, word ptr [bp+4]	;@6405B
	mov	word ptr [bp-0Ch], 0	;@6405E
	mov	es, word ptr ds:[8AB0h]	;@64063
	mov	ax, word ptr es:[si+6]	;@64067
	jmp	@@8	;@6406B
@@1:	mov	bx, word ptr [bp-2]	;@6406E
	mov	es, word ptr ds:[8A78h]	;@64071
	mov	ax, word ptr es:[bx+2]	;@64075
	mov	word ptr [bp-4], ax	;@64079
	mov	word ptr [bp-6], ax	;@6407C
	mov	word ptr ds:[8D60h], 69BAh	;@6407F
	mov	di, word ptr es:[bx+4]	;@64085
	jmp	short @@3	;@64089
@@2:	push	si	;@6408B
	push	word ptr [bp-2]	;@6408C
	push	di	;@6408F
	call	OBJ_WRITE_FIXUP	;@64090
	mov	es, word ptr ds:[8AA0h]	;@64093
	mov	di, word ptr es:[di]	;@64097
@@3:	or	di, di	;@6409A
	jne	@@2	;@6409C
	mov	es, word ptr ds:[8AB0h]	;@6409E
	cmp	word ptr es:[si+4], 7Fh	;@640A2
	jle	@@4	;@640A7
	mov	al, 0A0h	;@640A9
	push	ax	;@640AB
	mov	ax, word ptr [bp-4]	;@640AC
	add	ax, 5	;@640AF
	push	ax	;@640B2
	call	OBJ_BEGIN_RECORD	;@640B3
	mov	es, word ptr ds:[8AB0h]	;@640B6
	mov	ax, word ptr es:[si+4]	;@640BA
	mov	cl, 8	;@640BE
	sar	ax, cl	;@640C0
	or	al, 80h	;@640C2
	push	ax	;@640C4
	call	OBJ_OUT_BYTE	;@640C5
	jmp	short @@5	;@640C8
@@4:	mov	al, 0A0h	;@640CA
	push	ax	;@640CC
	mov	ax, word ptr [bp-4]	;@640CD
	add	ax, 4	;@640D0
	push	ax	;@640D3
	call	OBJ_BEGIN_RECORD	;@640D4
@@5:	mov	es, word ptr ds:[8AB0h]	;@640D7
	mov	al, byte ptr es:[si+4]	;@640DB
	push	ax	;@640DF
	call	OBJ_OUT_BYTE	;@640E0
	mov	es, word ptr ds:[8A78h]	;@640E3
	mov	bx, word ptr [bp-2]	;@640E7
	mov	ax, word ptr es:[bx]	;@640EA
	mov	word ptr [bp-8], ax	;@640ED
	mov	al, byte ptr [bp-8]	;@640F0
	and	al, 0FFh	;@640F3
	push	ax	;@640F5
	call	OBJ_OUT_BYTE	;@640F6
	mov	ax, word ptr [bp-8]	;@640F9
	mov	cl, 8	;@640FC
	shr	ax, cl	;@640FE
	push	ax	;@64100
	call	OBJ_OUT_BYTE	;@64101
	mov	es, word ptr ds:[8AB0h]	;@64104
	mov	ax, word ptr [bp-8]	;@64108
	sub	ax, word ptr es:[si+17h]	;@6410B
	mov	word ptr [bp-0Ah], ax	;@6410F
	jmp	short @@7	;@64112
@@6:	dec	word ptr [bp-4]	;@64114
	mov	es, word ptr ds:[8AB0h]	;@64117
	les	bx, dword ptr es:[si+13h]	;@6411B
	mov	es, word ptr es:[bx]	;@6411F
	mov	bx, word ptr [bp-0Ah]	;@64122
	mov	al, byte ptr es:[bx]	;@64125
	push	ax	;@64128
	call	OBJ_OUT_BYTE	;@64129
	inc	word ptr [bp-0Ah]	;@6412C
@@7:	cmp	word ptr [bp-4], 0	;@6412F
	ja	@@6	;@64133
	call	OBJ_END_RECORD	;@64135
	mov	al, 9Ch	;@64138
	push	ax	;@6413A
	push	cs	;@6413B
	call	L6382A	;@6413C
	mov	ax, word ptr [bp-6]	;@6413F
	add	word ptr [bp-0Ch], ax	;@64142
	mov	bx, word ptr [bp-2]	;@64145
	mov	es, word ptr ds:[8A78h]	;@64148
	mov	ax, word ptr es:[bx+8]	;@6414C
@@8:	mov	word ptr [bp-2], ax	;@64150
	cmp	word ptr [bp-2], 0	;@64153
	je	@@9	;@64157
	jmp	@@1	;@64159
@@9:	pop	di	;@6415C
	pop	si	;@6415D
	mov	sp, bp	;@6415E
	pop	bp	;@64160
	dec	bp	;@64161
	ret	2	;@64162
OBJ_PATCH_FIXUP_WORD:	inc	bp	;@64165
	push	bp	;@64166
	mov	bp, sp	;@64167
	dec	sp	;@64169
	dec	sp	;@6416A
	push	si	;@6416B
	push	di	;@6416C
	mov	si, word ptr [bp+0Ah]	;@6416D
	mov	di, word ptr [bp+6]	;@64170
	mov	es, word ptr ds:[8A78h]	;@64173
	mov	bx, word ptr [bp+8]	;@64177
	add	di, word ptr es:[bx]	;@6417A
	mov	es, word ptr ds:[8AB0h]	;@6417D
	mov	ax, di	;@64181
	sub	ax, word ptr es:[si+17h]	;@64183
	mov	word ptr [bp-2], ax	;@64187
	les	bx, dword ptr es:[si+13h]	;@6418A
	mov	es, word ptr es:[bx]	;@6418E
	mov	bx, word ptr [bp-2]	;@64191
	mov	ax, word ptr [bp+4]	;@64194
	add	word ptr es:[bx], ax	;@64197
	pop	di	;@6419A
	pop	si	;@6419B
	mov	sp, bp	;@6419C
	pop	bp	;@6419E
	dec	bp	;@6419F
	ret	8	;@641A0
OBJ_WRITE_FIXUP:	inc	bp	;@641A3
	push	bp	;@641A4
	mov	bp, sp	;@641A5
	sub	sp, 0Ah	;@641A7
	push	si	;@641AA
	push	di	;@641AB
	mov	si, word ptr [bp+8]	;@641AC
	mov	bx, word ptr [bp+4]	;@641AF
	mov	es, word ptr ds:[8AA0h]	;@641B2
	mov	di, word ptr es:[bx+4]	;@641B6
	mov	ax, word ptr es:[bx+2]	;@641BA
	mov	word ptr [bp-6], ax	;@641BE
	mov	ax, word ptr es:[bx+6]	;@641C1
	mov	word ptr [bp-2], ax	;@641C5
	cmp	word ptr [bp-2], 6	;@641C8
	jne	@@3	;@641CC
	push	di	;@641CE
	call	dword ptr ds:[836Ch]	;@641CF
	cmp	ax, 2	;@641D3
	jne	@@1	;@641D6
	jmp	@@7	;@641D8
@@1:	push	di	;@641DB
	call	dword ptr ds:[8334h]	;@641DC
	mov	word ptr [bp-0Ah], ax	;@641E0
	push	di	;@641E3
	call	dword ptr ds:[8350h]	;@641E4
	mov	es, word ptr ds:[8AB0h]	;@641E8
	cmp	ax, word ptr es:[si+4]	;@641EC
	jne	@@2	;@641F0
	mov	es, word ptr ds:[8A78h]	;@641F2
	mov	bx, word ptr [bp+6]	;@641F6
	mov	ax, word ptr es:[bx]	;@641F9
	add	ax, word ptr [bp-6]	;@641FC
	inc	ax	;@641FF
	inc	ax	;@64200
	sub	word ptr [bp-0Ah], ax	;@64201
@@2:	push	si	;@64204
	push	word ptr [bp+6]	;@64205
	push	word ptr [bp-6]	;@64208
	push	word ptr [bp-0Ah]	;@6420B
	call	OBJ_PATCH_FIXUP_WORD	;@6420E
	push	di	;@64211
	call	dword ptr ds:[8350h]	;@64212
	mov	es, word ptr ds:[8AB0h]	;@64216
	cmp	ax, word ptr es:[si+4]	;@6421A
	jne	@@7	;@6421E
	jmp	@@23	;@64220
@@3:	cmp	word ptr [bp-2], 1	;@64223
	je	@@4	;@64227
	cmp	word ptr [bp-2], 7	;@64229
	jne	@@5	;@6422D
@@4:	push	di	;@6422F
	call	dword ptr ds:[836Ch]	;@64230
	cmp	ax, 2	;@64234
	je	@@7	;@64237
	push	si	;@64239
	push	word ptr [bp+6]	;@6423A
	push	word ptr [bp-6]	;@6423D
	push	di	;@64240
	call	dword ptr ds:[8334h]	;@64241
	push	ax	;@64245
	call	OBJ_PATCH_FIXUP_WORD	;@64246
	jmp	short @@7	;@64249
@@5:	cmp	word ptr [bp-2], 10h	;@6424B
	jne	@@6	;@6424F
	push	si	;@64251
	push	word ptr [bp+6]	;@64252
	push	word ptr [bp-6]	;@64255
	mov	es, word ptr ds:[8A78h]	;@64258
	mov	bx, word ptr [bp+6]	;@6425C
	mov	ax, word ptr es:[bx]	;@6425F
	add	ax, word ptr [bp-6]	;@64262
	push	ax	;@64265
	call	OBJ_PATCH_FIXUP_WORD	;@64266
	jmp	short @@7	;@64269
@@6:	cmp	word ptr [bp-2], 5	;@6426B
	jne	@@7	;@6426F
	or	di, di	;@64271
	je	@@7	;@64273
	push	si	;@64275
	push	word ptr [bp+6]	;@64276
	push	word ptr [bp-6]	;@64279
	push	di	;@6427C
	call	OBJ_PATCH_FIXUP_WORD	;@6427D
	xor	di, di	;@64280
@@7:	mov	bx, word ptr [bp-2]	;@64282
	mov	al, byte ptr [bx+5546h]	;@64285
	cbw	;@64289
	mov	word ptr [bp-4], ax	;@6428A
	cmp	byte ptr ds:[1729h], 0	;@6428D
	jne	@@8	;@64292
	cmp	byte ptr ds:[1796h], 0	;@64294
	je	@@9	;@64299
@@8:	cmp	word ptr [bp-2], 1	;@6429B
	jne	@@9	;@6429F
	push	di	;@642A1
	call	dword ptr ds:[837Ch]	;@642A2
	cmp	al, 12h	;@642A6
	jne	@@9	;@642A8
	push	di	;@642AA
	call	dword ptr ds:[8384h]	;@642AB
	push	ax	;@642AF
	call	dword ptr ds:[82F0h]	;@642B0
	test	ax, 1	;@642B4
	je	@@9	;@642B7
	mov	word ptr [bp-4], 0D4h	;@642B9
@@9:	mov	ax, word ptr [bp-6]	;@642BE
	mov	cl, 8	;@642C1
	shr	ax, cl	;@642C3
	mov	dl, byte ptr [bp-4]	;@642C5
	or	dl, al	;@642C8
	mov	bx, word ptr ds:[8D60h]	;@642CA
	mov	byte ptr [bx], dl	;@642CE
	inc	word ptr ds:[8D60h]	;@642D0
	mov	al, byte ptr [bp-6]	;@642D4
	and	al, 0FFh	;@642D7
	mov	bx, word ptr ds:[8D60h]	;@642D9
	mov	byte ptr [bx], al	;@642DD
	inc	word ptr ds:[8D60h]	;@642DF
	cmp	word ptr [bp-2], 0	;@642E3
	jne	@@12	;@642E7
	push	si	;@642E9
	push	word ptr [bp+6]	;@642EA
	push	word ptr [bp-6]	;@642ED
	mov	es, word ptr ds:[65DEh]	;@642F0
	push	word ptr es:[di]	;@642F4
	call	OBJ_PATCH_FIXUP_WORD	;@642F7
	mov	es, word ptr ds:[8AB0h]	;@642FA
	cmp	word ptr es:[si+2], 0	;@642FE
	je	@@10	;@64303
	mov	bx, word ptr ds:[8D60h]	;@64305
	mov	byte ptr [bx], 14h	;@64309
	inc	word ptr ds:[8D60h]	;@6430C
	mov	bx, word ptr es:[si+2]	;@64310
	push	word ptr es:[bx+2]	;@64314
	push	cs	;@64318
	call	L637AF	;@64319
	jmp	short @@11	;@6431C
@@10:	mov	bx, word ptr ds:[8D60h]	;@6431E
	mov	byte ptr [bx], 54h	;@64322
	inc	word ptr ds:[8D60h]	;@64325
@@11:	mov	es, word ptr ds:[8AB0h]	;@64329
	mov	al, byte ptr es:[si+4]	;@6432D
	mov	bx, word ptr ds:[8D60h]	;@64331
	mov	byte ptr [bx], al	;@64335
	inc	word ptr ds:[8D60h]	;@64337
	jmp	@@23	;@6433B
@@12:	cmp	word ptr [bp-2], 5	;@6433E
	je	@@13	;@64342
	cmp	word ptr [bp-2], 10h	;@64344
	jne	@@16	;@64348
@@13:	mov	es, word ptr ds:[8AB0h]	;@6434A
	cmp	word ptr es:[si+2], 0	;@6434E
	je	@@14	;@64353
	mov	bx, word ptr ds:[8D60h]	;@64355
	mov	byte ptr [bx], 14h	;@64359
	inc	word ptr ds:[8D60h]	;@6435C
	mov	bx, word ptr es:[si+2]	;@64360
	push	word ptr es:[bx+2]	;@64364
	push	cs	;@64368
	call	L637AF	;@64369
	jmp	short @@15	;@6436C
@@14:	mov	bx, word ptr ds:[8D60h]	;@6436E
	mov	byte ptr [bx], 54h	;@64372
	inc	word ptr ds:[8D60h]	;@64375
@@15:	mov	es, word ptr ds:[8AB0h]	;@64379
	push	word ptr es:[si+4]	;@6437D
	jmp	@@22	;@64381
@@16:	mov	bx, word ptr [bp+4]	;@64384
	mov	es, word ptr ds:[8AA0h]	;@64387
	cmp	word ptr es:[bx+6], 0Ah	;@6438B
	jne	@@18	;@64390
	push	word ptr ds:[88E4h]	;@64392
	db	9Ah, 61h, 0, 88h, 4	; lcall 0x488, 0x61	;@64396
	mov	word ptr [bp-8], ax	;@6439B
	mov	bx, word ptr [bp-8]	;@6439E
	mov	es, word ptr ds:[8AB0h]	;@643A1
	cmp	word ptr es:[bx+2], 0	;@643A5
	je	@@17	;@643AA
	mov	bx, word ptr ds:[8D60h]	;@643AC
	mov	byte ptr [bx], 14h	;@643B0
	inc	word ptr ds:[8D60h]	;@643B3
	mov	bx, word ptr [bp-8]	;@643B7
	mov	bx, word ptr es:[bx+2]	;@643BA
	push	word ptr es:[bx+2]	;@643BE
	push	cs	;@643C2
	call	L637AF	;@643C3
	jmp	@@21	;@643C6
@@17:	mov	bx, word ptr ds:[8D60h]	;@643C9
	mov	byte ptr [bx], 54h	;@643CD
	inc	word ptr ds:[8D60h]	;@643D0
	jmp	@@21	;@643D4
	db	0E9h, 0D5h, 0	;@643D7
@@18:	mov	bx, word ptr [bp+4]	;@643DA
	mov	es, word ptr ds:[8AA0h]	;@643DD
	cmp	word ptr es:[bx+6], 0Bh	;@643E1
	jne	@@19	;@643E6
	mov	bx, word ptr ds:[8D60h]	;@643E8
	mov	byte ptr [bx], 46h	;@643EC
	inc	word ptr ds:[8D60h]	;@643EF
	push	di	;@643F3
	call	dword ptr ds:[8334h]	;@643F4
	push	ax	;@643F8
	jmp	@@22	;@643F9
@@19:	push	di	;@643FC
	call	dword ptr ds:[836Ch]	;@643FD
	dec	ax	;@64401
	mov	bx, ax	;@64402
	cmp	bx, 3	;@64404
	jbe	@@20	;@64407
	jmp	@@23	;@64409
@@20:	shl	bx, 1	;@6440C
	jmp	word ptr cs:[bx+0D37h]	;@6440E
	db	57h, 0FFh, 1Eh, 50h, 83h, 50h, 9Ah, 61h, 0, 88h, 4, 89h, 46h, 0F8h	;@64413
	db	57h, 0FFh, 1Eh, 50h, 83h, 3Dh, 0FFh, 0FFh, 74h, 0Eh, 8Bh, 5Eh
	db	0F8h, 8Eh, 6, 0B0h, 8Ah, 26h, 83h, 7Fh, 2, 0, 75h, 0Dh, 8Bh, 1Eh
	db	60h, 8Dh, 0C6h, 7, 56h, 0FFh, 6, 60h, 8Dh, 0EBh, 1Eh, 8Bh, 1Eh
	db	60h, 8Dh, 0C6h, 7, 16h, 0FFh, 6, 60h, 8Dh, 8Bh, 5Eh, 0F8h, 8Eh
	db	6, 0B0h, 8Ah, 26h, 8Bh, 5Fh, 2, 26h, 0FFh, 77h, 2, 0Eh, 0E8h, 4Bh
	db	0F3h, 57h, 0FFh, 1Eh, 34h, 83h, 50h, 0EBh, 4Eh, 57h, 0FFh, 1Eh
	db	50h, 83h, 50h, 9Ah, 61h, 0, 88h, 4, 89h, 46h, 0F8h, 8Bh, 5Eh, 0F8h
	db	8Eh, 6, 0B0h, 8Ah, 26h, 83h, 7Fh, 2, 0, 74h, 1Ch, 8Bh, 1Eh, 60h
	db	8Dh, 0C6h, 7, 14h, 0FFh, 6, 60h, 8Dh, 8Bh, 5Eh, 0F8h, 26h, 8Bh
	db	5Fh, 2, 26h, 0FFh, 77h, 2, 0Eh, 0E8h, 0Dh, 0F3h, 0EBh, 0Bh, 8Bh
	db	1Eh, 60h, 8Dh, 0C6h, 7, 54h, 0FFh, 6, 60h, 8Dh
@@21:	mov	bx, word ptr [bp-8]	;@644AF
	mov	es, word ptr ds:[8AB0h]	;@644B2
	push	word ptr es:[bx+4]	;@644B6
@@22:	push	cs	;@644BA
	call	L637AF	;@644BB
@@23:	pop	di	;@644BE
	pop	si	;@644BF
	mov	sp, bp	;@644C0
	pop	bp	;@644C2
	dec	bp	;@644C3
	ret	6	;@644C4
	db	0DCh, 0Ch, 83h, 0Ch, 0DCh, 0Ch, 0DCh, 0Ch	;@644C7
OBJ_BEGIN_RECORD:	inc	bp	;@644CF
	push	bp	;@644D0
	mov	bp, sp	;@644D1
	mov	word ptr ds:[8D62h], 0	;@644D3
	mov	al, byte ptr [bp+6]	;@644D9
	push	ax	;@644DC
	call	OBJ_OUT_BYTE	;@644DD
	mov	al, byte ptr [bp+4]	;@644E0
	and	al, 0FFh	;@644E3
	push	ax	;@644E5
	call	OBJ_OUT_BYTE	;@644E6
	mov	ax, word ptr [bp+4]	;@644E9
	mov	cl, 8	;@644EC
	shr	ax, cl	;@644EE
	push	ax	;@644F0
	call	OBJ_OUT_BYTE	;@644F1
	pop	bp	;@644F4
	dec	bp	;@644F5
	ret	4	;@644F6
OBJ_OUT_BYTE:	inc	bp	;@644F9
	push	bp	;@644FA
	mov	bp, sp	;@644FB
	mov	al, byte ptr [bp+4]	;@644FD
	mov	ah, 0	;@64500
	add	word ptr ds:[8D62h], ax	;@64502
	mov	al, byte ptr [bp+4]	;@64506
	push	ax	;@64509
	db	9Ah, 74h, 0, 30h, 0	; lcall 0x30, 0x74	;@6450A
	pop	bp	;@6450F
	dec	bp	;@64510
	ret	2	;@64511
OBJ_END_RECORD:	inc	bp	;@64514
	push	bp	;@64515
	mov	bp, sp	;@64516
	dec	sp	;@64518
	dec	sp	;@64519
	mov	ax, word ptr ds:[8D62h]	;@6451A
	neg	ax	;@6451D
	and	ax, 0FFh	;@6451F
	mov	word ptr [bp-2], ax	;@64522
	mov	al, byte ptr [bp-2]	;@64525
	push	ax	;@64528
	call	OBJ_OUT_BYTE	;@64529
	mov	sp, bp	;@6452C
	pop	bp	;@6452E
	dec	bp	;@6452F
	ret	;@64530
	push	bp	;@64531
	mov	bp, sp	;@64532
	mov	ax, 69BAh	;@64534
	pop	bp	;@64537
	retf	;@64538
O144	ends

G64539	segment byte public 'CODE'
	db	84h, 3, 21h, 2, 17h, 2, 0FFh, 0, 60h, 0, 9Dh, 5, 72h, 5, 68h, 5	;@64539
	db	1, 5, 0DAh, 4, 63h, 8, 55h, 8, 7Dh, 0Dh, 0E5h, 0Ch, 8Ch, 0Ch, 9
	db	0Ch, 0, 0, 0, 0, 0, 0, 0
G64539	ends

O145	segment para public 'CODE'
	assume	cs:O145
L64560:	push	bp	;@64560
	mov	bp, sp	;@64561
	push	si	;@64563
	push	di	;@64564
	cmp	word ptr [bp+8], 0	;@64565
	je	@@6	;@64569
	mov	di, word ptr ds:[8AC2h]	;@6456B
	jmp	short @@2	;@6456F
@@1:	mov	es, word ptr ds:[8AB0h]	;@64571
	push	word ptr ds:[7A62h]	;@64575
	push	word ptr es:[di+4]	;@64579
	push	word ptr ds:[7A62h]	;@6457D
	push	word ptr [bp+8]	;@64581
	db	9Ah, 9, 0, 10h, 1	; lcall 0x110, 9	;@64584
	or	ax, ax	;@64589
	je	@@3	;@6458B
	mov	es, word ptr ds:[8AB0h]	;@6458D
	mov	di, word ptr es:[di]	;@64591
@@2:	or	di, di	;@64594
	jne	@@1	;@64596
@@3:	or	di, di	;@64598
	jne	@@7	;@6459A
	push	ds	;@6459C
	mov	ax, 8AB0h	;@6459D
	push	ax	;@645A0
	mov	ax, 6	;@645A1
	push	ax	;@645A4
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@645A5
	mov	di, ax	;@645AA
	inc	word ptr ds:[8AC6h]	;@645AC
	mov	es, word ptr ds:[8AB0h]	;@645B0
	mov	ax, word ptr ds:[8AC6h]	;@645B4
	mov	word ptr es:[di+2], ax	;@645B7
	mov	ax, word ptr [bp+8]	;@645BB
	mov	word ptr es:[di+4], ax	;@645BE
	mov	word ptr es:[di], 0	;@645C2
	cmp	word ptr ds:[8AC2h], 0	;@645C7
	jne	@@4	;@645CC
	mov	word ptr ds:[8AC2h], di	;@645CE
	jmp	short @@5	;@645D2
@@4:	mov	es, word ptr ds:[8AB0h]	;@645D4
	mov	bx, word ptr ds:[8AC4h]	;@645D8
	mov	word ptr es:[bx], di	;@645DC
@@5:	mov	word ptr ds:[8AC4h], di	;@645DF
	jmp	short @@7	;@645E3
@@6:	xor	di, di	;@645E5
@@7:	mov	si, word ptr ds:[8ABAh]	;@645E7
	jmp	short @@10	;@645EB
@@8:	mov	es, word ptr ds:[8AB0h]	;@645ED
	push	word ptr ds:[7A62h]	;@645F1
	push	word ptr es:[si+11h]	;@645F5
	push	word ptr ds:[7A62h]	;@645F9
	push	word ptr [bp+0Ah]	;@645FD
	db	9Ah, 9, 0, 10h, 1	; lcall 0x110, 9	;@64600
	or	ax, ax	;@64605
	jne	@@9	;@64607
	mov	es, word ptr ds:[8AB0h]	;@64609
	cmp	word ptr es:[si+2], di	;@6460D
	jne	@@9	;@64611
	push	word ptr ds:[7A62h]	;@64613
	push	word ptr es:[si+0Ah]	;@64617
	push	word ptr ds:[7A62h]	;@6461B
	push	word ptr [bp+6]	;@6461F
	db	9Ah, 9, 0, 10h, 1	; lcall 0x110, 9	;@64622
	or	ax, ax	;@64627
	jne	@@9	;@64629
	mov	es, word ptr ds:[8AB0h]	;@6462B
	mov	ax, word ptr es:[si+4]	;@6462F
	jmp	short @@13	;@64633
@@9:	mov	es, word ptr ds:[8AB0h]	;@64635
	mov	si, word ptr es:[si]	;@64639
@@10:	or	si, si	;@6463C
	jne	@@8	;@6463E
	push	ds	;@64640
	mov	ax, 8AB0h	;@64641
	push	ax	;@64644
	mov	ax, 1Bh	;@64645
	push	ax	;@64648
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@64649
	mov	si, ax	;@6464E
	push	word ptr ds:[8AB0h]	;@64650
	push	si	;@64654
	xor	ax, ax	;@64655
	push	ax	;@64657
	mov	ax, 1Bh	;@64658
	push	ax	;@6465B
	db	9Ah, 5, 0, 50h, 1	; lcall 0x150, 5	;@6465C
	mov	es, word ptr ds:[8AB0h]	;@64661
	mov	ax, word ptr [bp+0Ah]	;@64665
	mov	word ptr es:[si+11h], ax	;@64668
	mov	ax, word ptr [bp+6]	;@6466C
	mov	word ptr es:[si+0Ah], ax	;@6466F
	inc	word ptr ds:[88ECh]	;@64673
	mov	ax, word ptr ds:[88ECh]	;@64677
	mov	word ptr es:[si+4], ax	;@6467A
	mov	word ptr es:[si+2], di	;@6467E
	mov	al, byte ptr [bp+0Ch]	;@64682
	mov	byte ptr es:[si+10h], al	;@64685
	mov	word ptr es:[si+19h], 0	;@64689
	cmp	word ptr ds:[8ABAh], 0	;@6468F
	je	@@11	;@64694
	mov	bx, word ptr ds:[8ABCh]	;@64696
	mov	word ptr es:[bx], si	;@6469A
	jmp	short @@12	;@6469D
@@11:	mov	word ptr ds:[8ABAh], si	;@6469F
@@12:	mov	word ptr ds:[8ABCh], si	;@646A3
	mov	ax, word ptr ds:[88ECh]	;@646A7
@@13:	pop	di	;@646AA
	pop	si	;@646AB
	pop	bp	;@646AC
	retf	8	;@646AD
STAOV002:	push	bp	;@646B0
	mov	bp, sp	;@646B1
	dec	sp	;@646B3
	dec	sp	;@646B4
	push	si	;@646B5
	mov	si, word ptr [bp+0Ch]	;@646B6
	mov	ax, word ptr ds:[88ECh]	;@646B9
	mov	word ptr [bp-2], ax	;@646BC
	push	word ptr [bp+8]	;@646BF
	push	word ptr [bp+6]	;@646C2
	xor	ax, ax	;@646C5
	push	ax	;@646C7
	push	ax	;@646C8
	push	cs	;@646C9
	call	L64560	;@646CA
	mov	ax, word ptr [bp-2]	;@646CD
	mov	word ptr ds:[88ECh], ax	;@646D0
	mov	bx, word ptr ds:[8ABCh]	;@646D3
	mov	es, word ptr ds:[8AB0h]	;@646D7
	mov	word ptr es:[bx+4], si	;@646DB
	mov	ax, word ptr [bp+0Ah]	;@646DF
	mov	word ptr es:[bx+19h], ax	;@646E2
	mov	ax, si	;@646E6
	pop	si	;@646E8
	mov	sp, bp	;@646E9
	pop	bp	;@646EB
	retf	8	;@646EC
	push	bp	;@646EF
	mov	bp, sp	;@646F0
	push	si	;@646F2
	push	di	;@646F3
	mov	si, word ptr [bp+6]	;@646F4
	mov	di, word ptr ds:[88EAh]	;@646F7
	or	si, si	;@646FB
	jne	@@1	;@646FD
	jmp	short @@2	;@646FF
@@1:	push	si	;@64701
	nop	;@64702
	push	cs	;@64703
	call	BCC_FAR_01CE	;@64704
	mov	word ptr ds:[8ABEh], ax	;@64707
	mov	word ptr ds:[8AC0h], ax	;@6470A
	mov	word ptr ds:[88EAh], si	;@6470D
@@2:	mov	ax, di	;@64711
	pop	di	;@64713
	pop	si	;@64714
	pop	bp	;@64715
	retf	2	;@64716
	push	bp	;@64719
	mov	bp, sp	;@6471A
	mov	bx, word ptr ds:[8ABEh]	;@6471C
	mov	es, word ptr ds:[8AB0h]	;@64720
	mov	dx, word ptr es:[bx+0Eh]	;@64724
	mov	ax, word ptr es:[bx+0Ch]	;@64728
	pop	bp	;@6472C
	retf	;@6472D
BCC_FAR_01CE:	push	bp	;@6472E
	mov	bp, sp	;@6472F
	push	si	;@64731
	push	di	;@64732
	mov	di, word ptr [bp+6]	;@64733
	mov	si, word ptr ds:[8ABAh]	;@64736
	jmp	short @@3	;@6473A
@@1:	mov	es, word ptr ds:[8AB0h]	;@6473C
	cmp	word ptr es:[si+4], di	;@64740
	jne	@@2	;@64744
	mov	ax, si	;@64746
	jmp	short @@4	;@64748
@@2:	mov	es, word ptr ds:[8AB0h]	;@6474A
	mov	si, word ptr es:[si]	;@6474E
@@3:	or	si, si	;@64751
	jne	@@1	;@64753
	xor	ax, ax	;@64755
@@4:	pop	di	;@64757
	pop	si	;@64758
	pop	bp	;@64759
	retf	2	;@6475A
ALLOCATE_DATA_BLOCK:	inc	bp	;@6475D
	push	bp	;@6475E
	mov	bp, sp	;@6475F
	push	si	;@64761
	push	di	;@64762
	mov	si, word ptr [bp+4]	;@64763
	push	ds	;@64766
	mov	ax, 8A78h	;@64767
	push	ax	;@6476A
	mov	ax, 0Ah	;@6476B
	push	ax	;@6476E
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@6476F
	mov	di, ax	;@64774
	push	word ptr ds:[8A78h]	;@64776
	push	di	;@6477A
	xor	ax, ax	;@6477B
	push	ax	;@6477D
	mov	ax, 0Ah	;@6477E
	push	ax	;@64781
	db	9Ah, 5, 0, 50h, 1	; lcall 0x150, 5	;@64782
	mov	es, word ptr ds:[8AB0h]	;@64787
	mov	ax, word ptr es:[si+0Ch]	;@6478B
	mov	es, word ptr ds:[8A78h]	;@6478F
	mov	word ptr es:[di], ax	;@64793
	mov	word ptr es:[di+8], 0	;@64796
	mov	es, word ptr ds:[8AB0h]	;@6479C
	cmp	word ptr es:[si+6], 0	;@647A0
	je	@@1	;@647A5
	mov	bx, word ptr es:[si+8]	;@647A7
	mov	es, word ptr ds:[8A78h]	;@647AB
	mov	word ptr es:[bx+8], di	;@647AF
	jmp	short @@2	;@647B3
@@1:	mov	es, word ptr ds:[8AB0h]	;@647B5
	mov	word ptr es:[si+6], di	;@647B9
@@2:	mov	es, word ptr ds:[8AB0h]	;@647BD
	mov	word ptr es:[si+8], di	;@647C1
	mov	ax, di	;@647C5
	pop	di	;@647C7
	pop	si	;@647C8
	pop	bp	;@647C9
	dec	bp	;@647CA
	ret	2	;@647CB
	push	bp	;@647CE
	mov	bp, sp	;@647CF
	sub	sp, 6	;@647D1
	push	si	;@647D4
	push	di	;@647D5
	push	word ptr [bp+8]	;@647D6
	db	9Ah, 20h, 0, 0, 5	; lcall 0x500, 0x20	;@647D9
	mov	di, ax	;@647DE
	or	di, di	;@647E0
	jne	@@3	;@647E2
	jmp	@@14	;@647E4
@@3:	mov	ax, di	;@647E7
	add	ax, 0Eh	;@647E9
	mov	si, ax	;@647EC
	jmp	short @@6	;@647EE
@@4:	mov	es, word ptr ds:[83AAh]	;@647F0
	cmp	word ptr es:[si+2], 0	;@647F4
	je	@@5	;@647F9
	push	ds	;@647FB
	mov	ax, 83AAh	;@647FC
	push	ax	;@647FF
	mov	ax, 0Eh	;@64800
	push	ax	;@64803
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@64804
	mov	si, ax	;@64809
	mov	es, word ptr ds:[83AAh]	;@6480B
	mov	ax, word ptr es:[di]	;@6480F
	mov	word ptr es:[si], ax	;@64812
	mov	ax, word ptr ds:[8880h]	;@64815
	mov	word ptr es:[si+8], ax	;@64818
	mov	ax, word ptr es:[di+0Ah]	;@6481C
	mov	word ptr es:[si+0Ah], ax	;@64820
	mov	word ptr es:[si+2], 0	;@64824
	mov	ax, word ptr es:[di+4]	;@6482A
	mov	word ptr es:[si+4], ax	;@6482E
	mov	ax, word ptr es:[di+6]	;@64832
	mov	word ptr es:[si+6], ax	;@64836
	mov	di, si	;@6483A
	jmp	short @@7	;@6483C
@@5:	add	si, 0Eh	;@6483E
@@6:	cmp	si, word ptr ds:[83AEh]	;@64841
	jb	@@4	;@64845
@@7:	mov	bx, word ptr ds:[8ABEh]	;@64847
	mov	es, word ptr ds:[8AB0h]	;@6484B
	mov	ax, word ptr es:[bx+0Ch]	;@6484F
	mov	word ptr [bp-6], ax	;@64853
	mov	ax, word ptr ds:[88D8h]	;@64856
	mov	word ptr [bp-4], ax	;@64859
	mov	es, word ptr ds:[83AAh]	;@6485C
	cmp	word ptr es:[di+2], 0	;@64860
	jne	@@8	;@64865
	mov	word ptr es:[di+0Ch], ax	;@64867
	jmp	short @@12	;@6486B
@@8:	mov	es, word ptr ds:[83AAh]	;@6486D
	mov	ax, word ptr es:[di+0Ch]	;@64871
	cmp	ax, word ptr [bp-4]	;@64875
	jae	@@12	;@64878
	sub	word ptr [bp-4], 4	;@6487A
	mov	es, word ptr ds:[88D4h]	;@6487E
	mov	bx, word ptr [bp-4]	;@64882
	mov	ax, word ptr es:[bx]	;@64885
	cmp	ax, word ptr [bp+6]	;@64888
	jne	@@9	;@6488B
	jmp	@@14	;@6488D
@@9:	mov	es, word ptr ds:[88D4h]	;@64890
	mov	bx, word ptr [bp-4]	;@64894
	mov	ax, word ptr es:[bx]	;@64897
	cmp	ax, word ptr [bp+6]	;@6489A
	jbe	@@12	;@6489D
	mov	es, word ptr ds:[83AAh]	;@6489F
	mov	ax, word ptr es:[di+0Ch]	;@648A3
	mov	word ptr [bp-2], ax	;@648A7
	jmp	short @@11	;@648AA
@@10:	mov	es, word ptr ds:[88D4h]	;@648AC
	mov	bx, word ptr [bp-2]	;@648B0
	mov	ax, word ptr es:[bx]	;@648B3
	cmp	ax, word ptr [bp+6]	;@648B6
	je	@@14	;@648B9
	add	word ptr [bp-2], 4	;@648BB
@@11:	mov	ax, word ptr [bp-2]	;@648BF
	cmp	ax, word ptr [bp-4]	;@648C2
	jbe	@@10	;@648C5
@@12:	push	ds	;@648C7
	mov	ax, 88D4h	;@648C8
	push	ax	;@648CB
	mov	ax, 4	;@648CC
	push	ax	;@648CF
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@648D0
	mov	word ptr [bp-2], ax	;@648D5
	mov	es, word ptr ds:[83AAh]	;@648D8
	inc	word ptr es:[di+2]	;@648DC
	mov	es, word ptr ds:[88D4h]	;@648E0
	mov	bx, word ptr [bp-2]	;@648E4
	mov	ax, word ptr [bp+6]	;@648E7
	mov	word ptr es:[bx], ax	;@648EA
	mov	ax, word ptr [bp-6]	;@648ED
	mov	word ptr es:[bx+2], ax	;@648F0
	mov	bx, word ptr ds:[8D38h]	;@648F4
	mov	es, word ptr ds:[8A60h]	;@648F8
	cmp	word ptr es:[bx+12h], 0	;@648FC
	jne	@@13	;@64901
	mov	ax, word ptr [bp-2]	;@64903
	mov	word ptr es:[bx+10h], ax	;@64906
@@13:	mov	bx, word ptr ds:[8D38h]	;@6490A
	mov	es, word ptr ds:[8A60h]	;@6490E
	inc	word ptr es:[bx+12h]	;@64912
	mov	ax, word ptr es:[bx+6]	;@64916
	mov	bx, word ptr [bp-2]	;@6491A
	mov	es, word ptr ds:[88D4h]	;@6491D
	sub	word ptr es:[bx+2], ax	;@64921
@@14:	pop	di	;@64925
	pop	si	;@64926
	mov	sp, bp	;@64927
	pop	bp	;@64929
	retf	4	;@6492A
@@15:	push	bp	;@6492D
	mov	bp, sp	;@6492E
	dec	sp	;@64930
	dec	sp	;@64931
	push	si	;@64932
	push	di	;@64933
	mov	ax, word ptr ds:[8ABEh]	;@64934
	mov	word ptr [bp-2], ax	;@64937
	mov	bx, word ptr [bp-2]	;@6493A
	mov	es, word ptr ds:[8AB0h]	;@6493D
	cmp	word ptr es:[bx+6], 0	;@64941
	jne	@@16	;@64946
	push	word ptr [bp-2]	;@64948
	call	ALLOCATE_DATA_BLOCK	;@6494B
	mov	si, ax	;@6494E
	jmp	short @@17	;@64950
@@16:	mov	bx, word ptr [bp-2]	;@64952
	mov	es, word ptr ds:[8AB0h]	;@64955
	mov	si, word ptr es:[bx+8]	;@64959
@@17:	cmp	word ptr [bp+8], 7	;@6495D
	jne	@@18	;@64961
	mov	es, word ptr ds:[8A78h]	;@64963
	cmp	word ptr es:[si+2], 3FCh	;@64967
	jbe	@@19	;@6496D
	push	word ptr [bp-2]	;@6496F
	call	ALLOCATE_DATA_BLOCK	;@64972
	mov	si, ax	;@64975
	jmp	short @@19	;@64977
@@18:	mov	es, word ptr ds:[8A78h]	;@64979
	cmp	word ptr es:[si+2], 3FEh	;@6497D
	jbe	@@19	;@64983
	push	word ptr [bp-2]	;@64985
	call	ALLOCATE_DATA_BLOCK	;@64988
	mov	si, ax	;@6498B
@@19:	push	ds	;@6498D
	mov	ax, 8AA0h	;@6498E
	push	ax	;@64991
	mov	ax, 8	;@64992
	push	ax	;@64995
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@64996
	mov	di, ax	;@6499B
	mov	es, word ptr ds:[8AA0h]	;@6499D
	mov	ax, word ptr [bp+8]	;@649A1
	mov	word ptr es:[di+6], ax	;@649A4
	mov	es, word ptr ds:[8A78h]	;@649A8
	mov	ax, word ptr es:[si+2]	;@649AC
	mov	es, word ptr ds:[8AA0h]	;@649B0
	mov	word ptr es:[di+2], ax	;@649B4
	mov	ax, word ptr [bp+6]	;@649B8
	mov	word ptr es:[di+4], ax	;@649BB
	mov	es, word ptr ds:[8A78h]	;@649BF
	mov	ax, word ptr es:[si+4]	;@649C3
	mov	es, word ptr ds:[8AA0h]	;@649C7
	mov	word ptr es:[di], ax	;@649CB
	mov	es, word ptr ds:[8A78h]	;@649CE
	mov	word ptr es:[si+4], di	;@649D2
	pop	di	;@649D6
	pop	si	;@649D7
	mov	sp, bp	;@649D8
	pop	bp	;@649DA
	retf	4	;@649DB
	push	bp	;@649DE
	mov	bp, sp	;@649DF
	sub	sp, 4	;@649E1
	push	si	;@649E4
	push	di	;@649E5
	mov	si, word ptr [bp+6]	;@649E6
	mov	di, word ptr ds:[8ABEh]	;@649E9
	mov	es, word ptr ds:[8AB0h]	;@649ED
	cmp	word ptr es:[di+6], 0	;@649F1
	jne	@@23	;@649F6
	mov	ax, word ptr es:[di+0Eh]	;@649F8
	mov	dx, word ptr es:[di+0Ch]	;@649FC
	add	dx, si	;@64A00
	adc	ax, 0	;@64A02
	mov	word ptr [bp-2], ax	;@64A05
	mov	word ptr [bp-4], dx	;@64A08
	cmp	word ptr [bp-2], 1	;@64A0B
	jl	@@21	;@64A0F
	jg	@@20	;@64A11
	cmp	word ptr [bp-4], 0	;@64A13
	jbe	@@21	;@64A17
@@20:	mov	es, word ptr ds:[8AB0h]	;@64A19
	push	word ptr es:[di+11h]	;@64A1D
	mov	ax, 21h	;@64A21
	push	ax	;@64A24
	db	9Ah, 0C6h, 0, 20h, 0	; lcall 0x20, 0xc6	;@64A25
	add	sp, 4	;@64A2A
@@21:	mov	es, word ptr ds:[8AB0h]	;@64A2D
	mov	ax, word ptr [bp-2]	;@64A31
	mov	dx, word ptr [bp-4]	;@64A34
	mov	word ptr es:[di+0Eh], ax	;@64A37
	mov	word ptr es:[di+0Ch], dx	;@64A3B
	jmp	short @@24	;@64A3F
@@22:	dec	si	;@64A41
	mov	al, 0	;@64A42
	push	ax	;@64A44
	nop	;@64A45
	push	cs	;@64A46
	db	0E8h, 7Ch, 0	; call @@28	;@64A47
@@23:	or	si, si	;@64A4A
	jne	@@22	;@64A4C
@@24:	pop	di	;@64A4E
	pop	si	;@64A4F
	mov	sp, bp	;@64A50
	pop	bp	;@64A52
	retf	2	;@64A53
	push	bp	;@64A56
	mov	bp, sp	;@64A57
	push	si	;@64A59
	cmp	word ptr [bp+6], 2	;@64A5A
	db	7Ch, 61h	; jl @@27	;@64A5E
	mov	si, word ptr ds:[8ABEh]	;@64A60
	test	word ptr ds:[88EEh], 4	;@64A64
	je	@@25	;@64A6A
	mov	es, word ptr ds:[8AB0h]	;@64A6C
	mov	ax, word ptr es:[si+0Ch]	;@64A70
	and	ax, 1	;@64A74
	or	ax, 0	;@64A77
	db	74h, 45h	; je @@27	;@64A7A
	mov	al, 0	;@64A7C
	push	ax	;@64A7E
	db	9Ah, 20h, 0, 70h, 4	; lcall 0x470, 0x20	;@64A7F
	db	0EBh, 3Bh	; jmp short @@27	;@64A84
@@25:	mov	es, word ptr ds:[8AB0h]	;@64A86
	cmp	word ptr es:[si+6], 0	;@64A8A
	db	75h, 18h	; jne @@26	;@64A8F
	add	word ptr es:[si+0Ch], 1	;@64A91
	adc	word ptr es:[si+0Eh], 0	;@64A96
	db	26h, 81h, 64h, 0Ch, 0FEh, 0FFh	; and word ptr es:[si+0Ch], 0FFFEh	;@64A9B
	db	26h, 81h, 64h, 0Eh, 0FFh, 0FFh	; and word ptr es:[si+0Eh], 0FFFFh	;@64AA1
	jmp	short @@27	;@64AA7
@@26:	mov	es, word ptr ds:[8AB0h]	;@64AA9
	mov	ax, word ptr es:[si+0Ch]	;@64AAD
	and	ax, 1	;@64AB1
	or	ax, 0	;@64AB4
	je	@@27	;@64AB7
	mov	al, 0	;@64AB9
	push	ax	;@64ABB
	nop	;@64ABC
	push	cs	;@64ABD
	call	@@28	;@64ABE
@@27:	pop	si	;@64AC1
	pop	bp	;@64AC2
	retf	2	;@64AC3
@@28:	push	bp	;@64AC6
	mov	bp, sp	;@64AC7
	sub	sp, 6	;@64AC9
	push	si	;@64ACC
	push	di	;@64ACD
	mov	si, word ptr ds:[8ABEh]	;@64ACE
	test	word ptr ds:[88EEh], 4	;@64AD2
	je	@@29	;@64AD8
	mov	al, byte ptr [bp+6]	;@64ADA
	push	ax	;@64ADD
	db	9Ah, 20h, 0, 70h, 4	; lcall 0x470, 0x20	;@64ADE
	jmp	@@37	;@64AE3
@@29:	mov	es, word ptr ds:[8AB0h]	;@64AE6
	mov	di, word ptr es:[si+8]	;@64AEA
	or	di, di	;@64AEE
	je	@@30	;@64AF0
	mov	es, word ptr ds:[8A78h]	;@64AF2
	cmp	word ptr es:[di+2], 400h	;@64AF6
	jb	@@31	;@64AFC
@@30:	push	si	;@64AFE
	call	ALLOCATE_DATA_BLOCK	;@64AFF
	mov	di, ax	;@64B02
@@31:	mov	es, word ptr ds:[8AB0h]	;@64B04
	mov	ax, word ptr es:[si+13h]	;@64B08
	or	ax, word ptr es:[si+15h]	;@64B0C
	jne	@@32	;@64B10
	mov	ax, 400h	;@64B12
	push	ax	;@64B15
	db	9Ah, 0EAh, 1Dh, 10h, 0	; lcall 0x10, 0x1dea	;@64B16
	mov	es, word ptr ds:[8AB0h]	;@64B1B
	mov	word ptr es:[si+15h], dx	;@64B1F
	mov	word ptr es:[si+13h], ax	;@64B23
	mov	es, word ptr ds:[8A78h]	;@64B27
	mov	ax, word ptr es:[di]	;@64B2B
	add	ax, word ptr es:[di+2]	;@64B2E
	mov	es, word ptr ds:[8AB0h]	;@64B32
	mov	word ptr es:[si+17h], ax	;@64B36
@@32:	mov	es, word ptr ds:[8A78h]	;@64B3A
	mov	ax, word ptr es:[di]	;@64B3E
	add	ax, word ptr es:[di+2]	;@64B41
	mov	word ptr [bp-4], ax	;@64B45
	mov	es, word ptr ds:[8AB0h]	;@64B48
	sub	ax, word ptr es:[si+17h]	;@64B4C
	mov	word ptr [bp-2], ax	;@64B50
	test	word ptr [bp-2], 3FFh	;@64B53
	jne	@@34	;@64B58
	add	ax, 400h	;@64B5A
	mov	word ptr [bp-6], ax	;@64B5D
	cmp	word ptr [bp-6], 0	;@64B60
	jne	@@33	;@64B64
	mov	word ptr [bp-6], 0FFFFh	;@64B66
@@33:	mov	es, word ptr ds:[8AB0h]	;@64B6B
	push	word ptr es:[si+15h]	;@64B6F
	push	word ptr es:[si+13h]	;@64B73
	push	word ptr [bp-6]	;@64B77
	db	9Ah, 0D1h, 47h, 10h, 0	; lcall 0x10, 0x47d1	;@64B7A
@@34:	mov	es, word ptr ds:[8AB0h]	;@64B7F
	les	bx, dword ptr es:[si+13h]	;@64B83
	mov	es, word ptr es:[bx]	;@64B87
	mov	bx, word ptr [bp-2]	;@64B8A
	mov	al, byte ptr [bp+6]	;@64B8D
	mov	byte ptr es:[bx], al	;@64B90
	mov	es, word ptr ds:[8A78h]	;@64B93
	inc	word ptr es:[di+2]	;@64B97
	mov	es, word ptr ds:[8AB0h]	;@64B9B
	cmp	word ptr es:[si+0Eh], 1	;@64B9F
	jl	@@36	;@64BA4
	jne	@@35	;@64BA6
	cmp	word ptr es:[si+0Ch], 0	;@64BA8
	jb	@@36	;@64BAD
@@35:	mov	es, word ptr ds:[8AB0h]	;@64BAF
	push	word ptr es:[si+11h]	;@64BB3
	mov	ax, 21h	;@64BB7
	push	ax	;@64BBA
	db	9Ah, 0C6h, 0, 20h, 0	; lcall 0x20, 0xc6	;@64BBB
	add	sp, 4	;@64BC0
@@36:	mov	es, word ptr ds:[8AB0h]	;@64BC3
	add	word ptr es:[si+0Ch], 1	;@64BC7
	adc	word ptr es:[si+0Eh], 0	;@64BCC
@@37:	pop	di	;@64BD1
	pop	si	;@64BD2
	mov	sp, bp	;@64BD3
	pop	bp	;@64BD5
	retf	2	;@64BD6
	push	bp	;@64BD9
	mov	bp, sp	;@64BDA
	push	si	;@64BDC
	push	di	;@64BDD
	mov	di, word ptr [bp+6]	;@64BDE
	mov	si, word ptr ds:[8ABEh]	;@64BE1
	push	di	;@64BE5
	mov	es, word ptr ds:[8AB0h]	;@64BE6
	push	word ptr es:[si+4]	;@64BEA
	call	dword ptr ds:[835Ch]	;@64BEE
	push	di	;@64BF2
	mov	es, word ptr ds:[8AB0h]	;@64BF3
	push	word ptr es:[si+0Ch]	;@64BF7
	call	dword ptr ds:[8358h]	;@64BFB
	pop	di	;@64BFF
	pop	si	;@64C00
	pop	bp	;@64C01
	retf	2	;@64C02
	push	bp	;@64C05
	mov	bp, sp	;@64C06
	push	si	;@64C08
	mov	si, word ptr [bp+6]	;@64C09
	mov	ax, 18h	;@64C0C
	push	ax	;@64C0F
	push	si	;@64C10
	mov	es, word ptr ds:[8870h]	;@64C11
	mov	ax, word ptr es:[si+1Ch]	;@64C15
	and	ax, 100h	;@64C19
	push	ax	;@64C1C
	db	9Ah, 2Ah, 0, 0C8h, 4	; lcall 0x4c8, 0x2a	;@64C1D
	db	9Ah, 20h, 0, 0C8h, 4	; lcall 0x4c8, 0x20	;@64C22
	pop	si	;@64C27
	pop	bp	;@64C28
	retf	2	;@64C29
	push	bp	;@64C2C
	mov	bp, sp	;@64C2D
	mov	ax, 1	;@64C2F
	push	ax	;@64C32
	push	word ptr [bp+8]	;@64C33
	push	cs	;@64C36
	call	@@15	;@64C37
	mov	al, byte ptr [bp+6]	;@64C3A
	push	ax	;@64C3D
	push	cs	;@64C3E
	call	@@28	;@64C3F
	mov	ax, word ptr [bp+6]	;@64C42
	mov	cl, 8	;@64C45
	shr	ax, cl	;@64C47
	push	ax	;@64C49
	push	cs	;@64C4A
	call	@@28	;@64C4B
	pop	bp	;@64C4E
	retf	4	;@64C4F
	push	bp	;@64C52
	mov	bp, sp	;@64C53
	mov	ax, 7	;@64C55
	push	ax	;@64C58
	push	word ptr [bp+8]	;@64C59
	push	cs	;@64C5C
	call	@@15	;@64C5D
	mov	al, byte ptr [bp+6]	;@64C60
	push	ax	;@64C63
	push	cs	;@64C64
	call	@@28	;@64C65
	mov	ax, word ptr [bp+6]	;@64C68
	mov	cl, 8	;@64C6B
	shr	ax, cl	;@64C6D
	push	ax	;@64C6F
	push	cs	;@64C70
	call	@@28	;@64C71
	mov	al, 0	;@64C74
	push	ax	;@64C76
	push	cs	;@64C77
	call	@@28	;@64C78
	mov	al, 0	;@64C7B
	push	ax	;@64C7D
	push	cs	;@64C7E
	call	@@28	;@64C7F
	pop	bp	;@64C82
	retf	4	;@64C83
	push	bp	;@64C86
	mov	bp, sp	;@64C87
	push	si	;@64C89
	mov	si, word ptr ds:[8ABAh]	;@64C8A
	jmp	short @@40	;@64C8E
@@38:	mov	es, word ptr ds:[8AB0h]	;@64C90
	mov	ax, word ptr es:[si+0Ch]	;@64C94
	or	ax, word ptr es:[si+0Eh]	;@64C98
	je	@@39	;@64C9C
	mov	ax, 1	;@64C9E
	jmp	short @@41	;@64CA1
@@39:	mov	es, word ptr ds:[8AB0h]	;@64CA3
	mov	si, word ptr es:[si]	;@64CA7
@@40:	or	si, si	;@64CAA
	jne	@@38	;@64CAC
	xor	ax, ax	;@64CAE
@@41:	pop	si	;@64CB0
	pop	bp	;@64CB1
	retf	;@64CB2
O145	ends

G64CB3	segment byte public 'CODE'
	db	73h, 3, 0A7h, 2, 7Ch, 2, 25h, 2, 12h, 2, 0FFh, 0, 0ECh, 0, 0C5h	;@64CB3
	db	0, 0A3h, 0, 48h, 0, 27h, 0, 0C5h, 6, 0C0h, 6, 5Eh, 6, 1Dh, 6, 0B9h
	db	5, 81h, 5, 22h, 5, 0C8h, 4, 39h, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G64CB3	ends

O146	segment para public 'CODE'
	assume	cs:O146
L64CF0:	push	bp	;@64CF0
	mov	bp, sp	;@64CF1
	push	si	;@64CF3
	push	ds	;@64CF4
	mov	ax, 8870h	;@64CF5
	push	ax	;@64CF8
	mov	ax, 2Eh	;@64CF9
	push	ax	;@64CFC
	db	9Ah, 25h, 0, 0E0h, 3	; lcall 0x3e0, 0x25	;@64CFD
	mov	si, ax	;@64D02
	push	word ptr ds:[8870h]	;@64D04
	push	si	;@64D08
	xor	ax, ax	;@64D09
	push	ax	;@64D0B
	mov	ax, 2Eh	;@64D0C
	push	ax	;@64D0F
	db	9Ah, 5, 0, 50h, 1	; lcall 0x150, 5	;@64D10
	mov	es, word ptr ds:[8870h]	;@64D15
	mov	ax, word ptr ds:[8915h]	;@64D19
	mov	word ptr es:[si+4], ax	;@64D1C
	mov	word ptr es:[si+1Eh], 0FFFFh	;@64D20
	mov	ax, si	;@64D26
	pop	si	;@64D28
	pop	bp	;@64D29
	retf	;@64D2A
	push	bp	;@64D2B
	mov	bp, sp	;@64D2C
	dec	sp	;@64D2E
	dec	sp	;@64D2F
	push	si	;@64D30
	push	di	;@64D31
	push	word ptr [bp+0Eh]	;@64D32
	push	word ptr [bp+0Ch]	;@64D35
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@64D38
	inc	ax	;@64D3D
	mov	word ptr [bp-2], ax	;@64D3E
	push	cs	;@64D41
	call	L64CF0	;@64D42
	mov	di, ax	;@64D45
	mov	es, word ptr ds:[8870h]	;@64D47
	mov	word ptr es:[di], 5	;@64D4B
	push	ds	;@64D50
	mov	ax, 7A62h	;@64D51
	push	ax	;@64D54
	mov	ax, word ptr [bp-2]	;@64D55
	add	ax, 7	;@64D58
	push	ax	;@64D5B
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@64D5C
	mov	si, ax	;@64D61
	mov	es, word ptr ds:[8870h]	;@64D63
	mov	word ptr es:[di+12h], si	;@64D67
	mov	word ptr es:[di+8], 0	;@64D6B
	mov	es, word ptr ds:[7A62h]	;@64D71
	mov	byte ptr es:[si], 0FFh	;@64D75
	mov	byte ptr es:[si+1], 1	;@64D79
	mov	ax, word ptr [bp+6]	;@64D7E
	mov	cl, 0Ch	;@64D81
	shr	ax, cl	;@64D83
	and	al, 0Fh	;@64D85
	add	al, 61h	;@64D87
	mov	byte ptr es:[si+2], al	;@64D89
	mov	ax, word ptr [bp+6]	;@64D8D
	mov	cl, 8	;@64D90
	shr	ax, cl	;@64D92
	and	al, 0Fh	;@64D94
	add	al, 61h	;@64D96
	mov	byte ptr es:[si+3], al	;@64D98
	mov	ax, word ptr [bp+6]	;@64D9C
	mov	cl, 4	;@64D9F
	shr	ax, cl	;@64DA1
	and	al, 0Fh	;@64DA3
	add	al, 61h	;@64DA5
	mov	byte ptr es:[si+4], al	;@64DA7
	mov	ax, word ptr [bp+6]	;@64DAB
	and	al, 0Fh	;@64DAE
	add	al, 61h	;@64DB0
	mov	byte ptr es:[si+5], al	;@64DB2
	push	es	;@64DB6
	mov	ax, word ptr [bp+8]	;@64DB7
	cmp	ax, word ptr ds:[88F4h]	;@64DBA
	jne	@@1	;@64DBE
	mov	ax, 1	;@64DC0
	jmp	short @@2	;@64DC3
@@1:	xor	ax, ax	;@64DC5
@@2:	add	al, 30h	;@64DC7
	pop	es	;@64DC9
	mov	byte ptr es:[si+6], al	;@64DCA
	mov	ax, si	;@64DCE
	add	ax, 7	;@64DD0
	push	word ptr ds:[7A62h]	;@64DD3
	push	ax	;@64DD7
	push	word ptr [bp+0Eh]	;@64DD8
	push	word ptr [bp+0Ch]	;@64DDB
	push	word ptr [bp-2]	;@64DDE
	db	9Ah, 3, 0, 68h, 1	; lcall 0x168, 3	;@64DE1
	mov	ax, di	;@64DE6
	pop	di	;@64DE8
	pop	si	;@64DE9
	mov	sp, bp	;@64DEA
	pop	bp	;@64DEC
	retf	0Ah	;@64DED
	push	bp	;@64DF0
	mov	bp, sp	;@64DF1
	push	ds	;@64DF3
	mov	ax, 88F0h	;@64DF4
	push	ax	;@64DF7
	xor	ax, ax	;@64DF8
	push	ax	;@64DFA
	mov	ax, 21h	;@64DFB
	push	ax	;@64DFE
	db	9Ah, 5, 0, 50h, 1	; lcall 0x150, 5	;@64DFF
	inc	word ptr ds:[8911h]	;@64E04
	mov	ax, word ptr [bp+18h]	;@64E08
	mov	word ptr ds:[88F0h], ax	;@64E0B
	mov	ax, word ptr [bp+16h]	;@64E0E
	mov	word ptr ds:[890Ah], ax	;@64E11
	mov	ax, word ptr [bp+14h]	;@64E14
	mov	word ptr ds:[890Ch], ax	;@64E17
	mov	al, byte ptr [bp+12h]	;@64E1A
	mov	byte ptr ds:[890Eh], al	;@64E1D
	mov	al, byte ptr [bp+10h]	;@64E20
	mov	ah, 0	;@64E23
	mov	word ptr ds:[890Fh], ax	;@64E25
	mov	ax, word ptr [bp+0Eh]	;@64E28
	mov	word ptr ds:[88F2h], ax	;@64E2B
	mov	ax, word ptr [bp+0Ch]	;@64E2E
	mov	word ptr ds:[88F4h], ax	;@64E31
	mov	ax, word ptr [bp+0Ah]	;@64E34
	mov	word ptr ds:[88F6h], ax	;@64E37
	mov	ax, word ptr [bp+8]	;@64E3A
	mov	dx, word ptr [bp+6]	;@64E3D
	mov	word ptr ds:[88FAh], ax	;@64E40
	mov	word ptr ds:[88F8h], dx	;@64E43
	nop	;@64E47
	push	cs	;@64E48
	db	0E8h, 0FFh, 3	; call L6524B	;@64E49
	mov	word ptr ds:[8900h], ax	;@64E4C
	mov	word ptr ds:[8915h], 1	;@64E4F
	mov	word ptr ds:[8917h], 0	;@64E55
	mov	word ptr ds:[8919h], 0	;@64E5B
	mov	ax, 1	;@64E61
	pop	bp	;@64E64
	retf	14h	;@64E65
	push	bp	;@64E68
	mov	bp, sp	;@64E69
	push	si	;@64E6B
	push	di	;@64E6C
	mov	di, word ptr [bp+6]	;@64E6D
	push	cs	;@64E70
	call	L64CF0	;@64E71
	mov	si, ax	;@64E74
	mov	es, word ptr ds:[8870h]	;@64E76
	mov	word ptr es:[si], 1	;@64E7A
	mov	word ptr es:[si+10h], di	;@64E7F
	cmp	word ptr es:[di+16h], 0	;@64E83
	je	@@3	;@64E88
	mov	ax, word ptr es:[di+16h]	;@64E8A
	mov	word ptr es:[si+18h], ax	;@64E8E
@@3:	mov	es, word ptr ds:[8870h]	;@64E92
	mov	word ptr es:[di+16h], si	;@64E96
	mov	ax, word ptr [bp+8]	;@64E9A
	mov	word ptr es:[si+12h], ax	;@64E9D
	mov	word ptr es:[si+4], 0	;@64EA1
	cmp	word ptr ds:[8908h], 0	;@64EA7
	jne	@@4	;@64EAC
	mov	word ptr ds:[8908h], si	;@64EAE
@@4:	mov	word ptr ds:[8923h], si	;@64EB2
	mov	ax, si	;@64EB6
	pop	di	;@64EB8
	pop	si	;@64EB9
	pop	bp	;@64EBA
	retf	4	;@64EBB
	push	bp	;@64EBE
	mov	bp, sp	;@64EBF
	sub	sp, 4	;@64EC1
	push	si	;@64EC4
	push	di	;@64EC5
	mov	si, word ptr [bp+0Eh]	;@64EC6
	mov	di, word ptr [bp+0Ch]	;@64EC9
	push	cs	;@64ECC
	call	L64CF0	;@64ECD
	mov	word ptr ds:[8913h], ax	;@64ED0
	cmp	byte ptr ds:[1720h], 0	;@64ED3
	jne	@@5	;@64ED8
	cmp	byte ptr ds:[1721h], 0	;@64EDA
	jne	@@5	;@64EDF
	cmp	byte ptr ds:[1734h], 0	;@64EE1
	je	@@8	;@64EE6
@@5:	or	di, di	;@64EE8
	je	@@6	;@64EEA
	mov	ax, 1	;@64EEC
	push	ax	;@64EEF
	mov	al, 40h	;@64EF0
	push	ax	;@64EF2
	push	di	;@64EF3
	push	word ptr [bp+0Ah]	;@64EF4
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@64EF7
@@6:	cmp	word ptr [bp+8], 0	;@64EFC
	je	@@8	;@64F00
	cmp	word ptr [bp+8], di	;@64F02
	jne	@@7	;@64F05
	mov	ax, word ptr [bp+6]	;@64F07
	cmp	ax, word ptr [bp+0Ah]	;@64F0A
	je	@@8	;@64F0D
@@7:	mov	ax, 1	;@64F0F
	push	ax	;@64F12
	mov	al, 40h	;@64F13
	push	ax	;@64F15
	push	word ptr [bp+8]	;@64F16
	push	word ptr [bp+6]	;@64F19
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@64F1C
@@8:	cmp	word ptr ds:[8860h], 0	;@64F21
	jne	@@9	;@64F26
	push	si	;@64F28
	nop	;@64F29
	push	cs	;@64F2A
	db	0E8h, 0C4h, 8	; call L657F2	;@64F2B
	push	ax	;@64F2E
	mov	ax, 1	;@64F2F
	push	ax	;@64F32
	db	9Ah, 34h, 0, 0A0h, 4	; lcall 0x4a0, 0x34	;@64F33
	mov	word ptr [bp-2], dx	;@64F38
	jmp	short @@10	;@64F3B
@@9:	xor	ax, ax	;@64F3D
	mov	word ptr [bp-2], ax	;@64F3F
@@10:	mov	word ptr [bp-4], ax	;@64F42
	mov	bx, word ptr ds:[8913h]	;@64F45
	mov	es, word ptr ds:[8870h]	;@64F49
	mov	ax, word ptr [bp-2]	;@64F4D
	mov	dx, word ptr [bp-4]	;@64F50
	mov	word ptr es:[bx+18h], ax	;@64F53
	mov	word ptr es:[bx+16h], dx	;@64F57
	mov	ax, word ptr ds:[8915h]	;@64F5B
	sub	ax, word ptr es:[bx+4]	;@64F5E
	mov	word ptr es:[bx+6], ax	;@64F62
	mov	es, word ptr ds:[83A2h]	;@64F66
	cmp	word ptr es:[si+2], 7	;@64F6A
	db	7Ch, 0Ch	; jl @@11	;@64F6F
	mov	es, word ptr ds:[8870h]	;@64F71
	db	26h, 81h, 4Fh, 1Ch, 4, 0	; or word ptr es:[bx+1Ch], 4	;@64F75
	db	0EBh, 27h	; jmp short @@13	;@64F7B
@@11:	mov	es, word ptr ds:[83A2h]	;@64F7D
	cmp	word ptr es:[si+2], 2	;@64F81
	je	@@12	;@64F86
	cmp	word ptr es:[si+2], 4	;@64F88
	je	@@12	;@64F8D
	cmp	word ptr es:[si+2], 6	;@64F8F
	jne	@@13	;@64F94
@@12:	mov	bx, word ptr ds:[8913h]	;@64F96
	mov	es, word ptr ds:[8870h]	;@64F9A
	or	word ptr es:[bx+1Ch], 200h	;@64F9E
@@13:	mov	es, word ptr ds:[8870h]	;@64FA4
	mov	bx, word ptr ds:[8913h]	;@64FA8
	mov	word ptr es:[bx], 4	;@64FAC
	call	dword ptr ds:[82E4h]	;@64FB1
	mov	ax, word ptr ds:[8913h]	;@64FB5
	pop	di	;@64FB8
	pop	si	;@64FB9
	mov	sp, bp	;@64FBA
	pop	bp	;@64FBC
	retf	0Ah	;@64FBD
	push	bp	;@64FC0
	mov	bp, sp	;@64FC1
	sub	sp, 4	;@64FC3
	xor	ax, ax	;@64FC6
	push	ax	;@64FC8
	push	word ptr ds:[8900h]	;@64FC9
	mov	ax, 1	;@64FCD
	push	ax	;@64FD0
	nop	;@64FD1
	push	cs	;@64FD2
	db	0E8h, 0A1h, 2	; call L65277	;@64FD3
	cmp	word ptr ds:[8860h], 0	;@64FD6
	jne	@@14	;@64FDB
	push	word ptr [bp+8]	;@64FDD
	push	word ptr [bp+6]	;@64FE0
	db	9Ah, 2Ah, 0, 0B8h, 4	; lcall 0x4b8, 0x2a	;@64FE3
@@14:	db	9Ah, 0DEh, 2Fh, 10h, 0	; lcall 0x10, 0x2fde	;@64FE8
	sub	ax, word ptr ds:[7A3Eh]	;@64FED
	sbb	dx, word ptr ds:[7A40h]	;@64FF1
	mov	word ptr [bp-2], dx	;@64FF5
	mov	word ptr [bp-4], ax	;@64FF8
	mov	ax, word ptr [bp-2]	;@64FFB
	mov	dx, word ptr [bp-4]	;@64FFE
	cmp	ax, word ptr ds:[2A16h]	;@65001
	jg	@@16	;@65005
	jl	@@15	;@65007
	cmp	dx, word ptr ds:[2A14h]	;@65009
	jae	@@16	;@6500D
@@15:	mov	ax, word ptr [bp-2]	;@6500F
	mov	dx, word ptr [bp-4]	;@65012
	mov	word ptr ds:[2A16h], ax	;@65015
	mov	word ptr ds:[2A14h], dx	;@65018
@@16:	mov	word ptr ds:[88A2h], 0	;@6501C
	mov	word ptr ds:[88A0h], 4	;@65022
	mov	word ptr ds:[88BAh], 0	;@65028
	mov	word ptr ds:[88B8h], 4	;@6502E
	mov	word ptr ds:[8876h], 0	;@65034
	mov	word ptr ds:[8874h], 2	;@6503A
	mov	word ptr ds:[88AAh], 0	;@65040
	mov	word ptr ds:[88A8h], 2	;@65046
	mov	sp, bp	;@6504C
	pop	bp	;@6504E
	retf	6	;@6504F
	push	bp	;@65052
	mov	bp, sp	;@65053
	push	si	;@65055
	push	di	;@65056
	mov	di, word ptr [bp+6]	;@65057
	push	cs	;@6505A
	call	L64CF0	;@6505B
	mov	si, ax	;@6505E
	mov	es, word ptr ds:[8870h]	;@65060
	mov	word ptr es:[si], 2	;@65064
	mov	word ptr es:[si+10h], di	;@65069
	mov	ax, word ptr es:[di+10h]	;@6506D
	mov	word ptr ds:[8923h], ax	;@65071
	mov	ax, si	;@65074
	pop	di	;@65076
	pop	si	;@65077
	pop	bp	;@65078
	retf	2	;@65079
	push	bp	;@6507C
	mov	bp, sp	;@6507D
	push	si	;@6507F
	mov	si, word ptr [bp+0Ah]	;@65080
	jmp	short @@18	;@65083
@@17:	mov	es, word ptr ds:[8870h]	;@65085
	mov	si, word ptr es:[si+0Ch]	;@65089
@@18:	mov	es, word ptr ds:[8870h]	;@6508D
	cmp	word ptr es:[si], 4	;@65091
	jne	@@17	;@65095
	mov	ax, word ptr [bp+8]	;@65097
	mov	word ptr es:[si+10h], ax	;@6509A
	mov	word ptr es:[si+8], 1	;@6509E
	mov	ax, word ptr [bp+6]	;@650A4
	mov	word ptr es:[si+12h], ax	;@650A7
	pop	si	;@650AB
	pop	bp	;@650AC
	retf	6	;@650AD
	push	bp	;@650B0
	mov	bp, sp	;@650B1
	dec	sp	;@650B3
	dec	sp	;@650B4
	push	si	;@650B5
	push	di	;@650B6
	mov	si, word ptr [bp+0Ch]	;@650B7
	mov	di, word ptr [bp+8]	;@650BA
	push	cs	;@650BD
	call	L64CF0	;@650BE
	mov	word ptr [bp-2], ax	;@650C1
	mov	word ptr ds:[8913h], ax	;@650C4
	cmp	byte ptr ds:[1720h], 0	;@650C7
	jne	@@19	;@650CC
	cmp	byte ptr ds:[1721h], 0	;@650CE
	jne	@@19	;@650D3
	cmp	byte ptr ds:[1734h], 0	;@650D5
	je	@@22	;@650DA
@@19:	or	si, si	;@650DC
	je	@@20	;@650DE
	mov	ax, 1	;@650E0
	push	ax	;@650E3
	mov	al, 40h	;@650E4
	push	ax	;@650E6
	push	si	;@650E7
	push	word ptr [bp+0Ah]	;@650E8
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@650EB
@@20:	or	di, di	;@650F0
	je	@@22	;@650F2
	cmp	di, si	;@650F4
	jne	@@21	;@650F6
	mov	ax, word ptr [bp+6]	;@650F8
	cmp	ax, word ptr [bp+0Ah]	;@650FB
	je	@@22	;@650FE
@@21:	mov	ax, 1	;@65100
	push	ax	;@65103
	mov	al, 40h	;@65104
	push	ax	;@65106
	push	di	;@65107
	push	word ptr [bp+6]	;@65108
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@6510B
@@22:	cmp	word ptr [bp+0Eh], 0	;@65110
	je	@@23	;@65114
	cmp	word ptr ds:[8860h], 0	;@65116
	jne	@@23	;@6511B
	push	word ptr [bp+0Eh]	;@6511D
	nop	;@65120
	push	cs	;@65121
	db	0E8h, 0CDh, 6	; call L657F2	;@65122
	push	ax	;@65125
	xor	ax, ax	;@65126
	push	ax	;@65128
	db	9Ah, 34h, 0, 0A0h, 4	; lcall 0x4a0, 0x34	;@65129
@@23:	mov	bx, word ptr ds:[8913h]	;@6512E
	mov	es, word ptr ds:[8870h]	;@65132
	mov	ax, word ptr ds:[8915h]	;@65136
	sub	ax, word ptr es:[bx+4]	;@65139
	mov	word ptr es:[bx+6], ax	;@6513D
	call	dword ptr ds:[82E4h]	;@65141
	mov	ax, word ptr [bp-2]	;@65145
	pop	di	;@65148
	pop	si	;@65149
	mov	sp, bp	;@6514A
	pop	bp	;@6514C
	retf	0Ah	;@6514D
	push	bp	;@65150
	mov	bp, sp	;@65151
	dec	sp	;@65153
	dec	sp	;@65154
	push	si	;@65155
	push	di	;@65156
	mov	di, word ptr [bp+0Ah]	;@65157
	mov	si, word ptr [bp+8]	;@6515A
	or	si, si	;@6515D
	je	@@27	;@6515F
	push	si	;@65161
	db	9Ah, 2Fh, 0, 98h, 4	; lcall 0x498, 0x2f	;@65162
	mov	es, word ptr ds:[8870h]	;@65167
	mov	ax, word ptr [bp+6]	;@6516B
	mov	word ptr es:[si+24h], ax	;@6516E
	mov	word ptr es:[si+0Eh], di	;@65172
	or	di, di	;@65176
	jne	@@24	;@65178
	mov	ax, word ptr ds:[88FCh]	;@6517A
	mov	word ptr [bp-2], ax	;@6517D
	mov	word ptr ds:[88FCh], si	;@65180
	jmp	short @@26	;@65184
@@24:	mov	es, word ptr ds:[8870h]	;@65186
	mov	ax, word ptr es:[di+0Ch]	;@6518A
	mov	word ptr [bp-2], ax	;@6518E
	mov	word ptr es:[di+0Ch], si	;@65191
	jmp	short @@26	;@65195
@@25:	mov	es, word ptr ds:[8870h]	;@65197
	mov	si, word ptr es:[si+0Ch]	;@6519B
	mov	ax, word ptr [bp+6]	;@6519F
	mov	word ptr es:[si+24h], ax	;@651A2
@@26:	mov	es, word ptr ds:[8870h]	;@651A6
	cmp	word ptr es:[si+0Ch], 0	;@651AA
	jne	@@25	;@651AF
	mov	ax, word ptr [bp-2]	;@651B1
	mov	word ptr es:[si+0Ch], ax	;@651B4
	mov	bx, word ptr [bp-2]	;@651B8
	mov	word ptr es:[bx+0Eh], si	;@651BB
@@27:	pop	di	;@651BF
	pop	si	;@651C0
	mov	sp, bp	;@651C1
	pop	bp	;@651C3
	retf	6	;@651C4
L651C7:	push	bp	;@651C7
	mov	bp, sp	;@651C8
	push	si	;@651CA
	push	di	;@651CB
	mov	di, word ptr [bp+0Ch]	;@651CC
	push	cs	;@651CF
	call	L64CF0	;@651D0
	mov	si, ax	;@651D3
	cmp	byte ptr ds:[1720h], 0	;@651D5
	jne	@@1	;@651DA
	cmp	byte ptr ds:[1721h], 0	;@651DC
	jne	@@1	;@651E1
	cmp	byte ptr ds:[1734h], 0	;@651E3
	je	@@5	;@651E8
@@1:	or	di, di	;@651EA
	je	@@2	;@651EC
	mov	ax, 1	;@651EE
	push	ax	;@651F1
	mov	al, 40h	;@651F2
	push	ax	;@651F4
	push	di	;@651F5
	push	word ptr [bp+0Ah]	;@651F6
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@651F9
@@2:	cmp	word ptr [bp+8], 0	;@651FE
	je	@@4	;@65202
	cmp	word ptr [bp+8], di	;@65204
	jne	@@3	;@65207
	mov	ax, word ptr [bp+6]	;@65209
	cmp	ax, word ptr [bp+0Ah]	;@6520C
	je	@@4	;@6520F
@@3:	mov	ax, 1	;@65211
	push	ax	;@65214
	mov	al, 40h	;@65215
	push	ax	;@65217
	push	word ptr [bp+8]	;@65218
	push	word ptr [bp+6]	;@6521B
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@6521E
@@4:	mov	es, word ptr ds:[8870h]	;@65223
	mov	ax, word ptr ds:[8915h]	;@65227
	sub	ax, word ptr es:[si+4]	;@6522A
	mov	word ptr es:[si+6], ax	;@6522E
@@5:	mov	es, word ptr ds:[8870h]	;@65232
	mov	word ptr es:[si+8], 1	;@65236
	mov	ax, word ptr [bp+0Eh]	;@6523C
	mov	word ptr es:[si+10h], ax	;@6523F
	mov	ax, si	;@65243
	pop	di	;@65245
	pop	si	;@65246
	pop	bp	;@65247
	retf	0Ah	;@65248
L6524B:	push	bp	;@6524B
	mov	bp, sp	;@6524C
	push	si	;@6524E
	push	cs	;@6524F
	call	L64CF0	;@65250
	mov	si, ax	;@65253
	mov	es, word ptr ds:[8870h]	;@65255
	mov	word ptr es:[si], 3	;@65259
	pop	si	;@6525E
	pop	bp	;@6525F
	retf	;@65260
	push	bp	;@65261
	mov	bp, sp	;@65262
	push	si	;@65264
	mov	si, word ptr [bp+6]	;@65265
	mov	es, word ptr ds:[8870h]	;@65268
	db	26h, 81h, 4Ch, 1Ch, 1, 0	; or word ptr es:[si+1Ch], 1	;@6526C
	db	5Eh	; pop si	;@65272
	pop	bp	;@65273
	retf	2	;@65274
L65277:	push	bp	;@65277
	mov	bp, sp	;@65278
	push	si	;@6527A
	push	di	;@6527B
	mov	si, word ptr [bp+8]	;@6527C
	mov	di, word ptr [bp+6]	;@6527F
	or	si, si	;@65282
	jne	@@2	;@65284
	jmp	short @@6	;@65286
@@1:	mov	es, word ptr ds:[8870h]	;@65288
	mov	si, word ptr es:[si+0Eh]	;@6528C
@@2:	mov	es, word ptr ds:[8870h]	;@65290
	cmp	word ptr es:[si+0Eh], 0	;@65294
	jne	@@1	;@65299
	push	si	;@6529B
	db	9Ah, 2Fh, 0, 98h, 4	; lcall 0x498, 0x2f	;@6529C
	mov	es, word ptr ds:[8870h]	;@652A1
	mov	word ptr es:[si+24h], di	;@652A5
	cmp	word ptr ds:[88FCh], 0	;@652A9
	je	@@3	;@652AE
	push	word ptr ds:[88FEh]	;@652B0
	push	si	;@652B4
	nop	;@652B5
	push	cs	;@652B6
	call	L65B0A	;@652B7
	jmp	short @@5	;@652BA
@@3:	mov	word ptr ds:[88FCh], si	;@652BC
	mov	word ptr ds:[88FEh], si	;@652C0
	jmp	short @@5	;@652C4
@@4:	mov	bx, word ptr ds:[88FEh]	;@652C6
	mov	es, word ptr ds:[8870h]	;@652CA
	mov	ax, word ptr es:[bx+0Ch]	;@652CE
	mov	word ptr ds:[88FEh], ax	;@652D2
	mov	bx, word ptr ds:[88FEh]	;@652D5
	mov	word ptr es:[bx+24h], di	;@652D9
@@5:	mov	bx, word ptr ds:[88FEh]	;@652DD
	mov	es, word ptr ds:[8870h]	;@652E1
	cmp	word ptr es:[bx+0Ch], 0	;@652E5
	jne	@@4	;@652EA
	cmp	word ptr es:[si], 1	;@652EC
	jne	@@6	;@652F0
	cmp	word ptr es:[si+10h], 0	;@652F2
	jne	@@6	;@652F7
	db	9Ah, 48h, 0, 0A0h, 4	; lcall 0x4a0, 0x48	;@652F9
@@6:	pop	di	;@652FE
	pop	si	;@652FF
	pop	bp	;@65300
	retf	6	;@65301
	push	bp	;@65304
	mov	bp, sp	;@65305
	dec	sp	;@65307
	dec	sp	;@65308
	push	si	;@65309
	push	di	;@6530A
	mov	si, word ptr [bp+0Ch]	;@6530B
	mov	di, word ptr [bp+8]	;@6530E
	push	cs	;@65311
	call	L64CF0	;@65312
	mov	word ptr [bp-2], ax	;@65315
	mov	word ptr ds:[8913h], ax	;@65318
	cmp	byte ptr ds:[1720h], 0	;@6531B
	jne	@@7	;@65320
	cmp	byte ptr ds:[1721h], 0	;@65322
	jne	@@7	;@65327
	cmp	byte ptr ds:[1734h], 0	;@65329
	je	@@10	;@6532E
@@7:	or	si, si	;@65330
	je	@@8	;@65332
	mov	ax, 1	;@65334
	push	ax	;@65337
	mov	al, 40h	;@65338
	push	ax	;@6533A
	push	si	;@6533B
	push	word ptr [bp+0Ah]	;@6533C
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@6533F
@@8:	or	di, di	;@65344
	je	@@10	;@65346
	cmp	di, si	;@65348
	jne	@@9	;@6534A
	mov	ax, word ptr [bp+6]	;@6534C
	cmp	ax, word ptr [bp+0Ah]	;@6534F
	je	@@10	;@65352
@@9:	mov	ax, 1	;@65354
	push	ax	;@65357
	mov	al, 40h	;@65358
	push	ax	;@6535A
	push	di	;@6535B
	push	word ptr [bp+6]	;@6535C
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@6535F
@@10:	cmp	word ptr [bp+0Eh], 0	;@65364
	je	@@11	;@65368
	cmp	word ptr ds:[8860h], 0	;@6536A
	jne	@@11	;@6536F
	push	word ptr [bp+0Eh]	;@65371
	db	9Ah, 25h, 0, 0A0h, 4	; lcall 0x4a0, 0x25	;@65374
@@11:	mov	bx, word ptr ds:[8913h]	;@65379
	mov	es, word ptr ds:[8870h]	;@6537D
	mov	ax, word ptr ds:[8915h]	;@65381
	sub	ax, word ptr es:[bx+4]	;@65384
	mov	word ptr es:[bx+6], ax	;@65388
	call	dword ptr ds:[82E4h]	;@6538C
	push	word ptr [bp-2]	;@65390
	push	word ptr ds:[8900h]	;@65393
	xor	ax, ax	;@65397
	push	ax	;@65399
	push	ax	;@6539A
	push	ax	;@6539B
	push	ax	;@6539C
	push	cs	;@6539D
	call	L651C7	;@6539E
	push	ax	;@653A1
	nop	;@653A2
	push	cs	;@653A3
	call	L65B0A	;@653A4
	mov	ax, word ptr [bp-2]	;@653A7
	pop	di	;@653AA
	pop	si	;@653AB
	mov	sp, bp	;@653AC
	pop	bp	;@653AE
	retf	0Ah	;@653AF
	push	bp	;@653B2
	mov	bp, sp	;@653B3
	dec	sp	;@653B5
	dec	sp	;@653B6
	push	si	;@653B7
	push	di	;@653B8
	mov	di, word ptr [bp+0Ch]	;@653B9
	push	cs	;@653BC
	call	L64CF0	;@653BD
	mov	word ptr ds:[8913h], ax	;@653C0
	mov	word ptr [bp-2], ax	;@653C3
	cmp	byte ptr ds:[1720h], 0	;@653C6
	jne	@@12	;@653CB
	cmp	byte ptr ds:[1721h], 0	;@653CD
	jne	@@12	;@653D2
	cmp	byte ptr ds:[1734h], 0	;@653D4
	je	@@15	;@653D9
@@12:	or	di, di	;@653DB
	je	@@13	;@653DD
	mov	ax, 1	;@653DF
	push	ax	;@653E2
	mov	al, 40h	;@653E3
	push	ax	;@653E5
	push	di	;@653E6
	push	word ptr [bp+0Ah]	;@653E7
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@653EA
@@13:	cmp	word ptr [bp+8], 0	;@653EF
	je	@@15	;@653F3
	cmp	word ptr [bp+8], di	;@653F5
	jne	@@14	;@653F8
	mov	ax, word ptr [bp+6]	;@653FA
	cmp	ax, word ptr [bp+0Ah]	;@653FD
	je	@@15	;@65400
@@14:	mov	ax, 1	;@65402
	push	ax	;@65405
	mov	al, 40h	;@65406
	push	ax	;@65408
	push	word ptr [bp+8]	;@65409
	push	word ptr [bp+6]	;@6540C
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@6540F
@@15:	cmp	word ptr ds:[8860h], 0	;@65414
	jne	@@18	;@65419
	cmp	word ptr [bp+12h], 0	;@6541B
	je	@@16	;@6541F
	push	word ptr [bp+10h]	;@65421
	push	word ptr [bp+0Eh]	;@65424
	call	EMIT_COND_JUMP_TRUE	;@65427
	jmp	short @@17	;@6542A
@@16:	push	word ptr [bp+10h]	;@6542C
	push	word ptr [bp+0Eh]	;@6542F
	call	EMIT_COND_JUMP_FALSE	;@65432
@@17:	mov	si, ax	;@65435
	or	si, si	;@65437
	jne	@@19	;@65439
	push	ds	;@6543B
	mov	ax, 8870h	;@6543C
	push	ax	;@6543F
	push	word ptr [bp-2]	;@65440
	db	9Ah, 34h, 0, 0E0h, 3	; lcall 0x3e0, 0x34	;@65443
	jmp	short @@19	;@65448
@@18:	xor	si, si	;@6544A
@@19:	mov	ax, si	;@6544C
	pop	di	;@6544E
	pop	si	;@6544F
	mov	sp, bp	;@65450
	pop	bp	;@65452
	retf	0Eh	;@65453
EMIT_COND_JUMP_TRUE:	inc	bp	;@65456
	push	bp	;@65457
	mov	bp, sp	;@65458
	sub	sp, 4	;@6545A
	push	si	;@6545D
	push	di	;@6545E
	mov	di, word ptr [bp+6]	;@6545F
	mov	si, word ptr ds:[8913h]	;@65462
	mov	es, word ptr ds:[83A2h]	;@65466
	mov	ax, word ptr es:[di]	;@6546A
	cmp	ax, 21h	;@6546D
	jne	@@1	;@65470
	jmp	@@18	;@65472
@@1:	jg	@@7	;@65475
	cmp	ax, 1Eh	;@65477
	jne	@@2	;@6547A
	jmp	@@18	;@6547C
@@2:	jg	@@4	;@6547F
	cmp	ax, 2	;@65481
	je	@@11	;@65484
	cmp	ax, 1Dh	;@65486
	jne	@@3	;@65489
	jmp	@@18	;@6548B
@@3:	jmp	@@16	;@6548E
@@4:	cmp	ax, 1Fh	;@65491
	jne	@@5	;@65494
	jmp	@@18	;@65496
@@5:	cmp	ax, 20h	;@65499
	jne	@@6	;@6549C
	jmp	@@18	;@6549E
@@6:	jmp	@@16	;@654A1
@@7:	cmp	ax, 28h	;@654A4
	jne	@@8	;@654A7
	jmp	@@15	;@654A9
@@8:	jg	@@10	;@654AC
	cmp	ax, 22h	;@654AE
	jne	@@9	;@654B1
	jmp	@@18	;@654B3
@@9:	cmp	ax, 27h	;@654B6
	je	@@14	;@654B9
	jmp	@@16	;@654BB
@@10:	cmp	ax, 30h	;@654BE
	je	@@13	;@654C1
	cmp	ax, 32h	;@654C3
	je	@@12	;@654C6
	jmp	@@16	;@654C8
@@11:	mov	es, word ptr ds:[83A2h]	;@654CB
	mov	ax, word ptr es:[di+0Ah]	;@654CF
	or	ax, word ptr es:[di+0Ch]	;@654D3
	jne	@@12	;@654D7
	mov	es, word ptr ds:[8870h]	;@654D9
	mov	ax, word ptr ds:[8915h]	;@654DD
	sub	ax, word ptr es:[si+4]	;@654E0
	mov	word ptr es:[si+6], ax	;@654E4
	mov	word ptr es:[si+8], 0	;@654E8
	jmp	@@19	;@654EE
@@12:	mov	es, word ptr ds:[8870h]	;@654F1
	mov	ax, word ptr ds:[8915h]	;@654F5
	sub	ax, word ptr es:[si+4]	;@654F8
	mov	word ptr es:[si+6], ax	;@654FC
	mov	word ptr es:[si+8], 1	;@65500
	mov	ax, word ptr [bp+4]	;@65506
	mov	word ptr es:[si+10h], ax	;@65509
	jmp	@@19	;@6550D
@@13:	mov	es, word ptr ds:[83A2h]	;@65510
	push	word ptr es:[di+0Ah]	;@65514
	push	word ptr [bp+4]	;@65518
	call	EMIT_COND_JUMP_FALSE	;@6551B
	jmp	@@20	;@6551E
@@14:	push	cs	;@65521
	call	L6524B	;@65522
	mov	word ptr [bp-4], ax	;@65525
	mov	es, word ptr ds:[83A2h]	;@65528
	push	word ptr es:[di+0Ah]	;@6552C
	push	word ptr [bp-4]	;@65530
	call	EMIT_COND_JUMP_FALSE	;@65533
	push	cs	;@65536
	call	L64CF0	;@65537
	mov	word ptr ds:[8913h], ax	;@6553A
	mov	word ptr [bp-2], ax	;@6553D
	mov	es, word ptr ds:[83A2h]	;@65540
	push	word ptr es:[di+0Ch]	;@65544
	push	word ptr [bp+4]	;@65548
	call	EMIT_COND_JUMP_TRUE	;@6554B
	mov	word ptr [bp-2], ax	;@6554E
	push	word ptr [bp-2]	;@65551
	push	word ptr [bp-4]	;@65554
	nop	;@65557
	push	cs	;@65558
	call	L65B0A	;@65559
	push	si	;@6555C
	push	word ptr [bp-2]	;@6555D
	nop	;@65560
	push	cs	;@65561
	call	L65B0A	;@65562
	jmp	@@19	;@65565
@@15:	mov	es, word ptr ds:[83A2h]	;@65568
	push	word ptr es:[di+0Ah]	;@6556C
	push	word ptr [bp+4]	;@65570
	call	EMIT_COND_JUMP_TRUE	;@65573
	push	cs	;@65576
	call	L64CF0	;@65577
	mov	word ptr ds:[8913h], ax	;@6557A
	mov	word ptr [bp-2], ax	;@6557D
	mov	es, word ptr ds:[83A2h]	;@65580
	push	word ptr es:[di+0Ch]	;@65584
	push	word ptr [bp+4]	;@65588
	call	EMIT_COND_JUMP_TRUE	;@6558B
	mov	word ptr [bp-2], ax	;@6558E
	push	si	;@65591
	push	word ptr [bp-2]	;@65592
	nop	;@65595
	push	cs	;@65596
	call	L65B0A	;@65597
	jmp	short @@19	;@6559A
@@16:	mov	es, word ptr ds:[83A2h]	;@6559C
	cmp	word ptr es:[di+2], 6	;@655A0
	jg	@@17	;@655A5
	mov	ax, 1Eh	;@655A7
	push	ax	;@655AA
	mov	ax, 5	;@655AB
	push	ax	;@655AE
	call	dword ptr ds:[8324h]	;@655AF
	push	ax	;@655B3
	push	di	;@655B4
	mov	es, word ptr ds:[83A2h]	;@655B5
	push	word ptr es:[di+8]	;@655B9
	xor	ax, ax	;@655BD
	xor	dx, dx	;@655BF
	push	ax	;@655C1
	push	dx	;@655C2
	call	dword ptr ds:[82D0h]	;@655C3
	push	ax	;@655C7
	call	dword ptr ds:[82D4h]	;@655C8
	mov	di, ax	;@655CC
	jmp	short @@18	;@655CE
@@17:	push	di	;@655D0
	db	9Ah, 20h, 0, 0A0h, 4	; lcall 0x4a0, 0x20	;@655D1
	mov	bx, word ptr ds:[8913h]	;@655D6
	mov	es, word ptr ds:[8870h]	;@655DA
	mov	ax, word ptr ds:[8915h]	;@655DE
	sub	ax, word ptr es:[bx+4]	;@655E1
	mov	word ptr es:[bx+6], ax	;@655E5
	mov	word ptr es:[bx+8], 0Bh	;@655E9
	mov	ax, word ptr [bp+4]	;@655EF
	mov	word ptr es:[bx+10h], ax	;@655F2
	jmp	short @@19	;@655F6
@@18:	push	di	;@655F8
	push	word ptr [bp+4]	;@655F9
	db	9Ah, 2Ah, 0, 0A0h, 4	; lcall 0x4a0, 0x2a	;@655FC
@@19:	mov	ax, si	;@65601
@@20:	pop	di	;@65603
	pop	si	;@65604
	mov	sp, bp	;@65605
	pop	bp	;@65607
	dec	bp	;@65608
	ret	4	;@65609
EMIT_COND_JUMP_FALSE:	inc	bp	;@6560C
	push	bp	;@6560D
	mov	bp, sp	;@6560E
	sub	sp, 4	;@65610
	push	si	;@65613
	push	di	;@65614
	mov	di, word ptr [bp+6]	;@65615
	mov	si, word ptr ds:[8913h]	;@65618
	mov	es, word ptr ds:[83A2h]	;@6561C
	mov	ax, word ptr es:[di]	;@65620
	cmp	ax, 21h	;@65623
	jne	@@1	;@65626
	jmp	@@20	;@65628
@@1:	jg	@@7	;@6562B
	cmp	ax, 1Eh	;@6562D
	jne	@@2	;@65630
	jmp	@@20	;@65632
@@2:	jg	@@4	;@65635
	cmp	ax, 2	;@65637
	je	@@12	;@6563A
	cmp	ax, 1Dh	;@6563C
	jne	@@3	;@6563F
	jmp	@@20	;@65641
@@3:	jmp	@@18	;@65644
@@4:	cmp	ax, 1Fh	;@65647
	jne	@@5	;@6564A
	jmp	@@20	;@6564C
@@5:	cmp	ax, 20h	;@6564F
	jne	@@6	;@65652
	jmp	@@20	;@65654
@@6:	jmp	@@18	;@65657
@@7:	cmp	ax, 28h	;@6565A
	jne	@@8	;@6565D
	jmp	@@16	;@6565F
@@8:	jg	@@11	;@65662
	cmp	ax, 22h	;@65664
	jne	@@9	;@65667
	jmp	@@20	;@65669
@@9:	cmp	ax, 27h	;@6566C
	jne	@@10	;@6566F
	jmp	@@17	;@65671
@@10:	jmp	@@18	;@65674
@@11:	cmp	ax, 30h	;@65677
	je	@@15	;@6567A
	cmp	ax, 32h	;@6567C
	je	@@14	;@6567F
	jmp	@@18	;@65681
@@12:	mov	es, word ptr ds:[83A2h]	;@65684
	mov	ax, word ptr es:[di+0Ah]	;@65688
	or	ax, word ptr es:[di+0Ch]	;@6568C
	jne	@@13	;@65690
	mov	es, word ptr ds:[8870h]	;@65692
	mov	ax, word ptr ds:[8915h]	;@65696
	sub	ax, word ptr es:[si+4]	;@65699
	mov	word ptr es:[si+6], ax	;@6569D
	mov	word ptr es:[si+8], 1	;@656A1
	mov	ax, word ptr [bp+4]	;@656A7
	mov	word ptr es:[si+10h], ax	;@656AA
	mov	ax, si	;@656AE
	jmp	@@22	;@656B0
@@13:	mov	es, word ptr ds:[8870h]	;@656B3
	mov	ax, word ptr ds:[8915h]	;@656B7
	sub	ax, word ptr es:[si+4]	;@656BA
	mov	word ptr es:[si+6], ax	;@656BE
	mov	word ptr es:[si+8], 0	;@656C2
	mov	ax, si	;@656C8
	jmp	@@22	;@656CA
@@14:	mov	es, word ptr ds:[8870h]	;@656CD
	mov	ax, word ptr ds:[8915h]	;@656D1
	sub	ax, word ptr es:[si+4]	;@656D4
	mov	word ptr es:[si+6], ax	;@656D8
	mov	word ptr es:[si+8], 0	;@656DC
	mov	ax, si	;@656E2
	jmp	@@22	;@656E4
@@15:	mov	es, word ptr ds:[83A2h]	;@656E7
	push	word ptr es:[di+0Ah]	;@656EB
	jmp	@@21	;@656EF
@@16:	push	cs	;@656F2
	call	L6524B	;@656F3
	mov	word ptr [bp-4], ax	;@656F6
	mov	es, word ptr ds:[83A2h]	;@656F9
	push	word ptr es:[di+0Ah]	;@656FD
	push	word ptr [bp-4]	;@65701
	call	EMIT_COND_JUMP_TRUE	;@65704
	push	cs	;@65707
	call	L64CF0	;@65708
	mov	word ptr ds:[8913h], ax	;@6570B
	mov	word ptr [bp-2], ax	;@6570E
	mov	es, word ptr ds:[83A2h]	;@65711
	push	word ptr es:[di+0Ch]	;@65715
	push	word ptr [bp+4]	;@65719
	call	EMIT_COND_JUMP_FALSE	;@6571C
	mov	word ptr [bp-2], ax	;@6571F
	push	word ptr [bp-2]	;@65722
	push	word ptr [bp-4]	;@65725
	nop	;@65728
	push	cs	;@65729
	call	L65B0A	;@6572A
	push	si	;@6572D
	push	word ptr [bp-2]	;@6572E
	nop	;@65731
	push	cs	;@65732
	call	L65B0A	;@65733
	mov	ax, si	;@65736
	jmp	@@22	;@65738
@@17:	mov	es, word ptr ds:[83A2h]	;@6573B
	push	word ptr es:[di+0Ah]	;@6573F
	push	word ptr [bp+4]	;@65743
	call	EMIT_COND_JUMP_FALSE	;@65746
	push	cs	;@65749
	call	L64CF0	;@6574A
	mov	word ptr ds:[8913h], ax	;@6574D
	mov	word ptr [bp-2], ax	;@65750
	mov	es, word ptr ds:[83A2h]	;@65753
	push	word ptr es:[di+0Ch]	;@65757
	push	word ptr [bp+4]	;@6575B
	call	EMIT_COND_JUMP_FALSE	;@6575E
	mov	word ptr [bp-2], ax	;@65761
	push	si	;@65764
	push	word ptr [bp-2]	;@65765
	nop	;@65768
	push	cs	;@65769
	call	L65B0A	;@6576A
	mov	ax, si	;@6576D
	jmp	short @@22	;@6576F
@@18:	mov	es, word ptr ds:[83A2h]	;@65771
	cmp	word ptr es:[di+2], 6	;@65775
	jg	@@19	;@6577A
	mov	ax, 1Eh	;@6577C
	push	ax	;@6577F
	mov	ax, 5	;@65780
	push	ax	;@65783
	call	dword ptr ds:[8324h]	;@65784
	push	ax	;@65788
	push	di	;@65789
	mov	es, word ptr ds:[83A2h]	;@6578A
	push	word ptr es:[di+8]	;@6578E
	xor	ax, ax	;@65792
	xor	dx, dx	;@65794
	push	ax	;@65796
	push	dx	;@65797
	call	dword ptr ds:[82D0h]	;@65798
	push	ax	;@6579C
	call	dword ptr ds:[82D4h]	;@6579D
	mov	di, ax	;@657A1
	jmp	short @@20	;@657A3
@@19:	push	di	;@657A5
	db	9Ah, 20h, 0, 0A0h, 4	; lcall 0x4a0, 0x20	;@657A6
	mov	bx, word ptr ds:[8913h]	;@657AB
	mov	es, word ptr ds:[8870h]	;@657AF
	mov	ax, word ptr ds:[8915h]	;@657B3
	sub	ax, word ptr es:[bx+4]	;@657B6
	mov	word ptr es:[bx+6], ax	;@657BA
	mov	word ptr es:[bx+8], 0Ah	;@657BE
	mov	ax, word ptr [bp+4]	;@657C4
	mov	word ptr es:[bx+10h], ax	;@657C7
	mov	ax, si	;@657CB
	jmp	short @@22	;@657CD
@@20:	mov	es, word ptr ds:[83A2h]	;@657CF
	push	word ptr es:[di]	;@657D3
	nop	;@657D6
	push	cs	;@657D7
	call	L65BFE	;@657D8
	mov	es, word ptr ds:[83A2h]	;@657DB
	mov	word ptr es:[di], ax	;@657DF
	push	di	;@657E2
@@21:	push	word ptr [bp+4]	;@657E3
	call	EMIT_COND_JUMP_TRUE	;@657E6
@@22:	pop	di	;@657E9
	pop	si	;@657EA
	mov	sp, bp	;@657EB
	pop	bp	;@657ED
	dec	bp	;@657EE
	ret	4	;@657EF
L657F2:	push	bp	;@657F2
	mov	bp, sp	;@657F3
	sub	sp, 0Ah	;@657F5
	push	si	;@657F8
	mov	si, word ptr [bp+6]	;@657F9
	or	si, si	;@657FC
	je	@@1	;@657FE
	mov	es, word ptr ds:[83A2h]	;@65800
	cmp	word ptr es:[si+2], 0	;@65804
	jne	@@2	;@65809
@@1:	jmp	@@44	;@6580B
@@2:	mov	es, word ptr ds:[83A2h]	;@6580E
	mov	bx, word ptr es:[si]	;@65812
	cmp	bx, 5	;@65815
	je	@@5	;@65818
	jg	@@4	;@6581A
	dec	bx	;@6581C
	cmp	bx, 3	;@6581D
	jbe	@@3	;@65820
	jmp	@@11	;@65822
@@3:	shl	bx, 1	;@65825
	jmp	word ptr cs:[bx+0DE8h]	;@65827
@@4:	cmp	bx, 7	;@6582C
	je	@@5	;@6582F
	cmp	bx, 32h	;@65831
	je	@@7	;@65834
	cmp	bx, 33h	;@65836
	je	@@6	;@65839
	jmp	short @@11	;@6583B
	db	8Eh, 6, 0A2h, 83h, 26h, 0F7h, 44h, 4, 10h, 0, 74h, 5, 26h, 0C6h	;@6583D
	db	44h, 6, 1
@@5:	jmp	@@44	;@6584E
@@6:	mov	es, word ptr ds:[83A2h]	;@65851
	push	word ptr es:[si+0Ah]	;@65855
	push	cs	;@65859
	call	L657F2	;@6585A
	mov	es, word ptr ds:[83A2h]	;@6585D
	mov	word ptr es:[si+0Ah], ax	;@65861
	mov	bx, word ptr es:[si+0Ah]	;@65865
	mov	al, byte ptr es:[bx+6]	;@65869
	jmp	@@43	;@6586D
@@7:	mov	es, word ptr ds:[83A2h]	;@65870
	push	word ptr es:[si+0Ah]	;@65874
	push	cs	;@65878
	call	L657F2	;@65879
	mov	es, word ptr ds:[83A2h]	;@6587C
	mov	word ptr es:[si+0Ah], ax	;@65880
	mov	bx, word ptr es:[si+0Ah]	;@65884
	cmp	word ptr es:[bx], 5	;@65888
	je	@@8	;@6588C
	mov	bx, word ptr es:[si+0Ah]	;@6588E
	cmp	word ptr es:[bx], 6	;@65892
	jne	@@9	;@65896
@@8:	mov	es, word ptr ds:[83A2h]	;@65898
	mov	byte ptr es:[si+6], 1	;@6589C
	jmp	short @@10	;@658A1
@@9:	mov	es, word ptr ds:[83A2h]	;@658A3
	mov	bx, word ptr es:[si+0Ah]	;@658A7
	mov	al, byte ptr es:[bx+6]	;@658AB
	mov	byte ptr es:[si+6], al	;@658AF
@@10:	jmp	@@44	;@658B3
@@11:	mov	es, word ptr ds:[83A2h]	;@658B6
	push	word ptr es:[si+0Ah]	;@658BA
	push	cs	;@658BE
	call	L657F2	;@658BF
	mov	es, word ptr ds:[83A2h]	;@658C2
	mov	word ptr es:[si+0Ah], ax	;@658C6
	cmp	word ptr es:[si+0Ch], 0	;@658CA
	je	@@12	;@658CF
	push	word ptr es:[si+0Ch]	;@658D1
	push	cs	;@658D5
	call	L657F2	;@658D6
	mov	es, word ptr ds:[83A2h]	;@658D9
	mov	word ptr es:[si+0Ch], ax	;@658DD
@@12:	push	si	;@658E1
	call	@@45	;@658E2
	mov	word ptr [bp-2], ax	;@658E5
	mov	es, word ptr ds:[83A2h]	;@658E8
	push	word ptr es:[si+0Ah]	;@658EC
	call	@@45	;@658F0
	mov	word ptr [bp-4], ax	;@658F3
	mov	es, word ptr ds:[83A2h]	;@658F6
	mov	bx, word ptr es:[si+0Ah]	;@658FA
	mov	al, byte ptr es:[bx+6]	;@658FE
	cbw	;@65902
	cwd	;@65903
	xor	ax, dx	;@65904
	sub	ax, dx	;@65906
	mov	word ptr [bp-8], ax	;@65908
	cmp	word ptr es:[si], 23h	;@6590B
	je	@@13	;@6590F
	cmp	word ptr es:[si], 24h	;@65911
	jne	@@14	;@65915
@@13:	mov	ax, word ptr [bp-2]	;@65917
	add	word ptr [bp-8], ax	;@6591A
@@14:	mov	es, word ptr ds:[83A2h]	;@6591D
	cmp	word ptr es:[si+0Ch], 0	;@65921
	je	@@15	;@65926
	push	word ptr es:[si+0Ch]	;@65928
	call	@@45	;@6592C
	mov	word ptr [bp-6], ax	;@6592F
	mov	es, word ptr ds:[83A2h]	;@65932
	mov	bx, word ptr es:[si+0Ch]	;@65936
	mov	al, byte ptr es:[bx+6]	;@6593A
	cbw	;@6593E
	cwd	;@6593F
	xor	ax, dx	;@65940
	sub	ax, dx	;@65942
	mov	word ptr [bp-0Ah], ax	;@65944
	mov	ax, word ptr [bp-0Ah]	;@65947
	add	ax, word ptr [bp-4]	;@6594A
	mov	dx, word ptr [bp-8]	;@6594D
	add	dx, word ptr [bp-6]	;@65950
	cmp	ax, dx	;@65953
	jge	@@18	;@65955
	mov	ax, word ptr [bp-0Ah]	;@65957
	add	ax, word ptr [bp-4]	;@6595A
	jmp	short @@19	;@6595D
@@15:	mov	ax, word ptr [bp-2]	;@6595F
	cmp	ax, word ptr [bp-8]	;@65962
	jle	@@16	;@65965
	mov	al, byte ptr [bp-2]	;@65967
	jmp	short @@17	;@6596A
@@16:	mov	al, byte ptr [bp-8]	;@6596C
@@17:	jmp	@@43	;@6596F
@@18:	mov	ax, word ptr [bp-8]	;@65972
	add	ax, word ptr [bp-6]	;@65975
@@19:	cmp	ax, word ptr [bp-2]	;@65978
	jge	@@20	;@6597B
	mov	ax, word ptr [bp-2]	;@6597D
	jmp	short @@22	;@65980
@@20:	mov	ax, word ptr [bp-0Ah]	;@65982
	add	ax, word ptr [bp-4]	;@65985
	mov	dx, word ptr [bp-8]	;@65988
	add	dx, word ptr [bp-6]	;@6598B
	cmp	ax, dx	;@6598E
	jge	@@21	;@65990
	mov	ax, word ptr [bp-0Ah]	;@65992
	add	ax, word ptr [bp-4]	;@65995
	jmp	short @@22	;@65998
@@21:	mov	ax, word ptr [bp-8]	;@6599A
	add	ax, word ptr [bp-6]	;@6599D
@@22:	cmp	ax, word ptr [bp-8]	;@659A0
	jge	@@23	;@659A3
	mov	ax, word ptr [bp-8]	;@659A5
	jmp	short @@28	;@659A8
@@23:	mov	ax, word ptr [bp-0Ah]	;@659AA
	add	ax, word ptr [bp-4]	;@659AD
	mov	dx, word ptr [bp-8]	;@659B0
	add	dx, word ptr [bp-6]	;@659B3
	cmp	ax, dx	;@659B6
	jge	@@24	;@659B8
	mov	ax, word ptr [bp-0Ah]	;@659BA
	add	ax, word ptr [bp-4]	;@659BD
	jmp	short @@25	;@659C0
@@24:	mov	ax, word ptr [bp-8]	;@659C2
	add	ax, word ptr [bp-6]	;@659C5
@@25:	cmp	ax, word ptr [bp-2]	;@659C8
	jge	@@26	;@659CB
	mov	ax, word ptr [bp-2]	;@659CD
	jmp	short @@28	;@659D0
@@26:	mov	ax, word ptr [bp-0Ah]	;@659D2
	add	ax, word ptr [bp-4]	;@659D5
	mov	dx, word ptr [bp-8]	;@659D8
	add	dx, word ptr [bp-6]	;@659DB
	cmp	ax, dx	;@659DE
	jge	@@27	;@659E0
	mov	ax, word ptr [bp-0Ah]	;@659E2
	add	ax, word ptr [bp-4]	;@659E5
	jmp	short @@28	;@659E8
@@27:	mov	ax, word ptr [bp-8]	;@659EA
	add	ax, word ptr [bp-6]	;@659ED
@@28:	cmp	ax, word ptr [bp-0Ah]	;@659F0
	jge	@@29	;@659F3
	mov	al, byte ptr [bp-0Ah]	;@659F5
	jmp	@@40	;@659F8
@@29:	mov	ax, word ptr [bp-0Ah]	;@659FB
	add	ax, word ptr [bp-4]	;@659FE
	mov	dx, word ptr [bp-8]	;@65A01
	add	dx, word ptr [bp-6]	;@65A04
	cmp	ax, dx	;@65A07
	jge	@@30	;@65A09
	mov	ax, word ptr [bp-0Ah]	;@65A0B
	add	ax, word ptr [bp-4]	;@65A0E
	jmp	short @@31	;@65A11
@@30:	mov	ax, word ptr [bp-8]	;@65A13
	add	ax, word ptr [bp-6]	;@65A16
@@31:	cmp	ax, word ptr [bp-2]	;@65A19
	jge	@@32	;@65A1C
	mov	ax, word ptr [bp-2]	;@65A1E
	jmp	short @@34	;@65A21
@@32:	mov	ax, word ptr [bp-0Ah]	;@65A23
	add	ax, word ptr [bp-4]	;@65A26
	mov	dx, word ptr [bp-8]	;@65A29
	add	dx, word ptr [bp-6]	;@65A2C
	cmp	ax, dx	;@65A2F
	jge	@@33	;@65A31
	mov	ax, word ptr [bp-0Ah]	;@65A33
	add	ax, word ptr [bp-4]	;@65A36
	jmp	short @@34	;@65A39
@@33:	mov	ax, word ptr [bp-8]	;@65A3B
	add	ax, word ptr [bp-6]	;@65A3E
@@34:	cmp	ax, word ptr [bp-8]	;@65A41
	jge	@@35	;@65A44
	mov	al, byte ptr [bp-8]	;@65A46
	jmp	short @@40	;@65A49
@@35:	mov	ax, word ptr [bp-0Ah]	;@65A4B
	add	ax, word ptr [bp-4]	;@65A4E
	mov	dx, word ptr [bp-8]	;@65A51
	add	dx, word ptr [bp-6]	;@65A54
	cmp	ax, dx	;@65A57
	jge	@@36	;@65A59
	mov	ax, word ptr [bp-0Ah]	;@65A5B
	add	ax, word ptr [bp-4]	;@65A5E
	jmp	short @@37	;@65A61
@@36:	mov	ax, word ptr [bp-8]	;@65A63
	add	ax, word ptr [bp-6]	;@65A66
@@37:	cmp	ax, word ptr [bp-2]	;@65A69
	jge	@@38	;@65A6C
	mov	al, byte ptr [bp-2]	;@65A6E
	jmp	short @@40	;@65A71
@@38:	mov	ax, word ptr [bp-0Ah]	;@65A73
	add	ax, word ptr [bp-4]	;@65A76
	mov	dx, word ptr [bp-8]	;@65A79
	add	dx, word ptr [bp-6]	;@65A7C
	cmp	ax, dx	;@65A7F
	jge	@@39	;@65A81
	mov	al, byte ptr [bp-0Ah]	;@65A83
	add	al, byte ptr [bp-4]	;@65A86
	jmp	short @@40	;@65A89
@@39:	mov	al, byte ptr [bp-8]	;@65A8B
	add	al, byte ptr [bp-6]	;@65A8E
@@40:	mov	es, word ptr ds:[83A2h]	;@65A91
	mov	byte ptr es:[si+6], al	;@65A95
	mov	ax, word ptr [bp-8]	;@65A99
	cmp	ax, word ptr [bp-0Ah]	;@65A9C
	jge	@@41	;@65A9F
	jmp	short @@44	;@65AA1
@@41:	mov	ax, word ptr [bp-8]	;@65AA3
	cmp	ax, word ptr [bp-0Ah]	;@65AA6
	jne	@@42	;@65AA9
	mov	es, word ptr ds:[83A2h]	;@65AAB
	cmp	word ptr es:[si], 12h	;@65AAF
	jl	@@42	;@65AB3
	cmp	word ptr es:[si], 1Ch	;@65AB5
	jg	@@42	;@65AB9
	jmp	short @@44	;@65ABB
@@42:	mov	es, word ptr ds:[83A2h]	;@65ABD
	mov	al, byte ptr es:[si+6]	;@65AC1
@@43:	neg	al	;@65AC5
	mov	es, word ptr ds:[83A2h]	;@65AC7
	mov	byte ptr es:[si+6], al	;@65ACB
@@44:	mov	ax, si	;@65ACF
	pop	si	;@65AD1
	mov	sp, bp	;@65AD2
	pop	bp	;@65AD4
	retf	2	;@65AD5
	db	4Dh, 0Bh, 5Eh, 0Bh, 5Eh, 0Bh, 5Eh, 0Bh	;@65AD8
@@45:	inc	bp	;@65AE0
	push	bp	;@65AE1
	mov	bp, sp	;@65AE2
	push	si	;@65AE4
	mov	si, word ptr [bp+4]	;@65AE5
	mov	es, word ptr ds:[83A2h]	;@65AE8
	mov	bx, word ptr es:[si]	;@65AEC
	mov	al, byte ptr [bx+5254h]	;@65AEF
	cbw	;@65AF3
	mov	dx, 15h	;@65AF4
	imul	dx	;@65AF7
	add	ax, word ptr es:[si+2]	;@65AF9
	mov	bx, ax	;@65AFD
	mov	al, byte ptr [bx+51FFh]	;@65AFF
	cbw	;@65B03
	pop	si	;@65B04
	pop	bp	;@65B05
	dec	bp	;@65B06
	ret	2	;@65B07
L65B0A:	push	bp	;@65B0A
	mov	bp, sp	;@65B0B
	dec	sp	;@65B0D
	dec	sp	;@65B0E
	push	si	;@65B0F
	push	di	;@65B10
	mov	di, word ptr [bp+8]	;@65B11
	mov	si, word ptr [bp+6]	;@65B14
	or	si, si	;@65B17
	jne	@@2	;@65B19
	jmp	@@12	;@65B1B
@@1:	mov	es, word ptr ds:[8870h]	;@65B1E
	mov	di, word ptr es:[di+0Ch]	;@65B22
@@2:	mov	es, word ptr ds:[8870h]	;@65B26
	cmp	word ptr es:[di+0Ch], 0	;@65B2A
	jne	@@1	;@65B2F
	jmp	@@10	;@65B31
@@3:	mov	es, word ptr ds:[8870h]	;@65B34
	cmp	word ptr es:[di], 0	;@65B38
	je	@@4	;@65B3C
	jmp	@@9	;@65B3E
@@4:	cmp	word ptr es:[si], 0	;@65B41
	je	@@5	;@65B45
	jmp	@@9	;@65B47
@@5:	cmp	word ptr es:[di+8], 0	;@65B4A
	je	@@6	;@65B4F
	jmp	@@9	;@65B51
@@6:	cmp	word ptr es:[si+6], 0	;@65B54
	jne	@@7	;@65B59
	mov	ax, word ptr es:[si+8]	;@65B5B
	mov	word ptr es:[di+8], ax	;@65B5F
	mov	ax, word ptr es:[si+10h]	;@65B63
	mov	word ptr es:[di+10h], ax	;@65B67
	mov	ax, word ptr es:[si+1Ch]	;@65B6B
	or	word ptr es:[di+1Ch], ax	;@65B6F
	mov	ax, word ptr es:[si+0Ch]	;@65B73
	mov	word ptr [bp-2], ax	;@65B77
	push	ds	;@65B7A
	mov	ax, 8870h	;@65B7B
	push	ax	;@65B7E
	push	si	;@65B7F
	db	9Ah, 34h, 0, 0E0h, 3	; lcall 0x3e0, 0x34	;@65B80
	mov	si, word ptr [bp-2]	;@65B85
	jmp	short @@10	;@65B88
@@7:	mov	es, word ptr ds:[8870h]	;@65B8A
	mov	ax, word ptr es:[di+4]	;@65B8E
	add	ax, word ptr es:[di+6]	;@65B92
	cmp	ax, word ptr es:[si+4]	;@65B96
	jne	@@8	;@65B9A
	mov	ax, word ptr es:[si+6]	;@65B9C
	add	word ptr es:[di+6], ax	;@65BA0
	mov	ax, word ptr es:[si+8]	;@65BA4
	mov	word ptr es:[di+8], ax	;@65BA8
	mov	ax, word ptr es:[si+10h]	;@65BAC
	mov	word ptr es:[di+10h], ax	;@65BB0
	mov	ax, word ptr es:[si+1Ch]	;@65BB4
	or	word ptr es:[di+1Ch], ax	;@65BB8
	mov	ax, word ptr es:[si+0Ch]	;@65BBC
	mov	word ptr [bp-2], ax	;@65BC0
	push	ds	;@65BC3
	mov	ax, 8870h	;@65BC4
	push	ax	;@65BC7
	push	si	;@65BC8
	db	9Ah, 34h, 0, 0E0h, 3	; lcall 0x3e0, 0x34	;@65BC9
	mov	si, word ptr [bp-2]	;@65BCE
	jmp	short @@10	;@65BD1
@@8:	mov	es, word ptr ds:[8870h]	;@65BD3
	mov	word ptr es:[si+0Eh], di	;@65BD7
	jmp	short @@11	;@65BDB
@@9:	mov	es, word ptr ds:[8870h]	;@65BDD
	mov	word ptr es:[si+0Eh], di	;@65BE1
	jmp	short @@11	;@65BE5
@@10:	or	si, si	;@65BE7
	je	@@11	;@65BE9
	jmp	@@3	;@65BEB
@@11:	mov	es, word ptr ds:[8870h]	;@65BEE
	mov	word ptr es:[di+0Ch], si	;@65BF2
@@12:	pop	di	;@65BF6
	pop	si	;@65BF7
	mov	sp, bp	;@65BF8
	pop	bp	;@65BFA
	retf	4	;@65BFB
L65BFE:	push	bp	;@65BFE
	mov	bp, sp	;@65BFF
	mov	bx, word ptr [bp+6]	;@65C01
	shl	bx, 1	;@65C04
	mov	ax, word ptr [bx+38E2h]	;@65C06
	pop	bp	;@65C0A
	retf	2	;@65C0B
	push	bp	;@65C0E
	mov	bp, sp	;@65C0F
	mov	bx, word ptr [bp+6]	;@65C11
	shl	bx, 1	;@65C14
	mov	ax, word ptr [bx+38EEh]	;@65C16
	pop	bp	;@65C1A
	retf	2	;@65C1B
O146	ends

G65C1E	segment byte public 'CODE'
	db	0FEh, 3, 0FBh, 2, 0F6h, 2, 46h, 2, 2Fh, 2, 0Ah, 2, 12h, 1, 0F4h	;@65C1E
	db	0, 6Fh, 0, 4Bh, 0, 23h, 0, 10h, 0, 56h, 7, 22h, 7, 0FDh, 6, 87h
	db	6, 72h, 6, 52h, 6, 0Ch, 6, 0AFh, 5, 31h, 5, 0Ch, 5, 75h, 4, 3Ch
	db	4, 1Eh, 4, 0B9h, 0Ah, 0Fh, 9, 0E4h, 8, 0DCh, 0Eh, 93h, 0Eh, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G65C1E	ends

O147	segment para public 'CODE'
	assume	cs:O147
L65C80:	push	bp	;@65C80
	mov	bp, sp	;@65C81
	dec	sp	;@65C83
	dec	sp	;@65C84
	push	si	;@65C85
	push	di	;@65C86
	mov	di, word ptr [bp+8]	;@65C87
	push	ds	;@65C8A
	mov	ax, 889Ch	;@65C8B
	push	ax	;@65C8E
	mov	ax, 4	;@65C8F
	push	ax	;@65C92
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@65C93
	mov	si, ax	;@65C98
	push	ds	;@65C9A
	mov	ax, 88B4h	;@65C9B
	push	ax	;@65C9E
	mov	ax, 4	;@65C9F
	push	ax	;@65CA2
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@65CA3
	mov	es, word ptr ds:[889Ch]	;@65CA8
	mov	al, byte ptr [bp+0Ch]	;@65CAC
	mov	byte ptr es:[si], al	;@65CAF
	mov	al, byte ptr [bp+0Ah]	;@65CB2
	mov	byte ptr es:[si+1], al	;@65CB5
	mov	ax, word ptr [bp+0Ch]	;@65CB9
	mov	dx, 13h	;@65CBC
	imul	dx	;@65CBF
	add	ax, 3FB8h	;@65CC1
	mov	word ptr [bp-2], ax	;@65CC4
	mov	bx, word ptr [bp-2]	;@65CC7
	mov	ax, word ptr [bx+3]	;@65CCA
	and	ax, 4	;@65CCD
	or	ax, 0	;@65CD0
	je	@@1	;@65CD3
	mov	bx, di	;@65CD5
	shl	bx, 1	;@65CD7
	shl	bx, 1	;@65CD9
	or	byte ptr es:[bx+1], 4	;@65CDB
@@1:	test	byte ptr [bp+0Ah], 2	;@65CE0
	je	@@2	;@65CE4
	mov	bx, di	;@65CE6
	shl	bx, 1	;@65CE8
	shl	bx, 1	;@65CEA
	mov	es, word ptr ds:[889Ch]	;@65CEC
	or	byte ptr es:[bx+1], 1	;@65CF0
@@2:	mov	bx, word ptr [bp-2]	;@65CF5
	mov	ax, word ptr [bx+3]	;@65CF8
	and	ax, 20h	;@65CFB
	or	ax, 0	;@65CFE
	jne	@@4	;@65D01
	mov	es, word ptr ds:[889Ch]	;@65D03
	cmp	byte ptr es:[si], 1	;@65D07
	je	@@4	;@65D0B
	or	di, di	;@65D0D
	je	@@3	;@65D0F
	mov	bx, di	;@65D11
	shl	bx, 1	;@65D13
	shl	bx, 1	;@65D15
	or	byte ptr es:[bx+1], 8	;@65D17
@@3:	cmp	word ptr [bp+6], 0	;@65D1C
	je	@@4	;@65D20
	mov	bx, word ptr [bp+6]	;@65D22
	shl	bx, 1	;@65D25
	shl	bx, 1	;@65D27
	mov	es, word ptr ds:[889Ch]	;@65D29
	or	byte ptr es:[bx+1], 8	;@65D2D
@@4:	mov	es, word ptr ds:[889Ch]	;@65D32
	mov	word ptr es:[si+2], 0	;@65D36
	mov	es, word ptr ds:[88B4h]	;@65D3C
	mov	word ptr es:[si], di	;@65D40
	mov	ax, word ptr [bp+6]	;@65D43
	mov	word ptr es:[si+2], ax	;@65D46
	mov	ax, word ptr ds:[8915h]	;@65D4A
	inc	word ptr ds:[8915h]	;@65D4D
	pop	di	;@65D51
	pop	si	;@65D52
	mov	sp, bp	;@65D53
	pop	bp	;@65D55
	retf	8	;@65D56
	push	bp	;@65D59
	mov	bp, sp	;@65D5A
	dec	sp	;@65D5C
	dec	sp	;@65D5D
	push	si	;@65D5E
	push	ds	;@65D5F
	mov	ax, 889Ch	;@65D60
	push	ax	;@65D63
	mov	ax, 4	;@65D64
	push	ax	;@65D67
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@65D68
	mov	si, ax	;@65D6D
	push	ds	;@65D6F
	mov	ax, 88B4h	;@65D70
	push	ax	;@65D73
	mov	ax, 4	;@65D74
	push	ax	;@65D77
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@65D78
	mov	es, word ptr ds:[889Ch]	;@65D7D
	mov	al, byte ptr [bp+0Ch]	;@65D81
	mov	byte ptr es:[si], al	;@65D84
	mov	byte ptr es:[si+1], 0	;@65D87
	mov	word ptr es:[si+2], 0	;@65D8C
	push	word ptr [bp+0Ah]	;@65D92
	mov	al, 0	;@65D95
	push	ax	;@65D97
	mov	al, byte ptr [bp+6]	;@65D98
	push	ax	;@65D9B
	db	9Ah, 2Ah, 0, 0E0h, 4	; lcall 0x4e0, 0x2a	;@65D9C
	mov	word ptr [bp-2], ax	;@65DA1
	mov	es, word ptr ds:[88B4h]	;@65DA4
	mov	word ptr es:[si], ax	;@65DA8
	mov	ax, word ptr [bp+8]	;@65DAB
	mov	word ptr es:[si+2], ax	;@65DAE
	mov	ax, word ptr ds:[8915h]	;@65DB2
	inc	word ptr ds:[8915h]	;@65DB5
	pop	si	;@65DB9
	mov	sp, bp	;@65DBA
	pop	bp	;@65DBC
	retf	8	;@65DBD
	push	bp	;@65DC0
	mov	bp, sp	;@65DC1
	push	si	;@65DC3
	push	ds	;@65DC4
	mov	ax, 889Ch	;@65DC5
	push	ax	;@65DC8
	mov	ax, 4	;@65DC9
	push	ax	;@65DCC
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@65DCD
	mov	si, ax	;@65DD2
	push	ds	;@65DD4
	mov	ax, 88B4h	;@65DD5
	push	ax	;@65DD8
	mov	ax, 4	;@65DD9
	push	ax	;@65DDC
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@65DDD
	mov	es, word ptr ds:[889Ch]	;@65DE2
	mov	al, byte ptr [bp+0Ah]	;@65DE6
	mov	byte ptr es:[si], al	;@65DE9
	mov	byte ptr es:[si+1], 0	;@65DEC
	mov	word ptr es:[si+2], 0	;@65DF1
	mov	es, word ptr ds:[88B4h]	;@65DF7
	mov	ax, word ptr [bp+8]	;@65DFB
	mov	word ptr es:[si], ax	;@65DFE
	mov	ax, word ptr [bp+6]	;@65E01
	mov	word ptr es:[si+2], ax	;@65E04
	mov	ax, word ptr ds:[8915h]	;@65E08
	inc	word ptr ds:[8915h]	;@65E0B
	pop	si	;@65E0F
	pop	bp	;@65E10
	retf	6	;@65E11
	push	bp	;@65E14
	mov	bp, sp	;@65E15
	push	si	;@65E17
	push	ds	;@65E18
	mov	ax, 889Ch	;@65E19
	push	ax	;@65E1C
	mov	ax, 4	;@65E1D
	push	ax	;@65E20
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@65E21
	mov	si, ax	;@65E26
	push	ds	;@65E28
	mov	ax, 88B4h	;@65E29
	push	ax	;@65E2C
	mov	ax, 4	;@65E2D
	push	ax	;@65E30
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@65E31
	mov	es, word ptr ds:[889Ch]	;@65E36
	mov	al, byte ptr [bp+0Ah]	;@65E3A
	mov	byte ptr es:[si], al	;@65E3D
	mov	byte ptr es:[si+1], 0	;@65E40
	mov	word ptr es:[si+2], 0	;@65E45
	mov	es, word ptr ds:[88B4h]	;@65E4B
	mov	ax, word ptr [bp+8]	;@65E4F
	mov	dx, word ptr [bp+6]	;@65E52
	mov	word ptr es:[si+2], ax	;@65E55
	mov	word ptr es:[si], dx	;@65E59
	mov	ax, word ptr ds:[8915h]	;@65E5C
	inc	word ptr ds:[8915h]	;@65E5F
	pop	si	;@65E63
	pop	bp	;@65E64
	retf	6	;@65E65
	push	bp	;@65E68
	mov	bp, sp	;@65E69
	sub	sp, 4	;@65E6B
	push	si	;@65E6E
	push	di	;@65E6F
	mov	di, word ptr [bp+6]	;@65E70
	jmp	@@13	;@65E73
@@5:	mov	es, word ptr ds:[8870h]	;@65E76
	cmp	word ptr es:[di], 0	;@65E7A
	je	@@6	;@65E7E
	cmp	word ptr es:[di], 4	;@65E80
	je	@@6	;@65E84
	jmp	@@12	;@65E86
@@6:	mov	es, word ptr ds:[8870h]	;@65E89
	mov	ax, word ptr es:[di+4]	;@65E8D
	shl	ax, 1	;@65E91
	shl	ax, 1	;@65E93
	mov	si, ax	;@65E95
	mov	ax, word ptr es:[di+6]	;@65E97
	mov	cx, ax	;@65E9B
	jmp	short @@11	;@65E9D
@@7:	mov	es, word ptr ds:[889Ch]	;@65E9F
	mov	al, byte ptr es:[si]	;@65EA3
	mov	ah, 0	;@65EA6
	mov	dx, 13h	;@65EA8
	imul	dx	;@65EAB
	mov	bx, ax	;@65EAD
	mov	ax, word ptr [bx+3FBDh]	;@65EAF
	mov	dx, word ptr [bx+3FBBh]	;@65EB3
	mov	word ptr [bp-2], ax	;@65EB7
	mov	word ptr [bp-4], dx	;@65EBA
	mov	ax, word ptr [bp-4]	;@65EBD
	and	ax, 1	;@65EC0
	or	ax, 0	;@65EC3
	je	@@10	;@65EC6
	mov	ax, word ptr [bp-4]	;@65EC8
	and	ax, 8	;@65ECB
	or	ax, 0	;@65ECE
	je	@@8	;@65ED1
	mov	es, word ptr ds:[88B4h]	;@65ED3
	mov	bx, word ptr es:[si]	;@65ED7
	mov	es, word ptr ds:[888Ah]	;@65EDA
	or	byte ptr es:[bx+0Eh], 34h	;@65EDE
	jmp	short @@10	;@65EE3
@@8:	mov	es, word ptr ds:[889Ch]	;@65EE5
	test	byte ptr es:[si+1], 4	;@65EE9
	je	@@9	;@65EEE
	mov	es, word ptr ds:[88B4h]	;@65EF0
	mov	bx, word ptr es:[si]	;@65EF4
	mov	es, word ptr ds:[888Ah]	;@65EF7
	or	byte ptr es:[bx+0Eh], 20h	;@65EFB
	jmp	short @@10	;@65F00
@@9:	mov	es, word ptr ds:[88B4h]	;@65F02
	mov	bx, word ptr es:[si]	;@65F06
	mov	es, word ptr ds:[888Ah]	;@65F09
	or	byte ptr es:[bx+0Eh], 40h	;@65F0D
@@10:	dec	cx	;@65F12
	add	si, 4	;@65F13
@@11:	or	cx, cx	;@65F16
	jne	@@7	;@65F18
@@12:	mov	es, word ptr ds:[8870h]	;@65F1A
	mov	di, word ptr es:[di+0Ch]	;@65F1E
@@13:	or	di, di	;@65F22
	je	@@14	;@65F24
	jmp	@@5	;@65F26
@@14:	pop	di	;@65F29
	pop	si	;@65F2A
	mov	sp, bp	;@65F2B
	pop	bp	;@65F2D
	retf	2	;@65F2E
O147	ends

G65F31	segment byte public 'CODE'
	db	0B4h, 1, 0A4h, 1, 60h, 1, 50h, 1, 1Fh, 1, 0FBh, 0, 0EBh, 0, 26h	;@65F31
	db	0, 16h, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G65F31	ends

O148	segment para public 'CODE'
	assume	cs:O148
L65F50:	push	bp	;@65F50
	mov	bp, sp	;@65F51
	sub	sp, 1Eh	;@65F53
	push	si	;@65F56
	push	di	;@65F57
	mov	si, word ptr [bp+8]	;@65F58
	cmp	sp, 912Ch	;@65F5B
	jae	@@1	;@65F5F
	mov	ax, 6	;@65F61
	push	ax	;@65F64
	db	9Ah, 0C6h, 0, 20h, 0	; lcall 0x20, 0xc6	;@65F65
	inc	sp	;@65F6A
	inc	sp	;@65F6B
@@1:	xor	ax, ax	;@65F6C
	mov	word ptr [bp-4], ax	;@65F6E
	mov	word ptr [bp-6], ax	;@65F71
	mov	es, word ptr ds:[83A2h]	;@65F74
	cmp	word ptr es:[si+2], 0	;@65F78
	jne	@@2	;@65F7D
	mov	dx, word ptr [bp-4]	;@65F7F
	jmp	@@15	;@65F82
@@2:	mov	es, word ptr ds:[83A2h]	;@65F85
	cmp	word ptr es:[si+2], 13h	;@65F89
	je	@@3	;@65F8E
	cmp	word ptr es:[si+2], 14h	;@65F90
	jne	@@4	;@65F95
@@3:	mov	es, word ptr ds:[83A2h]	;@65F97
	push	word ptr es:[si+8]	;@65F9B
	call	dword ptr ds:[8380h]	;@65F9F
	cmp	ax, 4	;@65FA3
	ja	@@4	;@65FA6
	push	si	;@65FA8
	db	0E8h, 0DFh, 16h	; call NARROW_STRUCT_TO_SCALAR	;@65FA9
	jmp	short @@5	;@65FAC
@@4:	mov	es, word ptr ds:[83A2h]	;@65FAE
	cmp	word ptr es:[si+2], 15h	;@65FB2
	jne	@@5	;@65FB7
	mov	word ptr es:[si+2], 5	;@65FB9
@@5:	mov	es, word ptr ds:[83A2h]	;@65FBF
	cmp	word ptr es:[si], 13h	;@65FC3
	jl	@@9	;@65FC7
	cmp	word ptr es:[si], 1Ch	;@65FC9
	jg	@@9	;@65FCD
	mov	bx, word ptr es:[si+0Ah]	;@65FCF
	cmp	word ptr es:[bx], 4	;@65FD3
	jne	@@8	;@65FD7
	mov	bx, word ptr es:[si+0Ah]	;@65FD9
	push	word ptr es:[bx+0Ah]	;@65FDD
	call	dword ptr ds:[8334h]	;@65FE1
	mov	di, ax	;@65FE5
	cmp	di, 0Ch	;@65FE7
	jb	@@6	;@65FEA
	cmp	di, 0Fh	;@65FEC
	jbe	@@7	;@65FEF
@@6:	cmp	di, -1	;@65FF1
	jne	@@9	;@65FF4
@@7:	push	si	;@65FF6
	call	dword ptr ds:[8348h]	;@65FF7
	mov	si, ax	;@65FFB
	jmp	short @@9	;@65FFD
@@8:	mov	es, word ptr ds:[83A2h]	;@65FFF
	mov	bx, word ptr es:[si+0Ah]	;@66003
	cmp	word ptr es:[bx], 33h	;@66007
	jne	@@9	;@6600B
	push	si	;@6600D
	push	word ptr [bp+6]	;@6600E
	db	9Ah, 2Fh, 0, 88h, 5	; lcall 0x588, 0x2f	;@66011
	jmp	@@15	;@66016
@@9:	mov	es, word ptr ds:[83A2h]	;@66019
	mov	bx, word ptr es:[si]	;@6601D
	sub	bx, 0Bh	;@66020
	cmp	bx, 2Bh	;@66023
	jbe	@@10	;@66026
	jmp	@@11	;@66028
@@10:	shl	bx, 1	;@6602B
	jmp	word ptr cs:[bx+9D7h]	;@6602D
	db	8Eh, 6, 0A2h, 83h, 26h, 83h, 7Ch, 2, 0Ch, 74h, 3, 0E9h, 0A7h, 8	;@66032
	db	26h, 0FFh, 74h, 0Ah, 0FFh, 76h, 6, 0Eh, 0E8h, 5, 0FFh, 0E9h, 0D1h
	db	8, 56h, 9Ah, 34h, 0, 88h, 5, 0E9h, 0C8h, 8, 8Eh, 6, 0A2h, 83h
	db	26h, 0C6h, 44h, 6, 0FFh, 0E9h, 84h, 8, 8Eh, 6, 0A2h, 83h, 26h
	db	0C6h, 44h, 6, 0FFh, 26h, 8Bh, 5Ch, 0Ah, 26h, 83h, '?*t', 3, 0E9h
	db	6Eh, 8, 26h, 8Bh, 7Ch, 0Ah, 89h, 76h, 0F4h, 89h, 76h, 0F2h, 8Eh
	db	6, 0A2h, 83h, 26h, 8Bh, 45h, 0Ah, 89h, 46h, 0F0h, 26h, 8Bh, 45h
	db	0Ch, 8Bh, 0D0h, 8Bh, 46h, 0F2h, 26h, 89h, 45h, 0Ch, 8Bh, 0C2h
	db	26h, 89h, 45h, 0Ah, 89h, 7Eh, 0F2h, 83h, 7Eh, 0F0h, 0, 74h, 0Eh
	db	8Bh, 5Eh, 0F0h, 26h, 83h, '?*u', 5, 8Bh, 7Eh, 0F0h, 0EBh, 0CBh
	db	0FFh, 76h, 0F0h, 0B8h, 1, 0, 50h, 0Eh, 0E8h, 8Dh, 0FEh, 8Bh, 76h
	db	0F2h, 8Eh, 6, 0A2h, 83h, 26h, 0C6h, 44h, 6, 0FFh, 26h, 0FFh, 74h
	db	0Ah, 0B8h, 1, 0, 50h, 0Eh, 0E8h, 75h, 0FEh, 8Eh, 6, 0A2h, 83h
	db	26h, 8Bh, 44h, 0Ch, 89h, 46h, 0EEh, 26h, 8Bh, 44h, 0Ah, 26h, 89h
	db	44h, 0Ch, 8Bh, 46h, 0F0h, 26h, 89h, 44h, 0Ah, 89h, 76h, 0F0h, 8Bh
	db	76h, 0EEh, 3Bh, 76h, 0F4h, 75h, 0C6h, 26h, 0C6h, 44h, 6, 0FFh
	db	26h, 0FFh, 74h, 0Ch, 0B8h, 1, 0, 50h, 0Eh, 0E8h, 3Fh, 0FEh, 0E9h
	db	0Bh, 8, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 7Ch, 0Ah, 26h, 83h, 7Dh, 2
	db	0Eh, 'u1W', 0B8h, 1, 0, 50h, 0Eh, 0E8h, 24h, 0FEh, 89h, 56h, 0F8h
	db	89h, 46h, 0F6h, 89h, 46h, 0F8h, 0B8h, 0Ah, 0, 50h, 33h, 0C0h, 33h
	db	0D2h, 50h, 52h, 9Ah, 20h, 0, 98h, 4, 89h, 46h, 0F6h, 56h, 0FFh
	db	76h, 0F8h, 0FFh, 76h, 0F6h, 0E8h, 8Bh, 1Eh, 0E9h, 0CBh, 7, 8Eh
	db	6, 0A2h, 83h, 26h, 83h, '=2u', 0Eh, 56h, 26h, 0FFh, 75h, 0Ah, 33h
	db	0C0h, 50h, 0E8h, 43h, 16h, 0E9h, 0B3h, 7, 8Eh, 6, 0A2h, 83h, 26h
	db	83h, 3Dh, 8, 'u+&', 8Bh, 5Dh, 0Ah, 26h, 83h, '?2u!&', 8Bh, 5Dh
	db	0Ch, 26h, 83h, 3Fh, 2, 75h, 17h, 56h, 26h, 8Bh, 5Dh, 0Ah, 26h
	db	0FFh, 77h, 0Ah, 26h, 8Bh, 5Dh, 0Ch, 26h, 0FFh, 77h, 0Ah, 0E8h
	db	0Eh, 16h, 0E9h, 7Eh, 7, 57h, 0E8h, 54h, 1Fh, 89h, 56h, 0F8h, 89h
	db	46h, 0F6h, 83h, 7Eh, 0F6h, 0, 75h, 0Fh, 57h, 0B8h, 1, 0, 50h, 0Eh
	db	0E8h, 96h, 0FDh, 89h, 56h, 0F8h, 89h, 46h, 0F6h, 56h, 0FFh, 76h
	db	0F8h, 0FFh, 76h, 0F6h, 0E8h, 12h, 1Eh, 0E9h, 52h, 7, 8Eh, 6, 0A2h
	db	83h, 26h, 8Bh, 7Ch, 0Ah, 26h, 83h, 7Ch, 2, 14h, 74h, 7, 26h, 83h
	db	7Ch, 2, 13h, 75h, 0Ch, 56h, 0FFh, 76h, 6, 90h, 0Eh, 0E8h, 9Eh
	db	13h, 0E9h, 30h, 7, 8Eh, 6, 0A2h, 83h, 26h, 83h, '=3u', 10h, 57h
	db	26h, 0FFh, 74h, 0Ch, 0FFh, 76h, 6, 9Ah, 25h, 0, 88h, 5, 0E9h, 16h
	db	7, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 5Ch, 2, 0F6h, 87h, 0EAh, 9, 2
	db	't.&', 8Bh, 44h, 0Ch, 8Bh, 0D0h, 8Bh, 0DAh, 26h, 83h, '?5t', 3
	db	0E9h, 0BEh, 6, 26h, 8Bh, 47h, 0Ah, 8Bh, 0C8h, 8Bh, 0D9h, 26h, 8Bh
	db	5Fh, 2, 0F6h, 87h, 0EAh, 9, 2, 75h, 3, 0E9h, 0A8h, 6, 26h, 89h
	db	44h, 0Ch, 0E9h, 0A1h, 6, 8Eh, 6, 0A2h, 83h, 26h, 83h, 3Dh, 4, 74h
	db	3, 0E9h, 94h, 6, 26h, 0FFh, 75h, 0Ah, 0FFh, 1Eh, 34h, 83h, 3Dh
	db	0FFh, 0FFh, 74h, 3, 0E9h, 84h, 6, 8Eh, 6, 0A2h, 83h, 26h, 0FFh
	db	74h, 0Ch, 0B8h, 1, 0, 50h, 0Eh, 0E8h, 0DDh, 0FCh, 89h, 56h, 0FCh
	db	89h, 46h, 0FAh, 0B8h, 94h, 0, 50h, 0B0h, 0, 50h, 0FFh, 76h, 0FAh
	db	33h, 0C0h, 50h, 9Ah, 2Ah, 0, 98h, 4, 0B8h, 74h, 0, 50h, 0B0h, 0
	db	50h, 33h, 0C0h, 50h, 50h, 9Ah, 2Ah, 0, 98h, 4, 8Bh, 56h, 0FCh
	db	8Bh, 46h, 0FAh, 0E9h, 7Bh, 6, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 5Ch
	db	0Ah, 26h, 8Bh, 5Fh, 2, 0F6h, 87h, 0EAh, 9, 2, 74h, 6, 81h, 0Eh
	db	0EEh, 88h, 2, 0, 8Eh, 6, 0A2h, 83h, 26h, 0FFh, 74h, 0Ah, 26h, 8Ah
	db	44h, 2, 50h, 0E8h, 95h, 1Bh, 0E9h, 4Fh, 6, 8Eh, 6, 0A2h, 83h, 26h
	db	8Bh, 5Ch, 2, 0F6h, 87h, 0EAh, 9, 2, 74h, 1Ah, 56h, 0FFh, 76h, 6
	db	9Ah, 48h, 0, 0F0h, 4, 89h, 46h, 0FAh, 0C7h, 46h, 0FCh, 0, 0, 8Bh
	db	56h, 0FCh, 8Bh, 46h, 0FAh, 0E9h, 26h, 6, 8Eh, 6, 0A2h, 83h, 26h
	db	8Bh, 5Ch, 0Ah, 26h, 83h, '?3u', 0Ch, 56h, 0FFh, 76h, 6, 9Ah, 20h
	db	0, 88h, 5, 0E9h, 0Ch, 6, 56h, 0E8h, 0BAh, 18h, 0E9h, 5, 6, 8Eh
	db	6, 0A2h, 83h, 26h, 83h, 7Ch, 2, 7, 74h, 0Ah, 26h, 83h, 7Ch, 2
	db	8, 74h, 3, 0E9h, 0B8h, 5, 0B8h, 6, 0, 50h, 33h, 0C0h, 0BAh, 55h
	db	0, 50h, 52h, 9Ah, 20h, 0, 98h, 4, 8Eh, 6, 0A2h, 83h, 26h, 0FFh
	db	74h, 0Ch, 0B8h, 1, 0, 50h, 0Eh, 0E8h, 1, 0FCh, 89h, 56h, 0FCh
	db	89h, 46h, 0FAh, 0B8h, 94h, 0, 50h, 0B0h, 0, 50h, 0FFh, 76h, 0FCh
	db	33h, 0C0h, 50h, 9Ah, 2Ah, 0, 98h, 4, 0B8h, 94h, 0, 50h, 0B0h, 0
	db	50h, 0FFh, 76h, 0FAh, 33h, 0C0h, 50h, 9Ah, 2Ah, 0, 98h, 4, 8Eh
	db	6, 0A2h, 83h, 26h, 0FFh, 74h, 0Ah, 0B8h, 1, 0, 50h, 0Eh, 0E8h
	db	0C7h, 0FBh, 89h, 56h, 0FCh, 89h, 46h, 0FAh, 0B8h, 94h, 0, 50h
	db	0B0h, 0, 50h, 0FFh, 76h, 0FCh, 33h, 0C0h, 50h, 9Ah, 2Ah, 0, 98h
	db	4, 0B8h, 94h, 0, 50h, 0B0h, 0, 50h, 0FFh, 76h, 0FAh, 33h, 0C0h
	db	50h, 9Ah, 2Ah, 0, 98h, 4, 56h, 90h, 0Eh, 0E8h, 0C8h, 13h, 0B8h
	db	0AEh, 0, 50h, 33h, 0C0h, 0BAh, 8, 0, 50h, 52h, 9Ah, 20h, 0, 98h
	db	4, 0B8h, 0C2h, 0, 50h, 33h, 0C0h, 33h, 0D2h, 50h, 52h, 9Ah, 20h
	db	0, 98h, 4, 89h, 46h, 0FAh, 0B8h, 0C3h, 0, 50h, 33h, 0C0h, 33h
	db	0D2h, 50h, 52h, 9Ah, 20h, 0, 98h, 4, 89h, 46h, 0FCh, 8Bh, 56h
	db	0FCh, 8Bh, 46h, 0FAh, 0E9h, 29h, 5, 8Eh, 6, 0A2h, 83h, 26h, 8Bh
	db	5Ch, 2, 0F6h, 87h, 0EAh, 9, 2, 74h, 1Ah, 56h, 0FFh, 76h, 6, 9Ah
	db	48h, 0, 0F0h, 4, 89h, 46h, 0FAh, 0C7h, 46h, 0FCh, 0, 0, 8Bh, 56h
	db	0FCh, 8Bh, 46h, 0FAh, 0E9h, 0, 5, 8Eh, 6, 0A2h, 83h, 26h, 8Bh
	db	5Ch, 0Ah, 26h, 83h, '?3u', 0Ch, 56h, 0FFh, 76h, 6, 9Ah, 20h, 0
	db	88h, 5, 0E9h, 0E6h, 4, 56h, 0E8h, 3, 15h, 0E9h, 0DFh, 4, 8Eh, 6
	db	0A2h, 83h, 26h, 83h, 7Ch, 2, 3, 7Ch, 11h, 26h, 83h, 7Ch, 2, 6
	db	7Fh, 0Ah, 56h, 0FFh, 1Eh, 48h, 83h, 8Bh, 0F0h, 0E9h, 8Bh, 4, 8Eh
	db	6, 0A2h, 83h, 26h, 8Bh, 5Ch, 2, 0F6h, 87h, 0EAh, 9, 2, 74h, 1Ah
	db	26h, 8Bh, 5Ch, 0Ah, 26h, 83h, 3Fh, 7, 7Fh, 6, 83h, 7Eh, 6, 0, 74h
	db	0Ah, 56h, 0FFh, 1Eh, 48h, 83h, 8Bh, 0F0h, 0E9h, 62h, 4, 8Eh, 6
	db	0A2h, 83h, 26h, 83h, 7Ch, 2, 7, 74h, 0Ah, 26h, 83h, 7Ch, 2, 8
	db	74h, 3, 0E9h, 4Dh, 4, 56h, 0FFh, 1Eh, 48h, 83h, 8Bh, 0F0h, 0E9h
	db	43h, 4, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 5Ch, 2, 0F6h, 87h, 0EAh, 9
	db	2, 74h, 1Ah, 26h, 8Bh, 5Ch, 0Ah, 26h, 83h, 3Fh, 7, 7Fh, 6, 83h
	db	7Eh, 6, 0, 74h, 0Ah, 56h, 0FFh, 1Eh, 48h, 83h, 8Bh, 0F0h, 0E9h
	db	1Ah, 4, 0A0h, 32h, 17h, 98h, 0Bh, 0C0h, 74h, 3, 0E9h, 0Fh, 4, 8Eh
	db	6, 0A2h, 83h, 26h, 83h, 7Ch, 2, 10h, 74h, 3, 0E9h, 1, 4, 26h, 8Bh
	db	5Ch, 0Ah, 26h, 0FFh, 77h, 8, 26h, 0FFh, 74h, 0Ah, 0B8h, 1, 0, 50h
	db	0FFh, 1Eh, 74h, 83h, 8Eh, 6, 0A2h, 83h, 26h, 89h, 44h, 0Ah, 0E9h
	db	0E2h, 3, 8Eh, 6, 0A2h, 83h, 26h, 83h, 7Ch, 2, 7, 74h, 0Ah, 26h
	db	83h, 7Ch, 2, 8, 74h, 3, 0E9h, 0CDh, 3, 8Eh, 6, 0A2h, 83h, 26h
	db	8Bh, 5Ch, 0Ch, 26h, 83h, 3Fh, 2, 74h, 3, 0E9h, 0BCh, 3, 8Eh, 6
	db	0A2h, 83h, 26h, 8Bh, 5Ch, 0Ch, 26h, 83h, 7Fh, 0Ch, 0, 7Ch, 0Fh
	db	7Eh, 3, 0E9h, 0A8h, 3, 26h, 83h, 7Fh, 0Ah, 0FFh, 76h, 3, 0E9h
	db	9Eh, 3, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 5Ch, 0Ch, 26h, 8Bh, 47h, 0Ah
	db	89h, 46h, 0F4h, 83h, 7Eh, 0F4h, 10h, 74h, 9, 83h, 7Eh, 0F4h, 1
	db	74h, 3, 0E9h, 80h, 3, 8Eh, 6, 0A2h, 83h, 26h, 0FFh, 74h, 0Ah, 0B8h
	db	1, 0, 50h, 0Eh, 0E8h, 0D9h, 0F9h, 89h, 56h, 0F2h, 89h, 46h, 0F0h
	db	83h, 7Eh, 0F4h, 10h, 75h, 6Eh, 8Eh, 6, 0A2h, 83h, 26h, 83h, 3Ch
	db	0Dh, 75h, 15h, 89h, 46h, 0FCh, 0B8h, 0Ah, 0, 50h, 33h, 0C0h, 33h
	db	0D2h, 50h, 52h, 9Ah, 20h, 0, 98h, 4, 0E9h, 0C5h, 0, 8Eh, 6, 0A2h
	db	83h, 26h, 83h, 7Ch, 2, 8, 75h, 1Bh, 8Bh, 46h, 0F2h, 89h, 46h, 0FAh
	db	0B8h, 0Ah, 0, 50h, 33h, 0C0h, 33h, 0D2h, 50h, 52h, 9Ah, 20h, 0
	db	98h, 4, 89h, 46h, 0FCh, 0E9h, 0A2h, 0, 0B8h, 0ACh, 0, 50h, 0B0h
	db	0, 50h, 0FFh, 76h, 0F2h, 33h, 0C0h, 50h, 9Ah, 2Ah, 0, 98h, 4, 89h
	db	46h, 0FAh, 0B8h, 0C3h, 0, 50h, 33h, 0C0h, 33h, 0D2h, 50h, 52h
	db	9Ah, 20h, 0, 98h, 4, 89h, 46h, 0FCh, 0EBh, 79h, 0B8h, 9, 0, 50h
	db	33h, 0C0h, 50h, 0FFh, 76h, 0F4h, 9Ah, 20h, 0, 98h, 4, 8Bh, 0F8h
	db	8Eh, 6, 0A2h, 83h, 26h, 83h, 3Ch, 0Dh, 75h, 28h, 0B8h, 45h, 0
	db	50h, 0B0h, 0, 50h, 0FFh, 76h, 0F0h, 57h, 9Ah, 2Ah, 0, 98h, 4, 89h
	db	46h, 0FAh, 0B8h, 56h, 0, 50h, 0B0h, 0, 50h, 0FFh, 76h, 0F2h, 57h
	db	9Ah, 2Ah, 0, 98h, 4, 89h, 46h, 0FCh, 0EBh, 36h, 8Eh, 6, 0A2h, 83h
	db	26h, 83h, 7Ch, 2, 8, 75h, 5, 0B8h, 47h, 0, 0EBh, 3, 0B8h, 49h
	db	0, 50h, 0B0h, 0, 50h, 0FFh, 76h, 0F2h, 57h, 9Ah, 2Ah, 0, 98h, 4
	db	89h, 46h, 0FCh, 0B8h, 55h, 0, 50h, 0B0h, 0, 50h, 0FFh, 76h, 0F0h
	db	57h, 9Ah, 2Ah, 0, 98h, 4, 89h, 46h, 0FAh, 8Bh, 56h, 0FCh, 8Bh
	db	46h, 0FAh, 0E9h, 0ACh, 2, 56h, 0FFh, 76h, 6, 9Ah, 20h, 0, 90h
	db	5, 0E9h, 0A0h, 2, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 5Ch, 0Ah, 26h, 8Bh
	db	7, 89h, 46h, 0FEh, 83h, 7Eh, 0FEh, 28h, 74h, 14h, 83h, 7Eh, 0FEh
	db	27h, 74h, 0Eh, 26h, 8Bh, 5Ch, 0Ah, 26h, 83h, 7Fh, 2, 6, 7Fh, 3
	db	0E9h, 40h, 2, 0B8h, 5, 0, 50h, 0FFh, 1Eh, 24h, 83h, 50h, 33h, 0C0h
	db	0BAh, 1, 0, 50h, 52h, 0FFh, 1Eh, 0D0h, 82h, 8Bh, 0F8h, 0B8h, 5
	db	0, 50h, 0FFh, 1Eh, 24h, 83h, 50h, 33h, 0C0h, 33h, 0D2h, 50h, 52h
	db	0FFh, 1Eh, 0D0h, 82h, 89h, 46h, 0F4h, 0B8h, 26h, 0, 50h, 8Eh, 6
	db	0A2h, 83h, 26h, 0FFh, 75h, 8, 57h, 0FFh, 76h, 0F4h, 0FFh, 1Eh
	db	0D4h, 82h, 89h, 46h, 0F4h, 0B8h, 25h, 0, 50h, 8Eh, 6, 0A2h, 83h
	db	26h, 0FFh, 75h, 8, 56h, 0FFh, 76h, 0F4h, 0FFh, 1Eh, 0D4h, 82h
	db	8Bh, 0F0h, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 5Ch, 0Ch, 26h, 8Bh, 47h
	db	0Ah, 89h, 46h, 0EAh, 8Bh, 5Eh, 0EAh, 26h, 8Ah, 47h, 2, 88h, 46h
	db	0E9h, 26h, 8Bh, 5Ch, 0Ch, 26h, 8Bh, 47h, 0Ch, 89h, 46h, 0E6h, 8Bh
	db	3Eh, 13h, 89h, 9Ah, 39h, 0, 90h, 4, 89h, 46h, 0E4h, 9Ah, 39h, 0
	db	90h, 4, 89h, 46h, 0E2h, 0B8h, 6, 0, 50h, 33h, 0C0h, 0BAh, 55h
	db	10h, 50h, 52h, 9Ah, 20h, 0, 98h, 4, 8Eh, 6, 70h, 88h, 0A1h, 15h
	db	89h, '&+E', 4, 26h, 89h, 45h, 6, 33h, 0C0h, 50h, 8Eh, 6, 0A2h
	db	83h, 26h, 0FFh, 74h, 0Ah, 0FFh, 76h, 0E2h, 'PPPP', 9Ah, 48h, 0
	db	90h, 4, 89h, 46h, 0F4h, 57h, 0FFh, 76h, 0F4h, 9Ah, 4Dh, 0, 90h
	db	4, 9Ah, 61h, 0, 90h, 4, 89h, 46h, 0F4h, 0A3h, 13h, 89h, 80h, 7Eh
	db	0E9h, 0Ch, 74h, 43h, 0FFh, 76h, 0EAh, 0B8h, 1, 0, 50h, 0Eh, 0E8h
	db	0BAh, 0F7h, 89h, 56h, 0F2h, 89h, 46h, 0F0h, 0B8h, 2, 0, 50h, 0B0h
	db	0, 50h, 0FFh, 76h, 0F0h, 33h, 0C0h, 50h, 9Ah, 2Ah, 0, 98h, 4, 89h
	db	46h, 0F0h, 83h, 7Eh, 0F2h, 0, 74h, 21h, 0B8h, 2, 0, 50h, 0B0h
	db	0, 50h, 0FFh, 76h, 0F2h, 33h, 0C0h, 50h, 9Ah, 2Ah, 0, 98h, 4, 89h
	db	46h, 0F2h, 0EBh, 0Ah, 0FFh, 76h, 0EAh, 33h, 0C0h, 50h, 0Eh, 0E8h
	db	78h, 0F7h, 8Bh, 1Eh, 13h, 89h, 8Eh, 6, 70h, 88h, 0A1h, 15h, 89h
	db	'&+G', 4, 26h, 89h, 47h, 6, 57h, 0FFh, 76h, 0F4h, 9Ah, 4Dh, 0
	db	90h, 4, 57h, 0FFh, 76h, 0E4h, 33h, 0C0h, 'PPPP', 9Ah, 34h, 0, 90h
	db	4, 50h, 9Ah, 4Dh, 0, 90h, 4, 57h, 0FFh, 76h, 0E2h, 9Ah, 4Dh, 0
	db	90h, 4, 9Ah, 61h, 0, 90h, 4, 89h, 46h, 0F4h, 0A3h, 13h, 89h, 80h
	db	7Eh, 0E9h, 0Ch, 74h, 43h, 0FFh, 76h, 0E6h, 0B8h, 1, 0, 50h, 0Eh
	db	0E8h, 22h, 0F7h, 89h, 56h, 0EEh, 89h, 46h, 0ECh, 0B8h, 2, 0, 50h
	db	0B0h, 0, 50h, 0FFh, 76h, 0ECh, 0FFh, 76h, 0F0h, 9Ah, 2Ah, 0, 98h
	db	4, 89h, 46h, 0ECh, 83h, 7Eh, 0EEh, 0, 74h, 21h, 0B8h, 2, 0, 50h
	db	0B0h, 0, 50h, 0FFh, 76h, 0EEh, 0FFh, 76h, 0F2h, 9Ah, 2Ah, 0, 98h
	db	4, 89h, 46h, 0EEh, 0EBh, 0Ah, 0FFh, 76h, 0E6h, 33h, 0C0h, 50h
	db	0Eh, 0E8h, 0E0h, 0F6h, 8Bh, 1Eh, 13h, 89h, 8Eh, 6, 70h, 88h, 0A1h
	db	15h, 89h, '&+G', 4, 26h, 89h, 47h, 6, 57h, 0FFh, 76h, 0F4h, 9Ah
	db	4Dh, 0, 90h, 4, 57h, 0FFh, 76h, 0E4h, 9Ah, 4Dh, 0, 90h, 4, 9Ah
	db	61h, 0, 90h, 4, 89h, 46h, 0F4h, 0A3h, 13h, 89h, 57h, 0FFh, 76h
	db	0F4h, 9Ah, 4Dh, 0, 90h, 4, 80h, 7Eh, 0E9h, 0Ch, 74h, 30h, 0B8h
	db	3, 0, 50h, 0B0h, 0, 50h, 0FFh, 76h, 0F0h, 0FFh, 76h, 0ECh, 9Ah
	db	2Ah, 0, 98h, 4, 89h, 46h, 0FAh, 83h, 7Eh, 0F2h, 0, 74h, 15h, 0B8h
	db	3, 0, 50h, 0B0h, 0, 50h, 0FFh, 76h, 0F2h, 0FFh, 76h, 0EEh, 9Ah
	db	2Ah, 0, 98h, 4, 89h, 46h, 0FCh, 8Bh, 56h, 0FCh, 8Bh, 46h, 0FAh
	db	0EBh, 38h
@@11:	mov	es, word ptr ds:[83A2h]	;@668E7
	cmp	word ptr es:[si], 0Bh	;@668EB
	je	@@12	;@668EF
	cmp	word ptr es:[si], 0Ch	;@668F1
	jne	@@14	;@668F5
@@12:	mov	es, word ptr ds:[83A2h]	;@668F7
	cmp	word ptr es:[si+2], 7	;@668FB
	je	@@13	;@66900
	cmp	word ptr es:[si+2], 8	;@66902
	jne	@@14	;@66907
@@13:	mov	ax, 6	;@66909
	push	ax	;@6690C
	xor	ax, ax	;@6690D
	mov	dx, 55h	;@6690F
	push	ax	;@66912
	push	dx	;@66913
	db	9Ah, 20h, 0, 98h, 4	; lcall 0x498, 0x20	;@66914
@@14:	push	si	;@66919
	db	9Ah, 0Bh, 0, 38h, 0	; lcall 0x38, 0xb	;@6691A
@@15:	pop	di	;@6691F
	pop	si	;@66920
	mov	sp, bp	;@66921
	pop	bp	;@66923
	retf	4	;@66924
	db	0CAh, 3, 0CAh, 3, 0B5h, 5, 0B5h, 5, 97h, 9, 97h, 9, 97h, 9, 7Dh	;@66927
	db	2, 54h, 5, 54h, 5, 0Ch, 5, 0F0h, 4, 0F0h, 4, 0Ch, 5, 0Ch, 5, 97h
	db	9, 97h, 9, 97h, 9, 57h, 7, 57h, 7, 57h, 7, 57h, 7, 57h, 7, 57h
	db	7, 80h, 3, 0A6h, 4, 0B0h, 7, 97h, 9, 57h, 7, 57h, 7, 7, 1, 13h
	db	1, 97h, 9, 97h, 9, 97h, 9, 97h, 9, 97h, 9, 2Fh, 7, 0C4h, 1, 54h
	db	3, 0FEh, 0, 97h, 9, 0E2h, 0, 23h, 7
	push	bp	;@6697F
	mov	bp, sp	;@66980
	sub	sp, 4	;@66982
	push	si	;@66985
	mov	si, word ptr [bp+6]	;@66986
	push	si	;@66989
	db	9Ah, 3Eh, 0, 90h, 4	; lcall 0x490, 0x3e	;@6698A
	push	ax	;@6698F
	mov	ax, 1	;@66990
	push	ax	;@66993
	push	cs	;@66994
	call	L65F50	;@66995
	mov	word ptr [bp-2], dx	;@66998
	mov	word ptr [bp-4], ax	;@6699B
	mov	es, word ptr ds:[83A2h]	;@6699E
	mov	bx, word ptr es:[si+2]	;@669A2
	sub	bx, 7	;@669A6
	cmp	bx, 9	;@669A9
	ja	@@16	;@669AC
	shl	bx, 1	;@669AE
	jmp	word ptr cs:[bx+0A92h]	;@669B0
@@16:	mov	ax, 0B5h	;@669B5
	jmp	short @@17	;@669B8
	db	0B8h, 0B5h, 0, 50h, 0B0h, 0, 50h, 0FFh, 76h, 0FCh, 0FFh, 76h, 0FEh	;@669BA
	db	0EBh, 0Dh, 0B8h, 0B4h, 0
@@17:	push	ax	;@669CC
	mov	al, 0	;@669CD
	push	ax	;@669CF
	push	word ptr [bp-4]	;@669D0
	xor	ax, ax	;@669D3
	push	ax	;@669D5
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@669D6
	pop	si	;@669DB
	mov	sp, bp	;@669DC
	pop	bp	;@669DE
	retf	2	;@669DF
	db	6Ah, 0Ah, 6Ah, 0Ah, 79h, 0Ah, 79h, 0Ah, 79h, 0Ah, 65h, 0Ah, 65h	;@669E2
	db	0Ah, 65h, 0Ah, 6Ah, 0Ah, 6Ah, 0Ah
L669F6:	push	bp	;@669F6
	mov	bp, sp	;@669F7
	sub	sp, 0Eh	;@669F9
	push	si	;@669FC
	push	di	;@669FD
	mov	si, word ptr [bp+6]	;@669FE
	push	si	;@66A01
	db	9Ah, 3Eh, 0, 90h, 4	; lcall 0x490, 0x3e	;@66A02
	mov	si, ax	;@66A07
	mov	es, word ptr ds:[83A2h]	;@66A09
	mov	bx, word ptr es:[si+2]	;@66A0D
	dec	bx	;@66A11
	cmp	bx, 0Fh	;@66A12
	jbe	@@1	;@66A15
	jmp	@@2	;@66A17
@@1:	shl	bx, 1	;@66A1A
	jmp	word ptr cs:[bx+0C8Ch]	;@66A1C
	db	56h, 0B8h, 1, 0, 50h, 0Eh, 0E8h, 26h, 0F5h, 89h, 56h, 0FCh, 89h	;@66A21
	db	46h, 0FAh, 0B8h, 4Dh, 0, 50h, 0B0h, 0, 50h, 0FFh, 76h, 0FAh, 0FFh
	db	76h, 0FCh, 9Ah, 2Ah, 0, 98h, 4, 0E9h, 8Fh, 1, 8Eh, 6, 0A2h, 83h
	db	26h, 8Bh, 4, 89h, 46h, 0F2h, 83h, 7Eh, 0F2h, 0Fh, 'u[&', 8Bh, 44h
	db	0Ch, 89h, 46h, 0FEh, 26h, 8Bh, 7Ch, 0Ah, 26h, 80h, 7Ch, 6, 0, 7Eh
	db	14h, 0FFh, 76h, 0FEh, 0B8h, 1, 0, 50h, 0Eh, 0E8h, 0DEh, 0F4h, 89h
	db	56h, 0FCh, 89h, 46h, 0FAh, 57h, 0EBh, 12h, 57h, 0B8h, 1, 0, 50h
	db	0Eh, 0E8h, 0CCh, 0F4h, 89h, 56h, 0FCh, 89h, 46h, 0FAh, 0FFh, 76h
	db	0FEh, 0B8h, 1, 0, 50h, 0Eh, 0E8h, 0BBh, 0F4h, 89h, 56h, 0F8h, 89h
	db	46h, 0F6h, 0B8h, 86h, 0, 50h, 0B0h, 0, 50h, 0FFh, 76h, 0FAh, 0FFh
	db	76h, 0F6h, 9Ah, 2Ah, 0, 98h, 4, 0E9h, 24h, 1, 56h, 0E8h, 0E8h
	db	6, 0Bh, 0C0h, 'u6V', 0B8h, 1, 0, 50h, 0Eh, 0E8h, 8Fh, 0F4h, 89h
	db	56h, 0FCh, 89h, 46h, 0FAh, 0B8h, 0Ah, 0, 50h, 33h, 0C0h, 33h, 0D2h
	db	50h, 52h, 9Ah, 20h, 0, 98h, 4, 89h, 46h, 0F4h, 0B8h, 81h, 0, 50h
	db	0B0h, 0, 50h, 0FFh, 76h, 0FAh, 0FFh, 76h, 0F4h, 9Ah, 2Ah, 0, 98h
	db	4, 0E9h, 0E6h, 0, 56h, 0B8h, 1, 0, 50h, 0Eh, 0E8h, 59h, 0F4h, 0E9h
	db	0DAh, 0, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 4, 89h, 46h, 0F2h, 83h, 7Eh
	db	0F2h, 0Fh, 'uZ&', 8Bh, 44h, 0Ch, 89h, 46h, 0FEh, 26h, 8Bh, 7Ch
	db	0Ah, 26h, 80h, 7Ch, 6, 0, 7Eh, 14h, 0FFh, 76h, 0FEh, 0B8h, 1, 0
	db	50h, 0Eh, 0E8h, 29h, 0F4h, 89h, 56h, 0FCh, 89h, 46h, 0FAh, 57h
	db	0EBh, 12h, 57h, 0B8h, 1, 0, 50h, 0Eh, 0E8h, 17h, 0F4h, 89h, 56h
	db	0FCh, 89h, 46h, 0FAh, 0FFh, 76h, 0FEh, 0B8h, 1, 0, 50h, 0Eh, 0E8h
	db	6, 0F4h, 89h, 56h, 0F8h, 89h, 46h, 0F6h, 0B8h, 85h, 0, 50h, 0B0h
	db	0, 50h, 0FFh, 76h, 0FAh, 0FFh, 76h, 0F6h, 9Ah, 2Ah, 0, 98h, 4
	db	0EBh, 70h, 56h, 0E8h, 34h, 6, 0Bh, 0C0h, 'u5V', 0B8h, 1, 0, 50h
	db	0Eh, 0E8h, 0DBh, 0F3h, 89h, 56h, 0FCh, 89h, 46h, 0FAh, 0B8h, 9
	db	0, 50h, 33h, 0C0h, 33h, 0D2h, 50h, 52h, 9Ah, 20h, 0, 98h, 4, 89h
	db	46h, 0F4h, 0B8h, 80h, 0, 50h, 0B0h, 0, 50h, 0FFh, 76h, 0FAh, 0FFh
	db	76h, 0F4h, 9Ah, 2Ah, 0, 98h, 4, 0EBh, 33h, 56h, 0B8h, 1, 0, 50h
	db	0Eh, 0E8h, 0A6h, 0F3h, 0EBh, 28h, 56h, 0B8h, 1, 0, 50h, 0Eh, 0E8h
	db	9Bh, 0F3h, 89h, 56h, 0FCh, 89h, 46h, 0FAh, 0FFh, 76h, 0FAh, 0B8h
	db	8Ah, 0, 50h, 0B0h, 0, 50h, 33h, 0C0h, 50h, 50h, 9Ah, 2Ah, 0, 98h
	db	4, 50h, 9Ah, 7Ah, 0, 0F0h, 4
@@2:	pop	di	;@66BD4
	pop	si	;@66BD5
	mov	sp, bp	;@66BD6
	pop	bp	;@66BD8
	retf	2	;@66BD9
	db	0AAh, 0Bh, 0AAh, 0Bh, 0F5h, 0Ah, 0F5h, 0Ah, 0F5h, 0Ah, 0F5h, 0Ah	;@66BDC
	db	0D1h, 0Ah, 0D1h, 0Ah, 5Ch, 0Ch, 5Ch, 0Ch, 5Ch, 0Ch, 84h, 0Ch, 0F5h
	db	0Ah, 0F5h, 0Ah, 0D1h, 0Ah, 0D1h, 0Ah
	push	bp	;@66BFC
	mov	bp, sp	;@66BFD
	mov	bx, word ptr [bp+6]	;@66BFF
	dec	bx	;@66C02
	cmp	bx, 3	;@66C03
	ja	@@3	;@66C06
	shl	bx, 1	;@66C08
	jmp	word ptr cs:[bx+0CD5h]	;@66C0A
	db	0B0h, 0Eh, 0EBh, 0Eh, 0B0h, 0Dh, 0EBh, 0Ah, 0B0h, 0Ch, 0EBh, 6	;@66C0F
	db	0B0h, 0Fh, 0EBh, 2
@@3:	mov	al, 0FFh	;@66C1F
	pop	bp	;@66C21
	retf	2	;@66C22
	db	0C7h, 0Ch, 0BFh, 0Ch, 0CBh, 0Ch, 0C3h, 0Ch	;@66C25
	push	bp	;@66C2D
	mov	bp, sp	;@66C2E
	sub	sp, 16h	;@66C30
	push	si	;@66C33
	push	di	;@66C34
	push	word ptr [bp+8]	;@66C35
	db	9Ah, 3Eh, 0, 90h, 4	; lcall 0x490, 0x3e	;@66C38
	mov	word ptr [bp+8], ax	;@66C3D
	mov	es, word ptr ds:[83A2h]	;@66C40
	mov	bx, word ptr [bp+8]	;@66C44
	mov	ax, word ptr es:[bx]	;@66C47
	mov	word ptr [bp-10h], ax	;@66C4A
	mov	si, word ptr es:[bx+0Ah]	;@66C4D
	mov	di, word ptr es:[bx+0Ch]	;@66C51
	push	di	;@66C55
	call	IS_IMMEDIATE_OPERAND	;@66C56
	or	ax, ax	;@66C59
	jne	@@5	;@66C5B
	push	si	;@66C5D
	call	IS_IMMEDIATE_OPERAND	;@66C5E
	or	ax, ax	;@66C61
	jne	@@4	;@66C63
	mov	bx, word ptr [bp+8]	;@66C65
	mov	es, word ptr ds:[83A2h]	;@66C68
	cmp	byte ptr es:[bx+6], 0	;@66C6C
	jle	@@5	;@66C71
	cmp	word ptr es:[si], 4	;@66C73
	je	@@5	;@66C77
@@4:	mov	word ptr [bp-16h], si	;@66C79
	mov	si, di	;@66C7C
	mov	di, word ptr [bp-16h]	;@66C7E
	push	word ptr [bp-10h]	;@66C81
	db	9Ah, 2Ah, 0, 90h, 4	; lcall 0x490, 0x2a	;@66C84
	mov	word ptr [bp-10h], ax	;@66C89
	mov	bx, word ptr [bp+8]	;@66C8C
	mov	es, word ptr ds:[83A2h]	;@66C8F
	mov	al, byte ptr es:[bx+6]	;@66C93
	neg	al	;@66C97
	mov	byte ptr es:[bx+6], al	;@66C99
@@5:	mov	ax, word ptr [bp-10h]	;@66C9D
	mov	word ptr [bp-12h], ax	;@66CA0
	mov	es, word ptr ds:[83A2h]	;@66CA3
	mov	ax, word ptr es:[si+2]	;@66CA7
	mov	word ptr [bp-14h], ax	;@66CAB
	push	word ptr [bp-10h]	;@66CAE
	push	word ptr [bp-14h]	;@66CB1
	call	COMPARE_OP_TO_JUMP	;@66CB4
	mov	word ptr [bp-10h], ax	;@66CB7
	mov	ax, word ptr ds:[8913h]	;@66CBA
	mov	word ptr [bp-0Ah], ax	;@66CBD
	mov	es, word ptr ds:[83A2h]	;@66CC0
	mov	bx, word ptr es:[si+2]	;@66CC4
	dec	bx	;@66CC8
	cmp	bx, 0Fh	;@66CC9
	jbe	@@6	;@66CCC
	jmp	@@7	;@66CCE
@@6:	shl	bx, 1	;@66CD1
	jmp	word ptr cs:[bx+112Ch]	;@66CD3
	db	8Eh, 6, 0A2h, 83h, 26h, 83h, 3Dh, 2, 75h, 22h, 83h, 7Eh, 0F0h	;@66CD8
	db	0Ah, 74h, 6, 83h, 7Eh, 0F0h, 0Bh, 75h, 16h, 8Eh, 6, 0A2h, 83h
	db	26h, 8Bh, 45h, 0Ah, 26h, 0Bh, 45h, 0Ch, 75h, 8, 56h, 0Eh, 0E8h
	db	0F5h, 0FCh, 0E9h, 43h, 3, 8Bh, 5Eh, 8, 8Eh, 6, 0A2h, 83h, 26h
	db	80h, 7Fh, 6, 0, '} V', 0B8h, 1, 0, 50h, 0Eh, 0E8h, 35h, 0F2h, 89h
	db	56h, 0FEh, 89h, 46h, 0FCh, 57h, 0B8h, 1, 0, 50h, 0Eh, 0E8h, 26h
	db	0F2h, 89h, 56h, 0FAh, 89h, 46h, 0F8h, 0EBh, 1Eh, 57h, 0B8h, 1
	db	0, 50h, 0Eh, 0E8h, 15h, 0F2h, 89h, 56h, 0FAh, 89h, 46h, 0F8h, 56h
	db	0B8h, 1, 0, 50h, 0Eh, 0E8h, 6, 0F2h, 89h, 56h, 0FEh, 89h, 46h
	db	0FCh, 9Ah, 39h, 0, 90h, 4, 89h, 46h, 0F2h, 0B8h, 81h, 0, 50h, 0B0h
	db	0, 50h, 0FFh, 76h, 0FEh, 0FFh, 76h, 0FAh, 9Ah, 2Ah, 0, 98h, 4
	db	8Bh, 1Eh, 13h, 89h, 8Eh, 6, 70h, 88h, 26h, 81h, 4Fh, 1Ch, 8, 0
	db	8Bh, 5Eh, 0EEh, 83h, 0EBh, 1Dh, 83h, 0FBh, 5, 76h, 3, 0E9h, 90h
	db	0, 0D1h, 0E3h, 2Eh, 0FFh, 0A7h, 20h, 11h, 0FFh, 76h, 0F0h, 0FFh
	db	76h, 6, 0E8h, 6, 3, 9Ah, 61h, 0, 90h, 4, 89h, 46h, 0F4h, 0A3h
	db	13h, 89h, 0B8h, 0Bh, 0, 0EBh, 5Eh, 0B8h, 0Bh, 0, 50h, 0FFh, 76h
	db	0F2h, 0E8h, 0ECh, 2, 0EBh, 64h, 0FFh, 76h, 0F0h, 0FFh, 76h, 6
	db	0E8h, 0E1h, 2, 0EBh, 59h, 0B8h, 20h, 0, 50h, 0FFh, 76h, 0ECh, 0E8h
	db	0D8h, 4, 50h, 0FFh, 76h, 6, 0E8h, 0CEh, 2, 9Ah, 61h, 0, 90h, 4
	db	89h, 46h, 0F4h, 0A3h, 13h, 89h, 0B8h, 1Fh, 0, 0EBh, 1Fh, 0B8h
	db	1Fh, 0, 50h, 0FFh, 76h, 0ECh, 0E8h, 0B7h, 4, 50h, 0FFh, 76h, 6
	db	0E8h, 0ADh, 2, 9Ah, 61h, 0, 90h, 4, 89h, 46h, 0F4h, 0A3h, 13h
	db	89h, 0B8h, 20h, 0, 50h, 0FFh, 76h, 0ECh, 0E8h, 9Bh, 4, 50h, 0FFh
	db	76h, 0F2h, 0E8h, 91h, 2, 0FFh, 76h, 0F6h, 0FFh, 76h, 0F4h, 9Ah
	db	4Dh, 0, 90h, 4, 9Ah, 61h, 0, 90h, 4, 89h, 46h, 0F4h, 0A3h, 13h
	db	89h, 0B8h, 81h, 0, 50h, 0B0h, 0, 50h, 0FFh, 76h, 0FCh, 0FFh, 76h
	db	0F8h, 9Ah, 2Ah, 0, 98h, 4, 0FFh, 76h, 0EEh, 0B8h, 6, 0, 50h, 0E8h
	db	62h, 4, 50h, 0FFh, 76h, 6, 0E8h, 58h, 2, 0FFh, 76h, 0F4h, 0FFh
	db	76h, 0F2h, 9Ah, 4Dh, 0, 90h, 4, 0FFh, 76h, 0F6h, 0FFh, 76h, 0F4h
	db	9Ah, 4Dh, 0, 90h, 4, 0E9h, 0Bh, 2, 8Eh, 6, 0A2h, 83h, 26h, 83h
	db	3Dh, 2, 'u:&', 8Bh, 45h, 0Ah, 26h, 0Bh, 45h, 0Ch, 'u0&', 83h, 3Ch
	db	0Fh, 'u"&', 8Bh, 5Ch, 0Ah, 26h, 83h, 3Fh, 4, 75h, 18h, 26h, 8Bh
	db	5Ch, 0Ah, 26h, 83h, 7Fh, 0Ch, 0FFh, 75h, 0Dh, 0FFh, 76h, 0F0h
	db	56h, 0E8h, 36h, 2, 89h, 46h, 0F0h, 0E9h, 0AEh, 1, 56h, 0Eh, 0E8h
	db	58h, 0FBh, 0E9h, 0A6h, 1, 8Bh, 5Eh, 8, 8Eh, 6, 0A2h, 83h, 26h
	db	80h, 7Fh, 6, 0, '} V', 0B8h, 1, 0, 50h, 0Eh, 0E8h, 98h, 0F0h, 89h
	db	56h, 0FEh, 89h, 46h, 0FCh, 57h, 0B8h, 1, 0, 50h, 0Eh, 0E8h, 89h
	db	0F0h, 89h, 56h, 0FAh, 89h, 46h, 0F8h, 0EBh, 1Eh, 57h, 0B8h, 1
	db	0, 50h, 0Eh, 0E8h, 78h, 0F0h, 89h, 56h, 0FAh, 89h, 46h, 0F8h, 56h
	db	0B8h, 1, 0, 50h, 0Eh, 0E8h, 69h, 0F0h, 89h, 56h, 0FEh, 89h, 46h
	db	0FCh, 0B8h, 81h, 0, 50h, 0B0h, 0, 50h, 0FFh, 76h, 0FCh, 0FFh, 76h
	db	0F8h, 9Ah, 2Ah, 0, 98h, 4, 0E9h, 45h, 1, 8Eh, 6, 0A2h, 83h, 26h
	db	83h, 3Dh, 2, 75h, 12h, 26h, 8Bh, 45h, 0Ah, 26h, 0Bh, 45h, 0Ch
	db	75h, 8, 56h, 0Eh, 0E8h, 0DBh, 0FAh, 0E9h, 29h, 1, 8Bh, 5Eh, 8
	db	8Eh, 6, 0A2h, 83h, 26h, 80h, 7Fh, 6, 0, '} V', 0B8h, 1, 0, 50h
	db	0Eh, 0E8h, 1Bh, 0F0h, 89h, 56h, 0FEh, 89h, 46h, 0FCh, 57h, 0B8h
	db	1, 0, 50h, 0Eh, 0E8h, 0Ch, 0F0h, 89h, 56h, 0FAh, 89h, 46h, 0F8h
	db	0EBh, 1Eh, 57h, 0B8h, 1, 0, 50h, 0Eh, 0E8h, 0FBh, 0EFh, 89h, 56h
	db	0FAh, 89h, 46h, 0F8h, 56h, 0B8h, 1, 0, 50h, 0Eh, 0E8h, 0ECh, 0EFh
	db	89h, 56h, 0FEh, 89h, 46h, 0FCh, 0B8h, 80h, 0, 50h, 0B0h, 0, 50h
	db	0FFh, 76h, 0FCh, 0FFh, 76h, 0F8h, 9Ah, 2Ah, 0, 98h, 4, 0E9h, 0C8h
	db	0, 56h, 0B8h, 1, 0, 50h, 0Eh, 0E8h, 0C8h, 0EFh, 50h, 57h, 0B8h
	db	1, 0, 50h, 0Eh, 0E8h, 0BEh, 0EFh, 50h, 9Ah, 7Ah, 0, 0F0h, 4, 0E9h
	db	0ACh, 0, 8Eh, 6, 0A2h, 83h, 26h, 8Ah, 44h, 6, 98h, 99h, 33h, 0C2h
	db	2Bh, 0C2h, 50h, 26h, 8Ah, 45h, 6, 98h, 99h, 33h, 0C2h, 2Bh, 0C2h
	db	5Ah, 3Bh, 0D0h, '~?V', 0B8h, 1, 0, 50h, 0Eh, 0E8h, 8Eh, 0EFh, 89h
	db	56h, 0FEh, 89h, 46h, 0FCh, 57h, 0B8h, 1, 0, 50h, 0Eh, 0E8h, 7Fh
	db	0EFh, 89h, 56h, 0FAh, 89h, 46h, 0F8h, 0B8h, 0B5h, 0, 50h, 0B0h
	db	0, 50h, 0FFh, 76h, 0FCh, 0FFh, 76h, 0FEh, 9Ah, 2Ah, 0, 98h, 4
	db	0B8h, 0B6h, 0, 50h, 0B0h, 0, 50h, 0FFh, 76h, 0F8h, 0FFh, 76h, 0FAh
	db	0EBh, 3Dh, 57h, 0B8h, 1, 0, 50h, 0Eh, 0E8h, 4Fh, 0EFh, 89h, 56h
	db	0FAh, 89h, 46h, 0F8h, 56h, 0B8h, 1, 0, 50h, 0Eh, 0E8h, 40h, 0EFh
	db	89h, 56h, 0FEh, 89h, 46h, 0FCh, 0B8h, 0B6h, 0, 50h, 0B0h, 0, 50h
	db	0FFh, 76h, 0F8h, 0FFh, 76h, 0FAh, 9Ah, 2Ah, 0, 98h, 4, 0B8h, 0B5h
	db	0, 50h, 0B0h, 0, 50h, 0FFh, 76h, 0FCh, 0FFh, 76h, 0FEh, 9Ah, 2Ah
	db	0, 98h, 4, 0B8h, 0E2h, 52h, 50h, 0B8h, 55h, 0, 50h, 90h, 0Eh, 0E8h
	db	0C7h, 6
@@7:	mov	bx, word ptr ds:[8913h]	;@67047
	mov	es, word ptr ds:[8870h]	;@6704B
	mov	ax, word ptr ds:[8915h]	;@6704F
	sub	ax, word ptr es:[bx+4]	;@67052
	mov	word ptr es:[bx+6], ax	;@67056
	mov	ax, word ptr [bp-10h]	;@6705A
	mov	word ptr es:[bx+8], ax	;@6705D
	mov	ax, word ptr [bp+6]	;@67061
	mov	word ptr es:[bx+10h], ax	;@67064
	pop	di	;@67068
	pop	si	;@67069
	mov	sp, bp	;@6706A
	pop	bp	;@6706C
	retf	4	;@6706D
	db	56h, 0Eh, 62h, 0Eh, 3Dh, 0Eh, 3Dh, 0Eh, 8Eh, 0Eh, 6Dh, 0Eh, 0B2h	;@67070
	db	0Fh, 0B2h, 0Fh, 0Dh, 0Fh, 0Dh, 0Fh, 0Dh, 0Fh, 0Dh, 0Fh, 88h, 0Dh
	db	88h, 0Dh, 2Fh, 10h, 2Fh, 10h, 2Fh, 10h, 0F7h, 10h, 0Dh, 0Fh, 0Dh
	db	0Fh, 88h, 0Dh, 4Bh, 10h
SET_BLOCK_JUMP:	inc	bp	;@6709C
	push	bp	;@6709D
	mov	bp, sp	;@6709E
	mov	bx, word ptr ds:[8913h]	;@670A0
	mov	es, word ptr ds:[8870h]	;@670A4
	mov	ax, word ptr ds:[8915h]	;@670A8
	sub	ax, word ptr es:[bx+4]	;@670AB
	mov	word ptr es:[bx+6], ax	;@670AF
	mov	ax, word ptr [bp+6]	;@670B3
	mov	word ptr es:[bx+8], ax	;@670B6
	mov	ax, word ptr [bp+4]	;@670BA
	mov	word ptr es:[bx+10h], ax	;@670BD
	mov	ax, word ptr ds:[8913h]	;@670C1
	pop	bp	;@670C4
	dec	bp	;@670C5
	ret	4	;@670C6
FLAGS_BIT_TEST_JUMP_KIND:	inc	bp	;@670C9
	push	bp	;@670CA
	mov	bp, sp	;@670CB
	sub	sp, 4	;@670CD
	push	si	;@670D0
	push	di	;@670D1
	mov	si, word ptr [bp+6]	;@670D2
	mov	di, word ptr [bp+4]	;@670D5
	cmp	si, 0Ah	;@670D8
	je	@@1	;@670DB
	cmp	si, 0Bh	;@670DD
	je	@@1	;@670E0
	jmp	@@4	;@670E2
@@1:	mov	es, word ptr ds:[83A2h]	;@670E5
	mov	ax, word ptr es:[di+0Ch]	;@670E9
	mov	word ptr [bp-2], ax	;@670ED
	mov	bx, word ptr [bp-2]	;@670F0
	cmp	word ptr es:[bx], 2	;@670F3
	je	@@2	;@670F7
	jmp	short @@4	;@670F9
@@2:	mov	bx, word ptr [bp-2]	;@670FB
	mov	es, word ptr ds:[83A2h]	;@670FE
	push	word ptr es:[bx+0Ch]	;@67102
	push	word ptr es:[bx+0Ah]	;@67106
	db	9Ah, 20h, 0, 10h, 4	; lcall 0x410, 0x20	;@6710A
	mov	word ptr [bp-4], ax	;@6710F
	cmp	word ptr [bp-4], 0	;@67112
	jge	@@3	;@67116
	jmp	short @@4	;@67118
@@3:	mov	bx, word ptr [bp-4]	;@6711A
	cmp	bx, 0Bh	;@6711D
	ja	@@4	;@67120
	shl	bx, 1	;@67122
	jmp	word ptr cs:[bx+1234h]	;@67124
	db	83h, 0FEh, 0Ah, 75h, 5, 0B8h, 0Dh, 0, 0EBh, 3, 0B8h, 0Ch, 0, 0EBh	;@67129
	db	43h, 83h, 0FEh, 0Ah, 75h, 5, 0B8h, 13h, 0, 0EBh, 3, 0B8h, 12h
	db	0, 0EBh, 34h, 83h, 0FEh, 0Ah, 75h, 5, 0B8h, 0Bh, 0, 0EBh, 3, 0B8h
	db	0Ah, 0, 0EBh, 25h, 83h, 0FEh, 0Ah, 75h, 5, 0B8h, 11h, 0, 0EBh
	db	3, 0B8h, 10h, 0, 0EBh, 16h, 83h, 0FEh, 0Ah, 75h, 5, 0B8h, 0Fh
	db	0, 0EBh, 3, 0B8h, 0Eh, 0, 0EBh, 7
@@4:	push	di	;@67174
	push	cs	;@67175
	call	L669F6	;@67176
	mov	ax, si	;@67179
	pop	di	;@6717B
	pop	si	;@6717C
	mov	sp, bp	;@6717D
	pop	bp	;@6717F
	dec	bp	;@67180
	ret	4	;@67181
	db	0D9h, 11h, 24h, 12h, 0E8h, 11h, 24h, 12h, 24h, 12h, 24h, 12h, 0F7h	;@67184
	db	11h, 6, 12h, 24h, 12h, 24h, 12h, 24h, 12h, 15h, 12h
RESULT_SETS_FLAGS:	inc	bp	;@6719C
	push	bp	;@6719D
	mov	bp, sp	;@6719E
	push	si	;@671A0
	mov	si, word ptr [bp+4]	;@671A1
	mov	es, word ptr ds:[83A2h]	;@671A4
	mov	bx, word ptr es:[si+2]	;@671A8
	test	byte ptr [bx+9EAh], 20h	;@671AC
	je	@@1	;@671B1
	jmp	short @@2	;@671B3
@@1:	mov	es, word ptr ds:[83A2h]	;@671B5
	mov	bx, word ptr es:[si]	;@671B9
	sub	bx, 8	;@671BC
	cmp	bx, 14h	;@671BF
	ja	@@2	;@671C2
	shl	bx, 1	;@671C4
	jmp	word ptr cs:[bx+12D7h]	;@671C6
	db	8Eh, 6, 0A2h, 83h, 26h, 8Bh, 5Ch, 0Ch, 26h, 83h, 3Fh, 2, 75h, 17h	;@671CB
	db	26h, 8Bh, 5Ch, 0Ch, 26h, 83h, 7Fh, 0Ch, 0, 75h, 0Ch, 26h, 83h
	db	7Fh, 0Ah, 1, 75h, 5, 0B8h, 4, 0, 0EBh, 31h, 0B8h, 2, 0, 0EBh, 2Ch
	db	8Eh, 6, 0A2h, 83h, 26h, 8Bh, 5Ch, 0Ch, 26h, 83h, 3Fh, 2, 75h, 17h
	db	26h, 8Bh, 5Ch, 0Ch, 26h, 83h, 7Fh, 0Ch, 0, 75h, 0Ch, 26h, 83h
	db	7Fh, 0Ah, 1, 75h, 5, 0B8h, 3, 0, 0EBh, 7, 0B8h, 1, 0, 0EBh, 2
@@2:	xor	ax, ax	;@6721F
	pop	si	;@67221
	pop	bp	;@67222
	dec	bp	;@67223
	ret	2	;@67224
	db	7Bh, 12h, 7Bh, 12h, 0CFh, 12h, 0CFh, 12h, 0CFh, 12h, 0CFh, 12h	;@67227
	db	0CFh, 12h, 0CFh, 12h, 0A0h, 12h, 0A0h, 12h, 0CFh, 12h, 0A5h, 12h
	db	0A5h, 12h, 0CFh, 12h, 0CFh, 12h, 0CFh, 12h, 0CFh, 12h, 0CFh, 12h
	db	0CAh, 12h, 0CAh, 12h, 0CAh, 12h
IS_IMMEDIATE_OPERAND:	inc	bp	;@67251
	push	bp	;@67252
	mov	bp, sp	;@67253
	push	si	;@67255
	mov	si, word ptr [bp+4]	;@67256
	jmp	short @@2	;@67259
@@1:	mov	es, word ptr ds:[83A2h]	;@6725B
	mov	si, word ptr es:[si+0Ah]	;@6725F
@@2:	mov	es, word ptr ds:[83A2h]	;@67263
	cmp	word ptr es:[si], 35h	;@67267
	je	@@1	;@6726B
	cmp	word ptr es:[si], 2	;@6726D
	jne	@@3	;@67271
	mov	ax, 1	;@67273
	jmp	short @@6	;@67276
@@3:	mov	es, word ptr ds:[83A2h]	;@67278
	cmp	word ptr es:[si], 32h	;@6727C
	je	@@4	;@67280
	jmp	short @@5	;@67282
@@4:	mov	es, word ptr ds:[83A2h]	;@67284
	mov	bx, word ptr es:[si+0Ah]	;@67288
	cmp	word ptr es:[bx], 1	;@6728C
	jne	@@5	;@67290
	mov	ax, 3	;@67292
	jmp	short @@6	;@67295
@@5:	xor	ax, ax	;@67297
@@6:	pop	si	;@67299
	pop	bp	;@6729A
	dec	bp	;@6729B
	ret	2	;@6729C
COMPARE_OP_TO_JUMP:	inc	bp	;@6729F
	push	bp	;@672A0
	mov	bp, sp	;@672A1
	push	si	;@672A3
	mov	si, word ptr [bp+6]	;@672A4
	mov	ax, word ptr [bp+4]	;@672A7
	cmp	ax, 5	;@672AA
	je	@@2	;@672AD
	jg	@@1	;@672AF
	cmp	ax, 1	;@672B1
	je	@@2	;@672B4
	cmp	ax, 3	;@672B6
	je	@@2	;@672B9
	jmp	short @@3	;@672BB
@@1:	cmp	ax, 7	;@672BD
	je	@@2	;@672C0
	cmp	ax, 15h	;@672C2
	je	@@2	;@672C5
	jmp	short @@3	;@672C7
@@2:	mov	al, byte ptr [si+5288h]	;@672C9
	jmp	short @@4	;@672CD
@@3:	mov	al, byte ptr [si+5282h]	;@672CF
@@4:	cbw	;@672D3
	pop	si	;@672D4
	pop	bp	;@672D5
	dec	bp	;@672D6
	ret	4	;@672D7
	push	bp	;@672DA
	mov	bp, sp	;@672DB
	sub	sp, 0Eh	;@672DD
	push	si	;@672E0
	push	di	;@672E1
	push	word ptr ds:[88F2h]	;@672E2
	db	9Ah, 61h, 0, 88h, 4	; lcall 0x488, 0x61	;@672E6
	mov	word ptr [bp-2], ax	;@672EB
	mov	bx, word ptr [bp-2]	;@672EE
	mov	es, word ptr ds:[8AB0h]	;@672F1
	push	word ptr ds:[7A62h]	;@672F5
	push	word ptr es:[bx+11h]	;@672F9
	push	ds	;@672FD
	mov	ax, 52E8h	;@672FE
	push	ax	;@67301
	db	9Ah, 9, 0, 10h, 1	; lcall 0x110, 9	;@67302
	or	ax, ax	;@67307
	db	75h, 6	; jne @@5	;@67309
	db	81h, 0Eh, 0C8h, 8Ah, 8, 0	; or word ptr ds:[8AC8h], 8	;@6730B
@@5:	db	80h, 3Eh, 96h, 17h, 0	; cmp byte ptr ds:[1796h], 0	;@67311
	je	@@6	;@67316
	jmp	@@16	;@67318
@@6:	cmp	byte ptr ds:[171Fh], 0	;@6731B
	jne	@@7	;@67320
	jmp	@@16	;@67322
@@7:	cmp	byte ptr ds:[890Eh], 4	;@67325
	jne	@@8	;@6732A
	jmp	@@16	;@6732C
@@8:	db	9Ah, 39h, 0, 90h, 4	; lcall 0x490, 0x39	;@6732F
	mov	word ptr [bp-0Eh], ax	;@67334
	cmp	word ptr ds:[8902h], 0C8h	;@67337
	jbe	@@9	;@6733D
	db	9Ah, 39h, 0, 90h, 4	; lcall 0x490, 0x39	;@6733F
	mov	word ptr [bp-4], ax	;@67344
	db	9Ah, 61h, 0, 90h, 4	; lcall 0x490, 0x61	;@67347
	mov	word ptr [bp-6], ax	;@6734C
	mov	word ptr ds:[8913h], ax	;@6734F
	mov	ax, 8	;@67352
	push	ax	;@67355
	mov	al, 0	;@67356
	push	ax	;@67358
	mov	ax, 0Ah	;@67359
	push	ax	;@6735C
	xor	ax, ax	;@6735D
	push	ax	;@6735F
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@67360
	mov	si, ax	;@67365
	mov	ax, 8	;@67367
	push	ax	;@6736A
	mov	al, 0	;@6736B
	push	ax	;@6736D
	mov	ax, 0Bh	;@6736E
	push	ax	;@67371
	xor	ax, ax	;@67372
	push	ax	;@67374
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@67375
	mov	word ptr [bp-8], ax	;@6737A
	mov	ax, 81h	;@6737D
	push	ax	;@67380
	mov	al, 0	;@67381
	push	ax	;@67383
	push	si	;@67384
	push	word ptr [bp-8]	;@67385
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@67388
	mov	ax, 5	;@6738D
	push	ax	;@67390
	push	word ptr [bp-4]	;@67391
	call	SET_BLOCK_JUMP	;@67394
	push	word ptr ds:[8911h]	;@67397
	push	word ptr [bp-6]	;@6739B
	mov	ax, 1	;@6739E
	push	ax	;@673A1
	db	9Ah, 43h, 0, 90h, 4	; lcall 0x490, 0x43	;@673A2
@@9:	db	9Ah, 61h, 0, 90h, 4	; lcall 0x490, 0x61	;@673A7
	mov	word ptr [bp-6], ax	;@673AC
	mov	word ptr ds:[8913h], ax	;@673AF
	cmp	byte ptr ds:[170Fh], 5	;@673B2
	je	@@13	;@673B7
	cmp	byte ptr ds:[170Fh], 4	;@673B9
	je	@@10	;@673BE
	cmp	byte ptr ds:[170Fh], 3	;@673C0
	je	@@10	;@673C5
	cmp	byte ptr ds:[1733h], 0	;@673C7
	je	@@11	;@673CC
@@10:	mov	word ptr [bp-0Ah], 5	;@673CE
	mov	ax, 52EEh	;@673D3
	jmp	short @@12	;@673D6
@@11:	mov	word ptr [bp-0Ah], 4	;@673D8
	mov	ax, 52F6h	;@673DD
@@12:	push	ax	;@673E0
	xor	ax, ax	;@673E1
	push	ax	;@673E3
	call	dword ptr ds:[8368h]	;@673E4
	mov	word ptr [bp-0Ch], ax	;@673E8
	mov	ax, 10h	;@673EB
	push	ax	;@673EE
	push	word ptr [bp-0Ch]	;@673EF
	xor	ax, ax	;@673F2
	push	ax	;@673F4
	mov	al, 0	;@673F5
	push	ax	;@673F7
	db	9Ah, 34h, 0, 98h, 4	; lcall 0x498, 0x34	;@673F8
	mov	si, ax	;@673FD
	jmp	short @@14	;@673FF
@@13:	mov	ax, 52EEh	;@67401
	push	ax	;@67404
	xor	ax, ax	;@67405
	push	ax	;@67407
	call	dword ptr ds:[8368h]	;@67408
	mov	word ptr [bp-0Ch], ax	;@6740C
	mov	ax, 0Dh	;@6740F
	push	ax	;@67412
	push	word ptr [bp-0Ch]	;@67413
	xor	ax, ax	;@67416
	push	ax	;@67418
	mov	al, 10h	;@67419
	push	ax	;@6741B
	db	9Ah, 34h, 0, 98h, 4	; lcall 0x498, 0x34	;@6741C
	mov	si, ax	;@67421
	mov	ax, 0Ch	;@67423
	push	ax	;@67426
	push	word ptr [bp-0Ch]	;@67427
	xor	ax, ax	;@6742A
	push	ax	;@6742C
	mov	al, 10h	;@6742D
	push	ax	;@6742F
	db	9Ah, 34h, 0, 98h, 4	; lcall 0x498, 0x34	;@67430
	mov	word ptr [bp-8], ax	;@67435
	mov	ax, 16h	;@67438
	push	ax	;@6743B
	mov	al, 0	;@6743C
	push	ax	;@6743E
	push	si	;@6743F
	push	word ptr [bp-8]	;@67440
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@67443
	mov	si, ax	;@67448
	mov	word ptr [bp-0Ah], 5	;@6744A
@@14:	mov	ax, 8	;@6744F
	push	ax	;@67452
	mov	al, 0	;@67453
	push	ax	;@67455
	mov	ax, 0Bh	;@67456
	push	ax	;@67459
	xor	ax, ax	;@6745A
	push	ax	;@6745C
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@6745D
	mov	word ptr [bp-8], ax	;@67462
	mov	ax, 81h	;@67465
	push	ax	;@67468
	mov	al, 0	;@67469
	push	ax	;@6746B
	push	si	;@6746C
	push	word ptr [bp-8]	;@6746D
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@67470
	push	word ptr [bp-0Ah]	;@67475
	push	word ptr [bp-0Eh]	;@67478
	call	SET_BLOCK_JUMP	;@6747B
	push	word ptr ds:[8911h]	;@6747E
	push	word ptr [bp-6]	;@67482
	mov	ax, 1	;@67485
	push	ax	;@67488
	db	9Ah, 43h, 0, 90h, 4	; lcall 0x490, 0x43	;@67489
	cmp	word ptr ds:[8902h], 0C8h	;@6748E
	jbe	@@15	;@67494
	push	word ptr ds:[8911h]	;@67496
	push	word ptr [bp-4]	;@6749A
	mov	ax, 1	;@6749D
	push	ax	;@674A0
	db	9Ah, 43h, 0, 90h, 4	; lcall 0x490, 0x43	;@674A1
@@15:	db	9Ah, 61h, 0, 90h, 4	; lcall 0x490, 0x61	;@674A6
	mov	di, ax	;@674AB
	mov	ax, 52FFh	;@674AD
	push	ax	;@674B0
	xor	ax, ax	;@674B1
	push	ax	;@674B3
	nop	;@674B4
	push	cs	;@674B5
	call	L6770E	;@674B6
	mov	es, word ptr ds:[8870h]	;@674B9
	mov	ax, word ptr ds:[8915h]	;@674BD
	sub	ax, word ptr es:[di+4]	;@674C0
	mov	word ptr es:[di+6], ax	;@674C4
	push	word ptr ds:[8911h]	;@674C8
	push	di	;@674CC
	mov	ax, 1	;@674CD
	push	ax	;@674D0
	db	9Ah, 43h, 0, 90h, 4	; lcall 0x490, 0x43	;@674D1
	push	word ptr ds:[8911h]	;@674D6
	push	word ptr [bp-0Eh]	;@674DA
	mov	ax, 1	;@674DD
	push	ax	;@674E0
	db	9Ah, 43h, 0, 90h, 4	; lcall 0x490, 0x43	;@674E1
@@16:	pop	di	;@674E6
	pop	si	;@674E7
	mov	sp, bp	;@674E8
	pop	bp	;@674EA
	retf	;@674EB
	push	bp	;@674EC
	mov	bp, sp	;@674ED
	sub	sp, 4	;@674EF
	push	si	;@674F2
	push	di	;@674F3
	mov	di, word ptr [bp+6]	;@674F4
	mov	es, word ptr ds:[83A2h]	;@674F7
	push	word ptr es:[di+8]	;@674FB
	call	dword ptr ds:[8380h]	;@674FF
	mov	si, ax	;@67503
	cmp	si, 4	;@67505
	je	@@17	;@67508
	cmp	si, 2	;@6750A
	je	@@17	;@6750D
	cmp	si, 1	;@6750F
	jne	@@18	;@67512
@@17:	push	di	;@67514
	call	NARROW_STRUCT_TO_SCALAR	;@67515
	mov	ax, 1	;@67518
	jmp	short @@20	;@6751B
@@18:	push	di	;@6751D
	mov	ax, 1	;@6751E
	push	ax	;@67521
	push	cs	;@67522
	call	L65F50	;@67523
	mov	word ptr [bp-2], dx	;@67526
	mov	word ptr [bp-4], ax	;@67529
	mov	ax, 0B5h	;@6752C
	push	ax	;@6752F
	mov	al, 0	;@67530
	push	ax	;@67532
	push	word ptr [bp-4]	;@67533
	push	word ptr [bp-2]	;@67536
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@67539
	test	si, 1	;@6753E
	je	@@19	;@67542
	inc	si	;@67544
@@19:	mov	ax, 0B6h	;@67545
	push	ax	;@67548
	mov	al, 0	;@67549
	push	ax	;@6754B
	xor	ax, ax	;@6754C
	push	ax	;@6754E
	mov	ax, 0Ah	;@6754F
	push	ax	;@67552
	xor	ax, ax	;@67553
	push	ax	;@67555
	push	si	;@67556
	db	9Ah, 20h, 0, 98h, 4	; lcall 0x498, 0x20	;@67557
	push	ax	;@6755C
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@6755D
	mov	ax, 5309h	;@67562
	push	ax	;@67565
	mov	ax, 1050h	;@67566
	push	ax	;@67569
	nop	;@6756A
	push	cs	;@6756B
	call	L6770E	;@6756C
	mov	ax, 0AEh	;@6756F
	push	ax	;@67572
	mov	ax, si	;@67573
	neg	ax	;@67575
	xor	dx, dx	;@67577
	push	dx	;@67579
	push	ax	;@6757A
	db	9Ah, 20h, 0, 98h, 4	; lcall 0x498, 0x20	;@6757B
	xor	ax, ax	;@67580
@@20:	pop	di	;@67582
	pop	si	;@67583
	mov	sp, bp	;@67584
	pop	bp	;@67586
	retf	2	;@67587
	push	bp	;@6758A
	mov	bp, sp	;@6758B
	sub	sp, 0Ch	;@6758D
	push	si	;@67590
	push	di	;@67591
	mov	di, word ptr [bp+8]	;@67592
	mov	es, word ptr ds:[83A2h]	;@67595
	mov	si, word ptr es:[di+0Ah]	;@67599
	mov	ax, word ptr es:[di+0Ch]	;@6759D
	mov	word ptr [bp-2], ax	;@675A1
	push	word ptr es:[si+8]	;@675A4
	call	dword ptr ds:[8380h]	;@675A8
	mov	word ptr [bp-4], ax	;@675AC
	mov	ax, 6	;@675AF
	push	ax	;@675B2
	xor	ax, ax	;@675B3
	mov	dx, 1055h	;@675B5
	push	ax	;@675B8
	push	dx	;@675B9
	db	9Ah, 20h, 0, 98h, 4	; lcall 0x498, 0x20	;@675BA
	push	si	;@675BF
	mov	ax, 1	;@675C0
	push	ax	;@675C3
	push	cs	;@675C4
	call	L65F50	;@675C5
	mov	word ptr [bp-6], dx	;@675C8
	mov	word ptr [bp-8], ax	;@675CB
	mov	ax, 94h	;@675CE
	push	ax	;@675D1
	mov	al, 0	;@675D2
	push	ax	;@675D4
	push	word ptr [bp-6]	;@675D5
	xor	ax, ax	;@675D8
	push	ax	;@675DA
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@675DB
	mov	ax, 94h	;@675E0
	push	ax	;@675E3
	mov	al, 0	;@675E4
	push	ax	;@675E6
	push	word ptr [bp-8]	;@675E7
	xor	ax, ax	;@675EA
	push	ax	;@675EC
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@675ED
	push	word ptr [bp-2]	;@675F2
	mov	ax, 1	;@675F5
	push	ax	;@675F8
	push	cs	;@675F9
	call	L65F50	;@675FA
	mov	word ptr [bp-0Ah], dx	;@675FD
	mov	word ptr [bp-0Ch], ax	;@67600
	mov	ax, 94h	;@67603
	push	ax	;@67606
	mov	al, 0	;@67607
	push	ax	;@67609
	push	word ptr [bp-0Ah]	;@6760A
	xor	ax, ax	;@6760D
	push	ax	;@6760F
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@67610
	mov	ax, 94h	;@67615
	push	ax	;@67618
	mov	al, 0	;@67619
	push	ax	;@6761B
	push	word ptr [bp-0Ch]	;@6761C
	xor	ax, ax	;@6761F
	push	ax	;@67621
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@67622
	mov	ax, 0B6h	;@67627
	push	ax	;@6762A
	mov	al, 0	;@6762B
	push	ax	;@6762D
	xor	ax, ax	;@6762E
	push	ax	;@67630
	mov	ax, 0Ah	;@67631
	push	ax	;@67634
	xor	ax, ax	;@67635
	push	ax	;@67637
	push	word ptr [bp-4]	;@67638
	db	9Ah, 20h, 0, 98h, 4	; lcall 0x498, 0x20	;@6763B
	push	ax	;@67640
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@67641
	mov	ax, 5310h	;@67646
	push	ax	;@67649
	mov	ax, 1040h	;@6764A
	push	ax	;@6764D
	nop	;@6764E
	push	cs	;@6764F
	call	L6770E	;@67650
	mov	ax, 0AEh	;@67653
	push	ax	;@67656
	xor	ax, ax	;@67657
	mov	dx, 8	;@67659
	push	ax	;@6765C
	push	dx	;@6765D
	db	9Ah, 20h, 0, 98h, 4	; lcall 0x498, 0x20	;@6765E
	cmp	word ptr [bp+6], 0	;@67663
	je	@@21	;@67667
	push	si	;@67669
	push	word ptr [bp+6]	;@6766A
	push	cs	;@6766D
	call	L65F50	;@6766E
	jmp	short @@22	;@67671
@@21:	mov	word ptr [bp-6], 0	;@67673
	mov	word ptr [bp-8], 0	;@67678
	mov	dx, word ptr [bp-6]	;@6767D
	mov	ax, word ptr [bp-8]	;@67680
@@22:	pop	di	;@67683
	pop	si	;@67684
	mov	sp, bp	;@67685
	pop	bp	;@67687
	retf	4	;@67688
NARROW_STRUCT_TO_SCALAR:	inc	bp	;@6768B
	push	bp	;@6768C
	mov	bp, sp	;@6768D
	dec	sp	;@6768F
	dec	sp	;@67690
	push	si	;@67691
	push	di	;@67692
	mov	si, word ptr [bp+4]	;@67693
	mov	es, word ptr ds:[83A2h]	;@67696
	push	word ptr es:[si+8]	;@6769A
	call	dword ptr ds:[8380h]	;@6769E
	mov	di, ax	;@676A2
	cmp	di, 1	;@676A4
	jne	@@1	;@676A7
	mov	byte ptr [bp-1], 2	;@676A9
	jmp	short @@3	;@676AD
@@1:	cmp	di, 2	;@676AF
	jne	@@2	;@676B2
	mov	byte ptr [bp-1], 6	;@676B4
	jmp	short @@3	;@676B8
@@2:	cmp	di, 4	;@676BA
	jne	@@5	;@676BD
	mov	byte ptr [bp-1], 8	;@676BF
@@3:	mov	al, byte ptr [bp-1]	;@676C3
	mov	ah, 0	;@676C6
	push	ax	;@676C8
	call	dword ptr ds:[8324h]	;@676C9
	mov	es, word ptr ds:[83A2h]	;@676CD
	mov	word ptr es:[si+8], ax	;@676D1
	mov	al, byte ptr [bp-1]	;@676D5
	mov	ah, 0	;@676D8
	mov	word ptr es:[si+2], ax	;@676DA
	cmp	word ptr es:[si], 34h	;@676DE
	jne	@@4	;@676E2
	mov	word ptr es:[si], 12h	;@676E4
@@4:	mov	es, word ptr ds:[83A2h]	;@676E9
	cmp	word ptr es:[si], 12h	;@676ED
	jne	@@5	;@676F1
	push	word ptr es:[si+0Ah]	;@676F3
	call	NARROW_STRUCT_TO_SCALAR	;@676F7
	mov	es, word ptr ds:[83A2h]	;@676FA
	push	word ptr es:[si+0Ch]	;@676FE
	call	NARROW_STRUCT_TO_SCALAR	;@67702
@@5:	pop	di	;@67705
	pop	si	;@67706
	mov	sp, bp	;@67707
	pop	bp	;@67709
	dec	bp	;@6770A
	ret	2	;@6770B
L6770E:	push	bp	;@6770E
	mov	bp, sp	;@6770F
	sub	sp, 20h	;@67711
	push	si	;@67714
	push	di	;@67715
	mov	si, word ptr [bp+6]	;@67716
	cmp	byte ptr ds:[170Fh], 0	;@67719
	je	@@1	;@6771E
	test	word ptr ds:[8AC8h], 8	;@67720
	je	@@2	;@67726
@@1:	push	ss	;@67728
	lea	ax, [bp-20h]	;@67729
	push	ax	;@6772C
	push	ds	;@6772D
	mov	ax, 5317h	;@6772E
	jmp	short @@3	;@67731
@@2:	push	ss	;@67733
	lea	ax, [bp-20h]	;@67734
	push	ax	;@67737
	push	ds	;@67738
	mov	ax, 531Ah	;@67739
@@3:	push	ax	;@6773C
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@6773D
	push	ss	;@67742
	lea	ax, [bp-20h]	;@67743
	push	ax	;@67746
	push	ds	;@67747
	push	word ptr [bp+8]	;@67748
	db	9Ah, 8, 0, 70h, 1	; lcall 0x170, 8	;@6774B
	lea	ax, [bp-20h]	;@67750
	push	ax	;@67753
	mov	ax, 1	;@67754
	push	ax	;@67757
	call	dword ptr ds:[8368h]	;@67758
	mov	di, ax	;@6775C
	test	word ptr ds:[8AC8h], 8	;@6775E
	je	@@4	;@67764
	mov	ax, 77h	;@67766
	jmp	short @@5	;@67769
@@4:	mov	ax, 78h	;@6776B
@@5:	push	ax	;@6776E
	push	di	;@6776F
	push	si	;@67770
	mov	al, 10h	;@67771
	push	ax	;@67773
	db	9Ah, 34h, 0, 98h, 4	; lcall 0x498, 0x34	;@67774
	pop	di	;@67779
	pop	si	;@6777A
	mov	sp, bp	;@6777B
	pop	bp	;@6777D
	retf	4	;@6777E
	push	bp	;@67781
	mov	bp, sp	;@67782
	push	si	;@67784
	mov	si, word ptr [bp+6]	;@67785
	mov	es, word ptr ds:[83A2h]	;@67788
	mov	bx, word ptr es:[si]	;@6778C
	shl	bx, 1	;@6778F
	shl	bx, 1	;@67791
	mov	ax, word ptr es:[si+2]	;@67793
	shl	ax, 1	;@67797
	add	bx, ax	;@67799
	push	word ptr [bx+5255h]	;@6779B
	mov	ax, 55h	;@6779F
	push	ax	;@677A2
	push	cs	;@677A3
	call	L6770E	;@677A4
	pop	si	;@677A7
	pop	bp	;@677A8
	retf	2	;@677A9
GENERATE_DEREF_OF_ADDRESS:	inc	bp	;@677AC
	push	bp	;@677AD
	mov	bp, sp	;@677AE
	sub	sp, 6	;@677B0
	push	si	;@677B3
	push	di	;@677B4
	mov	di, word ptr [bp+8]	;@677B5
	mov	si, word ptr [bp+4]	;@677B8
	mov	bx, word ptr [bp+6]	;@677BB
	mov	es, word ptr ds:[83A2h]	;@677BE
	push	word ptr es:[bx+8]	;@677C2
	call	dword ptr ds:[8380h]	;@677C6
	mov	word ptr [bp-2], ax	;@677CA
	push	word ptr [bp+6]	;@677CD
	mov	ax, 1	;@677D0
	push	ax	;@677D3
	push	cs	;@677D4
	call	L65F50	;@677D5
	mov	word ptr [bp-4], dx	;@677D8
	mov	word ptr [bp-6], ax	;@677DB
	cmp	word ptr [bp-2], 3	;@677DE
	je	@@1	;@677E2
	cmp	word ptr [bp-2], 4	;@677E4
	jbe	@@3	;@677E8
@@1:	or	si, si	;@677EA
	je	@@2	;@677EC
	mov	ax, 1Fh	;@677EE
	push	ax	;@677F1
	mov	al, 0	;@677F2
	push	ax	;@677F4
	push	word ptr [bp-6]	;@677F5
	mov	ax, 0Ah	;@677F8
	push	ax	;@677FB
	xor	ax, ax	;@677FC
	push	ax	;@677FE
	push	si	;@677FF
	db	9Ah, 20h, 0, 98h, 4	; lcall 0x498, 0x20	;@67800
	push	ax	;@67805
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@67806
	mov	word ptr [bp-6], ax	;@6780B
@@2:	push	di	;@6780E
	push	word ptr [bp-4]	;@6780F
	push	word ptr [bp-6]	;@67812
	call	GENERATE_INDIRECT_LOAD	;@67815
	jmp	@@6	;@67818
@@3:	mov	es, word ptr ds:[83A2h]	;@6781B
	mov	bx, word ptr es:[di+2]	;@6781F
	dec	bx	;@67823
	cmp	bx, 0Dh	;@67824
	jbe	@@4	;@67827
	jmp	@@5	;@67829
@@4:	shl	bx, 1	;@6782C
	jmp	word ptr cs:[bx+19D4h]	;@6782E
	db	8Bh, 0C6h, 3Dh, 1, 0, 74h, 7, 3Dh, 2, 0, 74h, 78h, 0EBh, 7Eh, 0B8h	;@67833
	db	9Bh, 0, 50h, 0B0h, 2, 50h, 0B8h, 8, 0, 50h, 0B0h, 0, 50h, 33h
	db	0C0h, 50h, 50h, 9Ah, 2Ah, 0, 98h, 4, 50h, 0B8h, 8, 0, 50h, 0B0h
	db	0, 50h, 0B8h, 1, 0, 50h, 33h, 0C0h, 50h, 9Ah, 2Ah, 0, 98h, 4, 50h
	db	9Ah, 2Ah, 0, 98h, 4, 0B8h, 9Bh, 0, 50h, 0B0h, 2, 50h, 0B8h, 8
	db	0, 50h, 0B0h, 0, 50h, 0B8h, 1, 0, 50h, 33h, 0C0h, 50h, 9Ah, 2Ah
	db	0, 98h, 4, 50h, 0B8h, 8, 0, 50h, 0B0h, 0, 50h, 0B8h, 2, 0, 50h
	db	33h, 0C0h, 50h, 9Ah, 2Ah, 0, 98h, 4, 50h, 9Ah, 2Ah, 0, 98h, 4
	db	0B8h, 0C2h, 0, 50h, 33h, 0C0h, 33h, 0D2h, 50h, 52h, 9Ah, 20h, 0
	db	98h, 4, 0EBh, 3, 8Bh, 46h, 0FCh, 89h, 46h, 0FAh, 0EBh, 49h, 0EBh
	db	47h, 8Bh, 0DEh, 83h, 0FBh, 3, 77h, 40h, 0D1h, 0E3h, 2Eh, 0FFh
	db	0A7h, 0CCh, 19h, 0B8h, 7, 0, 50h, 0B0h, 0, 50h, 33h, 0C0h, 0EBh
	db	22h, 0B8h, 7, 0, 50h, 0B0h, 0, 50h, 0B8h, 1, 0, 0EBh, 16h, 0B8h
	db	7, 0, 50h, 0B0h, 0, 50h, 0B8h, 2, 0, 0EBh, 0Ah, 0B8h, 7, 0, 50h
	db	0B0h, 0, 50h, 0B8h, 3, 0, 50h, 33h, 0C0h, 50h, 9Ah, 2Ah, 0, 98h
	db	4, 89h, 46h, 0FAh, 0C7h, 46h, 0FCh, 0, 0
@@5:	mov	dx, word ptr [bp-4]	;@6790D
	mov	ax, word ptr [bp-6]	;@67910
@@6:	pop	di	;@67913
	pop	si	;@67914
	mov	sp, bp	;@67915
	pop	bp	;@67917
	dec	bp	;@67918
	ret	6	;@67919
	db	7Fh, 19h, 8Ah, 19h, 96h, 19h, 0A2h, 19h, 71h, 19h, 71h, 19h, 0E3h	;@6791C
	db	18h, 0E3h, 18h, 0E3h, 18h, 0E3h, 18h, 0BDh, 19h, 0BDh, 19h, 0BDh
	db	19h, 0BDh, 19h, 0BDh, 19h, 0BDh, 19h, 0E3h, 18h, 0E3h, 18h
GENERATE_POST_DECREMENT:	inc	bp	;@67940
	push	bp	;@67941
	mov	bp, sp	;@67942
	sub	sp, 10h	;@67944
	push	si	;@67947
	push	di	;@67948
	mov	si, word ptr [bp+4]	;@67949
	mov	es, word ptr ds:[83A2h]	;@6794C
	push	word ptr es:[si+0Ah]	;@67950
	mov	ax, 1	;@67954
	push	ax	;@67957
	push	cs	;@67958
	call	L65F50	;@67959
	mov	word ptr [bp-6], dx	;@6795C
	mov	word ptr [bp-8], ax	;@6795F
	mov	es, word ptr ds:[83A2h]	;@67962
	push	word ptr es:[si+0Ch]	;@67966
	mov	ax, 1	;@6796A
	push	ax	;@6796D
	push	cs	;@6796E
	call	L65F50	;@6796F
	mov	word ptr [bp-0Ah], dx	;@67972
	mov	word ptr [bp-0Ch], ax	;@67975
	mov	es, word ptr ds:[83A2h]	;@67978
	mov	bx, word ptr es:[si+2]	;@6797C
	dec	bx	;@67980
	cmp	bx, 0Fh	;@67981
	ja	@@1	;@67984
	shl	bx, 1	;@67986
	jmp	word ptr cs:[bx+1C61h]	;@67988
@@1:	mov	ax, 1	;@6798D
	push	ax	;@67990
	db	9Ah, 0C6h, 0, 20h, 0	; lcall 0x20, 0xc6	;@67991
	inc	sp	;@67996
	inc	sp	;@67997
	mov	word ptr [bp-2], 0	;@67998
	mov	es, word ptr ds:[83A2h]	;@6799D
	mov	bx, word ptr es:[si+2]	;@679A1
	mov	al, byte ptr [bx+5056h]	;@679A5
	mov	ah, 0	;@679A9
	add	ax, 97h	;@679AB
	push	ax	;@679AE
	mov	al, 0	;@679AF
	push	ax	;@679B1
	push	word ptr [bp-8]	;@679B2
	xor	ax, ax	;@679B5
	push	ax	;@679B7
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@679B8
	mov	word ptr [bp-4], ax	;@679BD
	push	si	;@679C0
	db	9Ah, 25h, 0, 80h, 5	; lcall 0x580, 0x25	;@679C1
	push	ax	;@679C6
	mov	al, 2	;@679C7
	push	ax	;@679C9
	push	word ptr [bp-8]	;@679CA
	push	word ptr [bp-0Ch]	;@679CD
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@679D0
	jmp	@@2	;@679D5
	db	0B8h, 98h, 0, 50h, 0B0h, 0, 50h, 0FFh, 76h, 0F8h, 33h, 0C0h, 50h	;@679D8
	db	9Ah, 2Ah, 0, 98h, 4, 89h, 46h, 0FCh, 0B8h, 99h, 0, 50h, 0B0h, 0
	db	50h, 0FFh, 76h, 0FAh, 33h, 0C0h, 50h, 9Ah, 2Ah, 0, 98h, 4, 89h
	db	46h, 0FEh, 0B8h, 26h, 0, 50h, 0B0h, 12h, 50h, 0FFh, 76h, 0F8h
	db	0FFh, 76h, 0F4h, 9Ah, 2Ah, 0, 98h, 4, 0B8h, 30h, 0, 50h, 0B0h
	db	22h, 50h, 0FFh, 76h, 0FAh, 0FFh, 76h, 0F6h, 9Ah, 2Ah, 0, 98h, 4
	db	0E9h, 79h, 1, 8Bh, 46h, 0FAh, 89h, 46h, 0FEh, 0B8h, 98h, 0, 50h
	db	0B0h, 0, 50h, 0FFh, 76h, 0F8h, 33h, 0C0h, 50h, 9Ah, 2Ah, 0, 98h
	db	4, 89h, 46h, 0FCh, 56h, 9Ah, 25h, 0, 80h, 5, 50h, 0B0h, 2, 50h
	db	0FFh, 76h, 0F8h, 0FFh, 76h, 0F4h, 9Ah, 2Ah, 0, 98h, 4, 0E9h, 46h
	db	1, 80h, 3Eh, 32h, 17h, 0, 75h, 3, 0E9h, 0B5h, 0, 0B8h, 99h, 0
	db	50h, 0B0h, 0, 50h, 0FFh, 76h, 0F8h, 33h, 0C0h, 50h, 9Ah, 2Ah, 0
	db	98h, 4, 89h, 46h, 0FCh, 0B8h, 99h, 0, 50h, 0B0h, 0, 50h, 0FFh
	db	76h, 0FAh, 33h, 0C0h, 50h, 9Ah, 2Ah, 0, 98h, 4, 89h, 46h, 0FEh
	db	0B8h, 0Ah, 0, 50h, 33h, 0C0h, 33h, 0D2h, 50h, 52h, 9Ah, 20h, 0
	db	98h, 4, 89h, 46h, 0F2h, 0B8h, 0Dh, 0, 50h, 0B8h, 1Dh, 53h, 50h
	db	0B8h, 1, 0, 50h, 0FFh, 1Eh, 68h, 83h, 50h, 33h, 0C0h, 50h, 0B0h
	db	10h, 50h, 9Ah, 34h, 0, 98h, 4, 89h, 46h, 0F0h, 8Eh, 6, 0A2h, 83h
	db	26h, 83h, '<#u', 5, 0B8h, 1Dh, 0, 0EBh, 3, 0B8h, 26h, 0, 50h, 0B0h
	db	12h, 50h, 0FFh, 76h, 0F8h, 0FFh, 76h, 0F4h, 9Ah, 2Ah, 0, 98h, 4
	db	0B8h, 24h, 0, 50h, 0B0h, 20h, 50h, 0FFh, 76h, 0F2h, 0FFh, 76h
	db	0F6h, 9Ah, 2Ah, 0, 98h, 4, 8Bh, 0F8h, 0B8h, 45h, 0, 50h, 0B0h
	db	0, 50h, 57h, 0FFh, 76h, 0F0h, 9Ah, 2Ah, 0, 98h, 4, 8Bh, 0F8h, 0B8h
	db	28h, 0, 50h, 0B0h, 2, 50h, 0FFh, 76h, 0FAh, 57h, 9Ah, 2Ah, 0, 98h
	db	4, 0E9h, 87h, 0, 8Eh, 6, 0A2h, 83h, 26h, 0FFh, 74h, 0Ah, 0B0h
	db	0Fh, 50h, 0E8h, 39h, 3, 89h, 56h, 0FAh, 89h, 46h, 0F8h, 0B8h, 6
	db	0, 50h, 33h, 0C0h, 0BAh, 40h, 0, 50h, 52h, 9Ah, 20h, 0, 98h, 4
	db	0B8h, 0BEh, 0, 50h, 0B0h, 0, 50h, 0FFh, 76h, 0F8h, 0FFh, 76h, 0FAh
	db	9Ah, 2Ah, 0, 98h, 4, 0B8h, 0B5h, 0, 50h, 0B0h, 0, 50h, 0FFh, 76h
	db	0F4h, 0FFh, 76h, 0F6h, 9Ah, 2Ah, 0, 98h, 4, 8Eh, 6, 0A2h, 83h
	db	26h, 83h, '<$u', 5, 0B8h, 27h, 53h, 0EBh, 3, 0B8h, '-SP', 0B8h
	db	55h, 10h, 50h, 0Eh, 0E8h, 90h, 0FBh, 0B8h, 0C2h, 0, 50h, 33h, 0C0h
	db	33h, 0D2h, 50h, 52h, 9Ah, 20h, 0, 98h, 4, 89h, 46h, 0FCh, 0B8h
	db	0C3h, 0, 50h, 33h, 0C0h, 33h, 0D2h, 50h, 52h, 9Ah, 20h, 0, 98h
	db	4, 89h, 46h, 0FEh
@@2:	mov	dx, word ptr [bp-2]	;@67BA2
	mov	ax, word ptr [bp-4]	;@67BA5
	pop	di	;@67BA8
	pop	si	;@67BA9
	mov	sp, bp	;@67BAA
	pop	bp	;@67BAC
	dec	bp	;@67BAD
	ret	2	;@67BAE
	db	48h, 1Ah, 48h, 1Ah, 48h, 1Ah, 48h, 1Ah, 48h, 1Ah, 48h, 1Ah, 88h	;@67BB1
	db	1Ah, 88h, 1Ah, 3Dh, 1Ah, 3Dh, 1Ah, 3Dh, 1Ah, 3Dh, 1Ah, 48h, 1Ah
	db	3Dh, 1Ah, 0D9h, 1Ah, 0Ch, 1Bh
GENERATE_POST_INCREMENT:	inc	bp	;@67BD1
	push	bp	;@67BD2
	mov	bp, sp	;@67BD3
	sub	sp, 10h	;@67BD5
	push	si	;@67BD8
	push	di	;@67BD9
	mov	si, word ptr [bp+4]	;@67BDA
	mov	es, word ptr ds:[83A2h]	;@67BDD
	push	word ptr es:[si+0Ah]	;@67BE1
	mov	ax, 1	;@67BE5
	push	ax	;@67BE8
	push	cs	;@67BE9
	call	L65F50	;@67BEA
	mov	word ptr [bp-6], dx	;@67BED
	mov	word ptr [bp-8], ax	;@67BF0
	mov	es, word ptr ds:[83A2h]	;@67BF3
	push	word ptr es:[si+0Ch]	;@67BF7
	mov	ax, 1	;@67BFB
	push	ax	;@67BFE
	push	cs	;@67BFF
	call	L65F50	;@67C00
	mov	word ptr [bp-0Ah], dx	;@67C03
	mov	word ptr [bp-0Ch], ax	;@67C06
	mov	es, word ptr ds:[83A2h]	;@67C09
	mov	bx, word ptr es:[si+2]	;@67C0D
	dec	bx	;@67C11
	cmp	bx, 0Fh	;@67C12
	ja	@@1	;@67C15
	shl	bx, 1	;@67C17
	jmp	word ptr cs:[bx+1EF2h]	;@67C19
@@1:	mov	ax, 1	;@67C1E
	push	ax	;@67C21
	db	9Ah, 0C6h, 0, 20h, 0	; lcall 0x20, 0xc6	;@67C22
	inc	sp	;@67C27
	inc	sp	;@67C28
	mov	es, word ptr ds:[83A2h]	;@67C29
	mov	bx, word ptr es:[si+2]	;@67C2D
	mov	al, byte ptr [bx+5056h]	;@67C31
	mov	ah, 0	;@67C35
	add	ax, 97h	;@67C37
	push	ax	;@67C3A
	mov	al, 0	;@67C3B
	push	ax	;@67C3D
	push	word ptr [bp-8]	;@67C3E
	xor	ax, ax	;@67C41
	push	ax	;@67C43
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@67C44
	mov	word ptr [bp-4], ax	;@67C49
	mov	word ptr [bp-2], 0	;@67C4C
	push	si	;@67C51
	db	9Ah, 25h, 0, 80h, 5	; lcall 0x580, 0x25	;@67C52
	push	ax	;@67C57
	mov	al, 2	;@67C58
	push	ax	;@67C5A
	push	word ptr [bp-8]	;@67C5B
	push	word ptr [bp-0Ch]	;@67C5E
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@67C61
	jmp	@@2	;@67C66
	db	0B8h, 98h, 0, 50h, 0B0h, 0, 50h, 0FFh, 76h, 0F8h, 33h, 0C0h, 50h	;@67C69
	db	9Ah, 2Ah, 0, 98h, 4, 89h, 46h, 0FCh, 0B8h, 99h, 0, 50h, 0B0h, 0
	db	50h, 0FFh, 76h, 0FAh, 33h, 0C0h, 50h, 9Ah, 2Ah, 0, 98h, 4, 89h
	db	46h, 0FEh, 0B8h, 1Dh, 0, 50h, 0B0h, 12h, 50h, 0FFh, 76h, 0F8h
	db	0FFh, 76h, 0F4h, 9Ah, 2Ah, 0, 98h, 4, 0B8h, 24h, 0, 50h, 0B0h
	db	22h, 50h, 0FFh, 76h, 0FAh, 0FFh, 76h, 0F6h, 9Ah, 2Ah, 0, 98h, 4
	db	0E9h, 79h, 1, 8Bh, 46h, 0FAh, 89h, 46h, 0FEh, 0B8h, 98h, 0, 50h
	db	0B0h, 0, 50h, 0FFh, 76h, 0F8h, 33h, 0C0h, 50h, 9Ah, 2Ah, 0, 98h
	db	4, 89h, 46h, 0FCh, 56h, 9Ah, 25h, 0, 80h, 5, 50h, 0B0h, 2, 50h
	db	0FFh, 76h, 0F8h, 0FFh, 76h, 0F4h, 9Ah, 2Ah, 0, 98h, 4, 0E9h, 46h
	db	1, 80h, 3Eh, 32h, 17h, 0, 75h, 3, 0E9h, 0B5h, 0, 0B8h, 99h, 0
	db	50h, 0B0h, 0, 50h, 0FFh, 76h, 0F8h, 33h, 0C0h, 50h, 9Ah, 2Ah, 0
	db	98h, 4, 89h, 46h, 0FCh, 0B8h, 99h, 0, 50h, 0B0h, 0, 50h, 0FFh
	db	76h, 0FAh, 33h, 0C0h, 50h, 9Ah, 2Ah, 0, 98h, 4, 89h, 46h, 0FEh
	db	0B8h, 0Ah, 0, 50h, 33h, 0C0h, 33h, 0D2h, 50h, 52h, 9Ah, 20h, 0
	db	98h, 4, 89h, 46h, 0F0h, 0B8h, 0Dh, 0, 50h, 0B8h, 1Dh, 53h, 50h
	db	0B8h, 1, 0, 50h, 0FFh, 1Eh, 68h, 83h, 50h, 33h, 0C0h, 50h, 0B0h
	db	10h, 50h, 9Ah, 34h, 0, 98h, 4, 89h, 46h, 0F2h, 8Eh, 6, 0A2h, 83h
	db	26h, 83h, '<#u', 5, 0B8h, 1Dh, 0, 0EBh, 3, 0B8h, 26h, 0, 50h, 0B0h
	db	12h, 50h, 0FFh, 76h, 0F8h, 0FFh, 76h, 0F4h, 9Ah, 2Ah, 0, 98h, 4
	db	0B8h, 24h, 0, 50h, 0B0h, 20h, 50h, 0FFh, 76h, 0F0h, 0FFh, 76h
	db	0F6h, 9Ah, 2Ah, 0, 98h, 4, 8Bh, 0F8h, 0B8h, 45h, 0, 50h, 0B0h
	db	0, 50h, 57h, 0FFh, 76h, 0F2h, 9Ah, 2Ah, 0, 98h, 4, 8Bh, 0F8h, 0B8h
	db	1Fh, 0, 50h, 0B0h, 2, 50h, 0FFh, 76h, 0FAh, 57h, 9Ah, 2Ah, 0, 98h
	db	4, 0E9h, 87h, 0, 8Eh, 6, 0A2h, 83h, 26h, 0FFh, 74h, 0Ah, 0B0h
	db	0Fh, 50h, 0E8h, 0A8h, 0, 89h, 56h, 0FAh, 89h, 46h, 0F8h, 0B8h
	db	6, 0, 50h, 33h, 0C0h, 0BAh, 40h, 0, 50h, 52h, 9Ah, 20h, 0, 98h
	db	4, 0B8h, 0BEh, 0, 50h, 0B0h, 0, 50h, 0FFh, 76h, 0F8h, 0FFh, 76h
	db	0FAh, 9Ah, 2Ah, 0, 98h, 4, 0B8h, 0B5h, 0, 50h, 0B0h, 0, 50h, 0FFh
	db	76h, 0F4h, 0FFh, 76h, 0F6h, 9Ah, 2Ah, 0, 98h, 4, 8Eh, 6, 0A2h
	db	83h, 26h, 83h, '<$u', 5, 0B8h, 27h, 53h, 0EBh, 3, 0B8h, '-SP'
	db	0B8h, 55h, 10h, 50h, 0Eh, 0E8h, 0FFh, 0F8h, 0B8h, 0C2h, 0, 50h
	db	33h, 0C0h, 33h, 0D2h, 50h, 52h, 9Ah, 20h, 0, 98h, 4, 89h, 46h
	db	0FCh, 0B8h, 0C3h, 0, 50h, 33h, 0C0h, 33h, 0D2h, 50h, 52h, 9Ah
	db	20h, 0, 98h, 4, 89h, 46h, 0FEh
@@2:	mov	dx, word ptr [bp-2]	;@67E33
	mov	ax, word ptr [bp-4]	;@67E36
	pop	di	;@67E39
	pop	si	;@67E3A
	mov	sp, bp	;@67E3B
	pop	bp	;@67E3D
	dec	bp	;@67E3E
	ret	2	;@67E3F
	db	0D9h, 1Ch, 0D9h, 1Ch, 0D9h, 1Ch, 0D9h, 1Ch, 0D9h, 1Ch, 0D9h, 1Ch	;@67E42
	db	19h, 1Dh, 19h, 1Dh, 0CEh, 1Ch, 0CEh, 1Ch, 0CEh, 1Ch, 0CEh, 1Ch
	db	0D9h, 1Ch, 0CEh, 1Ch, 6Ah, 1Dh, 9Dh, 1Dh
GENERATE_ADDRESS_OF:	inc	bp	;@67E62
	push	bp	;@67E63
	mov	bp, sp	;@67E64
	sub	sp, 6	;@67E66
	push	si	;@67E69
	push	di	;@67E6A
	mov	si, word ptr [bp+6]	;@67E6B
	mov	es, word ptr ds:[83A2h]	;@67E6E
	cmp	word ptr es:[si], 31h	;@67E72
	jne	@@1	;@67E76
	push	word ptr es:[si+0Ah]	;@67E78
	mov	ax, 1	;@67E7C
	push	ax	;@67E7F
	push	cs	;@67E80
	call	L65F50	;@67E81
	jmp	@@9	;@67E84
@@1:	cmp	byte ptr [bp+4], 0Dh	;@67E87
	je	@@4	;@67E8B
	mov	es, word ptr ds:[83A2h]	;@67E8D
	cmp	word ptr es:[si], 1	;@67E91
	jne	@@2	;@67E95
	mov	ax, 0Ch	;@67E97
	push	ax	;@67E9A
	push	word ptr es:[si+0Ah]	;@67E9B
	push	word ptr es:[si+0Ch]	;@67E9F
	mov	al, byte ptr es:[si+4]	;@67EA3
	push	ax	;@67EA7
	db	9Ah, 34h, 0, 98h, 4	; lcall 0x498, 0x34	;@67EA8
	jmp	short @@3	;@67EAD
@@2:	mov	ax, 8	;@67EAF
	push	ax	;@67EB2
	mov	al, 0	;@67EB3
	push	ax	;@67EB5
	mov	ax, 0Fh	;@67EB6
	push	ax	;@67EB9
	xor	ax, ax	;@67EBA
	push	ax	;@67EBC
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@67EBD
@@3:	mov	di, ax	;@67EC2
@@4:	mov	es, word ptr ds:[83A2h]	;@67EC4
	cmp	word ptr es:[si], 7	;@67EC8
	jne	@@5	;@67ECC
	mov	ax, 0Eh	;@67ECE
	push	ax	;@67ED1
	xor	ax, ax	;@67ED2
	xor	dx, dx	;@67ED4
	push	ax	;@67ED6
	push	dx	;@67ED7
	db	9Ah, 20h, 0, 98h, 4	; lcall 0x498, 0x20	;@67ED8
	mov	word ptr [bp-6], ax	;@67EDD
	mov	word ptr [bp-4], di	;@67EE0
	jmp	short @@8	;@67EE3
@@5:	cmp	byte ptr [bp+4], 0Eh	;@67EE5
	je	@@7	;@67EE9
	mov	es, word ptr ds:[83A2h]	;@67EEB
	cmp	word ptr es:[si], 1	;@67EEF
	jne	@@6	;@67EF3
	jmp	short @@6	;@67EF5
@@6:	mov	ax, 0Dh	;@67EF7
	push	ax	;@67EFA
	mov	es, word ptr ds:[83A2h]	;@67EFB
	push	word ptr es:[si+0Ah]	;@67EFF
	push	word ptr es:[si+0Ch]	;@67F03
	mov	al, byte ptr es:[si+4]	;@67F07
	push	ax	;@67F0B
	db	9Ah, 34h, 0, 98h, 4	; lcall 0x498, 0x34	;@67F0C
	mov	word ptr [bp-2], ax	;@67F11
@@7:	mov	al, byte ptr [bp+4]	;@67F14
	mov	ah, 0	;@67F17
	sub	ax, 0Dh	;@67F19
	mov	bx, ax	;@67F1C
	cmp	bx, 3	;@67F1E
	ja	@@8	;@67F21
	shl	bx, 1	;@67F23
	jmp	word ptr cs:[bx+2004h]	;@67F25
	db	89h, 7Eh, 0FAh, 0EBh, 11h, 8Bh, 46h, 0FEh, 89h, 46h, 0FAh, 89h	;@67F2A
	db	7Eh, 0FCh, 0EBh, 0Bh, 8Bh, 46h, 0FEh, 89h, 46h, 0FAh, 0C7h, 46h
	db	0FCh, 0, 0
@@8:	mov	dx, word ptr [bp-4]	;@67F45
	mov	ax, word ptr [bp-6]	;@67F48
@@9:	pop	di	;@67F4B
	pop	si	;@67F4C
	mov	sp, bp	;@67F4D
	pop	bp	;@67F4F
	dec	bp	;@67F50
	ret	4	;@67F51
	db	0EAh, 1Fh, 0DAh, 1Fh, 0DFh, 1Fh, 0DFh, 1Fh	;@67F54
L67F5C:	push	bp	;@67F5C
	mov	bp, sp	;@67F5D
	dec	sp	;@67F5F
	dec	sp	;@67F60
	push	si	;@67F61
	mov	si, word ptr [bp+6]	;@67F62
	mov	es, word ptr ds:[83A2h]	;@67F65
	mov	bx, word ptr es:[si+0Ah]	;@67F69
	cmp	word ptr es:[bx+2], 0Dh	;@67F6D
	jne	@@4	;@67F72
	mov	bx, word ptr es:[si+0Ah]	;@67F74
	push	word ptr es:[bx+8]	;@67F78
	call	dword ptr ds:[8320h]	;@67F7C
	mov	word ptr [bp-2], ax	;@67F80
	cmp	ax, 1	;@67F83
	je	@@3	;@67F86
	cmp	ax, 2	;@67F88
	je	@@1	;@67F8B
	cmp	ax, 3	;@67F8D
	je	@@2	;@67F90
	jmp	short @@4	;@67F92
@@1:	mov	ax, 8	;@67F94
	push	ax	;@67F97
	mov	al, 0	;@67F98
	push	ax	;@67F9A
	mov	ax, 0Eh	;@67F9B
	push	ax	;@67F9E
	xor	ax, ax	;@67F9F
	push	ax	;@67FA1
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@67FA2
	jmp	short @@5	;@67FA7
@@2:	mov	ax, 8	;@67FA9
	push	ax	;@67FAC
	mov	al, 0	;@67FAD
	push	ax	;@67FAF
	mov	ax, 0Fh	;@67FB0
	push	ax	;@67FB3
	xor	ax, ax	;@67FB4
	push	ax	;@67FB6
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@67FB7
	jmp	short @@5	;@67FBC
@@3:	mov	ax, 8	;@67FBE
	push	ax	;@67FC1
	mov	al, 0	;@67FC2
	push	ax	;@67FC4
	mov	ax, 0Ch	;@67FC5
	push	ax	;@67FC8
	xor	ax, ax	;@67FC9
	push	ax	;@67FCB
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@67FCC
	jmp	short @@5	;@67FD1
@@4:	xor	ax, ax	;@67FD3
@@5:	pop	si	;@67FD5
	mov	sp, bp	;@67FD6
	pop	bp	;@67FD8
	retf	2	;@67FD9
GENERATE_INDIRECT_LOAD:	inc	bp	;@67FDC
	push	bp	;@67FDD
	mov	bp, sp	;@67FDE
	sub	sp, 4	;@67FE0
	push	si	;@67FE3
	mov	si, word ptr [bp+8]	;@67FE4
	mov	es, word ptr ds:[83A2h]	;@67FE7
	mov	bx, word ptr es:[si+2]	;@67FEB
	sub	bx, 7	;@67FEF
	cmp	bx, 0Dh	;@67FF2
	ja	@@1	;@67FF5
	shl	bx, 1	;@67FF7
	jmp	word ptr cs:[bx+218Dh]	;@67FF9
@@1:	mov	word ptr [bp-2], 0	;@67FFE
	cmp	word ptr [bp+6], 0	;@68003
	jne	@@2	;@68007
	push	si	;@68009
	push	cs	;@6800A
	call	L67F5C	;@6800B
	mov	word ptr [bp+6], ax	;@6800E
@@2:	push	si	;@68011
	db	9Ah, 25h, 0, 80h, 5	; lcall 0x580, 0x25	;@68012
	push	ax	;@68017
	mov	al, 0	;@68018
	push	ax	;@6801A
	push	word ptr [bp+4]	;@6801B
	push	word ptr [bp+6]	;@6801E
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@68021
	mov	word ptr [bp-4], ax	;@68026
	jmp	@@3	;@68029
	db	83h, 7Eh, 6, 0, 75h, 8, 56h, 0Eh, 0E8h, 25h, 0FFh, 89h, 46h, 6	;@6802C
	db	0B8h, 1Bh, 0, 50h, 0B0h, 0, 50h, 0FFh, 76h, 4, 0FFh, 76h, 6, 9Ah
	db	2Ah, 0, 98h, 4, 89h, 46h, 0FEh, 0B8h, 16h, 0, 50h, 0B0h, 0, 50h
	db	0FFh, 76h, 4, 0FFh, 76h, 6, 9Ah, 2Ah, 0, 98h, 4, 89h, 46h, 0FCh
	db	0EBh, 69h, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 74h, 0Ah, 26h, 83h, 7Ch
	db	2, 0Dh, 75h, 29h, 8Bh, 46h, 4, 89h, 46h, 0FCh, 0B8h, 8, 0, 50h
	db	0B0h, 0, 50h, 26h, 0FFh, 74h, 8, 0FFh, 1Eh, 20h, 83h, 50h, 0Eh
	db	0E8h, 6Dh, 0EBh, 98h, 50h, 33h, 0C0h, 50h, 9Ah, 2Ah, 0, 98h, 4
	db	89h, 46h, 0FEh, 0EBh, 31h, 8Eh, 6, 0A2h, 83h, 26h, 83h, 7Ch, 2
	db	0Eh, 75h, 1Ah, 8Bh, 46h, 4, 89h, 46h, 0FEh, 0B8h, 0Ah, 0, 50h
	db	33h, 0C0h, 33h, 0D2h, 50h, 52h, 9Ah, 20h, 0, 98h, 4, 89h, 46h
	db	0FCh, 0EBh, 0Ch, 8Bh, 46h, 6, 8Bh, 56h, 4, 89h, 46h, 0FEh, 89h
	db	56h, 0FCh
@@3:	mov	dx, word ptr [bp-2]	;@680CF
	mov	ax, word ptr [bp-4]	;@680D2
	pop	si	;@680D5
	mov	sp, bp	;@680D6
	pop	bp	;@680D8
	dec	bp	;@680D9
	ret	6	;@680DA
	db	0DCh, 20h, 0DCh, 20h, 0AEh, 20h, 0AEh, 20h, 0AEh, 20h, 0AEh, 20h	;@680DD
	db	0AEh, 20h, 0AEh, 20h, 0DCh, 20h, 0DCh, 20h, 0AEh, 20h, 0AEh, 20h
	db	16h, 21h, 16h, 21h
GEN_DEREF_FAR_ADD_ASSIGN:	inc	bp	;@680F9
	push	bp	;@680FA
	mov	bp, sp	;@680FB
	sub	sp, 0Ch	;@680FD
	push	si	;@68100
	mov	si, word ptr [bp+4]	;@68101
	mov	word ptr [bp-4], 0	;@68104
	mov	es, word ptr ds:[83A2h]	;@68109
	cmp	word ptr es:[si+2], 0Fh	;@6810D
	je	@@1	;@68112
	jmp	short @@3	;@68114
@@1:	mov	es, word ptr ds:[83A2h]	;@68116
	cmp	word ptr es:[si], 13h	;@6811A
	je	@@2	;@6811E
	cmp	word ptr es:[si], 14h	;@68120
	je	@@2	;@68124
	jmp	short @@3	;@68126
@@2:	mov	es, word ptr ds:[83A2h]	;@68128
	push	word ptr es:[si+0Ch]	;@6812C
	mov	ax, 1	;@68130
	push	ax	;@68133
	push	cs	;@68134
	call	L65F50	;@68135
	mov	word ptr [bp-0Ah], dx	;@68138
	mov	word ptr [bp-0Ch], ax	;@6813B
	mov	es, word ptr ds:[83A2h]	;@6813E
	push	word ptr es:[si+0Ah]	;@68142
	mov	ax, 1	;@68146
	push	ax	;@68149
	push	cs	;@6814A
	call	L65F50	;@6814B
	mov	word ptr [bp-6], dx	;@6814E
	mov	word ptr [bp-8], ax	;@68151
	push	si	;@68154
	db	9Ah, 25h, 0, 80h, 5	; lcall 0x580, 0x25	;@68155
	push	ax	;@6815A
	mov	al, 2	;@6815B
	push	ax	;@6815D
	push	word ptr [bp-8]	;@6815E
	push	word ptr [bp-0Ch]	;@68161
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@68164
	mov	ax, 98h	;@68169
	push	ax	;@6816C
	mov	al, 0	;@6816D
	push	ax	;@6816F
	push	word ptr [bp-6]	;@68170
	xor	ax, ax	;@68173
	push	ax	;@68175
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@68176
	mov	word ptr [bp-2], ax	;@6817B
	mov	ax, 99h	;@6817E
	push	ax	;@68181
	mov	al, 0	;@68182
	push	ax	;@68184
	push	word ptr [bp-8]	;@68185
	xor	ax, ax	;@68188
	push	ax	;@6818A
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@6818B
	mov	word ptr [bp-4], ax	;@68190
@@3:	mov	dx, word ptr [bp-2]	;@68193
	mov	ax, word ptr [bp-4]	;@68196
	pop	si	;@68199
	mov	sp, bp	;@6819A
	pop	bp	;@6819C
	dec	bp	;@6819D
	ret	2	;@6819E
O148	ends
	end
