	.286p
	locals

G31527	segment byte public 'CODE'
	db	0FEh, 3, 0F3h, 3, 96h, 3, 6Eh, 3, 3Ah, 3, 11h, 3, 0C6h, 2, 33h	;@31527
	db	2, 2Ah, 2, 0DAh, 1, 0CEh, 1, 0C8h, 1, 0A2h, 1, 9Ah, 1, 8Bh, 1
	db	63h, 1, 55h, 1, 43h, 1, 0D7h, 0, 0CAh, 0, 90h, 0, 87h, 0, 69h
	db	0, 0F2h, 7, 0E9h, 7, 0DAh, 7, 0C8h, 7, 0C2h, 7, 0ACh, 7, 0A3h
	db	7, 70h, 7, 68h, 7, 60h, 7, 4Eh, 7, 2Bh, 7, 1Ch, 7, 1, 7, 0F2h
	db	6, 0CDh, 6, 0BEh, 6, 92h, 6, 83h, 6, 6Eh, 6, 39h, 6, 1Eh, 6, 0F6h
	db	5, 0D8h, 5, 0B5h, 5, 0F3h, 4, 0A7h, 4, 37h, 4, 31h, 4, 27h, 4
	db	17h, 4, 0Ch, 4, 97h, 9, 8Dh, 9, 82h, 9, 75h, 9, 6Fh, 9, 65h, 9
	db	57h, 9, 4Ah, 9, 44h, 9, 3Ah, 9, 2Ch, 9, 1Fh, 9, 19h, 9, 0Fh, 9
	db	1, 9, 0FBh, 8, 0DDh, 8, 9Ah, 8, 65h, 8, 5Fh, 8, 43h, 8, 17h, 8
	db	11h, 8, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G31527	ends

O077	segment para public 'CODE'
	assume	cs:O077
L315D0:	push	bp	;@315D0
	mov	bp, sp	;@315D1
	sub	sp, 4	;@315D3
	push	si	;@315D6
	push	di	;@315D7
	mov	bx, word ptr [bp+6]	;@315D8
	mov	es, word ptr ds:[83A2h]	;@315DB
	mov	si, word ptr es:[bx+8]	;@315DF
	mov	bx, word ptr es:[bx+0Ch]	;@315E3
	mov	ax, word ptr es:[bx+8]	;@315E7
	mov	word ptr [bp-2], ax	;@315EB
	push	si	;@315EE
	push	word ptr [bp-2]	;@315EF
	mov	al, 1	;@315F2
	push	ax	;@315F4
	db	9Ah, 0A2h, 0, 38h, 2	; lcall 0x238, 0xa2	;@315F5
	or	al, al	;@315FA
	je	@@1	;@315FC
	push	si	;@315FE
	push	word ptr [bp-2]	;@315FF
	mov	ax, 1	;@31602
	push	ax	;@31605
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@31606
	mov	ah, 0	;@3160B
	or	ax, ax	;@3160D
	jne	@@1	;@3160F
	mov	bx, word ptr [bp+6]	;@31611
	mov	es, word ptr ds:[83A2h]	;@31614
	push	word ptr es:[bx+0Ch]	;@31618
	db	9Ah, 2Ah, 0, 0F8h, 1	; lcall 0x1f8, 0x2a	;@3161C
	mov	di, ax	;@31621
	push	di	;@31623
	push	word ptr [bp-2]	;@31624
	xor	ax, ax	;@31627
	push	ax	;@31629
	push	si	;@3162A
	mov	al, 0	;@3162B
	push	ax	;@3162D
	push	ax	;@3162E
	db	9Ah, 25h, 0, 30h, 5	; lcall 0x530, 0x25	;@3162F
	mov	di, ax	;@31634
	push	di	;@31636
	xor	ax, ax	;@31637
	push	ax	;@31639
	push	ax	;@3163A
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@3163B
	push	ax	;@31640
	db	9Ah, 3Eh, 0, 0F8h, 1	; lcall 0x1f8, 0x3e	;@31641
	mov	bx, word ptr [bp+6]	;@31646
	mov	es, word ptr ds:[83A2h]	;@31649
	mov	word ptr es:[bx+0Ch], ax	;@3164D
@@1:	mov	es, word ptr ds:[65B6h]	;@31651
	mov	bx, word ptr es:[si]	;@31655
	test	byte ptr [bx+9EAh], 7	;@31658
	je	@@2	;@3165D
	mov	bx, word ptr [bp-2]	;@3165F
	mov	bx, word ptr es:[bx]	;@31662
	test	byte ptr [bx+9EAh], 40h	;@31665
	je	@@2	;@3166A
	mov	bx, word ptr [bp+6]	;@3166C
	mov	es, word ptr ds:[83A2h]	;@3166F
	push	word ptr es:[bx+0Ch]	;@31673
	mov	ax, 7	;@31677
	push	ax	;@3167A
	push	si	;@3167B
	db	9Ah, 20h, 0, 8, 3	; lcall 0x308, 0x20	;@3167C
	mov	bx, word ptr [bp+6]	;@31681
	mov	es, word ptr ds:[83A2h]	;@31684
	mov	word ptr es:[bx+0Ch], ax	;@31688
	mov	bx, word ptr es:[bx+0Ch]	;@3168C
	mov	ax, word ptr es:[bx+8]	;@31690
	mov	word ptr [bp-2], ax	;@31694
@@2:	mov	es, word ptr ds:[65B6h]	;@31697
	mov	bx, word ptr es:[si]	;@3169B
	mov	al, byte ptr [bx+9EAh]	;@3169E
	mov	ah, 0	;@316A2
	test	ax, 40h	;@316A4
	jne	@@3	;@316A7
	push	si	;@316A9
	push	word ptr [bp-2]	;@316AA
	mov	al, 0	;@316AD
	push	ax	;@316AF
	db	9Ah, 2Ah, 0, 0D8h, 2	; lcall 0x2d8, 0x2a	;@316B0
	mov	ah, 0	;@316B5
	or	ax, ax	;@316B7
	jne	@@3	;@316B9
	mov	ax, 6Dh	;@316BB
	push	ax	;@316BE
	push	word ptr [bp-2]	;@316BF
	db	9Ah, 43h, 0, 0C8h, 2	; lcall 0x2c8, 0x43	;@316C2
	push	dx	;@316C7
	push	ax	;@316C8
	push	si	;@316C9
	db	9Ah, 43h, 0, 0C8h, 2	; lcall 0x2c8, 0x43	;@316CA
	push	dx	;@316CF
	push	ax	;@316D0
	push	word ptr [bp+6]	;@316D1
	db	9Ah, 3Eh, 0, 0D8h, 2	; lcall 0x2d8, 0x3e	;@316D4
	jmp	@@14	;@316D9
@@3:	mov	es, word ptr ds:[65B6h]	;@316DC
	cmp	word ptr es:[si], 15h	;@316E0
	jne	@@4	;@316E4
	push	si	;@316E6
	push	word ptr [bp-2]	;@316E7
	mov	ax, 1	;@316EA
	push	ax	;@316ED
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@316EE
	mov	ah, 0	;@316F3
	or	ax, ax	;@316F5
	jne	@@4	;@316F7
	mov	ax, 184h	;@316F9
	push	ax	;@316FC
	push	word ptr [bp-2]	;@316FD
	db	9Ah, 43h, 0, 0C8h, 2	; lcall 0x2c8, 0x43	;@31700
	push	dx	;@31705
	push	ax	;@31706
	push	si	;@31707
	db	9Ah, 43h, 0, 0C8h, 2	; lcall 0x2c8, 0x43	;@31708
	push	dx	;@3170D
	push	ax	;@3170E
	mov	bx, word ptr [bp+6]	;@3170F
	mov	es, word ptr ds:[83A2h]	;@31712
	push	word ptr es:[bx+16h]	;@31716
	push	word ptr es:[bx+18h]	;@3171A
	db	9Ah, 52h, 0, 88h, 2	; lcall 0x288, 0x52	;@3171E
@@4:	mov	bx, word ptr [bp+6]	;@31723
	mov	es, word ptr ds:[83A2h]	;@31726
	mov	di, word ptr es:[bx+0Ah]	;@3172A
	mov	es, word ptr ds:[65B6h]	;@3172E
	test	byte ptr es:[si+2], 8	;@31732
	jne	@@5	;@31737
	test	byte ptr es:[si+2], 10h	;@31739
	je	@@6	;@3173E
@@5:	xor	di, di	;@31740
@@6:	push	si	;@31742
	mov	bx, word ptr [bp+6]	;@31743
	mov	es, word ptr ds:[83A2h]	;@31746
	push	word ptr es:[bx+0Ch]	;@3174A
	push	di	;@3174E
	db	9Ah, 20h, 0, 0F8h, 1	; lcall 0x1f8, 0x20	;@3174F
	mov	bx, word ptr [bp+6]	;@31754
	mov	es, word ptr ds:[83A2h]	;@31757
	mov	word ptr es:[bx+0Ch], ax	;@3175B
	push	ss	;@3175F
	lea	ax, [bp+6]	;@31760
	push	ax	;@31763
	db	9Ah, 52h, 0, 0E0h, 1	; lcall 0x1e0, 0x52	;@31764
	or	al, al	;@31769
	je	@@7	;@3176B
	jmp	@@13	;@3176D
@@7:	mov	bx, word ptr [bp+6]	;@31770
	mov	es, word ptr ds:[83A2h]	;@31773
	mov	ax, word ptr es:[bx+0Ah]	;@31777
	mov	word ptr [bp-4], ax	;@3177B
	cmp	byte ptr ds:[6131h], 0	;@3177E
	jne	@@8	;@31783
	jmp	@@13	;@31785
@@8:	mov	bx, word ptr [bp-4]	;@31788
	cmp	word ptr es:[bx], 1	;@3178B
	je	@@9	;@3178F
	jmp	@@13	;@31791
@@9:	mov	ax, word ptr es:[bx+0Ah]	;@31794
	cmp	ax, word ptr ds:[612Eh]	;@31798
	je	@@10	;@3179C
	jmp	@@13	;@3179E
@@10:	mov	bx, word ptr [bp+6]	;@317A1
	mov	al, byte ptr es:[bx+6]	;@317A4
	mov	ah, 0	;@317A8
	test	ax, 10h	;@317AA
	jne	@@11	;@317AD
	mov	ax, 14Dh	;@317AF
	push	ax	;@317B2
	xor	ax, ax	;@317B3
	xor	dx, dx	;@317B5
	push	ax	;@317B7
	push	dx	;@317B8
	push	ax	;@317B9
	push	dx	;@317BA
	mov	bx, word ptr [bp-4]	;@317BB
	push	word ptr es:[bx+16h]	;@317BE
	push	ax	;@317C2
	db	9Ah, 52h, 0, 88h, 2	; lcall 0x288, 0x52	;@317C3
@@11:	mov	byte ptr ds:[6130h], 1	;@317C8
	cmp	word ptr ds:[6132h], 0	;@317CD
	je	@@13	;@317D2
	push	word ptr ds:[6132h]	;@317D4
	db	9Ah, 2Ah, 0, 20h, 3	; lcall 0x320, 0x2a	;@317D8
	mov	di, ax	;@317DD
	or	di, di	;@317DF
	je	@@12	;@317E1
	mov	ax, 6Bh	;@317E3
	push	ax	;@317E6
	push	word ptr ds:[612Eh]	;@317E7
	db	9Ah, 0BBh, 0, 38h, 2	; lcall 0x238, 0xbb	;@317EB
	push	ax	;@317F0
	push	di	;@317F1
	push	word ptr ds:[60E4h]	;@317F2
	xor	ax, ax	;@317F6
	xor	dx, dx	;@317F8
	push	ax	;@317FA
	push	dx	;@317FB
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@317FC
	push	ax	;@31801
	db	9Ah, 39h, 0, 0D8h, 2	; lcall 0x2d8, 0x39	;@31802
	mov	di, ax	;@31807
@@12:	push	word ptr [bp+6]	;@31809
	push	di	;@3180C
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@3180D
	mov	word ptr [bp+6], ax	;@31812
	push	word ptr [bp+6]	;@31815
	push	word ptr ds:[612Eh]	;@31818
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@3181C
	push	ax	;@31821
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@31822
	mov	word ptr [bp+6], ax	;@31827
	mov	byte ptr ds:[6131h], 0	;@3182A
	push	word ptr [bp+6]	;@3182F
	xor	ax, ax	;@31832
	push	ax	;@31834
	push	ax	;@31835
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@31836
	mov	word ptr [bp+6], ax	;@3183B
	mov	byte ptr ds:[6131h], 1	;@3183E
@@13:	mov	ax, word ptr [bp+6]	;@31843
@@14:	pop	di	;@31846
	pop	si	;@31847
	mov	sp, bp	;@31848
	pop	bp	;@3184A
	retf	2	;@3184B
	push	bp	;@3184E
	mov	bp, sp	;@3184F
	sub	sp, 6	;@31851
	push	si	;@31854
	push	di	;@31855
	mov	bx, word ptr [bp+6]	;@31856
	mov	es, word ptr ds:[83A2h]	;@31859
	mov	si, word ptr es:[bx+8]	;@3185D
	mov	di, word ptr es:[bx+0Ch]	;@31861
	mov	ax, word ptr es:[di+8]	;@31865
	mov	word ptr [bp-2], ax	;@31869
	mov	es, word ptr ds:[65B6h]	;@3186C
	mov	bx, word ptr es:[si]	;@31870
	test	byte ptr [bx+9EAh], 14h	;@31873
	jne	@@15	;@31878
	jmp	@@33	;@3187A
@@15:	test	byte ptr es:[si+2], 20h	;@3187D
	jne	@@16	;@31882
	jmp	@@33	;@31884
@@16:	mov	es, word ptr ds:[83A2h]	;@31887
	mov	bx, word ptr [bp+6]	;@3188B
	mov	word ptr es:[bx], 12h	;@3188E
	push	di	;@31893
	xor	ax, ax	;@31894
	push	ax	;@31896
	push	si	;@31897
	db	9Ah, 20h, 0, 8, 3	; lcall 0x308, 0x20	;@31898
	mov	di, ax	;@3189D
	mov	bx, word ptr [bp+6]	;@3189F
	mov	es, word ptr ds:[83A2h]	;@318A2
	mov	word ptr es:[bx+0Ch], ax	;@318A6
	mov	ax, word ptr es:[di+8]	;@318AA
	mov	word ptr [bp-2], ax	;@318AE
	push	si	;@318B1
	push	word ptr [bp-2]	;@318B2
	mov	al, 0	;@318B5
	push	ax	;@318B7
	db	9Ah, 2Ah, 0, 0D8h, 2	; lcall 0x2d8, 0x2a	;@318B8
	or	al, al	;@318BD
	je	@@17	;@318BF
	jmp	@@43	;@318C1
@@17:	push	di	;@318C4
	db	9Ah, 20h, 0, 30h, 5	; lcall 0x530, 0x20	;@318C5
	mov	di, ax	;@318CA
	mov	es, word ptr ds:[65B6h]	;@318CC
	mov	bx, word ptr [bp-2]	;@318D0
	cmp	word ptr es:[bx], 11h	;@318D3
	jne	@@20	;@318D7
	mov	ax, word ptr es:[bx+9]	;@318D9
	or	ax, word ptr es:[bx+0Bh]	;@318DD
	jne	@@20	;@318E1
	push	word ptr es:[si+7]	;@318E3
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@318E7
	or	ax, dx	;@318EC
	je	@@20	;@318EE
@@18:	mov	ax, 88h	;@318F0
	push	ax	;@318F3
	push	si	;@318F4
	db	9Ah, 43h, 0, 0C8h, 2	; lcall 0x2c8, 0x43	;@318F5
	push	dx	;@318FA
	push	ax	;@318FB
	push	word ptr [bp-2]	;@318FC
	db	9Ah, 43h, 0, 0C8h, 2	; lcall 0x2c8, 0x43	;@318FF
	push	dx	;@31904
	push	ax	;@31905
@@19:	push	word ptr [bp+6]	;@31906
	db	9Ah, 3Eh, 0, 0D8h, 2	; lcall 0x2d8, 0x3e	;@31909
	jmp	@@44	;@3190E
@@20:	push	di	;@31911
	db	9Ah, 0CAh, 0, 0D8h, 2	; lcall 0x2d8, 0xca	;@31912
	or	al, al	;@31917
	jne	@@21	;@31919
	push	di	;@3191B
	db	9Ah, 0A7h, 0, 0D8h, 2	; lcall 0x2d8, 0xa7	;@3191C
	or	al, al	;@31921
	jne	@@21	;@31923
	jmp	@@26	;@31925
@@21:	push	di	;@31928
	db	9Ah, 39h, 0, 0F8h, 1	; lcall 0x1f8, 0x39	;@31929
	mov	ah, 0	;@3192E
	or	ax, ax	;@31930
	je	@@22	;@31932
	jmp	@@26	;@31934
@@22:	mov	es, word ptr ds:[65B6h]	;@31937
	push	word ptr es:[si+7]	;@3193B
	push	word ptr [bp-2]	;@3193F
	mov	ax, 1	;@31942
	push	ax	;@31945
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@31946
	or	al, al	;@3194B
	jne	@@23	;@3194D
	mov	es, word ptr ds:[65B6h]	;@3194F
	push	word ptr es:[si+7]	;@31953
	push	word ptr [bp-2]	;@31957
	mov	al, 1	;@3195A
	push	ax	;@3195C
	db	9Ah, 0A2h, 0, 38h, 2	; lcall 0x238, 0xa2	;@3195D
	or	al, al	;@31962
	je	@@26	;@31964
@@23:	mov	bx, word ptr [bp+6]	;@31966
	mov	es, word ptr ds:[83A2h]	;@31969
	mov	bx, word ptr es:[bx+0Ah]	;@3196D
	cmp	word ptr es:[bx], 3Bh	;@31971
	jne	@@25	;@31975
	cmp	word ptr es:[di], 1	;@31977
	jne	@@25	;@3197B
	mov	bx, word ptr es:[di+0Ah]	;@3197D
	mov	es, word ptr ds:[662Ch]	;@31981
	mov	al, byte ptr es:[bx+7]	;@31985
	mov	ah, 0	;@31989
	sar	ax, 1	;@3198B
	sar	ax, 1	;@3198D
	sar	ax, 1	;@3198F
	cmp	ax, 6	;@31991
	jne	@@25	;@31994
	mov	ax, 13Bh	;@31996
@@24:	push	ax	;@31999
	mov	bx, word ptr [bp+6]	;@3199A
	mov	es, word ptr ds:[83A2h]	;@3199D
	mov	bx, word ptr es:[bx+0Ah]	;@319A1
	mov	bx, word ptr es:[bx+0Ch]	;@319A5
	push	word ptr es:[bx+0Eh]	;@319A9
	db	9Ah, 2Ah, 0, 88h, 2	; lcall 0x288, 0x2a	;@319AD
	jmp	@@28	;@319B2
@@25:	push	di	;@319B5
	db	9Ah, 2Ah, 0, 0F8h, 1	; lcall 0x1f8, 0x2a	;@319B6
	push	ax	;@319BB
	db	9Ah, 39h, 0, 30h, 5	; lcall 0x530, 0x39	;@319BC
	mov	di, ax	;@319C1
	push	si	;@319C3
	push	di	;@319C4
	mov	bx, word ptr [bp+6]	;@319C5
	mov	es, word ptr ds:[83A2h]	;@319C8
	push	word ptr es:[bx+0Ah]	;@319CC
	db	9Ah, 20h, 0, 0F8h, 1	; lcall 0x1f8, 0x20	;@319D0
	mov	bx, word ptr [bp+6]	;@319D5
	mov	es, word ptr ds:[83A2h]	;@319D8
	mov	word ptr es:[bx+0Ch], ax	;@319DC
	jmp	@@43	;@319E0
@@26:	push	di	;@319E3
	db	9Ah, 48h, 0, 30h, 5	; lcall 0x530, 0x48	;@319E4
	mov	di, ax	;@319E9
	mov	bx, word ptr [bp+6]	;@319EB
	mov	es, word ptr ds:[83A2h]	;@319EE
	mov	word ptr es:[bx+0Ch], ax	;@319F2
	mov	bx, word ptr es:[bx+0Ah]	;@319F6
	cmp	word ptr es:[bx], 3Bh	;@319FA
	jne	@@27	;@319FE
	mov	ax, 110h	;@31A00
	jmp	@@24	;@31A03
@@27:	mov	es, word ptr ds:[65B6h]	;@31A05
	mov	bx, word ptr es:[si+7]	;@31A09
	mov	bx, word ptr es:[bx]	;@31A0D
	test	byte ptr [bx+9EAh], 40h	;@31A10
	je	@@29	;@31A15
	mov	bx, word ptr es:[si+7]	;@31A17
	mov	bx, word ptr es:[bx+5]	;@31A1B
	mov	es, word ptr ds:[615Ah]	;@31A1F
	test	word ptr es:[bx+18h], 80h	;@31A23
	je	@@29	;@31A29
	mov	ax, 11Ah	;@31A2B
	push	ax	;@31A2E
	mov	es, word ptr ds:[65B6h]	;@31A2F
	push	word ptr es:[si+7]	;@31A33
	db	9Ah, 48h, 0, 0C8h, 2	; lcall 0x2c8, 0x48	;@31A37
@@28:	push	dx	;@31A3C
	push	ax	;@31A3D
	xor	ax, ax	;@31A3E
	xor	dx, dx	;@31A40
	push	ax	;@31A42
	push	dx	;@31A43
	jmp	@@19	;@31A44
@@29:	push	di	;@31A47
	db	9Ah, 0CAh, 0, 0D8h, 2	; lcall 0x2d8, 0xca	;@31A48
	or	al, al	;@31A4D
	je	@@32	;@31A4F
	mov	es, word ptr ds:[65B6h]	;@31A51
	mov	bx, word ptr es:[si+7]	;@31A55
	mov	al, byte ptr es:[bx+2]	;@31A59
	mov	ah, 0	;@31A5D
	test	ax, 1	;@31A5F
	jne	@@32	;@31A62
	mov	ax, 152h	;@31A64
	push	ax	;@31A67
	mov	bx, word ptr [bp+6]	;@31A68
	mov	es, word ptr ds:[83A2h]	;@31A6B
	mov	bx, word ptr es:[bx+0Ah]	;@31A6F
	cmp	word ptr es:[bx], 1	;@31A73
	jne	@@30	;@31A77
	mov	bx, word ptr [bp+6]	;@31A79
	mov	bx, word ptr es:[bx+0Ah]	;@31A7C
	push	word ptr es:[bx+0Ah]	;@31A80
	db	9Ah, 4Dh, 0, 88h, 2	; lcall 0x288, 0x4d	;@31A84
	jmp	short @@31	;@31A89
@@30:	mov	dx, ds	;@31A8B
	mov	ax, 0FEAh	;@31A8D
@@31:	push	dx	;@31A90
	push	ax	;@31A91
	xor	ax, ax	;@31A92
	xor	dx, dx	;@31A94
	push	ax	;@31A96
	push	dx	;@31A97
	mov	bx, word ptr [bp+6]	;@31A98
	mov	es, word ptr ds:[83A2h]	;@31A9B
	push	word ptr es:[bx+16h]	;@31A9F
	push	word ptr es:[bx+18h]	;@31AA3
	db	9Ah, 52h, 0, 88h, 2	; lcall 0x288, 0x52	;@31AA7
@@32:	mov	es, word ptr ds:[65B6h]	;@31AAC
	push	word ptr es:[si+7]	;@31AB0
	db	9Ah, 0C0h, 0, 0D8h, 2	; lcall 0x2d8, 0xc0	;@31AB4
	mov	word ptr [bp-4], ax	;@31AB9
	mov	ax, 5	;@31ABC
	push	ax	;@31ABF
	mov	bx, word ptr [bp+6]	;@31AC0
	mov	es, word ptr ds:[83A2h]	;@31AC3
	push	word ptr es:[bx+0Ah]	;@31AC7
	push	word ptr [bp-4]	;@31ACB
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@31ACE
	push	ax	;@31AD3
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@31AD4
	mov	word ptr [bp-6], ax	;@31AD9
	add	ax, 14h	;@31ADC
	push	word ptr ds:[83A2h]	;@31ADF
	push	ax	;@31AE3
	mov	bx, word ptr [bp+6]	;@31AE4
	mov	es, word ptr ds:[83A2h]	;@31AE7
	mov	ax, word ptr es:[bx+0Ah]	;@31AEB
	add	ax, 14h	;@31AEF
	push	word ptr ds:[83A2h]	;@31AF2
	push	ax	;@31AF6
	mov	cx, 6	;@31AF7
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@31AFA
	push	word ptr [bp-4]	;@31AFF
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@31B02
	mov	bx, word ptr [bp+6]	;@31B07
	mov	es, word ptr ds:[83A2h]	;@31B0A
	mov	word ptr es:[bx+0Ah], ax	;@31B0E
	and	byte ptr es:[bx+6], 0FEh	;@31B12
	mov	word ptr es:[bx], 47h	;@31B17
	push	word ptr [bp+6]	;@31B1C
	push	word ptr [bp-6]	;@31B1F
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@31B22
	push	ax	;@31B27
	xor	ax, ax	;@31B28
	push	ax	;@31B2A
	push	ax	;@31B2B
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@31B2C
	jmp	@@44	;@31B31
@@33:	push	di	;@31B34
	db	9Ah, 48h, 0, 30h, 5	; lcall 0x530, 0x48	;@31B35
	mov	di, ax	;@31B3A
	mov	bx, word ptr [bp+6]	;@31B3C
	mov	es, word ptr ds:[83A2h]	;@31B3F
	mov	word ptr es:[bx+0Ch], ax	;@31B43
	mov	ax, word ptr es:[di+8]	;@31B47
	mov	word ptr [bp-2], ax	;@31B4B
	mov	bx, word ptr es:[bx+8]	;@31B4E
	mov	es, word ptr ds:[65B6h]	;@31B52
	cmp	word ptr es:[bx], 15h	;@31B56
	jne	@@34	;@31B5A
	push	si	;@31B5C
	push	word ptr [bp-2]	;@31B5D
	mov	ax, 1	;@31B60
	push	ax	;@31B63
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@31B64
	mov	ah, 0	;@31B69
	or	ax, ax	;@31B6B
	jne	@@34	;@31B6D
	mov	ax, 150h	;@31B6F
	push	ax	;@31B72
	push	si	;@31B73
	db	9Ah, 43h, 0, 0C8h, 2	; lcall 0x2c8, 0x43	;@31B74
	push	dx	;@31B79
	push	ax	;@31B7A
	push	word ptr [bp-2]	;@31B7B
	db	9Ah, 43h, 0, 0C8h, 2	; lcall 0x2c8, 0x43	;@31B7E
	push	dx	;@31B83
	push	ax	;@31B84
	mov	bx, word ptr [bp+6]	;@31B85
	mov	es, word ptr ds:[83A2h]	;@31B88
	push	word ptr es:[bx+16h]	;@31B8C
	xor	ax, ax	;@31B90
	push	ax	;@31B92
	db	9Ah, 52h, 0, 88h, 2	; lcall 0x288, 0x52	;@31B93
@@34:	push	si	;@31B98
	push	word ptr [bp-2]	;@31B99
	mov	al, 1	;@31B9C
	push	ax	;@31B9E
	mov	bx, word ptr [bp+6]	;@31B9F
	mov	es, word ptr ds:[83A2h]	;@31BA2
	push	word ptr es:[bx+16h]	;@31BA6
	push	word ptr es:[bx+18h]	;@31BAA
	db	9Ah, 25h, 0, 8, 3	; lcall 0x308, 0x25	;@31BAE
	mov	word ptr [bp-4], ax	;@31BB3
	cmp	word ptr [bp-4], 0	;@31BB6
	jne	@@35	;@31BBA
	jmp	@@38	;@31BBC
@@35:	mov	bx, word ptr [bp-4]	;@31BBF
	mov	es, word ptr ds:[662Ch]	;@31BC2
	cmp	word ptr es:[bx+0Fh], 3	;@31BC6
	jne	@@38	;@31BCB
	mov	bx, word ptr [bp+6]	;@31BCD
	mov	es, word ptr ds:[83A2h]	;@31BD0
	mov	bx, word ptr es:[bx+0Ch]	;@31BD4
	cmp	word ptr es:[bx], 36h	;@31BD8
	je	@@36	;@31BDC
	push	si	;@31BDE
	mov	al, 0	;@31BDF
	push	ax	;@31BE1
	db	9Ah, 3Eh, 0, 38h, 2	; lcall 0x238, 0x3e	;@31BE2
	or	ax, ax	;@31BE7
	je	@@37	;@31BE9
	mov	bx, word ptr [bp+6]	;@31BEB
	mov	es, word ptr ds:[83A2h]	;@31BEE
	push	word ptr es:[bx+0Ch]	;@31BF2
	db	9Ah, 0CAh, 0, 0D8h, 2	; lcall 0x2d8, 0xca	;@31BF6
	or	al, al	;@31BFB
	jne	@@37	;@31BFD
	mov	bx, word ptr [bp+6]	;@31BFF
	mov	es, word ptr ds:[83A2h]	;@31C02
	push	word ptr es:[bx+0Ch]	;@31C06
	db	9Ah, 0A7h, 0, 0D8h, 2	; lcall 0x2d8, 0xa7	;@31C0A
	or	al, al	;@31C0F
	jne	@@37	;@31C11
@@36:	push	si	;@31C13
	push	word ptr [bp-2]	;@31C14
	mov	ax, 2	;@31C17
	push	ax	;@31C1A
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@31C1B
	or	al, al	;@31C20
	jne	@@38	;@31C22
	push	si	;@31C24
	push	word ptr [bp-2]	;@31C25
	mov	al, 1	;@31C28
	push	ax	;@31C2A
	db	9Ah, 0A2h, 0, 38h, 2	; lcall 0x238, 0xa2	;@31C2B
	or	al, al	;@31C30
	jne	@@38	;@31C32
@@37:	push	ss	;@31C34
	lea	ax, [bp+6]	;@31C35
	push	ax	;@31C38
	xor	ax, ax	;@31C39
	push	ax	;@31C3B
	push	ax	;@31C3C
	db	9Ah, 20h, 0, 50h, 2	; lcall 0x250, 0x20	;@31C3D
	or	al, al	;@31C42
	je	@@38	;@31C44
	jmp	@@43	;@31C46
@@38:	push	si	;@31C49
	push	word ptr [bp-2]	;@31C4A
	mov	al, 1	;@31C4D
	push	ax	;@31C4F
	db	9Ah, 0A2h, 0, 38h, 2	; lcall 0x238, 0xa2	;@31C50
	or	al, al	;@31C55
	je	@@39	;@31C57
	mov	bx, word ptr [bp+6]	;@31C59
	mov	es, word ptr ds:[83A2h]	;@31C5C
	push	word ptr es:[bx+0Ch]	;@31C60
	db	9Ah, 2Ah, 0, 0F8h, 1	; lcall 0x1f8, 0x2a	;@31C64
	mov	word ptr [bp-6], ax	;@31C69
	push	word ptr [bp-6]	;@31C6C
	push	word ptr [bp-2]	;@31C6F
	xor	ax, ax	;@31C72
	push	ax	;@31C74
	push	si	;@31C75
	mov	al, 0	;@31C76
	push	ax	;@31C78
	push	ax	;@31C79
	db	9Ah, 25h, 0, 30h, 5	; lcall 0x530, 0x25	;@31C7A
	mov	word ptr [bp-6], ax	;@31C7F
	push	word ptr [bp-6]	;@31C82
	xor	ax, ax	;@31C85
	push	ax	;@31C87
	push	ax	;@31C88
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@31C89
	push	ax	;@31C8E
	db	9Ah, 3Eh, 0, 0F8h, 1	; lcall 0x1f8, 0x3e	;@31C8F
	mov	bx, word ptr [bp+6]	;@31C94
	mov	es, word ptr ds:[83A2h]	;@31C97
	mov	word ptr es:[bx+0Ch], ax	;@31C9B
@@39:	mov	es, word ptr ds:[83A2h]	;@31C9F
	mov	bx, word ptr [bp+6]	;@31CA3
	mov	word ptr es:[bx], 12h	;@31CA6
	mov	bx, word ptr es:[bx+8]	;@31CAB
	mov	es, word ptr ds:[65B6h]	;@31CAF
	mov	bx, word ptr es:[bx]	;@31CB3
	test	byte ptr [bx+9EAh], 7	;@31CB6
	je	@@40	;@31CBB
	mov	bx, word ptr [bp+6]	;@31CBD
	mov	es, word ptr ds:[83A2h]	;@31CC0
	mov	bx, word ptr es:[bx+0Ch]	;@31CC4
	mov	bx, word ptr es:[bx+8]	;@31CC8
	mov	es, word ptr ds:[65B6h]	;@31CCC
	mov	bx, word ptr es:[bx]	;@31CD0
	test	byte ptr [bx+9EAh], 40h	;@31CD3
	je	@@40	;@31CD8
	mov	bx, word ptr [bp+6]	;@31CDA
	mov	es, word ptr ds:[83A2h]	;@31CDD
	push	word ptr es:[bx+0Ch]	;@31CE1
	mov	ax, 7	;@31CE5
	push	ax	;@31CE8
	push	si	;@31CE9
	db	9Ah, 20h, 0, 8, 3	; lcall 0x308, 0x20	;@31CEA
	mov	bx, word ptr [bp+6]	;@31CEF
	mov	es, word ptr ds:[83A2h]	;@31CF2
	mov	word ptr es:[bx+0Ch], ax	;@31CF6
	mov	bx, word ptr es:[bx+0Ch]	;@31CFA
	mov	ax, word ptr es:[bx+8]	;@31CFE
	mov	word ptr [bp-2], ax	;@31D02
@@40:	mov	es, word ptr ds:[65B6h]	;@31D05
	cmp	word ptr es:[si], 12h	;@31D09
	je	@@41	;@31D0D
	mov	bx, word ptr es:[si]	;@31D0F
	mov	al, byte ptr [bx+9EAh]	;@31D12
	mov	ah, 0	;@31D16
	test	ax, 40h	;@31D18
	jne	@@42	;@31D1B
	push	si	;@31D1D
	push	word ptr [bp-2]	;@31D1E
	mov	al, 0	;@31D21
	push	ax	;@31D23
	db	9Ah, 2Ah, 0, 0D8h, 2	; lcall 0x2d8, 0x2a	;@31D24
	mov	ah, 0	;@31D29
	or	ax, ax	;@31D2B
	jne	@@42	;@31D2D
@@41:	jmp	@@18	;@31D2F
@@42:	push	si	;@31D32
	mov	bx, word ptr [bp+6]	;@31D33
	mov	es, word ptr ds:[83A2h]	;@31D36
	push	word ptr es:[bx+0Ch]	;@31D3A
	db	9Ah, 5Ch, 0, 0F8h, 1	; lcall 0x1f8, 0x5c	;@31D3E
	push	ax	;@31D43
	mov	bx, word ptr [bp+6]	;@31D44
	mov	es, word ptr ds:[83A2h]	;@31D47
	push	word ptr es:[bx+0Ah]	;@31D4B
	db	9Ah, 20h, 0, 0F8h, 1	; lcall 0x1f8, 0x20	;@31D4F
	mov	bx, word ptr [bp+6]	;@31D54
	mov	es, word ptr ds:[83A2h]	;@31D57
	mov	word ptr es:[bx+0Ch], ax	;@31D5B
	push	ss	;@31D5F
	lea	ax, [bp+6]	;@31D60
	push	ax	;@31D63
	db	9Ah, 52h, 0, 0E0h, 1	; lcall 0x1e0, 0x52	;@31D64
@@43:	mov	ax, word ptr [bp+6]	;@31D69
@@44:	pop	di	;@31D6C
	pop	si	;@31D6D
	mov	sp, bp	;@31D6E
	pop	bp	;@31D70
	retf	2	;@31D71
	push	bp	;@31D74
	mov	bp, sp	;@31D75
	sub	sp, 0Ch	;@31D77
	push	si	;@31D7A
	push	di	;@31D7B
	mov	bx, word ptr [bp+8]	;@31D7C
	mov	es, word ptr ds:[83A2h]	;@31D7F
	mov	si, word ptr es:[bx+8]	;@31D83
	mov	di, word ptr es:[bx+0Ch]	;@31D87
	mov	ax, word ptr es:[di+8]	;@31D8B
	mov	word ptr [bp-4], ax	;@31D8F
	mov	es, word ptr ds:[65B6h]	;@31D92
	mov	bx, word ptr es:[si]	;@31D96
	test	byte ptr [bx+9EAh], 14h	;@31D99
	je	@@45	;@31D9E
	test	byte ptr es:[si+2], 20h	;@31DA0
	je	@@45	;@31DA5
	push	di	;@31DA7
	xor	ax, ax	;@31DA8
	push	ax	;@31DAA
	push	si	;@31DAB
	db	9Ah, 20h, 0, 8, 3	; lcall 0x308, 0x20	;@31DAC
	mov	di, ax	;@31DB1
	mov	bx, word ptr [bp+8]	;@31DB3
	mov	es, word ptr ds:[83A2h]	;@31DB6
	mov	word ptr es:[bx+0Ch], ax	;@31DBA
	mov	ax, word ptr es:[di+8]	;@31DBE
	mov	word ptr [bp-4], ax	;@31DC2
@@45:	mov	es, word ptr ds:[65B6h]	;@31DC5
	mov	bx, word ptr es:[si]	;@31DC9
	test	byte ptr [bx+9EAh], 14h	;@31DCC
	jne	@@46	;@31DD1
	jmp	@@58	;@31DD3
@@46:	test	byte ptr es:[si+2], 20h	;@31DD6
	jne	@@47	;@31DDB
	jmp	@@58	;@31DDD
@@47:	push	si	;@31DE0
	push	word ptr [bp-4]	;@31DE1
	mov	al, 0	;@31DE4
	push	ax	;@31DE6
	db	9Ah, 2Ah, 0, 0D8h, 2	; lcall 0x2d8, 0x2a	;@31DE7
	mov	ah, 0	;@31DEC
	or	ax, ax	;@31DEE
	je	@@48	;@31DF0
	jmp	@@58	;@31DF2
@@48:	push	di	;@31DF5
	db	9Ah, 48h, 0, 30h, 5	; lcall 0x530, 0x48	;@31DF6
	push	ax	;@31DFB
	db	9Ah, 20h, 0, 30h, 5	; lcall 0x530, 0x20	;@31DFC
	mov	di, ax	;@31E01
	push	di	;@31E03
	db	9Ah, 0CAh, 0, 0D8h, 2	; lcall 0x2d8, 0xca	;@31E04
	mov	ah, 0	;@31E09
	or	ax, ax	;@31E0B
	jne	@@50	;@31E0D
	mov	ax, 10Dh	;@31E0F
@@49:	push	ax	;@31E12
	push	word ptr [bp+8]	;@31E13
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@31E16
	jmp	@@78	;@31E1B
@@50:	mov	word ptr [bp-2], di	;@31E1E
	jmp	short @@52	;@31E21
@@51:	mov	bx, word ptr [bp-2]	;@31E23
	mov	es, word ptr ds:[83A2h]	;@31E26
	mov	ax, word ptr es:[bx+0Ch]	;@31E2A
	mov	word ptr [bp-2], ax	;@31E2E
@@52:	mov	es, word ptr ds:[83A2h]	;@31E31
	mov	bx, word ptr [bp-2]	;@31E35
	cmp	word ptr es:[bx], 2Ah	;@31E38
	je	@@51	;@31E3C
	push	di	;@31E3E
	db	9Ah, 0A7h, 0, 0D8h, 2	; lcall 0x2d8, 0xa7	;@31E3F
	or	al, al	;@31E44
	je	@@53	;@31E46
	mov	ax, 12Dh	;@31E48
	jmp	@@49	;@31E4B
@@53:	mov	es, word ptr ds:[83A2h]	;@31E4D
	mov	bx, word ptr [bp-2]	;@31E51
	cmp	word ptr es:[bx], 1	;@31E54
	jne	@@54	;@31E58
	mov	bx, word ptr es:[bx+0Ah]	;@31E5A
	mov	es, word ptr ds:[662Ch]	;@31E5E
	mov	al, byte ptr es:[bx+7]	;@31E62
	mov	ah, 0	;@31E66
	sar	ax, 1	;@31E68
	sar	ax, 1	;@31E6A
	sar	ax, 1	;@31E6C
	cmp	ax, 5	;@31E6E
	jne	@@54	;@31E71
	mov	ax, 0D9h	;@31E73
	push	ax	;@31E76
	mov	bx, word ptr [bp-2]	;@31E77
	mov	es, word ptr ds:[83A2h]	;@31E7A
	push	word ptr es:[bx+0Ah]	;@31E7E
	db	9Ah, 4Dh, 0, 88h, 2	; lcall 0x288, 0x4d	;@31E82
	push	dx	;@31E87
	push	ax	;@31E88
	xor	ax, ax	;@31E89
	xor	dx, dx	;@31E8B
	push	ax	;@31E8D
	push	dx	;@31E8E
	push	word ptr [bp+8]	;@31E8F
	db	9Ah, 3Eh, 0, 0D8h, 2	; lcall 0x2d8, 0x3e	;@31E92
	jmp	@@78	;@31E97
@@54:	mov	es, word ptr ds:[65B6h]	;@31E9A
	push	word ptr es:[si+7]	;@31E9E
	push	word ptr [bp-4]	;@31EA2
	mov	ax, 1	;@31EA5
	push	ax	;@31EA8
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@31EA9
	or	al, al	;@31EAE
	jne	@@56	;@31EB0
	mov	es, word ptr ds:[65B6h]	;@31EB2
	mov	bx, word ptr [bp-4]	;@31EB6
	mov	bx, word ptr es:[bx]	;@31EB9
	test	byte ptr [bx+9EAh], 14h	;@31EBC
	je	@@55	;@31EC1
	push	word ptr es:[si+7]	;@31EC3
	push	word ptr [bp-4]	;@31EC7
	mov	al, 0	;@31ECA
	push	ax	;@31ECC
	db	9Ah, 2Ah, 0, 0D8h, 2	; lcall 0x2d8, 0x2a	;@31ECD
	or	al, al	;@31ED2
	jne	@@56	;@31ED4
@@55:	mov	es, word ptr ds:[65B6h]	;@31ED6
	push	word ptr es:[si+7]	;@31EDA
	push	word ptr [bp-4]	;@31EDE
	mov	al, 1	;@31EE1
	push	ax	;@31EE3
	db	9Ah, 0A2h, 0, 38h, 2	; lcall 0x238, 0xa2	;@31EE4
	or	al, al	;@31EE9
	je	@@57	;@31EEB
@@56:	push	si	;@31EED
	push	di	;@31EEE
	db	9Ah, 2Ah, 0, 0F8h, 1	; lcall 0x1f8, 0x2a	;@31EEF
	push	ax	;@31EF4
	db	9Ah, 39h, 0, 30h, 5	; lcall 0x530, 0x39	;@31EF5
	push	ax	;@31EFA
	xor	ax, ax	;@31EFB
	push	ax	;@31EFD
	jmp	@@71	;@31EFE
@@57:	jmp	@@69	;@31F01
@@58:	mov	es, word ptr ds:[65B6h]	;@31F04
	mov	bx, word ptr es:[si]	;@31F08
	test	byte ptr [bx+9EAh], 14h	;@31F0B
	je	@@59	;@31F10
	test	byte ptr es:[si+2], 20h	;@31F12
	jne	@@60	;@31F17
@@59:	mov	bx, word ptr [bp+8]	;@31F19
	mov	es, word ptr ds:[83A2h]	;@31F1C
	push	word ptr es:[bx+0Ch]	;@31F20
	db	9Ah, 48h, 0, 0F8h, 1	; lcall 0x1f8, 0x48	;@31F24
	mov	di, ax	;@31F29
	mov	bx, word ptr [bp+8]	;@31F2B
	mov	es, word ptr ds:[83A2h]	;@31F2E
	mov	word ptr es:[bx+0Ch], ax	;@31F32
	mov	ax, word ptr es:[di+8]	;@31F36
	mov	word ptr [bp-4], ax	;@31F3A
@@60:	mov	es, word ptr ds:[65B6h]	;@31F3D
	cmp	word ptr es:[si], 15h	;@31F41
	jne	@@61	;@31F45
	push	word ptr [bp-4]	;@31F47
	push	si	;@31F4A
	mov	ax, 1	;@31F4B
	push	ax	;@31F4E
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@31F4F
	mov	ah, 0	;@31F54
	or	ax, ax	;@31F56
	jne	@@61	;@31F58
	mov	ax, 150h	;@31F5A
	push	ax	;@31F5D
	push	si	;@31F5E
	db	9Ah, 43h, 0, 0C8h, 2	; lcall 0x2c8, 0x43	;@31F5F
	push	dx	;@31F64
	push	ax	;@31F65
	push	word ptr [bp-4]	;@31F66
	db	9Ah, 43h, 0, 0C8h, 2	; lcall 0x2c8, 0x43	;@31F69
	push	dx	;@31F6E
	push	ax	;@31F6F
	mov	bx, word ptr [bp+8]	;@31F70
	mov	es, word ptr ds:[83A2h]	;@31F73
	push	word ptr es:[bx+16h]	;@31F77
	xor	ax, ax	;@31F7B
	push	ax	;@31F7D
	db	9Ah, 52h, 0, 88h, 2	; lcall 0x288, 0x52	;@31F7E
@@61:	mov	es, word ptr ds:[65B6h]	;@31F83
	mov	bx, word ptr es:[si]	;@31F87
	test	byte ptr [bx+9EAh], 40h	;@31F8A
	jne	@@62	;@31F8F
	mov	bx, word ptr [bp-4]	;@31F91
	mov	bx, word ptr es:[bx]	;@31F94
	test	byte ptr [bx+9EAh], 40h	;@31F97
	jne	@@62	;@31F9C
	jmp	@@68	;@31F9E
@@62:	mov	es, word ptr ds:[65B6h]	;@31FA1
	mov	bx, word ptr es:[si]	;@31FA5
	test	byte ptr [bx+9EAh], 7	;@31FA8
	je	@@64	;@31FAD
	mov	bx, word ptr [bp-4]	;@31FAF
	mov	bx, word ptr es:[bx]	;@31FB2
	test	byte ptr [bx+9EAh], 40h	;@31FB5
	je	@@64	;@31FBA
	push	di	;@31FBC
	mov	ax, 7	;@31FBD
	push	ax	;@31FC0
	push	si	;@31FC1
	db	9Ah, 20h, 0, 8, 3	; lcall 0x308, 0x20	;@31FC2
@@63:	mov	di, ax	;@31FC7
	jmp	@@68	;@31FC9
@@64:	push	ss	;@31FCC
	lea	ax, [bp+8]	;@31FCD
	push	ax	;@31FD0
	db	9Ah, 52h, 0, 0E0h, 1	; lcall 0x1e0, 0x52	;@31FD1
	or	al, al	;@31FD6
	je	@@65	;@31FD8
	push	word ptr [bp+8]	;@31FDA
	mov	bx, word ptr ds:[65B4h]	;@31FDD
	mov	es, word ptr ds:[7A46h]	;@31FE1
	push	word ptr es:[bx+10h]	;@31FE5
	push	word ptr [bp+6]	;@31FE9
	db	9Ah, 61h, 0, 38h, 2	; lcall 0x238, 0x61	;@31FEC
	push	ax	;@31FF1
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@31FF2
	mov	word ptr [bp+8], ax	;@31FF7
	push	word ptr [bp+8]	;@31FFA
	jmp	@@67	;@31FFD
@@65:	push	si	;@32000
	push	word ptr [bp-4]	;@32001
	mov	al, 1	;@32004
	push	ax	;@32006
	mov	bx, word ptr [bp+8]	;@32007
	mov	es, word ptr ds:[83A2h]	;@3200A
	push	word ptr es:[bx+16h]	;@3200E
	push	word ptr es:[bx+18h]	;@32012
	db	9Ah, 25h, 0, 8, 3	; lcall 0x308, 0x25	;@32016
	mov	word ptr [bp-6], ax	;@3201B
	cmp	word ptr [bp-6], 0	;@3201E
	je	@@66	;@32022
	mov	bx, word ptr [bp-6]	;@32024
	mov	es, word ptr ds:[662Ch]	;@32027
	cmp	word ptr es:[bx+0Fh], 3	;@3202B
	je	@@66	;@32030
	push	si	;@32032
	push	di	;@32033
	mov	bx, word ptr [bp+8]	;@32034
	mov	es, word ptr ds:[83A2h]	;@32037
	push	word ptr es:[bx+0Ah]	;@3203B
	db	9Ah, 20h, 0, 0F8h, 1	; lcall 0x1f8, 0x20	;@3203F
	jmp	@@63	;@32044
@@66:	mov	es, word ptr ds:[65B6h]	;@32046
	mov	bx, word ptr es:[si]	;@3204A
	test	byte ptr [bx+9EAh], 40h	;@3204D
	je	@@68	;@32052
	test	byte ptr es:[si+2], 4	;@32054
	je	@@68	;@32059
	mov	bx, word ptr [bp+8]	;@3205B
	mov	es, word ptr ds:[83A2h]	;@3205E
	push	word ptr es:[bx+0Ah]	;@32062
	push	si	;@32066
	push	di	;@32067
	xor	ax, ax	;@32068
	push	ax	;@3206A
	db	9Ah, 0B6h, 0, 0D8h, 2	; lcall 0x2d8, 0xb6	;@3206B
	push	ax	;@32070
	db	9Ah, 5Ch, 0, 38h, 2	; lcall 0x238, 0x5c	;@32071
	mov	word ptr [bp-2], ax	;@32076
	push	word ptr [bp+8]	;@32079
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@3207C
	push	word ptr [bp-2]	;@32081
	mov	bx, word ptr ds:[65B4h]	;@32084
	mov	es, word ptr ds:[7A46h]	;@32088
	push	word ptr es:[bx+10h]	;@3208C
	push	word ptr [bp+6]	;@32090
	db	9Ah, 61h, 0, 38h, 2	; lcall 0x238, 0x61	;@32093
	push	ax	;@32098
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@32099
	mov	word ptr [bp-2], ax	;@3209E
	push	word ptr [bp-2]	;@320A1
@@67:	xor	ax, ax	;@320A4
	push	ax	;@320A6
	push	ax	;@320A7
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@320A8
	jmp	@@78	;@320AD
@@68:	mov	es, word ptr ds:[65B6h]	;@320B0
	cmp	word ptr es:[si], 0Ch	;@320B4
	je	@@70	;@320B8
	push	si	;@320BA
	mov	es, word ptr ds:[83A2h]	;@320BB
	push	word ptr es:[di+8]	;@320BF
	mov	al, 0	;@320C3
	push	ax	;@320C5
	db	9Ah, 2Ah, 0, 0D8h, 2	; lcall 0x2d8, 0x2a	;@320C6
	mov	ah, 0	;@320CB
	or	ax, ax	;@320CD
	jne	@@70	;@320CF
@@69:	mov	ax, 98h	;@320D1
	jmp	@@49	;@320D4
@@70:	push	si	;@320D7
	push	di	;@320D8
	mov	bx, word ptr [bp+8]	;@320D9
	mov	es, word ptr ds:[83A2h]	;@320DC
	push	word ptr es:[bx+0Ah]	;@320E0
@@71:	db	9Ah, 20h, 0, 0F8h, 1	; lcall 0x1f8, 0x20	;@320E4
	mov	bx, word ptr [bp+8]	;@320E9
	mov	es, word ptr ds:[83A2h]	;@320EC
	mov	word ptr es:[bx+0Ch], ax	;@320F0
	mov	es, word ptr ds:[83A2h]	;@320F4
	mov	bx, word ptr [bp+8]	;@320F8
	mov	word ptr es:[bx], 12h	;@320FB
	cmp	word ptr es:[bx+0Ah], 0	;@32100
	jne	@@72	;@32105
	mov	ax, word ptr [bp+8]	;@32107
	mov	word ptr [bp-2], ax	;@3210A
	mov	ax, word ptr es:[bx+0Ch]	;@3210D
	mov	word ptr [bp+8], ax	;@32111
	push	word ptr [bp-2]	;@32114
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@32117
	jmp	short @@73	;@3211C
@@72:	push	ss	;@3211E
	lea	ax, [bp+8]	;@3211F
	push	ax	;@32122
	db	9Ah, 52h, 0, 0E0h, 1	; lcall 0x1e0, 0x52	;@32123
@@73:	mov	bx, word ptr ds:[65B4h]	;@32128
	mov	es, word ptr ds:[7A46h]	;@3212C
	push	word ptr es:[bx+10h]	;@32130
	push	word ptr [bp+6]	;@32134
	db	9Ah, 61h, 0, 38h, 2	; lcall 0x238, 0x61	;@32137
	mov	word ptr [bp-8], ax	;@3213C
	cmp	word ptr [bp-8], 0	;@3213F
	jne	@@74	;@32143
	jmp	@@77	;@32145
@@74:	mov	es, word ptr ds:[65B6h]	;@32148
	mov	bx, word ptr es:[si]	;@3214C
	mov	al, byte ptr [bx+9EAh]	;@3214F
	mov	ah, 0	;@32153
	test	ax, 40h	;@32155
	jne	@@75	;@32158
	mov	es, word ptr ds:[83A2h]	;@3215A
	mov	bx, word ptr [bp+8]	;@3215E
	cmp	word ptr es:[bx], 12h	;@32161
	je	@@75	;@32165
	push	word ptr es:[bx+8]	;@32167
	db	9Ah, 0C0h, 0, 0D8h, 2	; lcall 0x2d8, 0xc0	;@3216B
	mov	word ptr [bp-0Ah], ax	;@32170
	mov	ax, 5	;@32173
	push	ax	;@32176
	push	word ptr [bp-0Ah]	;@32177
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@3217A
	push	ax	;@3217F
	push	word ptr [bp+8]	;@32180
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@32183
	mov	word ptr [bp-0Ch], ax	;@32188
	push	word ptr [bp-0Ch]	;@3218B
	push	word ptr [bp-8]	;@3218E
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@32191
	mov	word ptr [bp-0Ch], ax	;@32196
	push	word ptr [bp-0Ch]	;@32199
	push	word ptr [bp-0Ah]	;@3219C
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@3219F
	push	ax	;@321A4
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@321A5
	mov	word ptr [bp+8], ax	;@321AA
	jmp	short @@76	;@321AD
@@75:	push	word ptr [bp+8]	;@321AF
	push	word ptr [bp-8]	;@321B2
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@321B5
	mov	word ptr [bp+8], ax	;@321BA
@@76:	push	word ptr [bp+8]	;@321BD
	push	si	;@321C0
	xor	ax, ax	;@321C1
	push	ax	;@321C3
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@321C4
	mov	word ptr [bp+8], ax	;@321C9
@@77:	mov	ax, word ptr [bp+8]	;@321CC
@@78:	pop	di	;@321CF
	pop	si	;@321D0
	mov	sp, bp	;@321D1
	pop	bp	;@321D3
	retf	4	;@321D4
RESOLVE_CONVERSION_MEMBER:	push	bp	;@321D7
	mov	bp, sp	;@321D8
	sub	sp, 6	;@321DA
	push	si	;@321DD
	push	di	;@321DE
	mov	bx, word ptr [bp+6]	;@321DF
	mov	es, word ptr ds:[83A2h]	;@321E2
	mov	si, word ptr es:[bx+0Ch]	;@321E6
	cmp	word ptr es:[si+0Ch], 0	;@321EA
	jne	@@1	;@321EF
	mov	bx, word ptr es:[bx+0Ah]	;@321F1
	mov	ax, word ptr es:[bx+8]	;@321F5
	jmp	short @@2	;@321F9
@@1:	mov	es, word ptr ds:[83A2h]	;@321FB
	mov	ax, word ptr es:[si+0Ch]	;@321FF
@@2:	mov	word ptr [bp-4], ax	;@32203
	mov	es, word ptr ds:[83A2h]	;@32206
	push	word ptr es:[si+0Eh]	;@3220A
	push	word ptr [bp-4]	;@3220E
	mov	al, 1	;@32211
	push	ax	;@32213
	push	word ptr es:[si+16h]	;@32214
	push	word ptr es:[si+18h]	;@32218
	db	9Ah, 25h, 0, 8, 3	; lcall 0x308, 0x25	;@3221C
	mov	word ptr [bp-2], ax	;@32221
	cmp	word ptr [bp-2], 0	;@32224
	je	@@3	;@32228
	mov	bx, word ptr [bp-2]	;@3222A
	mov	es, word ptr ds:[662Ch]	;@3222D
	cmp	word ptr es:[bx+0Fh], 2	;@32231
	je	@@4	;@32236
@@3:	mov	ax, 12h	;@32238
	push	ax	;@3223B
	db	9Ah, 2Fh, 0, 28h, 3	; lcall 0x328, 0x2f	;@3223C
	mov	word ptr [bp-6], ax	;@32241
	mov	es, word ptr ds:[83A2h]	;@32244
	mov	ax, word ptr es:[si+0Eh]	;@32248
	mov	bx, word ptr [bp-6]	;@3224C
	mov	es, word ptr ds:[65B6h]	;@3224F
	mov	word ptr es:[bx+7], ax	;@32253
	mov	ax, 0D1h	;@32257
	push	ax	;@3225A
	mov	es, word ptr ds:[83A2h]	;@3225B
	push	word ptr es:[si+0Ah]	;@3225F
	push	word ptr es:[si+10h]	;@32263
	push	word ptr [bp-6]	;@32267
	push	word ptr [bp-4]	;@3226A
	db	9Ah, 2Fh, 0, 0C8h, 2	; lcall 0x2c8, 0x2f	;@3226D
	push	dx	;@32272
	push	ax	;@32273
	push	word ptr [bp-4]	;@32274
	db	9Ah, 48h, 0, 0C8h, 2	; lcall 0x2c8, 0x48	;@32277
	push	dx	;@3227C
	push	ax	;@3227D
	push	word ptr [bp+6]	;@3227E
	db	9Ah, 3Eh, 0, 0D8h, 2	; lcall 0x2d8, 0x3e	;@32281
	jmp	short @@5	;@32286
@@4:	push	word ptr [bp-2]	;@32288
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@3228B
	mov	di, ax	;@32290
	add	ax, 14h	;@32292
	push	word ptr ds:[83A2h]	;@32295
	push	ax	;@32299
	mov	ax, si	;@3229A
	add	ax, 14h	;@3229C
	push	word ptr ds:[83A2h]	;@3229F
	push	ax	;@322A3
	mov	cx, 6	;@322A4
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@322A7
	mov	bx, word ptr [bp-2]	;@322AC
	mov	es, word ptr ds:[662Ch]	;@322AF
	mov	ax, word ptr es:[bx+4]	;@322B3
	mov	es, word ptr ds:[83A2h]	;@322B7
	mov	word ptr es:[di+8], ax	;@322BB
	mov	ax, word ptr es:[si+0Ch]	;@322BF
	mov	word ptr es:[di+0Eh], ax	;@322C3
	or	byte ptr es:[di+6], 1	;@322C7
	push	si	;@322CC
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@322CD
	mov	bx, word ptr [bp+6]	;@322D2
	mov	es, word ptr ds:[83A2h]	;@322D5
	mov	word ptr es:[bx+0Ch], di	;@322D9
	mov	ax, word ptr [bp+6]	;@322DD
@@5:	pop	di	;@322E0
	pop	si	;@322E1
	mov	sp, bp	;@322E2
	pop	bp	;@322E4
	retf	2	;@322E5
	push	bp	;@322E8
	mov	bp, sp	;@322E9
	sub	sp, 10h	;@322EB
	push	si	;@322EE
	push	di	;@322EF
	mov	si, word ptr [bp+8]	;@322F0
	mov	word ptr [bp-2], 0	;@322F3
	mov	es, word ptr ds:[83A2h]	;@322F8
	mov	di, word ptr es:[si+0Ch]	;@322FC
	mov	ax, word ptr es:[si+0Ah]	;@32300
	mov	word ptr [bp-4], ax	;@32304
	mov	bx, word ptr [bp-4]	;@32307
	mov	ax, word ptr es:[bx+8]	;@3230A
	mov	word ptr [bp-6], ax	;@3230E
	mov	word ptr [bp-8], 0	;@32311
	mov	word ptr [bp-0Ch], 0	;@32316
	cmp	word ptr es:[di], 0	;@3231B
	jne	@@6	;@3231F
	xor	ax, ax	;@32321
	push	ax	;@32323
	push	si	;@32324
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@32325
	jmp	@@34	;@3232A
@@6:	mov	es, word ptr ds:[83A2h]	;@3232D
	cmp	word ptr es:[di], 1	;@32331
	jne	@@7	;@32335
	push	word ptr es:[si+0Ch]	;@32337
	xor	ax, ax	;@3233B
	push	ax	;@3233D
	db	9Ah, 25h, 0, 0D8h, 1	; lcall 0x1d8, 0x25	;@3233E
	mov	es, word ptr ds:[83A2h]	;@32343
	mov	word ptr es:[si+0Ch], ax	;@32347
	jmp	@@33	;@3234B
@@7:	mov	es, word ptr ds:[83A2h]	;@3234E
	cmp	word ptr es:[di], 4Ah	;@32352
	jne	@@8	;@32356
	mov	ax, word ptr es:[di+0Ch]	;@32358
	mov	word ptr [bp-0Ch], ax	;@3235C
	mov	ax, word ptr [bp-6]	;@3235F
	mov	word ptr [bp-0Eh], ax	;@32362
	mov	ax, word ptr es:[di+0Ah]	;@32365
	mov	word ptr [bp-2], ax	;@32369
	jmp	@@14	;@3236C
@@8:	mov	es, word ptr ds:[83A2h]	;@3236F
	cmp	word ptr es:[di+10h], 2	;@32373
	jne	@@9	;@32378
	push	si	;@3237A
	push	cs	;@3237B
	call	RESOLVE_CONVERSION_MEMBER	;@3237C
	jmp	@@34	;@3237F
@@9:	mov	es, word ptr ds:[83A2h]	;@32382
	mov	ax, word ptr es:[di+0Ch]	;@32386
	mov	word ptr [bp-0Ch], ax	;@3238A
	cmp	word ptr [bp-0Ch], 0	;@3238D
	jne	@@10	;@32391
	mov	ax, word ptr [bp-6]	;@32393
	jmp	short @@11	;@32396
@@10:	mov	ax, word ptr [bp-0Ch]	;@32398
@@11:	mov	word ptr [bp-0Eh], ax	;@3239B
	mov	es, word ptr ds:[83A2h]	;@3239E
	push	word ptr es:[di+0Ah]	;@323A2
	push	word ptr [bp-0Eh]	;@323A6
	push	ss	;@323A9
	lea	ax, [bp-8]	;@323AA
	push	ax	;@323AD
	push	ss	;@323AE
	lea	ax, [bp-2]	;@323AF
	push	ax	;@323B2
	push	ss	;@323B3
	lea	ax, [bp-0Ah]	;@323B4
	push	ax	;@323B7
	db	9Ah, 2Ah, 0, 40h, 5	; lcall 0x540, 0x2a	;@323B8
	cmp	word ptr [bp-8], 0	;@323BD
	je	@@13	;@323C1
	mov	ax, 65h	;@323C3
	push	ax	;@323C6
	mov	es, word ptr ds:[83A2h]	;@323C7
	push	word ptr es:[di+0Ah]	;@323CB
	push	word ptr es:[di+10h]	;@323CF
	xor	ax, ax	;@323D3
	push	ax	;@323D5
	push	word ptr [bp-0Eh]	;@323D6
	db	9Ah, 2Fh, 0, 0C8h, 2	; lcall 0x2c8, 0x2f	;@323D9
	push	dx	;@323DE
	push	ax	;@323DF
	push	word ptr [bp-8]	;@323E0
@@12:	db	9Ah, 48h, 0, 0C8h, 2	; lcall 0x2c8, 0x48	;@323E3
	push	dx	;@323E8
	push	ax	;@323E9
	push	di	;@323EA
	jmp	@@21	;@323EB
@@13:	cmp	word ptr [bp-2], 0	;@323EE
	jne	@@14	;@323F2
	mov	ax, 0D1h	;@323F4
	push	ax	;@323F7
	mov	es, word ptr ds:[83A2h]	;@323F8
	push	word ptr es:[di+0Ah]	;@323FC
	push	word ptr es:[di+10h]	;@32400
	xor	ax, ax	;@32404
	push	ax	;@32406
	push	word ptr [bp-0Eh]	;@32407
	db	9Ah, 2Fh, 0, 0C8h, 2	; lcall 0x2c8, 0x2f	;@3240A
	push	dx	;@3240F
	push	ax	;@32410
	push	word ptr [bp-0Eh]	;@32411
	jmp	@@12	;@32414
@@14:	cmp	word ptr [bp-0Ch], 0	;@32416
	je	@@16	;@3241A
	push	word ptr [bp-0Ch]	;@3241C
	push	word ptr [bp-6]	;@3241F
	mov	al, 0	;@32422
	push	ax	;@32424
	db	9Ah, 0A2h, 0, 38h, 2	; lcall 0x238, 0xa2	;@32425
	mov	ah, 0	;@3242A
	or	ax, ax	;@3242C
	jne	@@16	;@3242E
	mov	ax, 0BFh	;@32430
	push	ax	;@32433
	push	word ptr [bp-0Ch]	;@32434
	db	9Ah, 48h, 0, 0C8h, 2	; lcall 0x2c8, 0x48	;@32437
@@15:	push	dx	;@3243C
	push	ax	;@3243D
	push	word ptr [bp-6]	;@3243E
	db	9Ah, 48h, 0, 0C8h, 2	; lcall 0x2c8, 0x48	;@32441
	push	dx	;@32446
	push	ax	;@32447
	jmp	@@20	;@32448
@@16:	cmp	word ptr [bp-0Ch], 0	;@3244B
	je	@@18	;@3244F
	push	word ptr [bp-0Ch]	;@32451
	push	word ptr [bp-6]	;@32454
	db	9Ah, 66h, 0, 38h, 2	; lcall 0x238, 0x66	;@32457
	mov	ah, 0	;@3245C
	or	ax, ax	;@3245E
	jne	@@18	;@32460
	mov	bx, word ptr [bp-2]	;@32462
	mov	es, word ptr ds:[7AC0h]	;@32465
	mov	al, byte ptr es:[bx+4]	;@32469
	mov	ah, 0	;@3246D
	and	ax, 3	;@3246F
	cmp	ax, 3	;@32472
	jne	@@17	;@32475
	mov	bx, word ptr es:[bx+6]	;@32477
	mov	es, word ptr ds:[662Ch]	;@3247B
	cmp	word ptr es:[bx+0Fh], 3	;@3247F
	je	@@18	;@32484
@@17:	mov	ax, 65h	;@32486
	push	ax	;@32489
	push	word ptr [bp-2]	;@3248A
	db	9Ah, 3Eh, 0, 0C8h, 2	; lcall 0x2c8, 0x3e	;@3248D
	jmp	@@15	;@32492
@@18:	mov	bx, word ptr [bp-2]	;@32494
	mov	es, word ptr ds:[7AC0h]	;@32497
	mov	al, byte ptr es:[bx+4]	;@3249B
	mov	ah, 0	;@3249F
	and	ax, 3	;@324A1
	cmp	ax, 3	;@324A4
	jne	@@19	;@324A7
	mov	bx, word ptr es:[bx+6]	;@324A9
	mov	es, word ptr ds:[662Ch]	;@324AD
	cmp	word ptr es:[bx+13h], 0	;@324B1
	jne	@@22	;@324B6
@@19:	push	word ptr [bp-2]	;@324B8
	push	word ptr [bp-6]	;@324BB
	db	9Ah, 34h, 0, 40h, 5	; lcall 0x540, 0x34	;@324BE
	mov	ah, 0	;@324C3
	or	ax, ax	;@324C5
	jne	@@22	;@324C7
	mov	ax, 0B6h	;@324C9
	push	ax	;@324CC
	push	word ptr [bp-2]	;@324CD
	db	9Ah, 3Eh, 0, 0C8h, 2	; lcall 0x2c8, 0x3e	;@324D0
	push	dx	;@324D5
	push	ax	;@324D6
	xor	ax, ax	;@324D7
	xor	dx, dx	;@324D9
	push	ax	;@324DB
	push	dx	;@324DC
@@20:	push	si	;@324DD
@@21:	db	9Ah, 3Eh, 0, 0D8h, 2	; lcall 0x2d8, 0x3e	;@324DE
	jmp	@@34	;@324E3
@@22:	mov	bx, word ptr [bp-2]	;@324E6
	mov	es, word ptr ds:[7AC0h]	;@324E9
	mov	al, byte ptr es:[bx+4]	;@324ED
	mov	ah, 0	;@324F1
	and	ax, 3	;@324F3
	mov	bx, ax	;@324F6
	cmp	bx, 3	;@324F8
	jbe	@@23	;@324FB
	jmp	@@32	;@324FD
@@23:	shl	bx, 1	;@32500
	jmp	word ptr cs:[bx+112Bh]	;@32502
	cmp	byte ptr [bp+6], 0	;@32507
	je	@@24	;@3250B
	mov	es, word ptr ds:[83A2h]	;@3250D
	test	byte ptr es:[si+6], 2	;@32511
	je	@@24	;@32516
	cmp	word ptr [bp-0Ch], 0	;@32518
	je	@@24	;@3251C
	push	word ptr [bp-2]	;@3251E
	db	9Ah, 7Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x7f	;@32521
	mov	word ptr [bp-10h], ax	;@32526
	mov	bx, word ptr [bp-10h]	;@32529
	mov	es, word ptr ds:[83A2h]	;@3252C
	mov	ax, word ptr [bp-0Ch]	;@32530
	mov	word ptr es:[bx+0Ch], ax	;@32533
	mov	bx, word ptr [bp-2]	;@32537
	mov	es, word ptr ds:[7AC0h]	;@3253A
	mov	ax, word ptr es:[bx+8]	;@3253E
	mov	bx, word ptr [bp-10h]	;@32542
	mov	es, word ptr ds:[83A2h]	;@32545
	mov	word ptr es:[bx+8], ax	;@32549
	mov	ax, word ptr [bp-10h]	;@3254D
	add	ax, 14h	;@32550
	push	word ptr ds:[83A2h]	;@32553
	push	ax	;@32557
	mov	ax, di	;@32558
	add	ax, 14h	;@3255A
	push	word ptr ds:[83A2h]	;@3255D
	push	ax	;@32561
	mov	cx, 6	;@32562
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@32565
	mov	bx, word ptr [bp-10h]	;@3256A
	mov	es, word ptr ds:[83A2h]	;@3256D
	or	byte ptr es:[bx+6], 1	;@32571
	jmp	@@30	;@32576
@@24:	mov	bx, word ptr [bp-2]	;@32579
	mov	es, word ptr ds:[7AC0h]	;@3257C
	mov	bx, word ptr es:[bx+0Ah]	;@32580
	mov	es, word ptr ds:[65B6h]	;@32584
	mov	ax, word ptr es:[bx+5]	;@32588
	mov	bx, word ptr [bp-6]	;@3258C
	cmp	ax, word ptr es:[bx+5]	;@3258F
	je	@@25	;@32593
	push	word ptr [bp-4]	;@32595
	db	9Ah, 2Ah, 0, 0F8h, 1	; lcall 0x1f8, 0x2a	;@32598
	push	ax	;@3259D
	push	word ptr [bp-6]	;@3259E
	push	word ptr [bp-0Ch]	;@325A1
	mov	bx, word ptr [bp-2]	;@325A4
	mov	es, word ptr ds:[7AC0h]	;@325A7
	push	word ptr es:[bx+0Ah]	;@325AB
	mov	al, 0	;@325AF
	push	ax	;@325B1
	push	ax	;@325B2
	db	9Ah, 25h, 0, 30h, 5	; lcall 0x530, 0x25	;@325B3
	mov	word ptr [bp-4], ax	;@325B8
	push	word ptr [bp-4]	;@325BB
	db	9Ah, 3Eh, 0, 0F8h, 1	; lcall 0x1f8, 0x3e	;@325BE
	mov	es, word ptr ds:[83A2h]	;@325C3
	mov	word ptr es:[si+0Ah], ax	;@325C7
@@25:	push	word ptr [bp-2]	;@325CB
	mov	ax, di	;@325CE
	add	ax, 14h	;@325D0
	mov	dx, word ptr ds:[83A2h]	;@325D3
	mov	cx, 6	;@325D7
	db	9Ah, 0C2h, 3, 0, 0	; lcall 0, 0x3c2	;@325DA
	db	9Ah, 52h, 0, 0D8h, 2	; lcall 0x2d8, 0x52	;@325DF
	mov	es, word ptr ds:[83A2h]	;@325E4
	mov	word ptr es:[si+0Ch], ax	;@325E8
	mov	bx, word ptr es:[si+0Ch]	;@325EC
	push	word ptr es:[bx+8]	;@325F0
	mov	bx, word ptr [bp-6]	;@325F4
	mov	es, word ptr ds:[65B6h]	;@325F7
	test	byte ptr es:[bx+2], 2	;@325FB
	je	@@26	;@32600
	mov	ax, 1	;@32602
	jmp	short @@27	;@32605
@@26:	xor	ax, ax	;@32607
@@27:	push	ax	;@32609
	mov	bx, word ptr [bp-6]	;@3260A
	mov	es, word ptr ds:[65B6h]	;@3260D
	test	byte ptr es:[bx+2], 1	;@32611
	je	@@28	;@32616
	mov	ax, 1	;@32618
	jmp	short @@29	;@3261B
@@28:	xor	ax, ax	;@3261D
@@29:	push	ax	;@3261F
	db	9Ah, 39h, 0, 40h, 2	; lcall 0x240, 0x39	;@32620
	mov	es, word ptr ds:[83A2h]	;@32625
	mov	bx, word ptr es:[si+0Ch]	;@32629
	mov	word ptr es:[bx+8], ax	;@3262D
	jmp	@@32	;@32631
	mov	bx, word ptr [bp-2]	;@32634
	mov	es, word ptr ds:[7AC0h]	;@32637
	push	word ptr es:[bx+8]	;@3263B
	mov	ax, word ptr es:[bx+6]	;@3263F
	cwd	;@32643
	push	dx	;@32644
	push	ax	;@32645
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@32646
	mov	word ptr [bp-10h], ax	;@3264B
	jmp	short @@30	;@3264E
	mov	bx, word ptr [bp-2]	;@32650
	mov	es, word ptr ds:[7AC0h]	;@32653
	push	word ptr es:[bx+6]	;@32657
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@3265B
	mov	word ptr [bp-10h], ax	;@32660
	add	ax, 14h	;@32663
	push	word ptr ds:[83A2h]	;@32666
	push	ax	;@3266A
	mov	ax, di	;@3266B
	add	ax, 14h	;@3266D
	push	word ptr ds:[83A2h]	;@32670
	push	ax	;@32674
	mov	cx, 6	;@32675
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@32678
	mov	bx, word ptr [bp-2]	;@3267D
	mov	es, word ptr ds:[7AC0h]	;@32680
	mov	bx, word ptr es:[bx+6]	;@32684
	mov	es, word ptr ds:[662Ch]	;@32688
	mov	ax, word ptr es:[bx+4]	;@3268C
	mov	bx, word ptr [bp-10h]	;@32690
	mov	es, word ptr ds:[83A2h]	;@32693
	mov	word ptr es:[bx+8], ax	;@32697
	mov	ax, word ptr [bp-0Ch]	;@3269B
	mov	word ptr es:[bx+0Eh], ax	;@3269E
	or	byte ptr es:[bx+6], 1	;@326A2
	mov	bx, word ptr [bp-2]	;@326A7
	mov	es, word ptr ds:[7AC0h]	;@326AA
	mov	al, byte ptr es:[bx+4]	;@326AE
	mov	ah, 0	;@326B2
	and	ax, 3	;@326B4
	cmp	ax, 2	;@326B7
	jne	@@31	;@326BA
@@30:	push	si	;@326BC
	db	9Ah, 43h, 0, 0D8h, 2	; lcall 0x2d8, 0x43	;@326BD
	mov	ax, word ptr [bp-10h]	;@326C2
	jmp	short @@34	;@326C5
@@31:	mov	es, word ptr ds:[83A2h]	;@326C7
	mov	ax, word ptr [bp-10h]	;@326CB
	mov	word ptr es:[si+0Ch], ax	;@326CE
@@32:	mov	es, word ptr ds:[83A2h]	;@326D2
	mov	bx, word ptr es:[si+0Ch]	;@326D6
	mov	ax, word ptr es:[bx+8]	;@326DA
	mov	word ptr es:[si+8], ax	;@326DE
	push	di	;@326E2
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@326E3
	mov	es, word ptr ds:[83A2h]	;@326E8
	or	byte ptr es:[si+6], 1	;@326EC
@@33:	mov	ax, si	;@326F1
@@34:	pop	di	;@326F3
	pop	si	;@326F4
	mov	sp, bp	;@326F5
	pop	bp	;@326F7
	retf	4	;@326F8
	db	37h, 0Fh, 64h, 10h, 80h, 10h, 80h, 10h	;@326FB
	push	bp	;@32703
	mov	bp, sp	;@32704
	sub	sp, 4	;@32706
	push	si	;@32709
	push	di	;@3270A
	mov	si, word ptr [bp+6]	;@3270B
	mov	es, word ptr ds:[83A2h]	;@3270E
	push	word ptr es:[si+0Ah]	;@32712
	xor	ax, ax	;@32716
	push	ax	;@32718
	push	ax	;@32719
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@3271A
	push	ax	;@3271F
	db	9Ah, 48h, 0, 0F8h, 1	; lcall 0x1f8, 0x48	;@32720
	mov	es, word ptr ds:[83A2h]	;@32725
	mov	word ptr es:[si+0Ah], ax	;@32729
	mov	bx, word ptr es:[si+0Ah]	;@3272D
	cmp	word ptr es:[bx], 0	;@32731
	jne	@@36	;@32735
	xor	ax, ax	;@32737
@@35:	push	ax	;@32739
	push	si	;@3273A
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@3273B
	jmp	@@45	;@32740
@@36:	mov	es, word ptr ds:[83A2h]	;@32743
	mov	bx, word ptr es:[si+0Ah]	;@32747
	mov	bx, word ptr es:[bx+8]	;@3274B
	mov	es, word ptr ds:[65B6h]	;@3274F
	mov	bx, word ptr es:[bx]	;@32753
	mov	al, byte ptr [bx+9EAh]	;@32756
	mov	ah, 0	;@3275A
	test	ax, 40h	;@3275C
	jne	@@37	;@3275F
	mov	ax, 0EFh	;@32761
	push	ax	;@32764
	push	si	;@32765
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@32766
	mov	si, ax	;@3276B
@@37:	mov	es, word ptr ds:[83A2h]	;@3276D
	push	word ptr es:[si+0Ch]	;@32771
	xor	ax, ax	;@32775
	push	ax	;@32777
	push	ax	;@32778
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@32779
	mov	di, ax	;@3277E
	push	di	;@32780
	mov	ax, 80h	;@32781
	push	ax	;@32784
	xor	ax, ax	;@32785
	push	ax	;@32787
	db	9Ah, 20h, 0, 8, 3	; lcall 0x308, 0x20	;@32788
	mov	di, ax	;@3278D
	mov	es, word ptr ds:[83A2h]	;@3278F
	mov	word ptr es:[si+0Ch], ax	;@32793
	mov	bx, word ptr es:[di+8]	;@32797
	mov	es, word ptr ds:[65B6h]	;@3279B
	cmp	word ptr es:[bx], 0Dh	;@3279F
	jne	@@38	;@327A3
	mov	es, word ptr ds:[83A2h]	;@327A5
	mov	bx, word ptr es:[di+8]	;@327A9
	mov	es, word ptr ds:[65B6h]	;@327AD
	cmp	byte ptr es:[bx+0Dh], 0Bh	;@327B1
	je	@@39	;@327B6
@@38:	mov	ax, 0F6h	;@327B8
	jmp	@@35	;@327BB
@@39:	mov	es, word ptr ds:[83A2h]	;@327BE
	mov	bx, word ptr es:[di+8]	;@327C2
	mov	es, word ptr ds:[65B6h]	;@327C6
	mov	bx, word ptr es:[bx]	;@327CA
	test	byte ptr [bx+9EAh], 14h	;@327CD
	jne	@@40	;@327D2
	jmp	@@42	;@327D4
@@40:	mov	es, word ptr ds:[83A2h]	;@327D7
	mov	bx, word ptr es:[di+8]	;@327DB
	mov	es, word ptr ds:[65B6h]	;@327DF
	mov	ax, word ptr es:[bx+7]	;@327E3
	mov	word ptr [bp-4], ax	;@327E7
	mov	bx, word ptr [bp-4]	;@327EA
	push	word ptr es:[bx+3]	;@327ED
	mov	es, word ptr ds:[83A2h]	;@327F1
	mov	bx, word ptr es:[si+0Ah]	;@327F5
	push	word ptr es:[bx+8]	;@327F9
	mov	al, 1	;@327FD
	push	ax	;@327FF
	db	9Ah, 0A2h, 0, 38h, 2	; lcall 0x238, 0xa2	;@32800
	mov	ah, 0	;@32805
	or	ax, ax	;@32807
	jne	@@41	;@32809
	mov	ax, 8Ch	;@3280B
	jmp	@@35	;@3280E
@@41:	mov	bx, word ptr [bp-4]	;@32811
	mov	es, word ptr ds:[65B6h]	;@32814
	mov	ax, word ptr es:[bx+3]	;@32818
	mov	es, word ptr ds:[83A2h]	;@3281C
	mov	bx, word ptr es:[si+0Ah]	;@32820
	cmp	ax, word ptr es:[bx+8]	;@32824
	je	@@42	;@32828
	push	word ptr es:[si+0Ah]	;@3282A
	db	9Ah, 2Ah, 0, 0F8h, 1	; lcall 0x1f8, 0x2a	;@3282E
	mov	word ptr [bp-2], ax	;@32833
	mov	bx, word ptr [bp-4]	;@32836
	mov	es, word ptr ds:[65B6h]	;@32839
	push	word ptr es:[bx+3]	;@3283D
	xor	ax, ax	;@32841
	push	ax	;@32843
	mov	al, 0	;@32844
	push	ax	;@32846
	db	9Ah, 25h, 0, 10h, 2	; lcall 0x210, 0x25	;@32847
	push	ax	;@3284C
	push	word ptr [bp-2]	;@3284D
	xor	ax, ax	;@32850
	push	ax	;@32852
	db	9Ah, 20h, 0, 0F8h, 1	; lcall 0x1f8, 0x20	;@32853
	mov	word ptr [bp-2], ax	;@32858
	push	word ptr [bp-2]	;@3285B
	db	9Ah, 3Eh, 0, 0F8h, 1	; lcall 0x1f8, 0x3e	;@3285E
	mov	es, word ptr ds:[83A2h]	;@32863
	mov	word ptr es:[si+0Ah], ax	;@32867
@@42:	mov	es, word ptr ds:[83A2h]	;@3286B
	mov	bx, word ptr es:[di+8]	;@3286F
	mov	es, word ptr ds:[65B6h]	;@32873
	mov	bx, word ptr es:[bx]	;@32877
	test	byte ptr [bx+9EAh], 14h	;@3287A
	je	@@43	;@3287F
	mov	es, word ptr ds:[83A2h]	;@32881
	mov	bx, word ptr es:[di+8]	;@32885
	mov	es, word ptr ds:[65B6h]	;@32889
	mov	bx, word ptr es:[bx+7]	;@3288D
	cmp	word ptr es:[bx], 12h	;@32891
	je	@@44	;@32895
@@43:	mov	ax, 17h	;@32897
	push	ax	;@3289A
	push	word ptr ds:[60E4h]	;@3289B
	push	di	;@3289F
	db	9Ah, 84h, 0, 0D8h, 2	; lcall 0x2d8, 0x84	;@328A0
	push	ax	;@328A5
	push	word ptr ds:[60E4h]	;@328A6
	xor	ax, ax	;@328AA
	mov	dx, 1	;@328AC
	push	ax	;@328AF
	push	dx	;@328B0
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@328B1
	push	ax	;@328B6
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@328B7
	mov	di, ax	;@328BC
	mov	es, word ptr ds:[83A2h]	;@328BE
	mov	word ptr es:[si+0Ch], di	;@328C2
	push	word ptr ds:[6618h]	;@328C6
	push	word ptr es:[si+0Ah]	;@328CA
	db	9Ah, 2Ah, 0, 0F8h, 1	; lcall 0x1f8, 0x2a	;@328CE
	push	ax	;@328D3
	db	9Ah, 84h, 0, 0D8h, 2	; lcall 0x2d8, 0x84	;@328D4
	mov	es, word ptr ds:[83A2h]	;@328D9
	mov	word ptr es:[si+0Ah], ax	;@328DD
	mov	word ptr es:[si], 8	;@328E1
	push	word ptr [bp-4]	;@328E6
	xor	ax, ax	;@328E9
	push	ax	;@328EB
	mov	al, 0	;@328EC
	push	ax	;@328EE
	db	9Ah, 25h, 0, 10h, 2	; lcall 0x210, 0x25	;@328EF
	push	ax	;@328F4
	push	si	;@328F5
	db	9Ah, 84h, 0, 0D8h, 2	; lcall 0x2d8, 0x84	;@328F6
	push	ax	;@328FB
	xor	ax, ax	;@328FC
	push	ax	;@328FE
	push	ax	;@328FF
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@32900
	mov	si, ax	;@32905
	push	si	;@32907
	db	9Ah, 3Eh, 0, 0F8h, 1	; lcall 0x1f8, 0x3e	;@32908
	mov	si, ax	;@3290D
@@44:	mov	ax, si	;@3290F
@@45:	pop	di	;@32911
	pop	si	;@32912
	mov	sp, bp	;@32913
	pop	bp	;@32915
	retf	2	;@32916
IS_NULL_MEMBER_PTR:	inc	bp	;@32919
	push	bp	;@3291A
	mov	bp, sp	;@3291B
	push	si	;@3291D
	mov	si, word ptr [bp+4]	;@3291E
	mov	es, word ptr ds:[83A2h]	;@32921
	cmp	word ptr es:[si], 48h	;@32925
	jne	@@3	;@32929
	cmp	word ptr es:[si+0Ah], 0	;@3292B
	jne	@@1	;@32930
	cmp	word ptr es:[si+0Ch], 0	;@32932
	jne	@@1	;@32937
	cmp	word ptr es:[si+0Eh], 0	;@32939
	jne	@@1	;@3293E
	mov	ax, 1	;@32940
	jmp	short @@2	;@32943
@@1:	xor	ax, ax	;@32945
@@2:	jmp	short @@4	;@32947
@@3:	mov	al, 0	;@32949
@@4:	pop	si	;@3294B
	pop	bp	;@3294C
	dec	bp	;@3294D
	ret	2	;@3294E
	push	bp	;@32951
	mov	bp, sp	;@32952
	sub	sp, 8	;@32954
	push	si	;@32957
	push	di	;@32958
	mov	si, word ptr [bp+6]	;@32959
	mov	es, word ptr ds:[83A2h]	;@3295C
	cmp	word ptr es:[si], 1Dh	;@32960
	je	@@5	;@32964
	cmp	word ptr es:[si], 1Eh	;@32966
	je	@@5	;@3296A
	mov	ax, 107h	;@3296C
	push	ax	;@3296F
	push	si	;@32970
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@32971
	jmp	@@11	;@32976
@@5:	mov	es, word ptr ds:[83A2h]	;@32979
	push	word ptr es:[si+0Ah]	;@3297D
	call	IS_NULL_MEMBER_PTR	;@32981
	or	al, al	;@32984
	je	@@6	;@32986
	push	si	;@32988
	db	9Ah, 48h, 0, 0D8h, 2	; lcall 0x2d8, 0x48	;@32989
	mov	si, ax	;@3298E
@@6:	mov	es, word ptr ds:[83A2h]	;@32990
	push	word ptr es:[si+0Ch]	;@32994
	call	IS_NULL_MEMBER_PTR	;@32998
	or	al, al	;@3299B
	je	@@8	;@3299D
	mov	es, word ptr ds:[83A2h]	;@3299F
	push	word ptr es:[si+0Ah]	;@329A3
	db	9Ah, 2Ah, 0, 60h, 2	; lcall 0x260, 0x2a	;@329A7
	mov	word ptr [bp-2], ax	;@329AC
	mov	es, word ptr ds:[83A2h]	;@329AF
	cmp	word ptr es:[si], 1Dh	;@329B3
	jne	@@7	;@329B7
	mov	ax, 2Ah	;@329B9
	push	ax	;@329BC
	push	word ptr [bp-2]	;@329BD
	db	9Ah, 2Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x2f	;@329C0
	push	ax	;@329C5
	xor	ax, ax	;@329C6
	push	ax	;@329C8
	push	ax	;@329C9
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@329CA
	mov	word ptr [bp-2], ax	;@329CF
@@7:	mov	es, word ptr ds:[83A2h]	;@329D2
	push	word ptr es:[si+0Ch]	;@329D6
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@329DA
	push	si	;@329DF
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@329E0
	jmp	@@10	;@329E5
@@8:	mov	es, word ptr ds:[83A2h]	;@329E8
	mov	ax, word ptr es:[si+0Ah]	;@329EC
	mov	word ptr [bp-4], ax	;@329F0
	mov	bx, word ptr [bp-4]	;@329F3
	mov	ax, word ptr ds:[6378h]	;@329F6
	mov	word ptr es:[bx+8], ax	;@329F9
	push	ss	;@329FD
	lea	ax, [bp-4]	;@329FE
	push	ax	;@32A01
	push	ss	;@32A02
	lea	ax, [bp-8]	;@32A03
	push	ax	;@32A06
	db	9Ah, 61h, 0, 0D8h, 2	; lcall 0x2d8, 0x61	;@32A07
	mov	es, word ptr ds:[83A2h]	;@32A0C
	mov	ax, word ptr es:[si+0Ch]	;@32A10
	mov	word ptr [bp-6], ax	;@32A14
	mov	bx, word ptr [bp-6]	;@32A17
	mov	ax, word ptr ds:[6378h]	;@32A1A
	mov	word ptr es:[bx+8], ax	;@32A1D
	push	ss	;@32A21
	lea	ax, [bp-6]	;@32A22
	push	ax	;@32A25
	push	ss	;@32A26
	lea	ax, [bp-2]	;@32A27
	push	ax	;@32A2A
	db	9Ah, 61h, 0, 0D8h, 2	; lcall 0x2d8, 0x61	;@32A2B
	push	word ptr [bp-8]	;@32A30
	push	word ptr [bp-2]	;@32A33
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@32A36
	mov	word ptr [bp-8], ax	;@32A3B
	mov	ax, 24h	;@32A3E
	push	ax	;@32A41
	mov	ax, 2Fh	;@32A42
	push	ax	;@32A45
	push	word ptr [bp-4]	;@32A46
	db	9Ah, 66h, 0, 0D8h, 2	; lcall 0x2d8, 0x66	;@32A49
	push	ax	;@32A4E
	push	word ptr ds:[66B6h]	;@32A4F
	db	9Ah, 7Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x7f	;@32A53
	push	ax	;@32A58
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@32A59
	push	ax	;@32A5E
	mov	ax, 2Fh	;@32A5F
	push	ax	;@32A62
	push	word ptr [bp-6]	;@32A63
	db	9Ah, 66h, 0, 0D8h, 2	; lcall 0x2d8, 0x66	;@32A66
	push	ax	;@32A6B
	push	word ptr ds:[66B6h]	;@32A6C
	db	9Ah, 7Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x7f	;@32A70
	push	ax	;@32A75
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@32A76
	push	ax	;@32A7B
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@32A7C
	mov	word ptr [bp-2], ax	;@32A81
	mov	ax, 24h	;@32A84
	push	ax	;@32A87
	mov	ax, 2Fh	;@32A88
	push	ax	;@32A8B
	push	word ptr [bp-4]	;@32A8C
	db	9Ah, 66h, 0, 0D8h, 2	; lcall 0x2d8, 0x66	;@32A8F
	push	ax	;@32A94
	push	word ptr ds:[638Eh]	;@32A95
	db	9Ah, 7Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x7f	;@32A99
	push	ax	;@32A9E
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@32A9F
	push	ax	;@32AA4
	mov	ax, 2Fh	;@32AA5
	push	ax	;@32AA8
	push	word ptr [bp-6]	;@32AA9
	db	9Ah, 66h, 0, 0D8h, 2	; lcall 0x2d8, 0x66	;@32AAC
	push	ax	;@32AB1
	push	word ptr ds:[638Eh]	;@32AB2
	db	9Ah, 7Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x7f	;@32AB6
	push	ax	;@32ABB
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@32ABC
	push	ax	;@32AC1
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@32AC2
	mov	di, ax	;@32AC7
	mov	ax, 23h	;@32AC9
	push	ax	;@32ACC
	push	di	;@32ACD
	push	word ptr [bp-2]	;@32ACE
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@32AD1
	mov	word ptr [bp-2], ax	;@32AD6
	mov	ax, 24h	;@32AD9
	push	ax	;@32ADC
	mov	ax, 2Fh	;@32ADD
	push	ax	;@32AE0
	push	word ptr [bp-4]	;@32AE1
	db	9Ah, 66h, 0, 0D8h, 2	; lcall 0x2d8, 0x66	;@32AE4
	push	ax	;@32AE9
	push	word ptr ds:[6390h]	;@32AEA
	db	9Ah, 7Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x7f	;@32AEE
	push	ax	;@32AF3
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@32AF4
	push	ax	;@32AF9
	mov	ax, 2Fh	;@32AFA
	push	ax	;@32AFD
	push	word ptr [bp-6]	;@32AFE
	db	9Ah, 66h, 0, 0D8h, 2	; lcall 0x2d8, 0x66	;@32B01
	push	ax	;@32B06
	push	word ptr ds:[6390h]	;@32B07
	db	9Ah, 7Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x7f	;@32B0B
	push	ax	;@32B10
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@32B11
	push	ax	;@32B16
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@32B17
	mov	di, ax	;@32B1C
	mov	ax, 23h	;@32B1E
	push	ax	;@32B21
	push	di	;@32B22
	push	word ptr [bp-2]	;@32B23
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@32B26
	mov	word ptr [bp-2], ax	;@32B2B
	mov	ax, 24h	;@32B2E
	push	ax	;@32B31
	mov	ax, 2Fh	;@32B32
	push	ax	;@32B35
	push	word ptr [bp-4]	;@32B36
	push	word ptr ds:[64A4h]	;@32B39
	db	9Ah, 7Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x7f	;@32B3D
	push	ax	;@32B42
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@32B43
	push	ax	;@32B48
	mov	ax, 2Fh	;@32B49
	push	ax	;@32B4C
	push	word ptr [bp-6]	;@32B4D
	push	word ptr ds:[64A4h]	;@32B50
	db	9Ah, 7Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x7f	;@32B54
	push	ax	;@32B59
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@32B5A
	push	ax	;@32B5F
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@32B60
	mov	di, ax	;@32B65
	mov	ax, 23h	;@32B67
	push	ax	;@32B6A
	push	di	;@32B6B
	push	word ptr [bp-2]	;@32B6C
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@32B6F
	mov	word ptr [bp-2], ax	;@32B74
	mov	es, word ptr ds:[83A2h]	;@32B77
	cmp	word ptr es:[si], 1Eh	;@32B7B
	jne	@@9	;@32B7F
	mov	ax, 2Ah	;@32B81
	push	ax	;@32B84
	push	word ptr [bp-2]	;@32B85
	db	9Ah, 2Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x2f	;@32B88
	mov	word ptr [bp-2], ax	;@32B8D
@@9:	push	word ptr [bp-8]	;@32B90
	push	word ptr [bp-2]	;@32B93
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@32B96
	mov	word ptr [bp-2], ax	;@32B9B
	push	si	;@32B9E
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@32B9F
	push	word ptr [bp-2]	;@32BA4
	xor	ax, ax	;@32BA7
	push	ax	;@32BA9
	push	ax	;@32BAA
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@32BAB
	mov	word ptr [bp-2], ax	;@32BB0
@@10:	mov	ax, word ptr [bp-2]	;@32BB3
@@11:	pop	di	;@32BB6
	pop	si	;@32BB7
	mov	sp, bp	;@32BB8
	pop	bp	;@32BBA
	retf	2	;@32BBB
BUILD_ALLOC_CALL:	inc	bp	;@32BBE
	push	bp	;@32BBF
	mov	bp, sp	;@32BC0
	dec	sp	;@32BC2
	dec	sp	;@32BC3
	push	si	;@32BC4
	push	di	;@32BC5
	mov	si, word ptr [bp+0Ch]	;@32BC6
	cmp	byte ptr [bp+4], 0	;@32BC9
	jne	@@1	;@32BCD
	cmp	word ptr [bp+0Ah], 0	;@32BCF
	je	@@3	;@32BD3
@@1:	mov	ax, 18h	;@32BD5
	push	ax	;@32BD8
	push	word ptr [bp+6]	;@32BD9
	db	9Ah, 66h, 0, 0D8h, 2	; lcall 0x2d8, 0x66	;@32BDC
	push	ax	;@32BE1
	push	word ptr ds:[66B4h]	;@32BE2
	mov	bx, word ptr [bp+8]	;@32BE6
	mov	es, word ptr ds:[65B6h]	;@32BE9
	push	word ptr es:[bx+7]	;@32BED
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@32BF1
	push	dx	;@32BF6
	push	ax	;@32BF7
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@32BF8
	push	ax	;@32BFD
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@32BFE
	mov	word ptr [bp-2], ax	;@32C03
	or	si, si	;@32C06
	jne	@@2	;@32C08
	mov	si, word ptr ds:[65EEh]	;@32C0A
@@2:	mov	ax, 1	;@32C0E
	push	ax	;@32C11
	push	si	;@32C12
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@32C13
	push	ax	;@32C18
	push	word ptr [bp-2]	;@32C19
	push	word ptr [bp+0Ah]	;@32C1C
	db	9Ah, 0B6h, 0, 0D8h, 2	; lcall 0x2d8, 0xb6	;@32C1F
	push	ax	;@32C24
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@32C25
	mov	di, ax	;@32C2A
	mov	es, word ptr ds:[662Ch]	;@32C2C
	test	byte ptr es:[si+6], 10h	;@32C30
	je	@@4	;@32C35
	mov	bx, word ptr es:[si]	;@32C37
	mov	ax, word ptr es:[bx+4]	;@32C3A
	mov	es, word ptr ds:[83A2h]	;@32C3E
	mov	bx, word ptr es:[di+0Ah]	;@32C42
	mov	word ptr es:[bx+0Eh], ax	;@32C46
	jmp	short @@4	;@32C4A
@@3:	push	word ptr ds:[60E4h]	;@32C4C
	xor	ax, ax	;@32C50
	xor	dx, dx	;@32C52
	push	ax	;@32C54
	push	dx	;@32C55
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@32C56
	mov	di, ax	;@32C5B
@@4:	push	word ptr [bp+8]	;@32C5D
	push	di	;@32C60
	db	9Ah, 84h, 0, 0D8h, 2	; lcall 0x2d8, 0x84	;@32C61
	pop	di	;@32C66
	pop	si	;@32C67
	mov	sp, bp	;@32C68
	pop	bp	;@32C6A
	dec	bp	;@32C6B
	ret	0Ah	;@32C6C
	push	bp	;@32C6F
	mov	bp, sp	;@32C70
	sub	sp, 1Ah	;@32C72
	push	si	;@32C75
	push	di	;@32C76
	mov	word ptr [bp-8], 0	;@32C77
	mov	byte ptr [bp-11h], 0	;@32C7C
	mov	bx, word ptr [bp+6]	;@32C80
	mov	es, word ptr ds:[83A2h]	;@32C83
	mov	si, word ptr es:[bx+8]	;@32C87
	cmp	word ptr es:[bx+0Ah], 0	;@32C8B
	jne	@@5	;@32C90
	push	word ptr ds:[60E4h]	;@32C92
	xor	ax, ax	;@32C96
	mov	dx, 1	;@32C98
	push	ax	;@32C9B
	push	dx	;@32C9C
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@32C9D
	mov	bx, word ptr [bp+6]	;@32CA2
	mov	es, word ptr ds:[83A2h]	;@32CA5
	mov	word ptr es:[bx+0Ah], ax	;@32CA9
@@5:	mov	bx, word ptr [bp+6]	;@32CAD
	mov	es, word ptr ds:[83A2h]	;@32CB0
	mov	ax, word ptr es:[bx+0Ah]	;@32CB4
	mov	word ptr [bp-2], ax	;@32CB8
	mov	di, word ptr es:[bx+0Ch]	;@32CBB
	mov	ax, word ptr es:[di+0Ah]	;@32CBF
	mov	word ptr [bp-4], ax	;@32CC3
	mov	ax, word ptr es:[di+0Ch]	;@32CC6
	mov	word ptr [bp-6], ax	;@32CCA
	mov	al, byte ptr es:[bx+6]	;@32CCD
	mov	ah, 0	;@32CD1
	and	ax, 20h	;@32CD3
	neg	ax	;@32CD6
	sbb	ax, ax	;@32CD8
	inc	ax	;@32CDA
	mov	byte ptr [bp-0Dh], al	;@32CDB
	push	si	;@32CDE
	xor	ax, ax	;@32CDF
	push	ax	;@32CE1
	mov	al, 0	;@32CE2
	push	ax	;@32CE4
	db	9Ah, 25h, 0, 10h, 2	; lcall 0x210, 0x25	;@32CE5
	mov	word ptr [bp-0Ch], ax	;@32CEA
	mov	es, word ptr ds:[65B6h]	;@32CED
	test	byte ptr es:[si+2], 4	;@32CF1
	je	@@8	;@32CF6
	jmp	short @@7	;@32CF8
@@6:	mov	ax, 18h	;@32CFA
	push	ax	;@32CFD
	push	word ptr [bp-2]	;@32CFE
	push	word ptr ds:[60E4h]	;@32D01
	mov	es, word ptr ds:[65B6h]	;@32D05
	push	word ptr es:[si+0Bh]	;@32D09
	push	word ptr es:[si+9]	;@32D0D
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@32D11
	push	ax	;@32D16
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@32D17
	mov	word ptr [bp-2], ax	;@32D1C
	mov	es, word ptr ds:[65B6h]	;@32D1F
	mov	si, word ptr es:[si+7]	;@32D23
@@7:	mov	es, word ptr ds:[65B6h]	;@32D27
	cmp	word ptr es:[si], 11h	;@32D2B
	je	@@6	;@32D2F
@@8:	push	word ptr [bp-2]	;@32D31
	push	word ptr ds:[60E4h]	;@32D34
	xor	ax, ax	;@32D38
	push	ax	;@32D3A
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@32D3B
	push	ax	;@32D40
	db	9Ah, 48h, 0, 0F8h, 1	; lcall 0x1f8, 0x48	;@32D41
	mov	word ptr [bp-2], ax	;@32D46
	mov	byte ptr [bp-0Eh], 1	;@32D49
	push	word ptr [bp-2]	;@32D4D
	db	9Ah, 4Dh, 0, 0D8h, 2	; lcall 0x2d8, 0x4d	;@32D50
	or	al, al	;@32D55
	je	@@12	;@32D57
	push	word ptr [bp-2]	;@32D59
	mov	al, 0	;@32D5C
	push	ax	;@32D5E
	db	9Ah, 61h, 0, 18h, 3	; lcall 0x318, 0x61	;@32D5F
	mov	word ptr [bp-2], ax	;@32D64
	mov	es, word ptr ds:[83A2h]	;@32D67
	mov	bx, word ptr [bp-2]	;@32D6B
	cmp	word ptr es:[bx], 2	;@32D6E
	jne	@@12	;@32D72
	cmp	word ptr es:[bx+0Ch], 0	;@32D74
	jne	@@9	;@32D79
	cmp	word ptr es:[bx+0Ah], 1	;@32D7B
	je	@@10	;@32D80
@@9:	mov	ax, 1	;@32D82
	jmp	short @@11	;@32D85
@@10:	xor	ax, ax	;@32D87
@@11:	mov	byte ptr [bp-0Eh], al	;@32D89
@@12:	cmp	byte ptr [bp-0Dh], 0	;@32D8C
	jne	@@13	;@32D90
	cmp	byte ptr [bp-0Eh], 0	;@32D92
	je	@@14	;@32D96
@@13:	mov	ax, 1	;@32D98
	jmp	short @@15	;@32D9B
@@14:	xor	ax, ax	;@32D9D
@@15:	mov	byte ptr [bp-0Dh], al	;@32D9F
	push	si	;@32DA2
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@32DA3
	mov	word ptr [bp-10h], ax	;@32DA8
	cmp	byte ptr [bp-0Dh], 0	;@32DAB
	je	@@16	;@32DAF
	mov	ax, word ptr ds:[65EEh]	;@32DB1
	mov	word ptr [bp-8], ax	;@32DB4
@@16:	mov	es, word ptr ds:[65B6h]	;@32DB7
	mov	bx, word ptr es:[si]	;@32DBB
	test	byte ptr [bx+9EAh], 40h	;@32DBE
	je	@@21	;@32DC3
	mov	bx, word ptr es:[si+5]	;@32DC5
	mov	es, word ptr ds:[615Ah]	;@32DC9
	test	word ptr es:[bx+18h], 80h	;@32DCD
	je	@@18	;@32DD3
	mov	ax, 11Ah	;@32DD5
	push	ax	;@32DD8
	push	si	;@32DD9
	db	9Ah, 43h, 0, 0C8h, 2	; lcall 0x2c8, 0x43	;@32DDA
@@17:	push	dx	;@32DDF
	push	ax	;@32DE0
	xor	ax, ax	;@32DE1
	xor	dx, dx	;@32DE3
	push	ax	;@32DE5
	push	dx	;@32DE6
	push	word ptr [bp+6]	;@32DE7
	db	9Ah, 3Eh, 0, 0D8h, 2	; lcall 0x2d8, 0x3e	;@32DEA
	jmp	@@38	;@32DEF
@@18:	mov	es, word ptr ds:[65B6h]	;@32DF2
	mov	bx, word ptr es:[si+5]	;@32DF6
	mov	es, word ptr ds:[615Ah]	;@32DFA
	test	word ptr es:[bx+18h], 4	;@32DFE
	je	@@19	;@32E04
	mov	ax, 1	;@32E06
	jmp	short @@20	;@32E09
@@19:	xor	ax, ax	;@32E0B
@@20:	mov	byte ptr [bp-11h], al	;@32E0D
	mov	al, byte ptr [bp-0Dh]	;@32E10
	mov	ah, 0	;@32E13
	or	ax, ax	;@32E15
	jne	@@21	;@32E17
	push	word ptr ds:[6476h]	;@32E19
	push	si	;@32E1D
	db	9Ah, 25h, 0, 40h, 5	; lcall 0x540, 0x25	;@32E1E
	mov	word ptr [bp-16h], ax	;@32E23
	cmp	word ptr [bp-16h], 0	;@32E26
	je	@@21	;@32E2A
	mov	bx, word ptr [bp-16h]	;@32E2C
	mov	es, word ptr ds:[7AC0h]	;@32E2F
	mov	ax, word ptr es:[bx+6]	;@32E33
	mov	word ptr [bp-8], ax	;@32E37
@@21:	cmp	word ptr [bp-10h], 0	;@32E3A
	jne	@@22	;@32E3E
	mov	ax, 108h	;@32E40
	push	ax	;@32E43
	push	word ptr [bp+6]	;@32E44
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@32E47
	jmp	@@38	;@32E4C
@@22:	mov	es, word ptr ds:[65B6h]	;@32E4F
	test	byte ptr es:[si+2], 4	;@32E53
	jne	@@23	;@32E58
	jmp	@@33	;@32E5A
@@23:	cmp	byte ptr [bp-0Eh], 0	;@32E5D
	jne	@@24	;@32E61
	jmp	@@32	;@32E63
@@24:	push	si	;@32E66
	mov	al, 1	;@32E67
	push	ax	;@32E69
	db	9Ah, 9Dh, 0, 38h, 2	; lcall 0x238, 0x9d	;@32E6A
	mov	word ptr [bp-0Ah], ax	;@32E6F
	cmp	word ptr [bp-6], 0	;@32E72
	je	@@25	;@32E76
	mov	ax, 0CBh	;@32E78
	push	ax	;@32E7B
	push	word ptr [bp+6]	;@32E7C
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@32E7F
	jmp	@@38	;@32E84
@@25:	cmp	word ptr [bp-0Ah], 0	;@32E87
	jne	@@26	;@32E8B
	jmp	@@31	;@32E8D
@@26:	mov	word ptr [bp-16h], 0	;@32E90
	cmp	byte ptr [bp-11h], 0	;@32E95
	je	@@27	;@32E99
	mov	ax, word ptr ds:[6158h]	;@32E9B
	jmp	short @@28	;@32E9E
@@27:	mov	ax, word ptr ds:[60E0h]	;@32EA0
@@28:	mov	word ptr [bp-14h], ax	;@32EA3
	mov	bx, word ptr [bp-0Ch]	;@32EA6
	mov	es, word ptr ds:[65B6h]	;@32EA9
	push	word ptr es:[bx+7]	;@32EAD
	mov	ax, 0Fh	;@32EB1
	push	ax	;@32EB4
	mov	al, 0	;@32EB5
	push	ax	;@32EB7
	db	9Ah, 25h, 0, 10h, 2	; lcall 0x210, 0x25	;@32EB8
	mov	word ptr [bp-0Ch], ax	;@32EBD
	cmp	byte ptr [bp-0Dh], 0	;@32EC0
	jne	@@29	;@32EC4
	cmp	word ptr [bp-4], 0	;@32EC6
	je	@@30	;@32ECA
@@29:	push	ss	;@32ECC
	lea	ax, [bp-2]	;@32ECD
	push	ax	;@32ED0
	push	ss	;@32ED1
	lea	ax, [bp-16h]	;@32ED2
	push	ax	;@32ED5
	db	9Ah, 61h, 0, 0D8h, 2	; lcall 0x2d8, 0x61	;@32ED6
@@30:	push	word ptr [bp-14h]	;@32EDB
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@32EDE
	push	ax	;@32EE3
	push	word ptr [bp-8]	;@32EE4
	push	word ptr [bp-4]	;@32EE7
	push	word ptr [bp-0Ch]	;@32EEA
	push	word ptr [bp-2]	;@32EED
	mov	al, byte ptr [bp-0Dh]	;@32EF0
	push	ax	;@32EF3
	call	BUILD_ALLOC_CALL	;@32EF4
	push	ax	;@32EF7
	push	word ptr ds:[66B4h]	;@32EF8
	xor	ax, ax	;@32EFC
	push	ax	;@32EFE
	push	word ptr [bp-10h]	;@32EFF
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@32F02
	push	ax	;@32F07
	push	word ptr [bp-2]	;@32F08
	push	word ptr ds:[60E4h]	;@32F0B
	push	si	;@32F0F
	push	word ptr [bp-0Ah]	;@32F10
	db	9Ah, 4Dh, 0, 38h, 2	; lcall 0x238, 0x4d	;@32F13
	cwd	;@32F18
	push	dx	;@32F19
	push	ax	;@32F1A
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@32F1B
	push	ax	;@32F20
	mov	ax, 1Dh	;@32F21
	push	ax	;@32F24
	push	word ptr [bp-0Ah]	;@32F25
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@32F28
	push	ax	;@32F2D
	db	9Ah, 2Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x2f	;@32F2E
	push	ax	;@32F33
	db	9Ah, 8Eh, 0, 0D8h, 2	; lcall 0x2d8, 0x8e	;@32F34
	mov	di, ax	;@32F39
	push	word ptr [bp-16h]	;@32F3B
	push	di	;@32F3E
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@32F3F
	mov	di, ax	;@32F44
	jmp	@@37	;@32F46
@@31:	mov	ax, 0E1h	;@32F49
	push	ax	;@32F4C
	mov	ax, 5	;@32F4D
	push	ax	;@32F50
	xor	ax, ax	;@32F51
	push	ax	;@32F53
	push	si	;@32F54
	db	9Ah, 20h, 0, 0C8h, 2	; lcall 0x2c8, 0x20	;@32F55
	jmp	@@17	;@32F5A
@@32:	push	word ptr [bp-8]	;@32F5D
	push	word ptr [bp-4]	;@32F60
	push	word ptr [bp-0Ch]	;@32F63
	push	word ptr [bp-2]	;@32F66
	mov	al, byte ptr [bp-0Dh]	;@32F69
	push	ax	;@32F6C
	call	BUILD_ALLOC_CALL	;@32F6D
	mov	di, ax	;@32F70
	mov	ax, 18h	;@32F72
	push	ax	;@32F75
	push	di	;@32F76
	db	9Ah, 2Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x2f	;@32F77
	push	ax	;@32F7C
	push	si	;@32F7D
	push	word ptr [bp-6]	;@32F7E
	db	9Ah, 5Ch, 0, 38h, 2	; lcall 0x238, 0x5c	;@32F81
	mov	di, ax	;@32F86
	add	ax, 14h	;@32F88
	push	word ptr ds:[83A2h]	;@32F8B
	push	ax	;@32F8F
	mov	ax, word ptr [bp+6]	;@32F90
	add	ax, 14h	;@32F93
	push	word ptr ds:[83A2h]	;@32F96
	push	ax	;@32F9A
	mov	cx, 6	;@32F9B
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@32F9E
	jmp	@@37	;@32FA3
@@33:	push	word ptr [bp-8]	;@32FA6
	push	word ptr [bp-4]	;@32FA9
	push	word ptr [bp-0Ch]	;@32FAC
	push	word ptr [bp-2]	;@32FAF
	mov	al, 1	;@32FB2
	push	ax	;@32FB4
	call	BUILD_ALLOC_CALL	;@32FB5
	mov	di, ax	;@32FB8
	cmp	word ptr [bp-6], 0	;@32FBA
	jne	@@34	;@32FBE
	jmp	@@37	;@32FC0
@@34:	mov	word ptr [bp-16h], 0	;@32FC3
	jmp	short @@36	;@32FC8
@@35:	push	word ptr [bp-16h]	;@32FCA
	mov	bx, word ptr [bp-6]	;@32FCD
	mov	es, word ptr ds:[83A2h]	;@32FD0
	push	word ptr es:[bx+0Ch]	;@32FD4
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@32FD8
	mov	word ptr [bp-16h], ax	;@32FDD
	mov	ax, word ptr [bp-6]	;@32FE0
	mov	word ptr [bp-18h], ax	;@32FE3
	mov	bx, word ptr [bp-6]	;@32FE6
	mov	es, word ptr ds:[83A2h]	;@32FE9
	mov	ax, word ptr es:[bx+0Ah]	;@32FED
	mov	word ptr [bp-6], ax	;@32FF1
	push	word ptr [bp-18h]	;@32FF4
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@32FF7
@@36:	cmp	word ptr [bp-6], 0	;@32FFC
	jne	@@35	;@33000
	push	word ptr [bp-0Ch]	;@33002
	db	9Ah, 0C0h, 0, 0D8h, 2	; lcall 0x2d8, 0xc0	;@33005
	mov	word ptr [bp-1Ah], ax	;@3300A
	mov	ax, 5	;@3300D
	push	ax	;@33010
	push	word ptr [bp-1Ah]	;@33011
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@33014
	push	ax	;@33019
	push	word ptr [bp-0Ch]	;@3301A
	push	di	;@3301D
	db	9Ah, 84h, 0, 0D8h, 2	; lcall 0x2d8, 0x84	;@3301E
	push	ax	;@33023
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@33024
	mov	di, ax	;@33029
	push	di	;@3302B
	mov	ax, 0Bh	;@3302C
	push	ax	;@3302F
	mov	ax, 18h	;@33030
	push	ax	;@33033
	push	word ptr [bp-1Ah]	;@33034
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@33037
	push	ax	;@3303C
	db	9Ah, 2Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x2f	;@3303D
	push	ax	;@33042
	push	word ptr [bp-16h]	;@33043
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@33046
	push	ax	;@3304B
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@3304C
	mov	di, ax	;@33051
	push	di	;@33053
	push	word ptr [bp-1Ah]	;@33054
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@33057
	push	ax	;@3305C
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@3305D
	mov	di, ax	;@33062
@@37:	push	word ptr [bp-0Ch]	;@33064
	push	di	;@33067
	db	9Ah, 84h, 0, 0D8h, 2	; lcall 0x2d8, 0x84	;@33068
	push	ax	;@3306D
	push	word ptr [bp-0Ch]	;@3306E
	xor	ax, ax	;@33071
	push	ax	;@33073
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@33074
@@38:	pop	di	;@33079
	pop	si	;@3307A
	mov	sp, bp	;@3307B
	pop	bp	;@3307D
	retf	2	;@3307E
FIND_DELETE_OPERATOR:	inc	bp	;@33081
	push	bp	;@33082
	mov	bp, sp	;@33083
	dec	sp	;@33085
	dec	sp	;@33086
	push	si	;@33087
	push	di	;@33088
	mov	di, word ptr [bp+4]	;@33089
	mov	es, word ptr ds:[65B6h]	;@3308C
	mov	bx, word ptr es:[di]	;@33090
	mov	al, byte ptr [bx+9EAh]	;@33093
	mov	ah, 0	;@33097
	test	ax, 40h	;@33099
	jne	@@2	;@3309C
@@1:	xor	ax, ax	;@3309E
	jmp	short @@5	;@330A0
@@2:	push	word ptr ds:[6470h]	;@330A2
	push	di	;@330A6
	db	9Ah, 25h, 0, 40h, 5	; lcall 0x540, 0x25	;@330A7
	mov	word ptr [bp-2], ax	;@330AC
	cmp	word ptr [bp-2], 0	;@330AF
	jne	@@3	;@330B3
	jmp	@@1	;@330B5
@@3:	mov	bx, word ptr [bp-2]	;@330B7
	mov	es, word ptr ds:[7AC0h]	;@330BA
	mov	si, word ptr es:[bx+6]	;@330BE
	mov	es, word ptr ds:[662Ch]	;@330C2
	cmp	word ptr es:[si+13h], 0	;@330C6
	je	@@4	;@330CB
	mov	bx, word ptr es:[si+4]	;@330CD
	mov	es, word ptr ds:[65B6h]	;@330D1
	mov	bx, word ptr es:[bx+9]	;@330D5
	mov	es, word ptr ds:[6644h]	;@330D9
	cmp	word ptr es:[bx], 0	;@330DD
	jne	@@4	;@330E1
	mov	es, word ptr ds:[662Ch]	;@330E3
	mov	si, word ptr es:[si+13h]	;@330E7
@@4:	mov	ax, si	;@330EB
@@5:	pop	di	;@330ED
	pop	si	;@330EE
	mov	sp, bp	;@330EF
	pop	bp	;@330F1
	dec	bp	;@330F2
	ret	2	;@330F3
	push	bp	;@330F6
	mov	bp, sp	;@330F7
	sub	sp, 10h	;@330F9
	push	si	;@330FC
	push	di	;@330FD
	mov	bx, word ptr [bp+6]	;@330FE
	mov	es, word ptr ds:[83A2h]	;@33101
	push	word ptr es:[bx+0Ch]	;@33105
	xor	ax, ax	;@33109
	push	ax	;@3310B
	push	ax	;@3310C
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@3310D
	push	ax	;@33112
	db	9Ah, 48h, 0, 0F8h, 1	; lcall 0x1f8, 0x48	;@33113
	mov	word ptr [bp-2], ax	;@33118
	mov	bx, word ptr [bp-2]	;@3311B
	mov	es, word ptr ds:[83A2h]	;@3311E
	mov	bx, word ptr es:[bx+8]	;@33122
	mov	es, word ptr ds:[65B6h]	;@33126
	mov	bx, word ptr es:[bx]	;@3312A
	mov	al, byte ptr [bx+9EAh]	;@3312D
	mov	ah, 0	;@33131
	test	ax, 14h	;@33133
	jne	@@6	;@33136
	mov	ax, 12h	;@33138
	push	ax	;@3313B
	push	word ptr [bp-2]	;@3313C
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@3313F
	jmp	@@26	;@33144
@@6:	mov	bx, word ptr [bp-2]	;@33147
	mov	es, word ptr ds:[83A2h]	;@3314A
	mov	bx, word ptr es:[bx+8]	;@3314E
	mov	es, word ptr ds:[65B6h]	;@33152
	mov	ax, word ptr es:[bx+7]	;@33156
	mov	word ptr [bp-6], ax	;@3315A
	push	word ptr [bp-6]	;@3315D
	call	FIND_DELETE_OPERATOR	;@33160
	mov	di, ax	;@33163
	or	di, di	;@33165
	je	@@7	;@33167
	mov	bx, word ptr [bp+6]	;@33169
	mov	es, word ptr ds:[83A2h]	;@3316C
	mov	al, byte ptr es:[bx+6]	;@33170
	mov	ah, 0	;@33174
	test	ax, 20h	;@33176
	jne	@@7	;@33179
	mov	ax, 1	;@3317B
	jmp	short @@8	;@3317E
@@7:	xor	ax, ax	;@33180
@@8:	mov	byte ptr [bp-7], al	;@33182
	mov	bx, word ptr [bp+6]	;@33185
	mov	es, word ptr ds:[83A2h]	;@33188
	push	word ptr es:[bx+0Ah]	;@3318C
	xor	ax, ax	;@33190
	push	ax	;@33192
	push	ax	;@33193
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@33194
	push	ax	;@33199
	db	9Ah, 48h, 0, 0F8h, 1	; lcall 0x1f8, 0x48	;@3319A
	mov	word ptr [bp-4], ax	;@3319F
	mov	es, word ptr ds:[83A2h]	;@331A2
	mov	bx, word ptr [bp-4]	;@331A6
	cmp	word ptr es:[bx], 2	;@331A9
	jne	@@9	;@331AD
	cmp	word ptr es:[bx+0Ch], 0	;@331AF
	jne	@@9	;@331B4
	cmp	word ptr es:[bx+0Ah], 1	;@331B6
	jne	@@9	;@331BB
	mov	ax, 1	;@331BD
	jmp	short @@10	;@331C0
@@9:	xor	ax, ax	;@331C2
@@10:	mov	byte ptr [bp-8], al	;@331C4
	mov	bx, word ptr [bp-6]	;@331C7
	mov	es, word ptr ds:[65B6h]	;@331CA
	test	byte ptr es:[bx+2], 8	;@331CE
	jne	@@11	;@331D3
	jmp	@@20	;@331D5
@@11:	push	word ptr ds:[63AAh]	;@331D8
	push	word ptr [bp-6]	;@331DC
	db	9Ah, 0C5h, 0, 28h, 3	; lcall 0x328, 0xc5	;@331DF
	mov	word ptr [bp-0Ah], ax	;@331E4
	cmp	word ptr [bp-0Ah], 0	;@331E7
	je	@@12	;@331EB
	mov	bx, word ptr [bp-0Ah]	;@331ED
	mov	es, word ptr ds:[7AC0h]	;@331F0
	mov	bx, word ptr es:[bx+6]	;@331F4
	mov	es, word ptr ds:[662Ch]	;@331F8
	cmp	word ptr es:[bx+15h], 0	;@331FC
	je	@@12	;@33201
	mov	ax, 1	;@33203
	jmp	short @@13	;@33206
@@12:	xor	ax, ax	;@33208
@@13:	mov	byte ptr [bp-0Bh], al	;@3320A
	mov	word ptr [bp-0Eh], 0	;@3320D
	cmp	byte ptr [bp-0Bh], 0	;@33212
	jne	@@14	;@33216
	cmp	byte ptr [bp-7], 0	;@33218
	je	@@15	;@3321C
@@14:	push	ss	;@3321E
	lea	ax, [bp-2]	;@3321F
	push	ax	;@33222
	push	ss	;@33223
	lea	ax, [bp-0Eh]	;@33224
	push	ax	;@33227
	db	9Ah, 61h, 0, 0D8h, 2	; lcall 0x2d8, 0x61	;@33228
@@15:	push	word ptr [bp-2]	;@3322D
	xor	ax, ax	;@33230
	push	ax	;@33232
	push	ax	;@33233
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@33234
	mov	word ptr [bp-2], ax	;@33239
	push	word ptr [bp-2]	;@3323C
	db	9Ah, 66h, 0, 0D8h, 2	; lcall 0x2d8, 0x66	;@3323F
	push	ax	;@33244
	db	9Ah, 3Eh, 0, 0F8h, 1	; lcall 0x1f8, 0x3e	;@33245
	push	ax	;@3324A
	push	word ptr [bp-6]	;@3324B
	push	word ptr [bp-4]	;@3324E
	cmp	byte ptr [bp-7], 0	;@33251
	je	@@16	;@33255
	mov	ax, 2	;@33257
	jmp	short @@17	;@3325A
@@16:	mov	ax, 3	;@3325C
@@17:	push	ax	;@3325F
	db	9Ah, 57h, 0, 38h, 2	; lcall 0x238, 0x57	;@33260
	mov	si, ax	;@33265
	cmp	byte ptr [bp-7], 0	;@33267
	je	@@18	;@3326B
	push	word ptr ds:[66A8h]	;@3326D
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@33271
	push	ax	;@33276
	push	word ptr [bp-2]	;@33277
	db	9Ah, 66h, 0, 0D8h, 2	; lcall 0x2d8, 0x66	;@3327A
	push	ax	;@3327F
	xor	ax, ax	;@33280
	push	ax	;@33282
	push	ax	;@33283
	push	ax	;@33284
	push	ax	;@33285
	db	9Ah, 8Eh, 0, 0D8h, 2	; lcall 0x2d8, 0x8e	;@33286
	mov	word ptr [bp-10h], ax	;@3328B
	push	si	;@3328E
	push	word ptr [bp-10h]	;@3328F
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@33292
	mov	si, ax	;@33297
@@18:	cmp	byte ptr [bp-0Bh], 0	;@33299
	jne	@@19	;@3329D
	jmp	@@25	;@3329F
@@19:	mov	ax, 6Bh	;@332A2
	push	ax	;@332A5
	push	word ptr [bp-2]	;@332A6
	db	9Ah, 66h, 0, 0D8h, 2	; lcall 0x2d8, 0x66	;@332A9
	push	ax	;@332AE
	push	si	;@332AF
	push	word ptr ds:[64BAh]	;@332B0
	push	word ptr ds:[60E4h]	;@332B4
	xor	ax, ax	;@332B8
	xor	dx, dx	;@332BA
	push	ax	;@332BC
	push	dx	;@332BD
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@332BE
	push	ax	;@332C3
	db	9Ah, 84h, 0, 0D8h, 2	; lcall 0x2d8, 0x84	;@332C4
	push	ax	;@332C9
	db	9Ah, 39h, 0, 0D8h, 2	; lcall 0x2d8, 0x39	;@332CA
	mov	si, ax	;@332CF
	push	word ptr [bp-0Eh]	;@332D1
	push	si	;@332D4
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@332D5
	mov	si, ax	;@332DA
	jmp	@@25	;@332DC
@@20:	mov	al, byte ptr [bp-8]	;@332DF
	mov	ah, 0	;@332E2
	or	ax, ax	;@332E4
	je	@@21	;@332E6
	cmp	byte ptr [bp-7], 0	;@332E8
	jne	@@21	;@332EC
	or	di, di	;@332EE
	jne	@@22	;@332F0
@@21:	mov	di, word ptr ds:[66A8h]	;@332F2
@@22:	mov	es, word ptr ds:[662Ch]	;@332F6
	mov	bx, word ptr es:[di+4]	;@332FA
	mov	es, word ptr ds:[65B6h]	;@332FE
	mov	bx, word ptr es:[bx+9]	;@33302
	mov	es, word ptr ds:[6644h]	;@33306
	cmp	word ptr es:[bx], 0	;@3330A
	je	@@23	;@3330E
	mov	ax, 18h	;@33310
	push	ax	;@33313
	push	word ptr [bp-4]	;@33314
	push	word ptr ds:[66B4h]	;@33317
	mov	bx, word ptr [bp-2]	;@3331B
	mov	es, word ptr ds:[83A2h]	;@3331E
	push	word ptr es:[bx+8]	;@33322
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@33326
	push	dx	;@3332B
	push	ax	;@3332C
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@3332D
	push	ax	;@33332
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@33333
	mov	word ptr [bp-4], ax	;@33338
	jmp	short @@24	;@3333B
@@23:	mov	word ptr [bp-4], 0	;@3333D
@@24:	push	di	;@33342
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@33343
	push	ax	;@33348
	push	word ptr [bp-2]	;@33349
	push	word ptr [bp-4]	;@3334C
	xor	ax, ax	;@3334F
	push	ax	;@33351
	push	ax	;@33352
	push	ax	;@33353
	db	9Ah, 8Eh, 0, 0D8h, 2	; lcall 0x2d8, 0x8e	;@33354
	mov	si, ax	;@33359
	mov	es, word ptr ds:[662Ch]	;@3335B
	test	byte ptr es:[di+6], 10h	;@3335F
	je	@@25	;@33364
	mov	bx, word ptr es:[di]	;@33366
	mov	ax, word ptr es:[bx+4]	;@33369
	mov	es, word ptr ds:[83A2h]	;@3336D
	mov	bx, word ptr es:[si+0Ah]	;@33371
	mov	word ptr es:[bx+0Eh], ax	;@33375
@@25:	push	si	;@33379
	xor	ax, ax	;@3337A
	push	ax	;@3337C
	push	ax	;@3337D
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@3337E
@@26:	pop	di	;@33383
	pop	si	;@33384
	mov	sp, bp	;@33385
	pop	bp	;@33387
	retf	2	;@33388
O077	ends

G3338B	segment byte public 'CODE'
	db	0EFh, 3, 0E9h, 3, 0E0h, 3, 90h, 3, 79h, 3, 5Ch, 3, 4Fh, 3, 45h	;@3338B
	db	3, 3Ch, 3, 32h, 3, 28h, 3, 1Ah, 3, 0F8h, 2, 0EBh, 2, 0CBh, 2, 69h
	db	2, 55h, 2, 4Fh, 2, 40h, 2, 35h, 2, 2Fh, 2, 1Eh, 2, 0Bh, 2, 0F6h
	db	1, 97h, 1, 82h, 1, 51h, 1, 3Bh, 1, 33h, 1, 21h, 1, 7, 1, 0FDh
	db	0, 0F5h, 0, 0E3h, 0, 0AFh, 0, 74h, 0, 6Eh, 0, 62h, 0, 4Fh, 0, 39h
	db	0, 28h, 0, 0DFh, 7, 97h, 7, 82h, 7, 71h, 7, 57h, 7, 1Dh, 7, 0C2h
	db	6, 0BCh, 6, 0ADh, 6, 97h, 6, 83h, 6, 70h, 6, 5Eh, 6, 4Eh, 6, 3Dh
	db	6, 29h, 6, 15h, 6, 0E1h, 5, 0C6h, 5, 0B1h, 5, 0A7h, 5, 97h, 5
	db	68h, 5, 5Fh, 5, 55h, 5, 35h, 5, 2Dh, 5, 7, 5, 1, 5, 0E7h, 4, 0DAh
	db	4, 0B7h, 4, 7Bh, 4, 6Ah, 4, 17h, 4, 3, 4, 0F7h, 0Bh, 0E8h, 0Bh
	db	0D8h, 0Bh, 0D2h, 0Bh, 0C4h, 0Bh, 0B6h, 0Bh, 0ADh, 0Bh, 9Eh, 0Bh
	db	6Ah, 0Bh, 56h, 0Bh, 4Ah, 0Bh, 17h, 0Bh, 0F9h, 0Ah, 0DBh, 0Ah, 0CCh
	db	0Ah, 0C6h, 0Ah, 0AFh, 0Ah, 0A4h, 0Ah, 9Eh, 0Ah, 72h, 0Ah, 49h
	db	0Ah, 25h, 0Ah, 1Fh, 0Ah, 4, 0Ah, 0F5h, 9, 0B1h, 9, 9Ch, 9, 92h
	db	9, 82h, 9, 57h, 9, 28h, 9, 22h, 9, 17h, 9, 0, 9, 0DCh, 8, 0C5h
	db	8, 0B5h, 8, 72h, 8, 49h, 8, 37h, 8, 2Fh, 8, 29h, 8, 1Ah, 8, 0F1h
	db	0Fh, 0E6h, 0Fh, 0CBh, 0Fh, 98h, 0Fh, 54h, 0Fh, 11h, 0Fh, 3, 0Fh
	db	0F1h, 0Eh, 0C0h, 0Eh, 8Ah, 0Eh, 74h, 0Eh, 6Ah, 0Eh, 58h, 0Eh, 3Dh
	db	0Eh, 16h, 0Eh, 0Ch, 0Eh, 0EBh, 0Dh, 71h, 0Dh, 58h, 0Dh, 0, 0Dh
	db	0DAh, 0Ch, 0BEh, 0Ch, 0B4h, 0Ch, 0AAh, 0Ch, 0A0h, 0Ch, 6Fh, 0Ch
	db	4Fh, 0Ch, 0FDh, 13h, 0F3h, 13h, 0DAh, 13h, 0BCh, 13h, 0A4h, 13h
	db	3Bh, 13h, 33h, 13h, 29h, 13h, 22h, 13h, 7, 13h, 1, 13h, 0EAh, 12h
	db	0E4h, 12h, 0D3h, 12h, 91h, 12h, 86h, 12h, 7Ah, 12h, 61h, 12h, 33h
	db	12h, 0BBh, 11h, 0ACh, 11h, 99h, 11h, 6Eh, 11h, 53h, 11h, 4Dh, 11h
	db	16h, 11h, 0F0h, 10h, 0ABh, 10h, 8Eh, 10h, 79h, 10h, 53h, 10h, 12h
	db	10h, 0Dh, 10h, 0D6h, 17h, 92h, 17h, 83h, 17h, 74h, 17h, 6Eh, 17h
	db	4Ah, 17h, 44h, 17h, 18h, 17h, 0D0h, 16h, 94h, 16h, 89h, 16h, 58h
	db	16h, 52h, 16h, 46h, 16h, 31h, 16h, 2Bh, 16h, 24h, 16h, 0Fh, 16h
	db	0DEh, 15h, 0D2h, 15h, 0C9h, 15h, 0BBh, 15h, 0A2h, 15h, 93h, 15h
	db	8Dh, 15h, 87h, 15h, 76h, 15h, 70h, 15h, 59h, 15h, 4Ah, 15h, 44h
	db	15h, 3Eh, 15h, 34h, 15h, 27h, 15h, 21h, 15h, 17h, 15h, 4, 15h
	db	0F5h, 14h, 0EFh, 14h, 0E9h, 14h, 0DFh, 14h, 0D2h, 14h, 0CCh, 14h
	db	0C2h, 14h, 0AFh, 14h, 0A9h, 14h, 0A3h, 14h, 99h, 14h, 8Ch, 14h
	db	86h, 14h, 7Ch, 14h, 69h, 14h, 5Eh, 14h, 3Ah, 14h, 13h, 14h, 0Dh
	db	14h, 0CDh, 1Bh, 0C7h, 1Bh, 72h, 1Bh, 46h, 1Bh, 40h, 1Bh, 0DAh
	db	1Ah, 0A7h, 1Ah, 9Bh, 1Ah, 90h, 1Ah, 8Ah, 1Ah, 7Fh, 1Ah, 79h, 1Ah
	db	70h, 1Ah, 6Ah, 1Ah, 57h, 1Ah, 51h, 1Ah, 47h, 1Ah, 38h, 1Ah, 2Ah
	db	1Ah, 0Bh, 1Ah, 0D1h, 19h, 0B4h, 19h, 0AAh, 19h, 88h, 19h, 72h
	db	19h, 67h, 19h, 61h, 19h, 5Bh, 19h, 4Eh, 19h, 46h, 19h, 35h, 19h
	db	11h, 19h, 9, 19h, 0EBh, 18h, 0B2h, 18h, 9Dh, 18h, 7Ah, 18h, 51h
	db	18h, 1Dh, 18h, 0Dh, 18h, 0B1h, 1Dh, 87h, 1Dh, 76h, 1Dh, 66h, 1Dh
	db	60h, 1Dh, 59h, 1Dh, 8, 1Dh, 0FDh, 1Ch, 0F7h, 1Ch, 0F1h, 1Ch, 0DCh
	db	1Ch, 0C5h, 1Ch, 0B9h, 1Ch, 0ADh, 1Ch, 0A4h, 1Ch, 93h, 1Ch, 78h
	db	1Ch, 72h, 1Ch, 67h, 1Ch, 5Bh, 1Ch, 12h, 1Ch, 0, 0, 0
G3338B	ends

O078	segment para public 'CODE'
	assume	cs:O078
SCAN_FILE_SYMBOLS:	inc	bp	;@335E0
	push	bp	;@335E1
	mov	bp, sp	;@335E2
	sub	sp, 8	;@335E4
	push	si	;@335E7
	push	di	;@335E8
	mov	word ptr [bp-2], 0	;@335E9
	jmp	@@27	;@335EE
@@1:	mov	bx, word ptr [bp-2]	;@335F1
	shl	bx, 1	;@335F4
	mov	ax, word ptr [bx+7AC8h]	;@335F6
	jmp	@@25	;@335FA
@@2:	mov	es, word ptr ds:[7A4Eh]	;@335FD
	mov	bx, word ptr [bp-4]	;@33601
	mov	si, word ptr es:[bx]	;@33604
	jmp	@@23	;@33607
@@3:	mov	es, word ptr ds:[662Ch]	;@3360A
	mov	al, byte ptr es:[si+7]	;@3360E
	mov	ah, 0	;@33612
	and	ax, 7	;@33614
	cmp	ax, 2	;@33617
	jne	@@7	;@3361A
	mov	al, byte ptr ds:[64BCh]	;@3361C
	mov	ah, 0	;@3361F
	or	ax, ax	;@33621
	je	@@4	;@33623
	jmp	@@24	;@33625
@@4:	mov	bx, word ptr es:[si+4]	;@33628
	mov	es, word ptr ds:[65B6h]	;@3362C
	mov	bx, word ptr es:[bx]	;@33630
	test	byte ptr [bx+9EAh], 40h	;@33633
	jne	@@5	;@33638
	jmp	@@24	;@3363A
@@5:	mov	es, word ptr ds:[662Ch]	;@3363D
	push	word ptr es:[si+4]	;@33641
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@33645
	or	ax, dx	;@3364A
	je	@@6	;@3364C
	jmp	@@24	;@3364E
@@6:	mov	ax, 17Fh	;@33651
	push	ax	;@33654
	push	si	;@33655
	db	9Ah, 4Dh, 0, 88h, 2	; lcall 0x288, 0x4d	;@33656
	push	dx	;@3365B
	push	ax	;@3365C
	xor	ax, ax	;@3365D
	xor	dx, dx	;@3365F
	push	ax	;@33661
	push	dx	;@33662
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@33663
	jmp	@@24	;@33668
@@7:	mov	es, word ptr ds:[662Ch]	;@3366B
	mov	al, byte ptr es:[si+6]	;@3366F
	mov	ah, 0	;@33673
	mov	word ptr [bp-6], ax	;@33675
	mov	al, byte ptr es:[si+7]	;@33678
	mov	ah, 0	;@3367C
	sar	ax, 1	;@3367E
	sar	ax, 1	;@33680
	sar	ax, 1	;@33682
	dec	ax	;@33684
	mov	bx, ax	;@33685
	cmp	bx, 3	;@33687
	jbe	@@8	;@3368A
	jmp	@@22	;@3368C
@@8:	shl	bx, 1	;@3368F
	jmp	word ptr cs:[bx+27Eh]	;@33691
	mov	es, word ptr ds:[662Ch]	;@33696
	cmp	word ptr es:[si+8], 0	;@3369A
	je	@@9	;@3369F
	jmp	@@22	;@336A1
@@9:	push	si	;@336A4
	db	9Ah, 66h, 0, 28h, 3	; lcall 0x328, 0x66	;@336A5
	mov	di, ax	;@336AA
	push	di	;@336AC
	db	9Ah, 89h, 0, 28h, 3	; lcall 0x328, 0x89	;@336AD
	test	ax, 80h	;@336B2
	jne	@@10	;@336B5
	jmp	@@22	;@336B7
@@10:	mov	es, word ptr ds:[662Ch]	;@336BA
	push	word ptr es:[si+4]	;@336BE
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@336C2
	or	ax, dx	;@336C7
	je	@@11	;@336C9
	jmp	@@22	;@336CB
@@11:	push	di	;@336CE
	mov	ax, 80h	;@336CF
	push	ax	;@336D2
	db	9Ah, 70h, 0, 28h, 3	; lcall 0x328, 0x70	;@336D3
	jmp	@@22	;@336D8
	test	word ptr [bp-6], 4	;@336DB
	jne	@@13	;@336E0
	cmp	byte ptr ds:[65CAh], 0	;@336E2
	je	@@13	;@336E7
	cmp	byte ptr ds:[64BCh], 0	;@336E9
	je	@@12	;@336EE
	mov	es, word ptr ds:[662Ch]	;@336F0
	mov	al, byte ptr es:[si+0Ch]	;@336F4
	mov	ah, 0	;@336F8
	and	ax, 3	;@336FA
	cmp	ax, 1	;@336FD
	je	@@13	;@33700
@@12:	mov	ax, 17Ch	;@33702
	push	ax	;@33705
	push	si	;@33706
	db	9Ah, 4Dh, 0, 88h, 2	; lcall 0x288, 0x4d	;@33707
	push	dx	;@3370C
	push	ax	;@3370D
	xor	ax, ax	;@3370E
	xor	dx, dx	;@33710
	push	ax	;@33712
	push	dx	;@33713
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@33714
@@13:	test	word ptr [bp-6], 1	;@33719
	je	@@14	;@3371E
	jmp	@@22	;@33720
@@14:	push	si	;@33723
	db	9Ah, 66h, 0, 28h, 3	; lcall 0x328, 0x66	;@33724
	mov	di, ax	;@33729
	mov	es, word ptr ds:[662Ch]	;@3372B
	mov	bx, word ptr es:[si+4]	;@3372F
	mov	es, word ptr ds:[65B6h]	;@33733
	cmp	word ptr es:[bx], 12h	;@33737
	jne	@@16	;@3373B
	test	word ptr [bp-6], 4	;@3373D
	jne	@@15	;@33742
	jmp	@@22	;@33744
@@15:	mov	ax, 5Ah	;@33747
	push	ax	;@3374A
	push	si	;@3374B
	db	9Ah, 4Dh, 0, 88h, 2	; lcall 0x288, 0x4d	;@3374C
	push	dx	;@33751
	push	ax	;@33752
	xor	ax, ax	;@33753
	xor	dx, dx	;@33755
	push	ax	;@33757
	push	dx	;@33758
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@33759
	jmp	@@22	;@3375E
@@16:	mov	es, word ptr ds:[662Ch]	;@33761
	mov	bx, word ptr es:[si+4]	;@33765
	mov	es, word ptr ds:[65B6h]	;@33769
	cmp	word ptr es:[bx], 11h	;@3376D
	jne	@@17	;@33771
	mov	es, word ptr ds:[662Ch]	;@33773
	mov	bx, word ptr es:[si+4]	;@33777
	mov	es, word ptr ds:[65B6h]	;@3377B
	test	byte ptr es:[bx+2], 40h	;@3377F
	je	@@17	;@33784
	push	di	;@33786
	mov	es, word ptr ds:[662Ch]	;@33787
	push	word ptr es:[si+4]	;@3378B
	db	9Ah, 20h, 0, 48h, 2	; lcall 0x248, 0x20	;@3378F
	push	ax	;@33794
	call	dword ptr ds:[835Ch]	;@33795
	push	si	;@33799
	db	9Ah, 25h, 0, 48h, 2	; lcall 0x248, 0x25	;@3379A
	jmp	@@22	;@3379F
@@17:	push	di	;@337A2
	call	dword ptr ds:[8350h]	;@337A3
	cmp	ax, 0FFFFh	;@337A7
	jne	@@20	;@337AA
	mov	es, word ptr ds:[662Ch]	;@337AC
	mov	bx, word ptr es:[si+4]	;@337B0
	mov	es, word ptr ds:[65B6h]	;@337B4
	test	byte ptr es:[bx+2], 80h	;@337B8
	je	@@18	;@337BD
	push	di	;@337BF
	db	9Ah, 2Ah, 0, 70h, 3	; lcall 0x370, 0x2a	;@337C0
	push	ax	;@337C5
	jmp	short @@19	;@337C6
@@18:	push	di	;@337C8
	push	word ptr ds:[886Eh]	;@337C9
@@19:	call	dword ptr ds:[835Ch]	;@337CD
@@20:	push	di	;@337D1
	call	dword ptr ds:[8350h]	;@337D2
	push	ax	;@337D6
	call	dword ptr ds:[89F4h]	;@337D7
	mov	es, word ptr ds:[662Ch]	;@337DB
	push	word ptr es:[si+4]	;@337DF
	call	dword ptr ds:[82FCh]	;@337E3
	push	ax	;@337E7
	call	dword ptr ds:[89F0h]	;@337E8
	push	di	;@337EC
	call	dword ptr ds:[89ECh]	;@337ED
	mov	es, word ptr ds:[662Ch]	;@337F1
	push	word ptr es:[si+4]	;@337F5
	call	dword ptr ds:[8380h]	;@337F9
	mov	word ptr [bp-8], ax	;@337FD
	cmp	word ptr [bp-8], 0	;@33800
	jne	@@21	;@33804
	mov	ax, 109h	;@33806
	push	ax	;@33809
	push	si	;@3380A
	db	9Ah, 4Dh, 0, 88h, 2	; lcall 0x288, 0x4d	;@3380B
	push	dx	;@33810
	push	ax	;@33811
	xor	ax, ax	;@33812
	xor	dx, dx	;@33814
	push	ax	;@33816
	push	dx	;@33817
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@33818
	jmp	short @@22	;@3381D
@@21:	push	word ptr [bp-8]	;@3381F
	call	dword ptr ds:[89F8h]	;@33822
@@22:	mov	es, word ptr ds:[662Ch]	;@33826
	mov	si, word ptr es:[si]	;@3382A
@@23:	or	si, si	;@3382D
	je	@@24	;@3382F
	jmp	@@3	;@33831
@@24:	mov	es, word ptr ds:[7A56h]	;@33834
	mov	bx, word ptr [bp-4]	;@33838
	mov	ax, word ptr es:[bx]	;@3383B
@@25:	mov	word ptr [bp-4], ax	;@3383E
	cmp	word ptr [bp-4], 0	;@33841
	je	@@26	;@33845
	jmp	@@2	;@33847
@@26:	inc	word ptr [bp-2]	;@3384A
@@27:	cmp	word ptr [bp-2], 400h	;@3384D
	jge	@@28	;@33852
	jmp	@@1	;@33854
@@28:	pop	di	;@33857
	pop	si	;@33858
	mov	sp, bp	;@33859
	pop	bp	;@3385B
	dec	bp	;@3385C
	ret	;@3385D
	db	39h, 1, 0B6h, 0, 0FBh, 0, 0FBh, 0	;@3385E
	push	bp	;@33866
	mov	bp, sp	;@33867
	call	SCAN_FILE_SYMBOLS	;@33869
	pop	bp	;@3386C
	retf	;@3386D
O078	ends

G3386E	segment byte public 'CODE'
	db	3Bh, 2, 2Eh, 2, 0E3h, 1, 0BDh, 1, 0B2h, 1, 7Ch, 1, 6Fh, 1, 47h	;@3386E
	db	1, 37h, 1, 2Ah, 1, 0F6h, 0, 0E5h, 0, 0D0h, 0, 0C8h, 0, 86h, 0
	db	79h, 0, 68h, 0
G3386E	ends

O079	segment para public 'CODE'
	assume	cs:O079
L33890:	push	bp	;@33890
	mov	bp, sp	;@33891
	sub	sp, 6	;@33893
	push	si	;@33896
	push	di	;@33897
	mov	al, byte ptr ds:[64BCh]	;@33898
	mov	ah, 0	;@3389B
	or	ax, ax	;@3389D
	jne	@@2	;@3389F
@@1:	mov	ax, word ptr [bp+8]	;@338A1
	jmp	@@10	;@338A4
@@2:	mov	bx, word ptr [bp+8]	;@338A7
	mov	es, word ptr ds:[83A2h]	;@338AA
	mov	di, word ptr es:[bx+0Ah]	;@338AE
	mov	ax, word ptr es:[di+0Ah]	;@338B2
	mov	word ptr [bp-4], ax	;@338B6
	cmp	byte ptr ds:[64BCh], 0	;@338B9
	je	@@3	;@338BE
	push	word ptr [bp-4]	;@338C0
	db	9Ah, 52h, 0, 38h, 2	; lcall 0x238, 0x52	;@338C3
@@3:	cmp	byte ptr [bp+6], 0	;@338C8
	jne	@@4	;@338CC
	mov	es, word ptr ds:[83A2h]	;@338CE
	mov	bx, word ptr es:[di+8]	;@338D2
	mov	es, word ptr ds:[65B6h]	;@338D6
	cmp	word ptr es:[bx+3], 0	;@338DA
	jne	@@5	;@338DF
@@4:	jmp	@@1	;@338E1
@@5:	push	word ptr [bp-4]	;@338E3
	push	word ptr ds:[6654h]	;@338E6
	db	9Ah, 2Fh, 0, 40h, 5	; lcall 0x540, 0x2f	;@338EA
	mov	ah, 0	;@338EF
	or	ax, ax	;@338F1
	jne	@@6	;@338F3
	mov	ax, 0B6h	;@338F5
	push	ax	;@338F8
	push	word ptr [bp-4]	;@338F9
	db	9Ah, 39h, 0, 0C8h, 2	; lcall 0x2c8, 0x39	;@338FC
	push	dx	;@33901
	push	ax	;@33902
	xor	ax, ax	;@33903
	xor	dx, dx	;@33905
	push	ax	;@33907
	push	dx	;@33908
	push	word ptr [bp+8]	;@33909
	db	9Ah, 3Eh, 0, 0D8h, 2	; lcall 0x2d8, 0x3e	;@3390C
	jmp	@@10	;@33911
@@6:	mov	es, word ptr ds:[83A2h]	;@33914
	cmp	word ptr es:[di+0Eh], 0	;@33918
	jne	@@7	;@3391D
	mov	ax, 0DEh	;@3391F
	push	ax	;@33922
	push	word ptr [bp+8]	;@33923
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@33926
	jmp	@@10	;@3392B
@@7:	db	9Ah, 0A2h, 0, 0D8h, 2	; lcall 0x2d8, 0xa2	;@3392E
	mov	si, ax	;@33933
	mov	es, word ptr ds:[83A2h]	;@33935
	mov	word ptr es:[si], 48h	;@33939
	push	word ptr es:[di+8]	;@3393E
	mov	ax, 0Dh	;@33942
	push	ax	;@33945
	mov	al, 0	;@33946
	push	ax	;@33948
	db	9Ah, 25h, 0, 10h, 2	; lcall 0x210, 0x25	;@33949
	mov	es, word ptr ds:[83A2h]	;@3394E
	mov	word ptr es:[si+8], ax	;@33952
	mov	bx, word ptr es:[si+8]	;@33956
	mov	es, word ptr ds:[65B6h]	;@3395A
	mov	byte ptr es:[bx+0Dh], 0Bh	;@3395E
	mov	es, word ptr ds:[83A2h]	;@33963
	mov	ax, word ptr [bp-4]	;@33967
	mov	word ptr es:[si+0Eh], ax	;@3396A
	mov	es, word ptr ds:[662Ch]	;@3396E
	mov	bx, word ptr [bp-4]	;@33972
	mov	bx, word ptr es:[bx]	;@33975
	mov	ax, word ptr es:[bx+4]	;@33978
	mov	word ptr [bp-6], ax	;@3397C
	mov	es, word ptr ds:[83A2h]	;@3397F
	push	word ptr es:[di+0Eh]	;@33983
	push	word ptr [bp-6]	;@33987
	db	9Ah, 2Ah, 0, 30h, 5	; lcall 0x530, 0x2a	;@3398A
	mov	es, word ptr ds:[83A2h]	;@3398F
	mov	word ptr es:[si+0Ah], ax	;@33993
	mov	bx, word ptr [bp-4]	;@33997
	mov	es, word ptr ds:[662Ch]	;@3399A
	cmp	word ptr es:[bx+15h], 0	;@3399E
	je	@@8	;@339A3
	push	word ptr [bp-6]	;@339A5
	db	9Ah, 20h, 0, 38h, 2	; lcall 0x238, 0x20	;@339A8
	mov	word ptr [bp-2], ax	;@339AD
	mov	bx, word ptr [bp-2]	;@339B0
	mov	es, word ptr ds:[7AC0h]	;@339B3
	mov	ax, word ptr es:[bx+6]	;@339B7
	mov	es, word ptr ds:[83A2h]	;@339BB
	mov	word ptr es:[si+0Ch], ax	;@339BF
	jmp	short @@9	;@339C3
@@8:	mov	es, word ptr ds:[83A2h]	;@339C5
	mov	word ptr es:[si+0Ch], 0	;@339C9
@@9:	mov	es, word ptr ds:[83A2h]	;@339CF
	or	byte ptr es:[si+6], 1	;@339D3
	push	word ptr [bp+8]	;@339D8
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@339DB
	push	di	;@339E0
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@339E1
	mov	ax, si	;@339E6
@@10:	pop	di	;@339E8
	pop	si	;@339E9
	mov	sp, bp	;@339EA
	pop	bp	;@339EC
	retf	4	;@339ED
	push	bp	;@339F0
	mov	bp, sp	;@339F1
	dec	sp	;@339F3
	dec	sp	;@339F4
	push	si	;@339F5
	push	di	;@339F6
	mov	si, word ptr [bp+6]	;@339F7
	mov	es, word ptr ds:[83A2h]	;@339FA
	push	word ptr es:[si+8]	;@339FE
	mov	al, 1	;@33A02
	push	ax	;@33A04
	db	9Ah, 34h, 0, 0D8h, 2	; lcall 0x2d8, 0x34	;@33A05
	mov	word ptr [bp-2], ax	;@33A0A
	cmp	byte ptr ds:[65CAh], 0	;@33A0D
	jne	@@11	;@33A12
	mov	ax, word ptr ds:[65B4h]	;@33A14
	cmp	ax, word ptr ds:[65DCh]	;@33A17
	jne	@@12	;@33A1B
@@11:	push	ds	;@33A1D
	mov	ax, 6162h	;@33A1E
	push	ax	;@33A21
	mov	ax, 6	;@33A22
	push	ax	;@33A25
	db	9Ah, 25h, 0, 0E0h, 3	; lcall 0x3e0, 0x25	;@33A26
	mov	di, ax	;@33A2B
	mov	es, word ptr ds:[6162h]	;@33A2D
	mov	ax, word ptr ds:[6374h]	;@33A31
	mov	word ptr es:[di], ax	;@33A34
	mov	word ptr ds:[6374h], di	;@33A37
	mov	ax, word ptr [bp-2]	;@33A3B
	mov	word ptr es:[di+2], ax	;@33A3E
	push	si	;@33A42
	xor	ax, ax	;@33A43
	push	ax	;@33A45
	db	9Ah, 0B6h, 0, 0D8h, 2	; lcall 0x2d8, 0xb6	;@33A46
	mov	si, ax	;@33A4B
	push	si	;@33A4D
	db	9Ah, 2Fh, 0, 20h, 3	; lcall 0x320, 0x2f	;@33A4E
	mov	es, word ptr ds:[6162h]	;@33A53
	mov	word ptr es:[di+4], ax	;@33A57
@@12:	push	si	;@33A5B
	db	9Ah, 43h, 0, 0D8h, 2	; lcall 0x2d8, 0x43	;@33A5C
	push	word ptr [bp-2]	;@33A61
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@33A64
	push	ax	;@33A69
	xor	ax, ax	;@33A6A
	push	ax	;@33A6C
	push	ax	;@33A6D
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@33A6E
	pop	di	;@33A73
	pop	si	;@33A74
	mov	sp, bp	;@33A75
	pop	bp	;@33A77
	retf	2	;@33A78
O079	ends

G33A7B	segment byte public 'CODE'
	db	0E1h, 1, 0D7h, 1, 0CFh, 1, 0C1h, 1, 0B9h, 1, 99h, 1, 78h, 1, 54h	;@33A7B
	db	1, 4Eh, 1, 1Bh, 1, 0FDh, 0, 0BCh, 0, 0A1h, 0, 99h, 0, 7Fh, 0, 6Fh
	db	0, 5Dh, 0, 36h, 0, 0
G33A7B	ends

O080	segment para public 'CODE'
	assume	cs:O080
L33AA0:	push	bp	;@33AA0
	mov	bp, sp	;@33AA1
	sub	sp, 16h	;@33AA3
	push	si	;@33AA6
	mov	al, byte ptr ds:[6156h]	;@33AA7
	mov	byte ptr [bp-1], al	;@33AAA
	mov	byte ptr ds:[79ECh], 1	;@33AAD
	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@33AB2
	lea	ax, [bp-16h]	;@33AB7
	push	ss	;@33ABA
	push	ax	;@33ABB
	mov	ax, 659Eh	;@33ABC
	push	ds	;@33ABF
	push	ax	;@33AC0
	mov	cx, 13h	;@33AC1
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@33AC4
	mov	ax, 659Eh	;@33AC9
	push	ds	;@33ACC
	push	ax	;@33ACD
	mov	ax, 847Ch	;@33ACE
	push	ds	;@33AD1
	push	ax	;@33AD2
	mov	cx, 13h	;@33AD3
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@33AD6
	mov	byte ptr ds:[6156h], 0	;@33ADB
	mov	ax, word ptr ds:[659Eh]	;@33AE0
	mov	word ptr ds:[60DEh], ax	;@33AE3
	mov	word ptr ds:[847Ch], 82h	;@33AE6
	mov	ax, 0Ah	;@33AEC
	push	ax	;@33AEF
	db	9Ah, 25h, 0, 0D0h, 2	; lcall 0x2d0, 0x25	;@33AF0
	push	ax	;@33AF5
	push	word ptr ds:[64B8h]	;@33AF6
	db	9Ah, 20h, 0, 0D8h, 1	; lcall 0x1d8, 0x20	;@33AFA
	push	ax	;@33AFF
	mov	al, 0	;@33B00
	push	ax	;@33B02
	db	9Ah, 61h, 0, 18h, 3	; lcall 0x318, 0x61	;@33B03
	mov	si, ax	;@33B08
	mov	byte ptr ds:[79ECh], 0	;@33B0A
	mov	ax, 659Eh	;@33B0F
	push	ds	;@33B12
	push	ax	;@33B13
	lea	ax, [bp-16h]	;@33B14
	push	ss	;@33B17
	push	ax	;@33B18
	mov	cx, 13h	;@33B19
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@33B1C
	mov	ax, word ptr ds:[659Eh]	;@33B21
	mov	word ptr ds:[60DEh], ax	;@33B24
	mov	al, byte ptr [bp-1]	;@33B27
	mov	byte ptr ds:[6156h], al	;@33B2A
	mov	es, word ptr ds:[83A2h]	;@33B2D
	cmp	word ptr es:[si], 2	;@33B31
	jne	@@1	;@33B35
	mov	ax, word ptr es:[si+0Ch]	;@33B37
	mov	dx, word ptr es:[si+0Ah]	;@33B3B
	mov	word ptr ds:[8487h], ax	;@33B3F
	mov	word ptr ds:[8485h], dx	;@33B42
	push	si	;@33B46
	db	9Ah, 43h, 0, 0D8h, 2	; lcall 0x2d8, 0x43	;@33B47
	mov	ax, 1	;@33B4C
	jmp	short @@2	;@33B4F
@@1:	mov	ax, 0F1h	;@33B51
	push	ax	;@33B54
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@33B55
	pop	cx	;@33B5A
	push	si	;@33B5B
	db	9Ah, 43h, 0, 0D8h, 2	; lcall 0x2d8, 0x43	;@33B5C
	xor	ax, ax	;@33B61
@@2:	pop	si	;@33B63
	mov	sp, bp	;@33B64
	pop	bp	;@33B66
	retf	;@33B67
	push	bp	;@33B68
	mov	bp, sp	;@33B69
	push	si	;@33B6B
	push	ds	;@33B6C
	mov	ax, 79BAh	;@33B6D
	push	ax	;@33B70
	xor	ax, ax	;@33B71
	push	ax	;@33B73
	db	9Ah, 20h, 0, 40h, 3	; lcall 0x340, 0x20	;@33B74
	push	ax	;@33B79
	db	9Ah, 0CAh, 0, 28h, 3	; lcall 0x328, 0xca	;@33B7A
	mov	si, ax	;@33B7F
	or	si, si	;@33B81
	jne	@@3	;@33B83
	mov	ax, 5Ah	;@33B85
	push	ax	;@33B88
	push	ds	;@33B89
	mov	ax, 79BAh	;@33B8A
	push	ax	;@33B8D
	db	9Ah, 2Fh, 0, 48h, 3	; lcall 0x348, 0x2f	;@33B8E
	mov	ax, 0FFFFh	;@33B93
	jmp	short @@6	;@33B96
@@3:	mov	es, word ptr ds:[662Ch]	;@33B98
	mov	bx, word ptr es:[si+4]	;@33B9C
	mov	es, word ptr ds:[65B6h]	;@33BA0
	cmp	word ptr es:[bx], 12h	;@33BA4
	jne	@@5	;@33BA8
	cmp	word ptr [bp+6], 0	;@33BAA
	jne	@@4	;@33BAE
	mov	es, word ptr ds:[662Ch]	;@33BB0
	mov	bx, word ptr es:[si+4]	;@33BB4
	mov	es, word ptr ds:[65B6h]	;@33BB8
	cmp	word ptr es:[bx+9], 0	;@33BBC
	jne	@@5	;@33BC1
@@4:	push	si	;@33BC3
	db	9Ah, 66h, 0, 28h, 3	; lcall 0x328, 0x66	;@33BC4
	jmp	short @@6	;@33BC9
@@5:	xor	ax, ax	;@33BCB
@@6:	pop	si	;@33BCD
	pop	bp	;@33BCE
	retf	2	;@33BCF
O080	ends

G33BD2	segment byte public 'CODE'
	db	27h, 1, 0F1h, 0, 0DDh, 0, 0D7h, 0, 0BFh, 0, 0B8h, 0, 0AAh, 0, 7Fh	;@33BD2
	db	0, 66h, 0, 5Dh, 0, 53h, 0, 39h, 0, 27h, 0, 15h, 0, 0, 0
G33BD2	ends

O081	segment para public 'CODE'
	assume	cs:O081
APPEND_NAME_BYTE:	inc	bp	;@33BF0
	push	bp	;@33BF1
	mov	bp, sp	;@33BF2
	les	bx, dword ptr [bp+4]	;@33BF4
	cmp	word ptr es:[bx], 1FFh	;@33BF7
	jae	@@1	;@33BFC
	mov	ax, word ptr es:[bx]	;@33BFE
	inc	word ptr es:[bx]	;@33C01
	add	bx, ax	;@33C04
	mov	al, byte ptr [bp+8]	;@33C06
	mov	byte ptr es:[bx+2], al	;@33C09
@@1:	pop	bp	;@33C0D
	dec	bp	;@33C0E
	ret	6	;@33C0F
APPEND_NAME_TEXT:	inc	bp	;@33C12
	push	bp	;@33C13
	mov	bp, sp	;@33C14
	dec	sp	;@33C16
	dec	sp	;@33C17
	jmp	short @@2	;@33C18
@@1:	mov	al, byte ptr [bp-1]	;@33C1A
	push	ax	;@33C1D
	push	word ptr [bp+6]	;@33C1E
	push	word ptr [bp+4]	;@33C21
	call	APPEND_NAME_BYTE	;@33C24
@@2:	les	bx, dword ptr [bp+8]	;@33C27
	inc	word ptr [bp+8]	;@33C2A
	mov	al, byte ptr es:[bx]	;@33C2D
	mov	byte ptr [bp-1], al	;@33C30
	or	al, al	;@33C33
	jne	@@1	;@33C35
	mov	sp, bp	;@33C37
	pop	bp	;@33C39
	dec	bp	;@33C3A
	ret	8	;@33C3B
@@3:	push	bp	;@33C3E
	mov	bp, sp	;@33C3F
	sub	sp, 6	;@33C41
	push	si	;@33C44
	mov	si, word ptr [bp+12h]	;@33C45
	mov	ax, word ptr ds:[68DAh]	;@33C48
	mov	word ptr [bp-2], ax	;@33C4B
	mov	ax, word ptr ds:[68DEh]	;@33C4E
	mov	dx, word ptr ds:[68DCh]	;@33C51
	mov	word ptr [bp-4], ax	;@33C55
	mov	word ptr [bp-6], dx	;@33C58
	cmp	si, 14Dh	;@33C5B
	jge	@@4	;@33C5F
	mov	byte ptr ds:[65CAh], 0	;@33C61
@@4:	mov	al, byte ptr ds:[6694h]	;@33C66
	mov	ah, 0	;@33C69
	or	ax, ax	;@33C6B
	je	@@5	;@33C6D
	cmp	si, 0Ah	;@33C6F
	jl	@@5	;@33C72
	jmp	@@14	;@33C74
@@5:	mov	ax, word ptr [bp+8]	;@33C77
	mov	word ptr ds:[68DAh], ax	;@33C7A
	cmp	word ptr ds:[60F8h], 0	;@33C7D
	je	@@8	;@33C82
	mov	al, byte ptr ds:[6142h]	;@33C84
	mov	ah, 0	;@33C87
	or	ax, ax	;@33C89
	jne	@@8	;@33C8B
	cmp	byte ptr ds:[64BCh], 0	;@33C8D
	je	@@6	;@33C92
	push	word ptr ds:[60F8h]	;@33C94
	db	9Ah, 39h, 0, 0C8h, 2	; lcall 0x2c8, 0x39	;@33C98
	jmp	short @@7	;@33C9D
@@6:	push	word ptr ds:[60F8h]	;@33C9F
	nop	;@33CA3
	push	cs	;@33CA4
	call	@@30	;@33CA5
@@7:	mov	word ptr ds:[68DEh], dx	;@33CA8
	mov	word ptr ds:[68DCh], ax	;@33CAC
	jmp	short @@9	;@33CAF
@@8:	mov	word ptr ds:[68DEh], 0	;@33CB1
	mov	word ptr ds:[68DCh], 0	;@33CB7
@@9:	cmp	si, 0Ah	;@33CBD
	jge	@@10	;@33CC0
	push	word ptr [bp+0Ch]	;@33CC2
	push	word ptr [bp+0Ah]	;@33CC5
	push	word ptr [bp+10h]	;@33CC8
	push	word ptr [bp+0Eh]	;@33CCB
	push	si	;@33CCE
	db	9Ah, 0C6h, 0, 20h, 0	; lcall 0x20, 0xc6	;@33CCF
	jmp	short @@12	;@33CD4
@@10:	cmp	si, 14Dh	;@33CD6
	jge	@@11	;@33CDA
	push	word ptr [bp+0Ch]	;@33CDC
	push	word ptr [bp+0Ah]	;@33CDF
	push	word ptr [bp+10h]	;@33CE2
	push	word ptr [bp+0Eh]	;@33CE5
	push	si	;@33CE8
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@33CE9
	jmp	short @@12	;@33CEE
@@11:	cmp	word ptr ds:[60E6h], 0	;@33CF0
	jne	@@13	;@33CF5
	push	word ptr [bp+0Ch]	;@33CF7
	push	word ptr [bp+0Ah]	;@33CFA
	push	word ptr [bp+10h]	;@33CFD
	push	word ptr [bp+0Eh]	;@33D00
	push	si	;@33D03
	db	9Ah, 6Fh, 1, 20h, 0	; lcall 0x20, 0x16f	;@33D04
@@12:	add	sp, 0Ah	;@33D09
@@13:	mov	ax, word ptr [bp-2]	;@33D0C
	mov	word ptr ds:[68DAh], ax	;@33D0F
	mov	ax, word ptr [bp-4]	;@33D12
	mov	dx, word ptr [bp-6]	;@33D15
	mov	word ptr ds:[68DEh], ax	;@33D18
	mov	word ptr ds:[68DCh], dx	;@33D1B
@@14:	mov	word ptr ds:[616Ah], 0	;@33D1F
	pop	si	;@33D25
	mov	sp, bp	;@33D26
	pop	bp	;@33D28
	retf	0Eh	;@33D29
	push	bp	;@33D2C
	mov	bp, sp	;@33D2D
	push	word ptr [bp+0Eh]	;@33D2F
	push	word ptr [bp+0Ch]	;@33D32
	push	word ptr [bp+0Ah]	;@33D35
	push	word ptr [bp+8]	;@33D38
	push	word ptr [bp+6]	;@33D3B
	push	word ptr ds:[65A3h]	;@33D3E
	push	word ptr ds:[65A5h]	;@33D42
	push	cs	;@33D46
	call	@@3	;@33D47
	pop	bp	;@33D4A
	retf	0Ah	;@33D4B
	push	bp	;@33D4E
	mov	bp, sp	;@33D4F
	push	word ptr [bp+0Eh]	;@33D51
	push	word ptr [bp+0Ch]	;@33D54
	push	word ptr [bp+0Ah]	;@33D57
	push	word ptr [bp+8]	;@33D5A
	push	word ptr [bp+6]	;@33D5D
	push	word ptr ds:[65A3h]	;@33D60
	xor	ax, ax	;@33D64
	push	ax	;@33D66
	push	cs	;@33D67
	call	@@3	;@33D68
	pop	bp	;@33D6B
	retf	0Ah	;@33D6C
	push	bp	;@33D6F
	mov	bp, sp	;@33D70
	push	word ptr [bp+8]	;@33D72
	push	word ptr [bp+6]	;@33D75
	nop	;@33D78
	push	cs	;@33D79
	call	@@27	;@33D7A
	push	dx	;@33D7D
	push	ax	;@33D7E
	xor	ax, ax	;@33D7F
	xor	dx, dx	;@33D81
	push	ax	;@33D83
	push	dx	;@33D84
	push	word ptr ds:[65A3h]	;@33D85
	push	word ptr ds:[65A5h]	;@33D89
	push	cs	;@33D8D
	call	@@3	;@33D8E
	pop	bp	;@33D91
	retf	4	;@33D92
@@15:	push	bp	;@33D95
	mov	bp, sp	;@33D96
	push	word ptr [bp+6]	;@33D98
	les	bx, dword ptr [bp+8]	;@33D9B
	cmp	word ptr es:[bx], 31h	;@33D9E
	jne	@@16	;@33DA2
	mov	ax, word ptr es:[bx+9]	;@33DA4
	jmp	short @@17	;@33DA8
@@16:	les	bx, dword ptr [bp+8]	;@33DAA
	mov	bx, word ptr es:[bx]	;@33DAD
	shl	bx, 1	;@33DB0
	mov	ax, word ptr [bx+639Eh]	;@33DB2
@@17:	push	ax	;@33DB6
	nop	;@33DB7
	push	cs	;@33DB8
	call	@@27	;@33DB9
	push	dx	;@33DBC
	push	ax	;@33DBD
	xor	ax, ax	;@33DBE
	xor	dx, dx	;@33DC0
	push	ax	;@33DC2
	push	dx	;@33DC3
	les	bx, dword ptr [bp+8]	;@33DC4
	push	word ptr es:[bx+5]	;@33DC7
	push	word ptr es:[bx+7]	;@33DCB
	push	cs	;@33DCF
	call	@@3	;@33DD0
	pop	bp	;@33DD3
	retf	6	;@33DD4
	push	bp	;@33DD7
	mov	bp, sp	;@33DD8
	push	ds	;@33DDA
	mov	ax, 659Eh	;@33DDB
	push	ax	;@33DDE
	push	word ptr [bp+6]	;@33DDF
	push	cs	;@33DE2
	call	@@15	;@33DE3
	pop	bp	;@33DE6
	retf	2	;@33DE7
	push	bp	;@33DEA
	mov	bp, sp	;@33DEB
	jmp	short @@19	;@33DED
@@18:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@33DEF
@@19:	mov	bx, word ptr ds:[60DEh]	;@33DF4
	shl	bx, 1	;@33DF8
	test	word ptr [bx+7D3h], 200h	;@33DFA
	jne	@@20	;@33E00
	mov	ax, word ptr ds:[60DEh]	;@33E02
	cmp	ax, word ptr [bp+6]	;@33E05
	jne	@@18	;@33E08
@@20:	pop	bp	;@33E0A
	retf	2	;@33E0B
	push	bp	;@33E0E
	mov	bp, sp	;@33E0F
	push	si	;@33E11
	xor	si, si	;@33E12
	mov	byte ptr ds:[6694h], 1	;@33E14
	jmp	short @@22	;@33E19
@@21:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@33E1B
@@22:	mov	bx, word ptr ds:[60DEh]	;@33E20
	shl	bx, 1	;@33E24
	test	word ptr [bx+7D3h], 1000h	;@33E26
	jne	@@21	;@33E2C
	cmp	word ptr ds:[60DEh], 5	;@33E2E
	jne	@@26	;@33E33
@@23:	cmp	word ptr ds:[60DEh], 5	;@33E35
	jne	@@24	;@33E3A
	inc	si	;@33E3C
@@24:	cmp	word ptr ds:[60DEh], 6	;@33E3D
	jne	@@25	;@33E42
	dec	si	;@33E44
@@25:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@33E45
	or	si, si	;@33E4A
	je	@@26	;@33E4C
	cmp	word ptr ds:[60DEh], 0	;@33E4E
	jne	@@23	;@33E53
@@26:	pop	si	;@33E55
	pop	bp	;@33E56
	retf	;@33E57
@@27:	push	bp	;@33E58
	mov	bp, sp	;@33E59
	sub	sp, 8	;@33E5B
	push	si	;@33E5E
	mov	si, word ptr [bp+6]	;@33E5F
	or	si, si	;@33E62
	jne	@@28	;@33E64
	mov	dx, ds	;@33E66
	mov	ax, 0FF4h	;@33E68
	jmp	short @@29	;@33E6B
@@28:	mov	ax, word ptr ds:[616Ah]	;@33E6D
	add	ax, 616Ch	;@33E70
	mov	word ptr [bp-2], ds	;@33E73
	mov	word ptr [bp-4], ax	;@33E76
	mov	es, word ptr ds:[7A4Eh]	;@33E79
	mov	bx, word ptr es:[si+4]	;@33E7D
	mov	ax, word ptr [bx]	;@33E81
	mov	dx, word ptr es:[si+2]	;@33E83
	mov	word ptr [bp-6], ax	;@33E87
	mov	word ptr [bp-8], dx	;@33E8A
	push	word ptr [bp-6]	;@33E8D
	push	word ptr [bp-8]	;@33E90
	push	ds	;@33E93
	mov	ax, 616Ah	;@33E94
	push	ax	;@33E97
	call	APPEND_NAME_TEXT	;@33E98
	mov	al, 0	;@33E9B
	push	ax	;@33E9D
	push	ds	;@33E9E
	mov	ax, 616Ah	;@33E9F
	push	ax	;@33EA2
	call	APPEND_NAME_BYTE	;@33EA3
	mov	dx, word ptr [bp-2]	;@33EA6
	mov	ax, word ptr [bp-4]	;@33EA9
@@29:	pop	si	;@33EAC
	mov	sp, bp	;@33EAD
	pop	bp	;@33EAF
	retf	2	;@33EB0
@@30:	push	bp	;@33EB3
	mov	bp, sp	;@33EB4
	push	si	;@33EB6
	mov	si, word ptr [bp+6]	;@33EB7
	mov	es, word ptr ds:[662Ch]	;@33EBA
	cmp	word ptr es:[si+2], 0	;@33EBE
	jne	@@31	;@33EC3
	mov	dx, ds	;@33EC5
	mov	ax, 0FF4h	;@33EC7
	jmp	short @@32	;@33ECA
@@31:	mov	es, word ptr ds:[662Ch]	;@33ECC
	push	word ptr es:[si+2]	;@33ED0
	push	cs	;@33ED4
	call	@@27	;@33ED5
@@32:	pop	si	;@33ED8
	pop	bp	;@33ED9
	retf	2	;@33EDA
	push	bp	;@33EDD
	mov	bp, sp	;@33EDE
	push	si	;@33EE0
	mov	si, word ptr [bp+6]	;@33EE1
	mov	es, word ptr ds:[7AC0h]	;@33EE4
	cmp	word ptr es:[si+2], 0	;@33EE8
	jne	@@33	;@33EED
	mov	dx, ds	;@33EEF
	mov	ax, 0FF4h	;@33EF1
	jmp	short @@34	;@33EF4
@@33:	mov	es, word ptr ds:[7AC0h]	;@33EF6
	push	word ptr es:[si+2]	;@33EFA
	push	cs	;@33EFE
	call	@@27	;@33EFF
@@34:	pop	si	;@33F02
	pop	bp	;@33F03
	retf	2	;@33F04
O081	ends

G33F07	segment byte public 'CODE'
	db	58h, 2, 2Eh, 2, 2, 2, 17h, 1, 0FCh, 0, 0E2h, 0, 0ABh, 0, 0, 0	;@33F07
	db	0, 0, 0, 0, 0, 0, 0, 0, 0
G33F07	ends

O082	segment para public 'CODE'
	assume	cs:O082
L33F20:	push	bp	;@33F20
	mov	bp, sp	;@33F21
	sub	sp, 6	;@33F23
	push	si	;@33F26
	push	di	;@33F27
	mov	si, word ptr [bp+6]	;@33F28
	mov	byte ptr [bp-6], 0	;@33F2B
	mov	byte ptr [bp-5], 0	;@33F2F
	or	si, si	;@33F33
	db	74h, 7Ah	; je @@5	;@33F35
	mov	es, word ptr ds:[662Ch]	;@33F37
	mov	al, byte ptr es:[si+0Ch]	;@33F3B
	and	al, 0FCh	;@33F3F
	or	al, 1	;@33F41
	mov	byte ptr es:[si+0Ch], al	;@33F43
	mov	ax, word ptr ds:[6396h]	;@33F47
	mov	word ptr es:[si+0Dh], ax	;@33F4A
	or	byte ptr es:[si+6], 3	;@33F4E
	mov	al, byte ptr es:[si+7]	;@33F53
	and	al, 7	;@33F57
	or	al, 18h	;@33F59
	mov	byte ptr es:[si+7], al	;@33F5B
	db	26h, 81h, 4Ch, 0Ah, 4, 0	; or word ptr es:[si+0Ah], 4	;@33F5F
	db	26h, 8Bh, 5Ch, 4	; mov bx, word ptr es:[si+4]	;@33F65
	mov	es, word ptr ds:[65B6h]	;@33F69
	test	byte ptr es:[bx+0Ch], 4	;@33F6D
	jne	@@5	;@33F72
	mov	word ptr [bp-2], 0	;@33F74
	mov	es, word ptr ds:[662Ch]	;@33F79
	mov	bx, word ptr es:[si+4]	;@33F7D
	mov	es, word ptr ds:[65B6h]	;@33F81
	mov	ax, word ptr es:[bx+9]	;@33F85
	jmp	short @@2	;@33F89
@@1:	inc	word ptr [bp-2]	;@33F8B
	mov	es, word ptr ds:[6644h]	;@33F8E
	mov	bx, word ptr [bp-4]	;@33F92
	mov	ax, word ptr es:[bx]	;@33F95
@@2:	mov	word ptr [bp-4], ax	;@33F98
	cmp	word ptr [bp-4], 0	;@33F9B
	jne	@@1	;@33F9F
	cmp	word ptr [bp-2], 10h	;@33FA1
	jg	@@3	;@33FA5
	mov	ax, 1	;@33FA7
	jmp	short @@4	;@33FAA
@@3:	xor	ax, ax	;@33FAC
@@4:	mov	byte ptr [bp-5], al	;@33FAE
@@5:	mov	ax, word ptr ds:[639Ch]	;@33FB1
	mov	word ptr ds:[6384h], ax	;@33FB4
	push	word ptr ds:[639Ch]	;@33FB7
	push	word ptr ds:[6396h]	;@33FBB
	db	9Ah, 57h, 0, 0A0h, 2	; lcall 0x2a0, 0x57	;@33FBF
	push	word ptr ds:[639Ch]	;@33FC4
	push	ds	;@33FC8
	mov	ax, 659Eh	;@33FC9
	push	ax	;@33FCC
	db	9Ah, 4Dh, 0, 0A0h, 2	; lcall 0x2a0, 0x4d	;@33FCD
	mov	byte ptr ds:[6156h], 1	;@33FD2
	cmp	word ptr ds:[60DEh], 21h	;@33FD7
	jne	@@7	;@33FDC
	jmp	short @@6	;@33FDE
@@6:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@33FE0
	mov	bx, word ptr ds:[60DEh]	;@33FE5
	shl	bx, 1	;@33FE9
	test	word ptr [bx+7D3h], 800h	;@33FEB
	jne	@@6	;@33FF1
	cmp	word ptr ds:[60DEh], 8	;@33FF3
	je	@@6	;@33FF8
@@7:	cmp	word ptr ds:[60DEh], 5	;@33FFA
	je	@@8	;@33FFF
	jmp	@@17	;@34001
@@8:	xor	di, di	;@34004
@@9:	cmp	word ptr ds:[60DEh], 0	;@34006
	jne	@@10	;@3400B
	mov	ax, 1Dh	;@3400D
	push	ax	;@34010
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@34011
	jmp	short @@17	;@34016
@@10:	cmp	word ptr ds:[60DEh], 5	;@34018
	jne	@@11	;@3401D
	inc	di	;@3401F
	jmp	short @@16	;@34020
@@11:	cmp	word ptr ds:[60DEh], 6	;@34022
	jne	@@12	;@34027
	dec	di	;@34029
	jne	@@16	;@3402A
	jmp	short @@17	;@3402C
@@12:	mov	bx, word ptr ds:[60DEh]	;@3402E
	shl	bx, 1	;@34032
	test	word ptr [bx+7D3h], 80h	;@34034
	je	@@16	;@3403A
	cmp	word ptr ds:[60DEh], 57h	;@3403C
	jne	@@14	;@34041
	mov	al, byte ptr [bp-6]	;@34043
	mov	ah, 0	;@34046
	or	ax, ax	;@34048
	jne	@@13	;@3404A
	mov	ax, 0D6h	;@3404C
	push	ax	;@3404F
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@34050
	mov	byte ptr [bp-6], 1	;@34055
@@13:	db	9Ah, 2Ah, 0, 0A8h, 3	; lcall 0x3a8, 0x2a	;@34059
	jmp	short @@15	;@3405E
@@14:	mov	ax, 159h	;@34060
	push	ax	;@34063
	mov	bx, word ptr ds:[60DEh]	;@34064
	shl	bx, 1	;@34068
	push	word ptr [bx+639Eh]	;@3406A
	db	9Ah, 2Ah, 0, 88h, 2	; lcall 0x288, 0x2a	;@3406E
	push	dx	;@34073
	push	ax	;@34074
	xor	ax, ax	;@34075
	xor	dx, dx	;@34077
	push	ax	;@34079
	push	dx	;@3407A
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@3407B
@@15:	mov	byte ptr [bp-5], 0	;@34080
@@16:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@34084
	jmp	@@9	;@34089
@@17:	or	si, si	;@3408C
	db	74h, 13h	; je @@18	;@3408E
	mov	al, byte ptr [bp-5]	;@34090
	mov	ah, 0	;@34093
	or	ax, ax	;@34095
	db	75h, 0Ah	; jne @@18	;@34097
	mov	es, word ptr ds:[662Ch]	;@34099
	db	26h, 81h, 64h, 0Ah, 0FBh, 0FFh	; and word ptr es:[si+0Ah], 0FFFBh	;@3409D
@@18:	db	0FFh, 36h, 9Ch, 63h	; push word ptr ds:[639Ch]	;@340A3
	push	ds	;@340A7
	mov	ax, 659Eh	;@340A8
	push	ax	;@340AB
	db	9Ah, 4Dh, 0, 0A0h, 2	; lcall 0x2a0, 0x4d	;@340AC
	push	word ptr ds:[639Ch]	;@340B1
	db	9Ah, 39h, 0, 0A0h, 2	; lcall 0x2a0, 0x39	;@340B5
	push	word ptr ds:[639Ch]	;@340BA
	db	9Ah, 52h, 0, 0A0h, 2	; lcall 0x2a0, 0x52	;@340BE
	mov	word ptr ds:[6396h], ax	;@340C3
	cmp	word ptr ds:[60DEh], 6	;@340C6
	jne	@@19	;@340CB
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@340CD
@@19:	pop	di	;@340D2
	pop	si	;@340D3
	mov	sp, bp	;@340D4
	pop	bp	;@340D6
	retf	2	;@340D7
	push	bp	;@340DA
	mov	bp, sp	;@340DB
	sub	sp, 88h	;@340DD
	push	si	;@340E1
	mov	si, word ptr [bp+8]	;@340E2
	lea	ax, [bp-24h]	;@340E5
	push	ss	;@340E8
	push	ax	;@340E9
	mov	ax, 659Eh	;@340EA
	push	ds	;@340ED
	push	ax	;@340EE
	mov	cx, 13h	;@340EF
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@340F2
	lea	ax, [bp-38h]	;@340F7
	push	ss	;@340FA
	push	ax	;@340FB
	mov	ax, 847Ch	;@340FC
	push	ds	;@340FF
	push	ax	;@34100
	mov	cx, 13h	;@34101
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@34104
	mov	ax, word ptr ds:[68E0h]	;@34109
	mov	word ptr [bp-4], ax	;@3410C
	mov	ax, word ptr ds:[68DEh]	;@3410F
	mov	dx, word ptr ds:[68DCh]	;@34112
	mov	word ptr [bp-6], ax	;@34116
	mov	word ptr [bp-8], dx	;@34119
	mov	es, word ptr ds:[662Ch]	;@3411C
	mov	al, byte ptr es:[si+6]	;@34120
	mov	ah, 0	;@34124
	mov	word ptr [bp-0Ah], ax	;@34126
	mov	al, byte ptr ds:[65CAh]	;@34129
	mov	byte ptr [bp-0Bh], al	;@3412C
	mov	al, byte ptr ds:[60DCh]	;@3412F
	mov	byte ptr [bp-0Ch], al	;@34132
	mov	ax, word ptr ds:[60C8h]	;@34135
	mov	word ptr [bp-0Eh], ax	;@34138
	mov	al, byte ptr ds:[6376h]	;@3413B
	mov	byte ptr [bp-0Fh], al	;@3413E
	cmp	byte ptr [bp-0Ch], 0	;@34141
	je	@@20	;@34145
	lea	ax, [bp-88h]	;@34147
	push	ss	;@3414B
	push	ax	;@3414C
	mov	ax, 60F8h	;@3414D
	push	ds	;@34150
	push	ax	;@34151
	mov	cx, 50h	;@34152
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@34155
@@20:	mov	es, word ptr ds:[662Ch]	;@3415A
	and	byte ptr es:[si+6], 0FCh	;@3415E
	xor	ax, ax	;@34163
	push	ax	;@34165
	push	si	;@34166
	db	9Ah, 0CFh, 0, 28h, 3	; lcall 0x328, 0xcf	;@34167
	mov	word ptr ds:[64CAh], ax	;@3416C
	mov	bx, word ptr ds:[60C8h]	;@3416F
	shl	bx, 1	;@34173
	mov	ax, word ptr ds:[65FAh]	;@34175
	mov	word ptr [bx+614Ch], ax	;@34178
	inc	word ptr ds:[60C8h]	;@3417C
	push	word ptr ds:[65FAh]	;@34180
	push	word ptr ds:[639Ch]	;@34184
	db	9Ah, 2Fh, 0, 0A0h, 2	; lcall 0x2a0, 0x2f	;@34188
	push	word ptr ds:[65FAh]	;@3418D
	mov	es, word ptr ds:[662Ch]	;@34191
	push	word ptr es:[si+0Dh]	;@34195
	db	9Ah, 57h, 0, 0A0h, 2	; lcall 0x2a0, 0x57	;@34199
	push	word ptr ds:[65FAh]	;@3419E
	push	ds	;@341A2
	mov	ax, 659Eh	;@341A3
	push	ax	;@341A6
	db	9Ah, 20h, 0, 0A0h, 2	; lcall 0x2a0, 0x20	;@341A7
	mov	ax, word ptr ds:[659Eh]	;@341AC
	mov	word ptr ds:[60DEh], ax	;@341AF
	push	word ptr ds:[65FAh]	;@341B2
	push	ds	;@341B6
	mov	ax, 847Ch	;@341B7
	push	ax	;@341BA
	db	9Ah, 20h, 0, 0A0h, 2	; lcall 0x2a0, 0x20	;@341BB
	mov	al, byte ptr [bp+6]	;@341C0
	mov	byte ptr ds:[65CAh], al	;@341C3
	cmp	byte ptr ds:[6376h], 0	;@341C6
	je	@@21	;@341CB
	cmp	byte ptr [bp+6], 0	;@341CD
	je	@@21	;@341D1
	mov	ax, 1	;@341D3
	jmp	short @@22	;@341D6
@@21:	xor	ax, ax	;@341D8
@@22:	mov	byte ptr ds:[6376h], al	;@341DA
	mov	ax, word ptr ds:[65A3h]	;@341DD
	mov	word ptr ds:[613Eh], ax	;@341E0
	mov	ax, word ptr ds:[65A1h]	;@341E3
	mov	word ptr ds:[6140h], ax	;@341E6
	mov	word ptr ds:[613Ch], 0	;@341E9
	mov	word ptr ds:[613Ah], 0	;@341EF
	mov	es, word ptr ds:[662Ch]	;@341F5
	test	byte ptr es:[si+6], 10h	;@341F9
	je	@@23	;@341FE
	mov	bx, word ptr es:[si]	;@34200
	mov	ax, word ptr es:[bx+4]	;@34203
	jmp	short @@24	;@34207
@@23:	xor	ax, ax	;@34209
@@24:	mov	word ptr [bp-2], ax	;@3420B
	mov	es, word ptr ds:[662Ch]	;@3420E
	push	word ptr es:[si+4]	;@34212
	push	word ptr [bp-2]	;@34216
	push	word ptr es:[si+2]	;@34219
	push	word ptr es:[si+0Fh]	;@3421D
	mov	ax, 35h	;@34221
	push	ax	;@34224
	mov	al, 0	;@34225
	push	ax	;@34227
	mov	al, 1	;@34228
	push	ax	;@3422A
	db	9Ah, 34h, 0, 98h, 2	; lcall 0x298, 0x34	;@3422B
	mov	ax, word ptr [bp-0Eh]	;@34230
	mov	word ptr ds:[60C8h], ax	;@34233
	cmp	byte ptr [bp-0Ch], 0	;@34236
	je	@@25	;@3423A
	mov	ax, 60F8h	;@3423C
	push	ds	;@3423F
	push	ax	;@34240
	lea	ax, [bp-88h]	;@34241
	push	ss	;@34245
	push	ax	;@34246
	mov	cx, 50h	;@34247
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@3424A
@@25:	push	word ptr ds:[64CAh]	;@3424F
	db	9Ah, 0D9h, 0, 28h, 3	; lcall 0x328, 0xd9	;@34253
	mov	word ptr ds:[64CAh], 0	;@34258
	mov	ax, word ptr [bp-4]	;@3425E
	mov	word ptr ds:[68E0h], ax	;@34261
	mov	ax, 659Eh	;@34264
	push	ds	;@34267
	push	ax	;@34268
	lea	ax, [bp-24h]	;@34269
	push	ss	;@3426C
	push	ax	;@3426D
	mov	cx, 13h	;@3426E
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@34271
	mov	ax, word ptr ds:[659Eh]	;@34276
	mov	word ptr ds:[60DEh], ax	;@34279
	mov	ax, 847Ch	;@3427C
	push	ds	;@3427F
	push	ax	;@34280
	lea	ax, [bp-38h]	;@34281
	push	ss	;@34284
	push	ax	;@34285
	mov	cx, 13h	;@34286
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@34289
	cmp	byte ptr [bp-0Bh], 0	;@3428E
	je	@@26	;@34292
	cmp	word ptr ds:[8860h], 0	;@34294
	jne	@@26	;@34299
	mov	ax, 1	;@3429B
	jmp	short @@27	;@3429E
@@26:	xor	ax, ax	;@342A0
@@27:	mov	byte ptr ds:[65CAh], al	;@342A2
	mov	ax, word ptr [bp-6]	;@342A5
	mov	dx, word ptr [bp-8]	;@342A8
	mov	word ptr ds:[68DEh], ax	;@342AB
	mov	word ptr ds:[68DCh], dx	;@342AE
	mov	al, byte ptr [bp+6]	;@342B2
	mov	ah, 0	;@342B5
	or	ax, ax	;@342B7
	jne	@@28	;@342B9
	mov	es, word ptr ds:[662Ch]	;@342BB
	mov	al, byte ptr [bp-0Ah]	;@342BF
	mov	byte ptr es:[si+6], al	;@342C2
@@28:	mov	al, byte ptr [bp-0Fh]	;@342C6
	mov	byte ptr ds:[6376h], al	;@342C9
	pop	si	;@342CC
	mov	sp, bp	;@342CD
	pop	bp	;@342CF
	retf	4	;@342D0
O082	ends
	end
