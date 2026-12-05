	.286p
	locals
S0010	segment at 10h
	org	1DEAh
PM_01EEA	label	far
	org	2FDEh
PM_030DE	label	far
	org	47D1h
PM_048D1	label	far
S0010	ends
S0020	segment at 20h
	org	0C6h
PM_005D6	label	far
S0020	ends
S0038	segment at 38h
	org	0Bh
PM_00A4B	label	far
S0038	ends
S0110	segment at 110h
	org	9
PM_0A709	label	far
S0110	ends
S0120	segment at 120h
	org	4
PM_0A764	label	far
S0120	ends
S0150	segment at 150h
	org	5
PM_0AA35	label	far
S0150	ends
S0160	segment at 160h
	org	4
PM_0AAA4	label	far
S0160	ends
S0168	segment at 168h
	org	3
PM_0AAA3	label	far
S0168	ends
S0170	segment at 170h
	org	8
PM_0AAD8	label	far
S0170	ends
S03E0	segment at 3E0h
	org	25h
PM_0BF85	label	far
	org	2Fh
PM_0BF8F	label	far
	org	34h
PM_0BF94	label	far
S03E0	ends
S0410	segment at 410h
	org	20h
PM_0C060	label	far
S0410	ends
S0470	segment at 470h
	org	20h
PM_0C1A0	label	far
S0470	ends
S0488	segment at 488h
	org	61h
PM_0C221	label	far
S0488	ends
S0490	segment at 490h
	org	2Ah
PM_0C2EA	label	far
	org	34h
PM_0C2F4	label	far
	org	39h
PM_0C2F9	label	far
	org	3Eh
PM_0C2FE	label	far
	org	43h
PM_0C303	label	far
	org	48h
PM_0C308	label	far
	org	4Dh
PM_0C30D	label	far
	org	61h
PM_0C321	label	far
S0490	ends
S0498	segment at 498h
	org	20h
PM_0C2E0_498	label	far
	org	2Ah
PM_0C2EA_498	label	far
	org	2Fh
PM_0C2EF_498	label	far
	org	34h
PM_0C2F4_498	label	far
S0498	ends
S04A0	segment at 4A0h
	org	20h
PM_0C330_4A0	label	far
	org	25h
PM_0C335_4A0	label	far
	org	2Ah
PM_0C33A_4A0	label	far
	org	34h
PM_0C344	label	far
	org	48h
PM_0C358	label	far
S04A0	ends
S04B8	segment at 4B8h
	org	2Ah
PM_0C37A	label	far
S04B8	ends
S04C0	segment at 4C0h
	org	20h
PM_MAKE_MEMBER_POINTER_4C0	label	far
	org	25h
PM_MAKE_INITIALIZED_TEMP_4C0	label	far
S04C0	ends
S04C8	segment at 4C8h
	org	20h
PM_MAKE_MEMBER_POINTER	label	far
	org	25h
PM_MAKE_INITIALIZED_TEMP	label	far
	org	2Ah
PM_0C3CA	label	far
	org	57h
PM_0C3F7	label	far
S04C8	ends
S04D0	segment at 4D0h
	org	20h
PM_0C400	label	far
S04D0	ends
S04D8	segment at 4D8h
	org	2Ah
PM_0C40A	label	far
	org	2Fh
PM_0C40F	label	far
	org	34h
PM_0C414	label	far
	org	48h
PM_0C428	label	far
S04D8	ends
S04E0	segment at 4E0h
	org	20h
PM_0C440	label	far
	org	25h
PM_0C445	label	far
	org	2Ah
PM_0C44A	label	far
S04E0	ends
S04E8	segment at 4E8h
	org	2Fh
PM_0C44F	label	far
S04E8	ends
S04F0	segment at 4F0h
	org	2Fh
PM_0C49F	label	far
	org	48h
PM_0C4B8	label	far
	org	7Ah
PM_0C4EA	label	far
S04F0	ends
S04F8	segment at 4F8h
	org	20h
PM_0C490	label	far
	org	25h
PM_0C495	label	far
	org	2Fh
PM_0C49F_4F8	label	far
	org	34h
PM_0C4A4	label	far
	org	39h
PM_0C4A9	label	far
S04F8	ends
S0500	segment at 500h
	org	20h
PM_0C4C0	label	far
S0500	ends
S0510	segment at 510h
	org	20h
PM_STREAM_GET_TOKEN	label	far
S0510	ends
S0558	segment at 558h
	org	2Fh
PM_0C5FF	label	far
	org	34h
PM_0C604	label	far
S0558	ends
S0560	segment at 560h
	org	20h
PM_FORMAT_SPECIAL_MEMBER	label	far
S0560	ends
S0568	segment at 568h
	org	20h
PM_FORMAT_SPECIAL_MEMBER_568	label	far
S0568	ends
S0580	segment at 580h
	org	25h
PM_0C6E5_580	label	far
S0580	ends
S0588	segment at 588h
	org	20h
PM_0C6E0	label	far
	org	25h
PM_0C6E5	label	far
	org	2Fh
PM_0C6EF	label	far
	org	34h
PM_0C6F4	label	far
S0588	ends
S0590	segment at 590h
	org	20h
PM_0C710	label	far
S0590	ends

O145	segment para public 'CODE'
	assume	cs:O145
DEFINE_SEGMENT_O145:	push	bp	;@64560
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
	call	far ptr PM_0A709	;@64584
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
	call	far ptr PM_0BF8F	;@645A5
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
	call	far ptr PM_0A709	;@64600
	or	ax, ax	;@64605
	jne	@@9	;@64607
	mov	es, word ptr ds:[8AB0h]	;@64609
	cmp	word ptr es:[si+2], di	;@6460D
	jne	@@9	;@64611
	push	word ptr ds:[7A62h]	;@64613
	push	word ptr es:[si+0Ah]	;@64617
	push	word ptr ds:[7A62h]	;@6461B
	push	word ptr [bp+6]	;@6461F
	call	far ptr PM_0A709	;@64622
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
	call	far ptr PM_0BF8F	;@64649
	mov	si, ax	;@6464E
	push	word ptr ds:[8AB0h]	;@64650
	push	si	;@64654
	xor	ax, ax	;@64655
	push	ax	;@64657
	mov	ax, 1Bh	;@64658
	push	ax	;@6465B
	call	far ptr PM_0AA35	;@6465C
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
	call	DEFINE_SEGMENT_O145	;@646CA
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
SELECT_SEGMENT_O145:	push	bp	;@646EF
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
CURRENT_SEGMENT_SIZE_O145:	push	bp	;@64719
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
	call	far ptr PM_0BF8F	;@6476F
	mov	di, ax	;@64774
	push	word ptr ds:[8A78h]	;@64776
	push	di	;@6477A
	xor	ax, ax	;@6477B
	push	ax	;@6477D
	mov	ax, 0Ah	;@6477E
	push	ax	;@64781
	call	far ptr PM_0AA35	;@64782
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
ADD_LINENUM_ENTRY_O145:	push	bp	;@647CE
	mov	bp, sp	;@647CF
	sub	sp, 6	;@647D1
	push	si	;@647D4
	push	di	;@647D5
	push	word ptr [bp+8]	;@647D6
	call	far ptr PM_0C4C0	;@647D9
	mov	di, ax	;@647DE
	or	di, di	;@647E0
	jne	@@1	;@647E2
	jmp	@@12	;@647E4
@@1:	mov	ax, di	;@647E7
	add	ax, 0Eh	;@647E9
	mov	si, ax	;@647EC
	jmp	short @@4	;@647EE
@@2:	mov	es, word ptr ds:[83AAh]	;@647F0
	cmp	word ptr es:[si+2], 0	;@647F4
	je	@@3	;@647F9
	push	ds	;@647FB
	mov	ax, 83AAh	;@647FC
	push	ax	;@647FF
	mov	ax, 0Eh	;@64800
	push	ax	;@64803
	call	far ptr PM_0BF8F	;@64804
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
	jmp	short @@5	;@6483C
@@3:	add	si, 0Eh	;@6483E
@@4:	cmp	si, word ptr ds:[83AEh]	;@64841
	jb	@@2	;@64845
@@5:	mov	bx, word ptr ds:[8ABEh]	;@64847
	mov	es, word ptr ds:[8AB0h]	;@6484B
	mov	ax, word ptr es:[bx+0Ch]	;@6484F
	mov	word ptr [bp-6], ax	;@64853
	mov	ax, word ptr ds:[88D8h]	;@64856
	mov	word ptr [bp-4], ax	;@64859
	mov	es, word ptr ds:[83AAh]	;@6485C
	cmp	word ptr es:[di+2], 0	;@64860
	jne	@@6	;@64865
	mov	word ptr es:[di+0Ch], ax	;@64867
	jmp	short @@10	;@6486B
@@6:	mov	es, word ptr ds:[83AAh]	;@6486D
	mov	ax, word ptr es:[di+0Ch]	;@64871
	cmp	ax, word ptr [bp-4]	;@64875
	jae	@@10	;@64878
	sub	word ptr [bp-4], 4	;@6487A
	mov	es, word ptr ds:[88D4h]	;@6487E
	mov	bx, word ptr [bp-4]	;@64882
	mov	ax, word ptr es:[bx]	;@64885
	cmp	ax, word ptr [bp+6]	;@64888
	jne	@@7	;@6488B
	jmp	@@12	;@6488D
@@7:	mov	es, word ptr ds:[88D4h]	;@64890
	mov	bx, word ptr [bp-4]	;@64894
	mov	ax, word ptr es:[bx]	;@64897
	cmp	ax, word ptr [bp+6]	;@6489A
	jbe	@@10	;@6489D
	mov	es, word ptr ds:[83AAh]	;@6489F
	mov	ax, word ptr es:[di+0Ch]	;@648A3
	mov	word ptr [bp-2], ax	;@648A7
	jmp	short @@9	;@648AA
@@8:	mov	es, word ptr ds:[88D4h]	;@648AC
	mov	bx, word ptr [bp-2]	;@648B0
	mov	ax, word ptr es:[bx]	;@648B3
	cmp	ax, word ptr [bp+6]	;@648B6
	je	@@12	;@648B9
	add	word ptr [bp-2], 4	;@648BB
@@9:	mov	ax, word ptr [bp-2]	;@648BF
	cmp	ax, word ptr [bp-4]	;@648C2
	jbe	@@8	;@648C5
@@10:	push	ds	;@648C7
	mov	ax, 88D4h	;@648C8
	push	ax	;@648CB
	mov	ax, 4	;@648CC
	push	ax	;@648CF
	call	far ptr PM_0BF8F	;@648D0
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
	jne	@@11	;@64901
	mov	ax, word ptr [bp-2]	;@64903
	mov	word ptr es:[bx+10h], ax	;@64906
@@11:	mov	bx, word ptr ds:[8D38h]	;@6490A
	mov	es, word ptr ds:[8A60h]	;@6490E
	inc	word ptr es:[bx+12h]	;@64912
	mov	ax, word ptr es:[bx+6]	;@64916
	mov	bx, word ptr [bp-2]	;@6491A
	mov	es, word ptr ds:[88D4h]	;@6491D
	sub	word ptr es:[bx+2], ax	;@64921
@@12:	pop	di	;@64925
	pop	si	;@64926
	mov	sp, bp	;@64927
	pop	bp	;@64929
	retf	4	;@6492A
ADD_RELOCATION_O145:	push	bp	;@6492D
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
	jne	@@1	;@64946
	push	word ptr [bp-2]	;@64948
	call	ALLOCATE_DATA_BLOCK	;@6494B
	mov	si, ax	;@6494E
	jmp	short @@2	;@64950
@@1:	mov	bx, word ptr [bp-2]	;@64952
	mov	es, word ptr ds:[8AB0h]	;@64955
	mov	si, word ptr es:[bx+8]	;@64959
@@2:	cmp	word ptr [bp+8], 7	;@6495D
	jne	@@3	;@64961
	mov	es, word ptr ds:[8A78h]	;@64963
	cmp	word ptr es:[si+2], 3FCh	;@64967
	jbe	@@4	;@6496D
	push	word ptr [bp-2]	;@6496F
	call	ALLOCATE_DATA_BLOCK	;@64972
	mov	si, ax	;@64975
	jmp	short @@4	;@64977
@@3:	mov	es, word ptr ds:[8A78h]	;@64979
	cmp	word ptr es:[si+2], 3FEh	;@6497D
	jbe	@@4	;@64983
	push	word ptr [bp-2]	;@64985
	call	ALLOCATE_DATA_BLOCK	;@64988
	mov	si, ax	;@6498B
@@4:	push	ds	;@6498D
	mov	ax, 8AA0h	;@6498E
	push	ax	;@64991
	mov	ax, 8	;@64992
	push	ax	;@64995
	call	far ptr PM_0BF8F	;@64996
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
RESERVE_BYTES_O145:	push	bp	;@649DE
	mov	bp, sp	;@649DF
	sub	sp, 4	;@649E1
	push	si	;@649E4
	push	di	;@649E5
	mov	si, word ptr [bp+6]	;@649E6
	mov	di, word ptr ds:[8ABEh]	;@649E9
	mov	es, word ptr ds:[8AB0h]	;@649ED
	cmp	word ptr es:[di+6], 0	;@649F1
	jne	@@4	;@649F6
	mov	ax, word ptr es:[di+0Eh]	;@649F8
	mov	dx, word ptr es:[di+0Ch]	;@649FC
	add	dx, si	;@64A00
	adc	ax, 0	;@64A02
	mov	word ptr [bp-2], ax	;@64A05
	mov	word ptr [bp-4], dx	;@64A08
	cmp	word ptr [bp-2], 1	;@64A0B
	jl	@@2	;@64A0F
	jg	@@1	;@64A11
	cmp	word ptr [bp-4], 0	;@64A13
	jbe	@@2	;@64A17
@@1:	mov	es, word ptr ds:[8AB0h]	;@64A19
	push	word ptr es:[di+11h]	;@64A1D
	mov	ax, 21h	;@64A21
	push	ax	;@64A24
	call	far ptr PM_005D6	;@64A25
	add	sp, 4	;@64A2A
@@2:	mov	es, word ptr ds:[8AB0h]	;@64A2D
	mov	ax, word ptr [bp-2]	;@64A31
	mov	dx, word ptr [bp-4]	;@64A34
	mov	word ptr es:[di+0Eh], ax	;@64A37
	mov	word ptr es:[di+0Ch], dx	;@64A3B
	jmp	short @@5	;@64A3F
@@3:	dec	si	;@64A41
	mov	al, 0	;@64A42
	push	ax	;@64A44
	nop	;@64A45
	push	cs	;@64A46
	call	EMIT_DATA_BYTE_O145	;@64A47
@@4:	or	si, si	;@64A4A
	jne	@@3	;@64A4C
@@5:	pop	di	;@64A4E
	pop	si	;@64A4F
	mov	sp, bp	;@64A50
	pop	bp	;@64A52
	retf	2	;@64A53
ALIGN_SEGMENT_EVEN_O145:	push	bp	;@64A56
	mov	bp, sp	;@64A57
	push	si	;@64A59
	cmp	word ptr [bp+6], 2	;@64A5A
	jl	@@3	;@64A5E
	mov	si, word ptr ds:[8ABEh]	;@64A60
	test	word ptr ds:[88EEh], 4	;@64A64
	je	@@1	;@64A6A
	mov	es, word ptr ds:[8AB0h]	;@64A6C
	mov	ax, word ptr es:[si+0Ch]	;@64A70
	and	ax, 1	;@64A74
	or	ax, 0	;@64A77
	je	@@3	;@64A7A
	mov	al, 0	;@64A7C
	push	ax	;@64A7E
	call	far ptr PM_0C1A0	;@64A7F
	jmp	short @@3	;@64A84
@@1:	mov	es, word ptr ds:[8AB0h]	;@64A86
	cmp	word ptr es:[si+6], 0	;@64A8A
	jne	@@2	;@64A8F
	add	word ptr es:[si+0Ch], 1	;@64A91
	adc	word ptr es:[si+0Eh], 0	;@64A96
	db	26h, 81h, 64h, 0Ch, 0FEh, 0FFh	; and word ptr es:[si+0Ch], 0FFFEh	;@64A9B
	db	26h, 81h, 64h, 0Eh, 0FFh, 0FFh	; and word ptr es:[si+0Eh], 0FFFFh	;@64AA1
	jmp	short @@3	;@64AA7
@@2:	mov	es, word ptr ds:[8AB0h]	;@64AA9
	mov	ax, word ptr es:[si+0Ch]	;@64AAD
	and	ax, 1	;@64AB1
	or	ax, 0	;@64AB4
	je	@@3	;@64AB7
	mov	al, 0	;@64AB9
	push	ax	;@64ABB
	nop	;@64ABC
	push	cs	;@64ABD
	call	EMIT_DATA_BYTE_O145	;@64ABE
@@3:	pop	si	;@64AC1
	pop	bp	;@64AC2
	retf	2	;@64AC3
EMIT_DATA_BYTE_O145:	push	bp	;@64AC6
	mov	bp, sp	;@64AC7
	sub	sp, 6	;@64AC9
	push	si	;@64ACC
	push	di	;@64ACD
	mov	si, word ptr ds:[8ABEh]	;@64ACE
	test	word ptr ds:[88EEh], 4	;@64AD2
	je	@@1	;@64AD8
	mov	al, byte ptr [bp+6]	;@64ADA
	push	ax	;@64ADD
	call	far ptr PM_0C1A0	;@64ADE
	jmp	@@9	;@64AE3
@@1:	mov	es, word ptr ds:[8AB0h]	;@64AE6
	mov	di, word ptr es:[si+8]	;@64AEA
	or	di, di	;@64AEE
	je	@@2	;@64AF0
	mov	es, word ptr ds:[8A78h]	;@64AF2
	cmp	word ptr es:[di+2], 400h	;@64AF6
	jb	@@3	;@64AFC
@@2:	push	si	;@64AFE
	call	ALLOCATE_DATA_BLOCK	;@64AFF
	mov	di, ax	;@64B02
@@3:	mov	es, word ptr ds:[8AB0h]	;@64B04
	mov	ax, word ptr es:[si+13h]	;@64B08
	or	ax, word ptr es:[si+15h]	;@64B0C
	jne	@@4	;@64B10
	mov	ax, 400h	;@64B12
	push	ax	;@64B15
	call	far ptr PM_01EEA	;@64B16
	mov	es, word ptr ds:[8AB0h]	;@64B1B
	mov	word ptr es:[si+15h], dx	;@64B1F
	mov	word ptr es:[si+13h], ax	;@64B23
	mov	es, word ptr ds:[8A78h]	;@64B27
	mov	ax, word ptr es:[di]	;@64B2B
	add	ax, word ptr es:[di+2]	;@64B2E
	mov	es, word ptr ds:[8AB0h]	;@64B32
	mov	word ptr es:[si+17h], ax	;@64B36
@@4:	mov	es, word ptr ds:[8A78h]	;@64B3A
	mov	ax, word ptr es:[di]	;@64B3E
	add	ax, word ptr es:[di+2]	;@64B41
	mov	word ptr [bp-4], ax	;@64B45
	mov	es, word ptr ds:[8AB0h]	;@64B48
	sub	ax, word ptr es:[si+17h]	;@64B4C
	mov	word ptr [bp-2], ax	;@64B50
	test	word ptr [bp-2], 3FFh	;@64B53
	jne	@@6	;@64B58
	add	ax, 400h	;@64B5A
	mov	word ptr [bp-6], ax	;@64B5D
	cmp	word ptr [bp-6], 0	;@64B60
	jne	@@5	;@64B64
	mov	word ptr [bp-6], 0FFFFh	;@64B66
@@5:	mov	es, word ptr ds:[8AB0h]	;@64B6B
	push	word ptr es:[si+15h]	;@64B6F
	push	word ptr es:[si+13h]	;@64B73
	push	word ptr [bp-6]	;@64B77
	call	far ptr PM_048D1	;@64B7A
@@6:	mov	es, word ptr ds:[8AB0h]	;@64B7F
	les	bx, dword ptr es:[si+13h]	;@64B83
	mov	es, word ptr es:[bx]	;@64B87
	mov	bx, word ptr [bp-2]	;@64B8A
	mov	al, byte ptr [bp+6]	;@64B8D
	mov	byte ptr es:[bx], al	;@64B90
	mov	es, word ptr ds:[8A78h]	;@64B93
	inc	word ptr es:[di+2]	;@64B97
	mov	es, word ptr ds:[8AB0h]	;@64B9B
	cmp	word ptr es:[si+0Eh], 1	;@64B9F
	jl	@@8	;@64BA4
	jne	@@7	;@64BA6
	cmp	word ptr es:[si+0Ch], 0	;@64BA8
	jb	@@8	;@64BAD
@@7:	mov	es, word ptr ds:[8AB0h]	;@64BAF
	push	word ptr es:[si+11h]	;@64BB3
	mov	ax, 21h	;@64BB7
	push	ax	;@64BBA
	call	far ptr PM_005D6	;@64BBB
	add	sp, 4	;@64BC0
@@8:	mov	es, word ptr ds:[8AB0h]	;@64BC3
	add	word ptr es:[si+0Ch], 1	;@64BC7
	adc	word ptr es:[si+0Eh], 0	;@64BCC
@@9:	pop	di	;@64BD1
	pop	si	;@64BD2
	mov	sp, bp	;@64BD3
	pop	bp	;@64BD5
	retf	2	;@64BD6
SET_SYMBOL_AT_CURRENT_POS_O145:	push	bp	;@64BD9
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
ADD_JUMP_18_NEXT_FRAGMENT_ALT_O145:	push	bp	;@64C05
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
	call	far ptr PM_0C3CA	;@64C1D
	call	far ptr PM_MAKE_MEMBER_POINTER	;@64C22
	pop	si	;@64C27
	pop	bp	;@64C28
	retf	2	;@64C29
EMIT_WORD_RELOC_O145:	push	bp	;@64C2C
	mov	bp, sp	;@64C2D
	mov	ax, 1	;@64C2F
	push	ax	;@64C32
	push	word ptr [bp+8]	;@64C33
	push	cs	;@64C36
	call	ADD_RELOCATION_O145	;@64C37
	mov	al, byte ptr [bp+6]	;@64C3A
	push	ax	;@64C3D
	push	cs	;@64C3E
	call	EMIT_DATA_BYTE_O145	;@64C3F
	mov	ax, word ptr [bp+6]	;@64C42
	mov	cl, 8	;@64C45
	shr	ax, cl	;@64C47
	push	ax	;@64C49
	push	cs	;@64C4A
	call	EMIT_DATA_BYTE_O145	;@64C4B
	pop	bp	;@64C4E
	retf	4	;@64C4F
EMIT_DWORD_RELOC_O145:	push	bp	;@64C52
	mov	bp, sp	;@64C53
	mov	ax, 7	;@64C55
	push	ax	;@64C58
	push	word ptr [bp+8]	;@64C59
	push	cs	;@64C5C
	call	ADD_RELOCATION_O145	;@64C5D
	mov	al, byte ptr [bp+6]	;@64C60
	push	ax	;@64C63
	push	cs	;@64C64
	call	EMIT_DATA_BYTE_O145	;@64C65
	mov	ax, word ptr [bp+6]	;@64C68
	mov	cl, 8	;@64C6B
	shr	ax, cl	;@64C6D
	push	ax	;@64C6F
	push	cs	;@64C70
	call	EMIT_DATA_BYTE_O145	;@64C71
	mov	al, 0	;@64C74
	push	ax	;@64C76
	push	cs	;@64C77
	call	EMIT_DATA_BYTE_O145	;@64C78
	mov	al, 0	;@64C7B
	push	ax	;@64C7D
	push	cs	;@64C7E
	call	EMIT_DATA_BYTE_O145	;@64C7F
	pop	bp	;@64C82
	retf	4	;@64C83
ANY_SEGMENT_HAS_DATA_O145:	push	bp	;@64C86
	mov	bp, sp	;@64C87
	push	si	;@64C89
	mov	si, word ptr ds:[8ABAh]	;@64C8A
	jmp	short @@3	;@64C8E
@@1:	mov	es, word ptr ds:[8AB0h]	;@64C90
	mov	ax, word ptr es:[si+0Ch]	;@64C94
	or	ax, word ptr es:[si+0Eh]	;@64C98
	je	@@2	;@64C9C
	mov	ax, 1	;@64C9E
	jmp	short @@4	;@64CA1
@@2:	mov	es, word ptr ds:[8AB0h]	;@64CA3
	mov	si, word ptr es:[si]	;@64CA7
@@3:	or	si, si	;@64CAA
	jne	@@1	;@64CAC
	xor	ax, ax	;@64CAE
@@4:	pop	si	;@64CB0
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
NEW_BLOCK_O146:	push	bp	;@64CF0
	mov	bp, sp	;@64CF1
	push	si	;@64CF3
	push	ds	;@64CF4
	mov	ax, 8870h	;@64CF5
	push	ax	;@64CF8
	mov	ax, 2Eh	;@64CF9
	push	ax	;@64CFC
	call	far ptr PM_0BF85	;@64CFD
	mov	si, ax	;@64D02
	push	word ptr ds:[8870h]	;@64D04
	push	si	;@64D08
	xor	ax, ax	;@64D09
	push	ax	;@64D0B
	mov	ax, 2Eh	;@64D0C
	push	ax	;@64D0F
	call	far ptr PM_0AA35	;@64D10
	mov	es, word ptr ds:[8870h]	;@64D15
	mov	ax, word ptr ds:[8915h]	;@64D19
	mov	word ptr es:[si+4], ax	;@64D1C
	mov	word ptr es:[si+1Eh], 0FFFFh	;@64D20
	mov	ax, si	;@64D26
	pop	si	;@64D28
	pop	bp	;@64D29
	retf	;@64D2A
NEW_ASM_STATEMENT_BLOCK_O146:	push	bp	;@64D2B
	mov	bp, sp	;@64D2C
	dec	sp	;@64D2E
	dec	sp	;@64D2F
	push	si	;@64D30
	push	di	;@64D31
	push	word ptr [bp+0Eh]	;@64D32
	push	word ptr [bp+0Ch]	;@64D35
	call	far ptr PM_0A764	;@64D38
	inc	ax	;@64D3D
	mov	word ptr [bp-2], ax	;@64D3E
	push	cs	;@64D41
	call	NEW_BLOCK_O146	;@64D42
	mov	di, ax	;@64D45
	mov	es, word ptr ds:[8870h]	;@64D47
	mov	word ptr es:[di], 5	;@64D4B
	push	ds	;@64D50
	mov	ax, 7A62h	;@64D51
	push	ax	;@64D54
	mov	ax, word ptr [bp-2]	;@64D55
	add	ax, 7	;@64D58
	push	ax	;@64D5B
	call	far ptr PM_0BF8F	;@64D5C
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
	call	far ptr PM_0AAA3	;@64DE1
	mov	ax, di	;@64DE6
	pop	di	;@64DE8
	pop	si	;@64DE9
	mov	sp, bp	;@64DEA
	pop	bp	;@64DEC
	retf	0Ah	;@64DED
INIT_FUNCTION_STATE_O146:	push	bp	;@64DF0
	mov	bp, sp	;@64DF1
	push	ds	;@64DF3
	mov	ax, 88F0h	;@64DF4
	push	ax	;@64DF7
	xor	ax, ax	;@64DF8
	push	ax	;@64DFA
	mov	ax, 21h	;@64DFB
	push	ax	;@64DFE
	call	far ptr PM_0AA35	;@64DFF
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
	call	NEW_LABEL_O146	;@64E49
	mov	word ptr ds:[8900h], ax	;@64E4C
	mov	word ptr ds:[8915h], 1	;@64E4F
	mov	word ptr ds:[8917h], 0	;@64E55
	mov	word ptr ds:[8919h], 0	;@64E5B
	mov	ax, 1	;@64E61
	pop	bp	;@64E64
	retf	14h	;@64E65
NEW_SCOPE_ENTER_BLOCK_O146:	push	bp	;@64E68
	mov	bp, sp	;@64E69
	push	si	;@64E6B
	push	di	;@64E6C
	mov	di, word ptr [bp+6]	;@64E6D
	push	cs	;@64E70
	call	NEW_BLOCK_O146	;@64E71
	mov	si, ax	;@64E74
	mov	es, word ptr ds:[8870h]	;@64E76
	mov	word ptr es:[si], 1	;@64E7A
	mov	word ptr es:[si+10h], di	;@64E7F
	cmp	word ptr es:[di+16h], 0	;@64E83
	je	@@1	;@64E88
	mov	ax, word ptr es:[di+16h]	;@64E8A
	mov	word ptr es:[si+18h], ax	;@64E8E
@@1:	mov	es, word ptr ds:[8870h]	;@64E92
	mov	word ptr es:[di+16h], si	;@64E96
	mov	ax, word ptr [bp+8]	;@64E9A
	mov	word ptr es:[si+12h], ax	;@64E9D
	mov	word ptr es:[si+4], 0	;@64EA1
	cmp	word ptr ds:[8908h], 0	;@64EA7
	jne	@@2	;@64EAC
	mov	word ptr ds:[8908h], si	;@64EAE
@@2:	mov	word ptr ds:[8923h], si	;@64EB2
	mov	ax, si	;@64EB6
	pop	di	;@64EB8
	pop	si	;@64EB9
	pop	bp	;@64EBA
	retf	4	;@64EBB
NEW_SWITCH_BLOCK_O146:	push	bp	;@64EBE
	mov	bp, sp	;@64EBF
	sub	sp, 4	;@64EC1
	push	si	;@64EC4
	push	di	;@64EC5
	mov	si, word ptr [bp+0Eh]	;@64EC6
	mov	di, word ptr [bp+0Ch]	;@64EC9
	push	cs	;@64ECC
	call	NEW_BLOCK_O146	;@64ECD
	mov	word ptr ds:[8913h], ax	;@64ED0
	cmp	byte ptr ds:[1720h], 0	;@64ED3
	jne	@@1	;@64ED8
	cmp	byte ptr ds:[1721h], 0	;@64EDA
	jne	@@1	;@64EDF
	cmp	byte ptr ds:[1734h], 0	;@64EE1
	je	@@4	;@64EE6
@@1:	or	di, di	;@64EE8
	je	@@2	;@64EEA
	mov	ax, 1	;@64EEC
	push	ax	;@64EEF
	mov	al, 40h	;@64EF0
	push	ax	;@64EF2
	push	di	;@64EF3
	push	word ptr [bp+0Ah]	;@64EF4
	call	far ptr PM_0C2EA_498	;@64EF7
@@2:	cmp	word ptr [bp+8], 0	;@64EFC
	je	@@4	;@64F00
	cmp	word ptr [bp+8], di	;@64F02
	jne	@@3	;@64F05
	mov	ax, word ptr [bp+6]	;@64F07
	cmp	ax, word ptr [bp+0Ah]	;@64F0A
	je	@@4	;@64F0D
@@3:	mov	ax, 1	;@64F0F
	push	ax	;@64F12
	mov	al, 40h	;@64F13
	push	ax	;@64F15
	push	word ptr [bp+8]	;@64F16
	push	word ptr [bp+6]	;@64F19
	call	far ptr PM_0C2EA_498	;@64F1C
@@4:	cmp	word ptr ds:[8860h], 0	;@64F21
	jne	@@5	;@64F26
	push	si	;@64F28
	nop	;@64F29
	push	cs	;@64F2A
	call	LABEL_REGISTER_NEED_O146	;@64F2B
	push	ax	;@64F2E
	mov	ax, 1	;@64F2F
	push	ax	;@64F32
	call	far ptr PM_0C344	;@64F33
	mov	word ptr [bp-2], dx	;@64F38
	jmp	short @@6	;@64F3B
@@5:	xor	ax, ax	;@64F3D
	mov	word ptr [bp-2], ax	;@64F3F
@@6:	mov	word ptr [bp-4], ax	;@64F42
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
	jl	@@7	;@64F6F
	mov	es, word ptr ds:[8870h]	;@64F71
	db	26h, 81h, 4Fh, 1Ch, 4, 0	; or word ptr es:[bx+1Ch], 4	;@64F75
	jmp	short @@9	;@64F7B
@@7:	mov	es, word ptr ds:[83A2h]	;@64F7D
	cmp	word ptr es:[si+2], 2	;@64F81
	je	@@8	;@64F86
	cmp	word ptr es:[si+2], 4	;@64F88
	je	@@8	;@64F8D
	cmp	word ptr es:[si+2], 6	;@64F8F
	jne	@@9	;@64F94
@@8:	mov	bx, word ptr ds:[8913h]	;@64F96
	mov	es, word ptr ds:[8870h]	;@64F9A
	or	word ptr es:[bx+1Ch], 200h	;@64F9E
@@9:	mov	es, word ptr ds:[8870h]	;@64FA4
	mov	bx, word ptr ds:[8913h]	;@64FA8
	mov	word ptr es:[bx], 4	;@64FAC
	call	dword ptr ds:[82E4h]	;@64FB1
	mov	ax, word ptr ds:[8913h]	;@64FB5
	pop	di	;@64FB8
	pop	si	;@64FB9
	mov	sp, bp	;@64FBA
	pop	bp	;@64FBC
	retf	0Ah	;@64FBD
FINISH_FUNCTION_BLOCKS_O146:	push	bp	;@64FC0
	mov	bp, sp	;@64FC1
	sub	sp, 4	;@64FC3
	xor	ax, ax	;@64FC6
	push	ax	;@64FC8
	push	word ptr ds:[8900h]	;@64FC9
	mov	ax, 1	;@64FCD
	push	ax	;@64FD0
	nop	;@64FD1
	push	cs	;@64FD2
	call	APPEND_BLOCK_CHAIN_O146	;@64FD3
	cmp	word ptr ds:[8860h], 0	;@64FD6
	jne	@@1	;@64FDB
	push	word ptr [bp+8]	;@64FDD
	push	word ptr [bp+6]	;@64FE0
	call	far ptr PM_0C37A	;@64FE3
@@1:	call	far ptr PM_030DE	;@64FE8
	sub	ax, word ptr ds:[7A3Eh]	;@64FED
	sbb	dx, word ptr ds:[7A40h]	;@64FF1
	mov	word ptr [bp-2], dx	;@64FF5
	mov	word ptr [bp-4], ax	;@64FF8
	mov	ax, word ptr [bp-2]	;@64FFB
	mov	dx, word ptr [bp-4]	;@64FFE
	cmp	ax, word ptr ds:[2A16h]	;@65001
	jg	@@3	;@65005
	jl	@@2	;@65007
	cmp	dx, word ptr ds:[2A14h]	;@65009
	jae	@@3	;@6500D
@@2:	mov	ax, word ptr [bp-2]	;@6500F
	mov	dx, word ptr [bp-4]	;@65012
	mov	word ptr ds:[2A16h], ax	;@65015
	mov	word ptr ds:[2A14h], dx	;@65018
@@3:	mov	word ptr ds:[88A2h], 0	;@6501C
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
NEW_SCOPE_EXIT_BLOCK_O146:	push	bp	;@65052
	mov	bp, sp	;@65053
	push	si	;@65055
	push	di	;@65056
	mov	di, word ptr [bp+6]	;@65057
	push	cs	;@6505A
	call	NEW_BLOCK_O146	;@6505B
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
SET_SWITCH_BLOCK_INFO_O146:	push	bp	;@6507C
	mov	bp, sp	;@6507D
	push	si	;@6507F
	mov	si, word ptr [bp+0Ah]	;@65080
	jmp	short @@2	;@65083
@@1:	mov	es, word ptr ds:[8870h]	;@65085
	mov	si, word ptr es:[si+0Ch]	;@65089
@@2:	mov	es, word ptr ds:[8870h]	;@6508D
	cmp	word ptr es:[si], 4	;@65091
	jne	@@1	;@65095
	mov	ax, word ptr [bp+8]	;@65097
	mov	word ptr es:[si+10h], ax	;@6509A
	mov	word ptr es:[si+8], 1	;@6509E
	mov	ax, word ptr [bp+6]	;@650A4
	mov	word ptr es:[si+12h], ax	;@650A7
	pop	si	;@650AB
	pop	bp	;@650AC
	retf	6	;@650AD
NEW_EXPRESSION_BLOCK_O146:	push	bp	;@650B0
	mov	bp, sp	;@650B1
	dec	sp	;@650B3
	dec	sp	;@650B4
	push	si	;@650B5
	push	di	;@650B6
	mov	si, word ptr [bp+0Ch]	;@650B7
	mov	di, word ptr [bp+8]	;@650BA
	push	cs	;@650BD
	call	NEW_BLOCK_O146	;@650BE
	mov	word ptr [bp-2], ax	;@650C1
	mov	word ptr ds:[8913h], ax	;@650C4
	cmp	byte ptr ds:[1720h], 0	;@650C7
	jne	@@1	;@650CC
	cmp	byte ptr ds:[1721h], 0	;@650CE
	jne	@@1	;@650D3
	cmp	byte ptr ds:[1734h], 0	;@650D5
	je	@@4	;@650DA
@@1:	or	si, si	;@650DC
	je	@@2	;@650DE
	mov	ax, 1	;@650E0
	push	ax	;@650E3
	mov	al, 40h	;@650E4
	push	ax	;@650E6
	push	si	;@650E7
	push	word ptr [bp+0Ah]	;@650E8
	call	far ptr PM_0C2EA_498	;@650EB
@@2:	or	di, di	;@650F0
	je	@@4	;@650F2
	cmp	di, si	;@650F4
	jne	@@3	;@650F6
	mov	ax, word ptr [bp+6]	;@650F8
	cmp	ax, word ptr [bp+0Ah]	;@650FB
	je	@@4	;@650FE
@@3:	mov	ax, 1	;@65100
	push	ax	;@65103
	mov	al, 40h	;@65104
	push	ax	;@65106
	push	di	;@65107
	push	word ptr [bp+6]	;@65108
	call	far ptr PM_0C2EA_498	;@6510B
@@4:	cmp	word ptr [bp+0Eh], 0	;@65110
	je	@@5	;@65114
	cmp	word ptr ds:[8860h], 0	;@65116
	jne	@@5	;@6511B
	push	word ptr [bp+0Eh]	;@6511D
	nop	;@65120
	push	cs	;@65121
	call	LABEL_REGISTER_NEED_O146	;@65122
	push	ax	;@65125
	xor	ax, ax	;@65126
	push	ax	;@65128
	call	far ptr PM_0C344	;@65129
@@5:	mov	bx, word ptr ds:[8913h]	;@6512E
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
SPLICE_BLOCK_CHAIN_O146:	push	bp	;@65150
	mov	bp, sp	;@65151
	dec	sp	;@65153
	dec	sp	;@65154
	push	si	;@65155
	push	di	;@65156
	mov	di, word ptr [bp+0Ah]	;@65157
	mov	si, word ptr [bp+8]	;@6515A
	or	si, si	;@6515D
	je	@@4	;@6515F
	push	si	;@65161
	call	far ptr PM_0C2EF_498	;@65162
	mov	es, word ptr ds:[8870h]	;@65167
	mov	ax, word ptr [bp+6]	;@6516B
	mov	word ptr es:[si+24h], ax	;@6516E
	mov	word ptr es:[si+0Eh], di	;@65172
	or	di, di	;@65176
	jne	@@1	;@65178
	mov	ax, word ptr ds:[88FCh]	;@6517A
	mov	word ptr [bp-2], ax	;@6517D
	mov	word ptr ds:[88FCh], si	;@65180
	jmp	short @@3	;@65184
@@1:	mov	es, word ptr ds:[8870h]	;@65186
	mov	ax, word ptr es:[di+0Ch]	;@6518A
	mov	word ptr [bp-2], ax	;@6518E
	mov	word ptr es:[di+0Ch], si	;@65191
	jmp	short @@3	;@65195
@@2:	mov	es, word ptr ds:[8870h]	;@65197
	mov	si, word ptr es:[si+0Ch]	;@6519B
	mov	ax, word ptr [bp+6]	;@6519F
	mov	word ptr es:[si+24h], ax	;@651A2
@@3:	mov	es, word ptr ds:[8870h]	;@651A6
	cmp	word ptr es:[si+0Ch], 0	;@651AA
	jne	@@2	;@651AF
	mov	ax, word ptr [bp-2]	;@651B1
	mov	word ptr es:[si+0Ch], ax	;@651B4
	mov	bx, word ptr [bp-2]	;@651B8
	mov	word ptr es:[bx+0Eh], si	;@651BB
@@4:	pop	di	;@651BF
	pop	si	;@651C0
	mov	sp, bp	;@651C1
	pop	bp	;@651C3
	retf	6	;@651C4
NEW_JUMP_BLOCK_O146:	push	bp	;@651C7
	mov	bp, sp	;@651C8
	push	si	;@651CA
	push	di	;@651CB
	mov	di, word ptr [bp+0Ch]	;@651CC
	push	cs	;@651CF
	call	NEW_BLOCK_O146	;@651D0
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
	call	far ptr PM_0C2EA_498	;@651F9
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
	call	far ptr PM_0C2EA_498	;@6521E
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
NEW_LABEL_O146:	push	bp	;@6524B
	mov	bp, sp	;@6524C
	push	si	;@6524E
	push	cs	;@6524F
	call	NEW_BLOCK_O146	;@65250
	mov	si, ax	;@65253
	mov	es, word ptr ds:[8870h]	;@65255
	mov	word ptr es:[si], 3	;@65259
	pop	si	;@6525E
	pop	bp	;@6525F
	retf	;@65260
SET_BLOCK_1C_FLAG_1_O146:	push	bp	;@65261
	mov	bp, sp	;@65262
	push	si	;@65264
	mov	si, word ptr [bp+6]	;@65265
	mov	es, word ptr ds:[8870h]	;@65268
	db	26h, 81h, 4Ch, 1Ch, 1, 0	; or word ptr es:[si+1Ch], 1	;@6526C
	pop	si	;@65272
	pop	bp	;@65273
	retf	2	;@65274
APPEND_BLOCK_CHAIN_O146:	push	bp	;@65277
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
	call	far ptr PM_0C2EF_498	;@6529C
	mov	es, word ptr ds:[8870h]	;@652A1
	mov	word ptr es:[si+24h], di	;@652A5
	cmp	word ptr ds:[88FCh], 0	;@652A9
	je	@@3	;@652AE
	push	word ptr ds:[88FEh]	;@652B0
	push	si	;@652B4
	nop	;@652B5
	push	cs	;@652B6
	call	JOIN_BLOCK_CHAINS_O146	;@652B7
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
	call	far ptr PM_0C358	;@652F9
@@6:	pop	di	;@652FE
	pop	si	;@652FF
	pop	bp	;@65300
	retf	6	;@65301
NEW_RETURN_JUMP_BLOCK_O146:	push	bp	;@65304
	mov	bp, sp	;@65305
	dec	sp	;@65307
	dec	sp	;@65308
	push	si	;@65309
	push	di	;@6530A
	mov	si, word ptr [bp+0Ch]	;@6530B
	mov	di, word ptr [bp+8]	;@6530E
	push	cs	;@65311
	call	NEW_BLOCK_O146	;@65312
	mov	word ptr [bp-2], ax	;@65315
	mov	word ptr ds:[8913h], ax	;@65318
	cmp	byte ptr ds:[1720h], 0	;@6531B
	jne	@@1	;@65320
	cmp	byte ptr ds:[1721h], 0	;@65322
	jne	@@1	;@65327
	cmp	byte ptr ds:[1734h], 0	;@65329
	je	@@4	;@6532E
@@1:	or	si, si	;@65330
	je	@@2	;@65332
	mov	ax, 1	;@65334
	push	ax	;@65337
	mov	al, 40h	;@65338
	push	ax	;@6533A
	push	si	;@6533B
	push	word ptr [bp+0Ah]	;@6533C
	call	far ptr PM_0C2EA_498	;@6533F
@@2:	or	di, di	;@65344
	je	@@4	;@65346
	cmp	di, si	;@65348
	jne	@@3	;@6534A
	mov	ax, word ptr [bp+6]	;@6534C
	cmp	ax, word ptr [bp+0Ah]	;@6534F
	je	@@4	;@65352
@@3:	mov	ax, 1	;@65354
	push	ax	;@65357
	mov	al, 40h	;@65358
	push	ax	;@6535A
	push	di	;@6535B
	push	word ptr [bp+6]	;@6535C
	call	far ptr PM_0C2EA_498	;@6535F
@@4:	cmp	word ptr [bp+0Eh], 0	;@65364
	je	@@5	;@65368
	cmp	word ptr ds:[8860h], 0	;@6536A
	jne	@@5	;@6536F
	push	word ptr [bp+0Eh]	;@65371
	call	far ptr PM_0C335_4A0	;@65374
@@5:	mov	bx, word ptr ds:[8913h]	;@65379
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
	call	NEW_JUMP_BLOCK_O146	;@6539E
	push	ax	;@653A1
	nop	;@653A2
	push	cs	;@653A3
	call	JOIN_BLOCK_CHAINS_O146	;@653A4
	mov	ax, word ptr [bp-2]	;@653A7
	pop	di	;@653AA
	pop	si	;@653AB
	mov	sp, bp	;@653AC
	pop	bp	;@653AE
	retf	0Ah	;@653AF
NEW_BRANCH_BLOCK_O146:	push	bp	;@653B2
	mov	bp, sp	;@653B3
	dec	sp	;@653B5
	dec	sp	;@653B6
	push	si	;@653B7
	push	di	;@653B8
	mov	di, word ptr [bp+0Ch]	;@653B9
	push	cs	;@653BC
	call	NEW_BLOCK_O146	;@653BD
	mov	word ptr ds:[8913h], ax	;@653C0
	mov	word ptr [bp-2], ax	;@653C3
	cmp	byte ptr ds:[1720h], 0	;@653C6
	jne	@@1	;@653CB
	cmp	byte ptr ds:[1721h], 0	;@653CD
	jne	@@1	;@653D2
	cmp	byte ptr ds:[1734h], 0	;@653D4
	je	@@4	;@653D9
@@1:	or	di, di	;@653DB
	je	@@2	;@653DD
	mov	ax, 1	;@653DF
	push	ax	;@653E2
	mov	al, 40h	;@653E3
	push	ax	;@653E5
	push	di	;@653E6
	push	word ptr [bp+0Ah]	;@653E7
	call	far ptr PM_0C2EA_498	;@653EA
@@2:	cmp	word ptr [bp+8], 0	;@653EF
	je	@@4	;@653F3
	cmp	word ptr [bp+8], di	;@653F5
	jne	@@3	;@653F8
	mov	ax, word ptr [bp+6]	;@653FA
	cmp	ax, word ptr [bp+0Ah]	;@653FD
	je	@@4	;@65400
@@3:	mov	ax, 1	;@65402
	push	ax	;@65405
	mov	al, 40h	;@65406
	push	ax	;@65408
	push	word ptr [bp+8]	;@65409
	push	word ptr [bp+6]	;@6540C
	call	far ptr PM_0C2EA_498	;@6540F
@@4:	cmp	word ptr ds:[8860h], 0	;@65414
	jne	@@7	;@65419
	cmp	word ptr [bp+12h], 0	;@6541B
	je	@@5	;@6541F
	push	word ptr [bp+10h]	;@65421
	push	word ptr [bp+0Eh]	;@65424
	call	EMIT_COND_JUMP_TRUE	;@65427
	jmp	short @@6	;@6542A
@@5:	push	word ptr [bp+10h]	;@6542C
	push	word ptr [bp+0Eh]	;@6542F
	call	EMIT_COND_JUMP_FALSE	;@65432
@@6:	mov	si, ax	;@65435
	or	si, si	;@65437
	jne	@@8	;@65439
	push	ds	;@6543B
	mov	ax, 8870h	;@6543C
	push	ax	;@6543F
	push	word ptr [bp-2]	;@65440
	call	far ptr PM_0BF94	;@65443
	jmp	short @@8	;@65448
@@7:	xor	si, si	;@6544A
@@8:	mov	ax, si	;@6544C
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
	call	NEW_LABEL_O146	;@65522
	mov	word ptr [bp-4], ax	;@65525
	mov	es, word ptr ds:[83A2h]	;@65528
	push	word ptr es:[di+0Ah]	;@6552C
	push	word ptr [bp-4]	;@65530
	call	EMIT_COND_JUMP_FALSE	;@65533
	push	cs	;@65536
	call	NEW_BLOCK_O146	;@65537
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
	call	JOIN_BLOCK_CHAINS_O146	;@65559
	push	si	;@6555C
	push	word ptr [bp-2]	;@6555D
	nop	;@65560
	push	cs	;@65561
	call	JOIN_BLOCK_CHAINS_O146	;@65562
	jmp	@@19	;@65565
@@15:	mov	es, word ptr ds:[83A2h]	;@65568
	push	word ptr es:[di+0Ah]	;@6556C
	push	word ptr [bp+4]	;@65570
	call	EMIT_COND_JUMP_TRUE	;@65573
	push	cs	;@65576
	call	NEW_BLOCK_O146	;@65577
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
	call	JOIN_BLOCK_CHAINS_O146	;@65597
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
	call	far ptr PM_0C330_4A0	;@655D1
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
	call	far ptr PM_0C33A_4A0	;@655FC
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
	call	NEW_LABEL_O146	;@656F3
	mov	word ptr [bp-4], ax	;@656F6
	mov	es, word ptr ds:[83A2h]	;@656F9
	push	word ptr es:[di+0Ah]	;@656FD
	push	word ptr [bp-4]	;@65701
	call	EMIT_COND_JUMP_TRUE	;@65704
	push	cs	;@65707
	call	NEW_BLOCK_O146	;@65708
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
	call	JOIN_BLOCK_CHAINS_O146	;@6572A
	push	si	;@6572D
	push	word ptr [bp-2]	;@6572E
	nop	;@65731
	push	cs	;@65732
	call	JOIN_BLOCK_CHAINS_O146	;@65733
	mov	ax, si	;@65736
	jmp	@@22	;@65738
@@17:	mov	es, word ptr ds:[83A2h]	;@6573B
	push	word ptr es:[di+0Ah]	;@6573F
	push	word ptr [bp+4]	;@65743
	call	EMIT_COND_JUMP_FALSE	;@65746
	push	cs	;@65749
	call	NEW_BLOCK_O146	;@6574A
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
	call	JOIN_BLOCK_CHAINS_O146	;@6576A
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
	call	far ptr PM_0C330_4A0	;@657A6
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
	call	INVERT_COMPARE_OP_O146	;@657D8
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
LABEL_REGISTER_NEED_O146:	push	bp	;@657F2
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
	mov	es, word ptr ds:[83A2h]	;@6583D
	test	word ptr es:[si+4], 10h	;@65841
	je	@@5	;@65847
	mov	byte ptr es:[si+6], 1	;@65849
@@5:	jmp	@@44	;@6584E
@@6:	mov	es, word ptr ds:[83A2h]	;@65851
	push	word ptr es:[si+0Ah]	;@65855
	push	cs	;@65859
	call	LABEL_REGISTER_NEED_O146	;@6585A
	mov	es, word ptr ds:[83A2h]	;@6585D
	mov	word ptr es:[si+0Ah], ax	;@65861
	mov	bx, word ptr es:[si+0Ah]	;@65865
	mov	al, byte ptr es:[bx+6]	;@65869
	jmp	@@43	;@6586D
@@7:	mov	es, word ptr ds:[83A2h]	;@65870
	push	word ptr es:[si+0Ah]	;@65874
	push	cs	;@65878
	call	LABEL_REGISTER_NEED_O146	;@65879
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
	call	LABEL_REGISTER_NEED_O146	;@658BF
	mov	es, word ptr ds:[83A2h]	;@658C2
	mov	word ptr es:[si+0Ah], ax	;@658C6
	cmp	word ptr es:[si+0Ch], 0	;@658CA
	je	@@12	;@658CF
	push	word ptr es:[si+0Ch]	;@658D1
	push	cs	;@658D5
	call	LABEL_REGISTER_NEED_O146	;@658D6
	mov	es, word ptr ds:[83A2h]	;@658D9
	mov	word ptr es:[si+0Ch], ax	;@658DD
@@12:	push	si	;@658E1
	call	EXPR_REGISTER_NEED_O146	;@658E2
	mov	word ptr [bp-2], ax	;@658E5
	mov	es, word ptr ds:[83A2h]	;@658E8
	push	word ptr es:[si+0Ah]	;@658EC
	call	EXPR_REGISTER_NEED_O146	;@658F0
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
	call	EXPR_REGISTER_NEED_O146	;@6592C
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
EXPR_REGISTER_NEED_O146:	inc	bp	;@65AE0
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
JOIN_BLOCK_CHAINS_O146:	push	bp	;@65B0A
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
	call	far ptr PM_0BF94	;@65B80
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
	call	far ptr PM_0BF94	;@65BC9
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
INVERT_COMPARE_OP_O146:	push	bp	;@65BFE
	mov	bp, sp	;@65BFF
	mov	bx, word ptr [bp+6]	;@65C01
	shl	bx, 1	;@65C04
	mov	ax, word ptr [bx+38E2h]	;@65C06
	pop	bp	;@65C0A
	retf	2	;@65C0B
MIRROR_COMPARE_OP_O146:	push	bp	;@65C0E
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
NEW_CODE_NODE_O147:	push	bp	;@65C80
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
	call	far ptr PM_0BF8F	;@65C93
	mov	si, ax	;@65C98
	push	ds	;@65C9A
	mov	ax, 88B4h	;@65C9B
	push	ax	;@65C9E
	mov	ax, 4	;@65C9F
	push	ax	;@65CA2
	call	far ptr PM_0BF8F	;@65CA3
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
NEW_VARIABLE_NODE_O147:	push	bp	;@65D59
	mov	bp, sp	;@65D5A
	dec	sp	;@65D5C
	dec	sp	;@65D5D
	push	si	;@65D5E
	push	ds	;@65D5F
	mov	ax, 889Ch	;@65D60
	push	ax	;@65D63
	mov	ax, 4	;@65D64
	push	ax	;@65D67
	call	far ptr PM_0BF8F	;@65D68
	mov	si, ax	;@65D6D
	push	ds	;@65D6F
	mov	ax, 88B4h	;@65D70
	push	ax	;@65D73
	mov	ax, 4	;@65D74
	push	ax	;@65D77
	call	far ptr PM_0BF8F	;@65D78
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
	call	far ptr PM_0C44A	;@65D9C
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
NEW_PLAIN_CODE_NODE_O147:	push	bp	;@65DC0
	mov	bp, sp	;@65DC1
	push	si	;@65DC3
	push	ds	;@65DC4
	mov	ax, 889Ch	;@65DC5
	push	ax	;@65DC8
	mov	ax, 4	;@65DC9
	push	ax	;@65DCC
	call	far ptr PM_0BF8F	;@65DCD
	mov	si, ax	;@65DD2
	push	ds	;@65DD4
	mov	ax, 88B4h	;@65DD5
	push	ax	;@65DD8
	mov	ax, 4	;@65DD9
	push	ax	;@65DDC
	call	far ptr PM_0BF8F	;@65DDD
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
NEW_CONSTANT_NODE_O147:	push	bp	;@65E14
	mov	bp, sp	;@65E15
	push	si	;@65E17
	push	ds	;@65E18
	mov	ax, 889Ch	;@65E19
	push	ax	;@65E1C
	mov	ax, 4	;@65E1D
	push	ax	;@65E20
	call	far ptr PM_0BF8F	;@65E21
	mov	si, ax	;@65E26
	push	ds	;@65E28
	mov	ax, 88B4h	;@65E29
	push	ax	;@65E2C
	mov	ax, 4	;@65E2D
	push	ax	;@65E30
	call	far ptr PM_0BF8F	;@65E31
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
MARK_VARIABLE_ACCESS_O147:	push	bp	;@65E68
	mov	bp, sp	;@65E69
	sub	sp, 4	;@65E6B
	push	si	;@65E6E
	push	di	;@65E6F
	mov	di, word ptr [bp+6]	;@65E70
	jmp	@@9	;@65E73
@@1:	mov	es, word ptr ds:[8870h]	;@65E76
	cmp	word ptr es:[di], 0	;@65E7A
	je	@@2	;@65E7E
	cmp	word ptr es:[di], 4	;@65E80
	je	@@2	;@65E84
	jmp	@@8	;@65E86
@@2:	mov	es, word ptr ds:[8870h]	;@65E89
	mov	ax, word ptr es:[di+4]	;@65E8D
	shl	ax, 1	;@65E91
	shl	ax, 1	;@65E93
	mov	si, ax	;@65E95
	mov	ax, word ptr es:[di+6]	;@65E97
	mov	cx, ax	;@65E9B
	jmp	short @@7	;@65E9D
@@3:	mov	es, word ptr ds:[889Ch]	;@65E9F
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
	je	@@6	;@65EC6
	mov	ax, word ptr [bp-4]	;@65EC8
	and	ax, 8	;@65ECB
	or	ax, 0	;@65ECE
	je	@@4	;@65ED1
	mov	es, word ptr ds:[88B4h]	;@65ED3
	mov	bx, word ptr es:[si]	;@65ED7
	mov	es, word ptr ds:[888Ah]	;@65EDA
	or	byte ptr es:[bx+0Eh], 34h	;@65EDE
	jmp	short @@6	;@65EE3
@@4:	mov	es, word ptr ds:[889Ch]	;@65EE5
	test	byte ptr es:[si+1], 4	;@65EE9
	je	@@5	;@65EEE
	mov	es, word ptr ds:[88B4h]	;@65EF0
	mov	bx, word ptr es:[si]	;@65EF4
	mov	es, word ptr ds:[888Ah]	;@65EF7
	or	byte ptr es:[bx+0Eh], 20h	;@65EFB
	jmp	short @@6	;@65F00
@@5:	mov	es, word ptr ds:[88B4h]	;@65F02
	mov	bx, word ptr es:[si]	;@65F06
	mov	es, word ptr ds:[888Ah]	;@65F09
	or	byte ptr es:[bx+0Eh], 40h	;@65F0D
@@6:	dec	cx	;@65F12
	add	si, 4	;@65F13
@@7:	or	cx, cx	;@65F16
	jne	@@3	;@65F18
@@8:	mov	es, word ptr ds:[8870h]	;@65F1A
	mov	di, word ptr es:[di+0Ch]	;@65F1E
@@9:	or	di, di	;@65F22
	je	@@10	;@65F24
	jmp	@@1	;@65F26
@@10:	pop	di	;@65F29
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
GENERATE_EXPRESSION_O148:	push	bp	;@65F50
	mov	bp, sp	;@65F51
	sub	sp, 1Eh	;@65F53
	push	si	;@65F56
	push	di	;@65F57
	mov	si, word ptr [bp+8]	;@65F58
	cmp	sp, 912Ch	;@65F5B
	jae	@@1	;@65F5F
	mov	ax, 6	;@65F61
	push	ax	;@65F64
	call	far ptr PM_005D6	;@65F65
	inc	sp	;@65F6A
	inc	sp	;@65F6B
@@1:	xor	ax, ax	;@65F6C
	mov	word ptr [bp-4], ax	;@65F6E
	mov	word ptr [bp-6], ax	;@65F71
	mov	es, word ptr ds:[83A2h]	;@65F74
	cmp	word ptr es:[si+2], 0	;@65F78
	jne	@@2	;@65F7D
	mov	dx, word ptr [bp-4]	;@65F7F
	jmp	@@65	;@65F82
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
	call	NARROW_STRUCT_TO_SCALAR	;@65FA9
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
	call	far ptr PM_0C6EF	;@66011
	jmp	@@65	;@66016
@@9:	mov	es, word ptr ds:[83A2h]	;@66019
	mov	bx, word ptr es:[si]	;@6601D
	sub	bx, 0Bh	;@66020
	cmp	bx, 2Bh	;@66023
	jbe	@@10	;@66026
	jmp	@@61	;@66028
@@10:	shl	bx, 1	;@6602B
	jmp	word ptr cs:[bx+9D7h]	;@6602D
	mov	es, word ptr ds:[83A2h]	;@66032
	cmp	word ptr es:[si+2], 0Ch	;@66036
	je	@@11	;@6603B
	jmp	@@61	;@6603D
@@11:	push	word ptr es:[si+0Ah]	;@66040
	push	word ptr [bp+6]	;@66044
	push	cs	;@66047
	call	GENERATE_EXPRESSION_O148	;@66048
	jmp	@@65	;@6604B
	push	si	;@6604E
	call	far ptr PM_0C6F4	;@6604F
	jmp	@@65	;@66054
	mov	es, word ptr ds:[83A2h]	;@66057
	mov	byte ptr es:[si+6], 0FFh	;@6605B
	jmp	@@61	;@66060
	mov	es, word ptr ds:[83A2h]	;@66063
	mov	byte ptr es:[si+6], 0FFh	;@66067
	mov	bx, word ptr es:[si+0Ah]	;@6606C
	cmp	word ptr es:[bx], 2Ah	;@66070
	je	@@12	;@66074
	jmp	@@61	;@66076
@@12:	mov	di, word ptr es:[si+0Ah]	;@66079
	mov	word ptr [bp-0Ch], si	;@6607D
	mov	word ptr [bp-0Eh], si	;@66080
@@13:	mov	es, word ptr ds:[83A2h]	;@66083
	mov	ax, word ptr es:[di+0Ah]	;@66087
	mov	word ptr [bp-10h], ax	;@6608B
	mov	ax, word ptr es:[di+0Ch]	;@6608E
	mov	dx, ax	;@66092
	mov	ax, word ptr [bp-0Eh]	;@66094
	mov	word ptr es:[di+0Ch], ax	;@66097
	mov	ax, dx	;@6609B
	mov	word ptr es:[di+0Ah], ax	;@6609D
	mov	word ptr [bp-0Eh], di	;@660A1
	cmp	word ptr [bp-10h], 0	;@660A4
	je	@@14	;@660A8
	mov	bx, word ptr [bp-10h]	;@660AA
	cmp	word ptr es:[bx], 2Ah	;@660AD
	jne	@@14	;@660B1
	mov	di, word ptr [bp-10h]	;@660B3
	jmp	@@13	;@660B6
@@14:	push	word ptr [bp-10h]	;@660B8
	mov	ax, 1	;@660BB
	push	ax	;@660BE
	push	cs	;@660BF
	call	GENERATE_EXPRESSION_O148	;@660C0
	mov	si, word ptr [bp-0Eh]	;@660C3
@@15:	mov	es, word ptr ds:[83A2h]	;@660C6
	mov	byte ptr es:[si+6], 0FFh	;@660CA
	push	word ptr es:[si+0Ah]	;@660CF
	mov	ax, 1	;@660D3
	push	ax	;@660D6
	push	cs	;@660D7
	call	GENERATE_EXPRESSION_O148	;@660D8
	mov	es, word ptr ds:[83A2h]	;@660DB
	mov	ax, word ptr es:[si+0Ch]	;@660DF
	mov	word ptr [bp-12h], ax	;@660E3
	mov	ax, word ptr es:[si+0Ah]	;@660E6
	mov	word ptr es:[si+0Ch], ax	;@660EA
	mov	ax, word ptr [bp-10h]	;@660EE
	mov	word ptr es:[si+0Ah], ax	;@660F1
	mov	word ptr [bp-10h], si	;@660F5
	mov	si, word ptr [bp-12h]	;@660F8
	cmp	si, word ptr [bp-0Ch]	;@660FB
	jne	@@15	;@660FE
	mov	byte ptr es:[si+6], 0FFh	;@66100
	push	word ptr es:[si+0Ch]	;@66105
	mov	ax, 1	;@66109
	push	ax	;@6610C
	push	cs	;@6610D
	call	GENERATE_EXPRESSION_O148	;@6610E
	jmp	@@65	;@66111
	mov	es, word ptr ds:[83A2h]	;@66114
	mov	di, word ptr es:[si+0Ah]	;@66118
	cmp	word ptr es:[di+2], 0Eh	;@6611C
	jne	@@16	;@66121
	push	di	;@66123
	mov	ax, 1	;@66124
	push	ax	;@66127
	push	cs	;@66128
	call	GENERATE_EXPRESSION_O148	;@66129
	mov	word ptr [bp-8], dx	;@6612C
	mov	word ptr [bp-0Ah], ax	;@6612F
	mov	word ptr [bp-8], ax	;@66132
	mov	ax, 0Ah	;@66135
	push	ax	;@66138
	xor	ax, ax	;@66139
	xor	dx, dx	;@6613B
	push	ax	;@6613D
	push	dx	;@6613E
	call	far ptr PM_0C2E0_498	;@6613F
	mov	word ptr [bp-0Ah], ax	;@66144
	push	si	;@66147
	push	word ptr [bp-8]	;@66148
	push	word ptr [bp-0Ah]	;@6614B
	call	GENERATE_INDIRECT_LOAD	;@6614E
	jmp	@@65	;@66151
@@16:	mov	es, word ptr ds:[83A2h]	;@66154
	cmp	word ptr es:[di], 32h	;@66158
	jne	@@17	;@6615C
	push	si	;@6615E
	push	word ptr es:[di+0Ah]	;@6615F
	xor	ax, ax	;@66163
	push	ax	;@66165
	call	GENERATE_DEREF_OF_ADDRESS	;@66166
	jmp	@@65	;@66169
@@17:	mov	es, word ptr ds:[83A2h]	;@6616C
	cmp	word ptr es:[di], 8	;@66170
	jne	@@18	;@66174
	mov	bx, word ptr es:[di+0Ah]	;@66176
	cmp	word ptr es:[bx], 32h	;@6617A
	jne	@@18	;@6617E
	mov	bx, word ptr es:[di+0Ch]	;@66180
	cmp	word ptr es:[bx], 2	;@66184
	jne	@@18	;@66188
	push	si	;@6618A
	mov	bx, word ptr es:[di+0Ah]	;@6618B
	push	word ptr es:[bx+0Ah]	;@6618F
	mov	bx, word ptr es:[di+0Ch]	;@66193
	push	word ptr es:[bx+0Ah]	;@66197
	call	GENERATE_DEREF_OF_ADDRESS	;@6619B
	jmp	@@65	;@6619E
@@18:	push	di	;@661A1
	call	GEN_DEREF_FAR_ADD_ASSIGN	;@661A2
	mov	word ptr [bp-8], dx	;@661A5
	mov	word ptr [bp-0Ah], ax	;@661A8
	cmp	word ptr [bp-0Ah], 0	;@661AB
	jne	@@19	;@661AF
	push	di	;@661B1
	mov	ax, 1	;@661B2
	push	ax	;@661B5
	push	cs	;@661B6
	call	GENERATE_EXPRESSION_O148	;@661B7
	mov	word ptr [bp-8], dx	;@661BA
	mov	word ptr [bp-0Ah], ax	;@661BD
@@19:	push	si	;@661C0
	push	word ptr [bp-8]	;@661C1
	push	word ptr [bp-0Ah]	;@661C4
	call	GENERATE_INDIRECT_LOAD	;@661C7
	jmp	@@65	;@661CA
	mov	es, word ptr ds:[83A2h]	;@661CD
	mov	di, word ptr es:[si+0Ah]	;@661D1
	cmp	word ptr es:[si+2], 14h	;@661D5
	je	@@20	;@661DA
	cmp	word ptr es:[si+2], 13h	;@661DC
	jne	@@21	;@661E1
@@20:	push	si	;@661E3
	push	word ptr [bp+6]	;@661E4
	nop	;@661E7
	push	cs	;@661E8
	call	GENERATE_STRUCT_ASSIGN_O148	;@661E9
	jmp	@@65	;@661EC
@@21:	mov	es, word ptr ds:[83A2h]	;@661EF
	cmp	word ptr es:[di], 33h	;@661F3
	jne	@@22	;@661F7
	push	di	;@661F9
	push	word ptr es:[si+0Ch]	;@661FA
	push	word ptr [bp+6]	;@661FE
	call	far ptr PM_0C6E5	;@66201
	jmp	@@65	;@66206
@@22:	mov	es, word ptr ds:[83A2h]	;@66209
	mov	bx, word ptr es:[si+2]	;@6620D
	test	byte ptr [bx+9EAh], 2	;@66211
	je	@@25	;@66216
	mov	ax, word ptr es:[si+0Ch]	;@66218
	mov	dx, ax	;@6621C
	mov	bx, dx	;@6621E
	cmp	word ptr es:[bx], 35h	;@66220
	je	@@23	;@66224
	jmp	@@61	;@66226
@@23:	mov	ax, word ptr es:[bx+0Ah]	;@66229
	mov	cx, ax	;@6622D
	mov	bx, cx	;@6622F
	mov	bx, word ptr es:[bx+2]	;@66231
	test	byte ptr [bx+9EAh], 2	;@66235
	jne	@@24	;@6623A
	jmp	@@61	;@6623C
@@24:	mov	word ptr es:[si+0Ch], ax	;@6623F
	jmp	@@61	;@66243
@@25:	mov	es, word ptr ds:[83A2h]	;@66246
	cmp	word ptr es:[di], 4	;@6624A
	je	@@26	;@6624E
	jmp	@@61	;@66250
@@26:	push	word ptr es:[di+0Ah]	;@66253
	call	dword ptr ds:[8334h]	;@66257
	cmp	ax, 0FFFFh	;@6625B
	je	@@27	;@6625E
	jmp	@@61	;@66260
@@27:	mov	es, word ptr ds:[83A2h]	;@66263
	push	word ptr es:[si+0Ch]	;@66267
	mov	ax, 1	;@6626B
	push	ax	;@6626E
	push	cs	;@6626F
	call	GENERATE_EXPRESSION_O148	;@66270
	mov	word ptr [bp-4], dx	;@66273
	mov	word ptr [bp-6], ax	;@66276
	mov	ax, 94h	;@66279
	push	ax	;@6627C
	mov	al, 0	;@6627D
	push	ax	;@6627F
	push	word ptr [bp-6]	;@66280
	xor	ax, ax	;@66283
	push	ax	;@66285
	call	far ptr PM_0C2EA_498	;@66286
	mov	ax, 74h	;@6628B
	push	ax	;@6628E
	mov	al, 0	;@6628F
	push	ax	;@66291
	xor	ax, ax	;@66292
	push	ax	;@66294
	push	ax	;@66295
	call	far ptr PM_0C2EA_498	;@66296
	mov	dx, word ptr [bp-4]	;@6629B
	mov	ax, word ptr [bp-6]	;@6629E
	jmp	@@65	;@662A1
	mov	es, word ptr ds:[83A2h]	;@662A4
	mov	bx, word ptr es:[si+0Ah]	;@662A8
	mov	bx, word ptr es:[bx+2]	;@662AC
	test	byte ptr [bx+9EAh], 2	;@662B0
	je	@@28	;@662B5
	db	81h, 0Eh, 0EEh, 88h, 2, 0	; or word ptr ds:[88EEh], 2	;@662B7
@@28:	db	8Eh, 6, 0A2h, 83h	; mov es, word ptr ds:[83A2h]	;@662BD
	push	word ptr es:[si+0Ah]	;@662C1
	mov	al, byte ptr es:[si+2]	;@662C5
	push	ax	;@662C9
	call	GENERATE_ADDRESS_OF	;@662CA
	jmp	@@65	;@662CD
	mov	es, word ptr ds:[83A2h]	;@662D0
	mov	bx, word ptr es:[si+2]	;@662D4
	test	byte ptr [bx+9EAh], 2	;@662D8
	je	@@29	;@662DD
	push	si	;@662DF
	push	word ptr [bp+6]	;@662E0
	call	far ptr PM_0C4B8	;@662E3
	mov	word ptr [bp-6], ax	;@662E8
	mov	word ptr [bp-4], 0	;@662EB
	mov	dx, word ptr [bp-4]	;@662F0
	mov	ax, word ptr [bp-6]	;@662F3
	jmp	@@65	;@662F6
@@29:	mov	es, word ptr ds:[83A2h]	;@662F9
	mov	bx, word ptr es:[si+0Ah]	;@662FD
	cmp	word ptr es:[bx], 33h	;@66301
	jne	@@30	;@66305
	push	si	;@66307
	push	word ptr [bp+6]	;@66308
	call	far ptr PM_0C6E0	;@6630B
	jmp	@@65	;@66310
@@30:	push	si	;@66313
	call	GENERATE_POST_INCREMENT	;@66314
	jmp	@@65	;@66317
	mov	es, word ptr ds:[83A2h]	;@6631A
	cmp	word ptr es:[si+2], 7	;@6631E
	je	@@31	;@66323
	cmp	word ptr es:[si+2], 8	;@66325
	je	@@31	;@6632A
	jmp	@@61	;@6632C
@@31:	mov	ax, 6	;@6632F
	push	ax	;@66332
	xor	ax, ax	;@66333
	mov	dx, 55h	;@66335
	push	ax	;@66338
	push	dx	;@66339
	call	far ptr PM_0C2E0_498	;@6633A
	mov	es, word ptr ds:[83A2h]	;@6633F
	push	word ptr es:[si+0Ch]	;@66343
	mov	ax, 1	;@66347
	push	ax	;@6634A
	push	cs	;@6634B
	call	GENERATE_EXPRESSION_O148	;@6634C
	mov	word ptr [bp-4], dx	;@6634F
	mov	word ptr [bp-6], ax	;@66352
	mov	ax, 94h	;@66355
	push	ax	;@66358
	mov	al, 0	;@66359
	push	ax	;@6635B
	push	word ptr [bp-4]	;@6635C
	xor	ax, ax	;@6635F
	push	ax	;@66361
	call	far ptr PM_0C2EA_498	;@66362
	mov	ax, 94h	;@66367
	push	ax	;@6636A
	mov	al, 0	;@6636B
	push	ax	;@6636D
	push	word ptr [bp-6]	;@6636E
	xor	ax, ax	;@66371
	push	ax	;@66373
	call	far ptr PM_0C2EA_498	;@66374
	mov	es, word ptr ds:[83A2h]	;@66379
	push	word ptr es:[si+0Ah]	;@6637D
	mov	ax, 1	;@66381
	push	ax	;@66384
	push	cs	;@66385
	call	GENERATE_EXPRESSION_O148	;@66386
	mov	word ptr [bp-4], dx	;@66389
	mov	word ptr [bp-6], ax	;@6638C
	mov	ax, 94h	;@6638F
	push	ax	;@66392
	mov	al, 0	;@66393
	push	ax	;@66395
	push	word ptr [bp-4]	;@66396
	xor	ax, ax	;@66399
	push	ax	;@6639B
	call	far ptr PM_0C2EA_498	;@6639C
	mov	ax, 94h	;@663A1
	push	ax	;@663A4
	mov	al, 0	;@663A5
	push	ax	;@663A7
	push	word ptr [bp-6]	;@663A8
	xor	ax, ax	;@663AB
	push	ax	;@663AD
	call	far ptr PM_0C2EA_498	;@663AE
	push	si	;@663B3
	nop	;@663B4
	push	cs	;@663B5
	call	EMIT_OPERATOR_HELPER_O148	;@663B6
	mov	ax, 0AEh	;@663B9
	push	ax	;@663BC
	xor	ax, ax	;@663BD
	mov	dx, 8	;@663BF
	push	ax	;@663C2
	push	dx	;@663C3
	call	far ptr PM_0C2E0_498	;@663C4
	mov	ax, 0C2h	;@663C9
	push	ax	;@663CC
	xor	ax, ax	;@663CD
	xor	dx, dx	;@663CF
	push	ax	;@663D1
	push	dx	;@663D2
	call	far ptr PM_0C2E0_498	;@663D3
	mov	word ptr [bp-6], ax	;@663D8
	mov	ax, 0C3h	;@663DB
	push	ax	;@663DE
	xor	ax, ax	;@663DF
	xor	dx, dx	;@663E1
	push	ax	;@663E3
	push	dx	;@663E4
	call	far ptr PM_0C2E0_498	;@663E5
	mov	word ptr [bp-4], ax	;@663EA
	mov	dx, word ptr [bp-4]	;@663ED
	mov	ax, word ptr [bp-6]	;@663F0
	jmp	@@65	;@663F3
	mov	es, word ptr ds:[83A2h]	;@663F6
	mov	bx, word ptr es:[si+2]	;@663FA
	test	byte ptr [bx+9EAh], 2	;@663FE
	je	@@32	;@66403
	push	si	;@66405
	push	word ptr [bp+6]	;@66406
	call	far ptr PM_0C4B8	;@66409
	mov	word ptr [bp-6], ax	;@6640E
	mov	word ptr [bp-4], 0	;@66411
	mov	dx, word ptr [bp-4]	;@66416
	mov	ax, word ptr [bp-6]	;@66419
	jmp	@@65	;@6641C
@@32:	mov	es, word ptr ds:[83A2h]	;@6641F
	mov	bx, word ptr es:[si+0Ah]	;@66423
	cmp	word ptr es:[bx], 33h	;@66427
	jne	@@33	;@6642B
	push	si	;@6642D
	push	word ptr [bp+6]	;@6642E
	call	far ptr PM_0C6E0	;@66431
	jmp	@@65	;@66436
@@33:	push	si	;@66439
	call	GENERATE_POST_DECREMENT	;@6643A
	jmp	@@65	;@6643D
	mov	es, word ptr ds:[83A2h]	;@66440
	cmp	word ptr es:[si+2], 3	;@66444
	jl	@@34	;@66449
	cmp	word ptr es:[si+2], 6	;@6644B
	jg	@@34	;@66450
	push	si	;@66452
	call	dword ptr ds:[8348h]	;@66453
	mov	si, ax	;@66457
	jmp	@@61	;@66459
@@34:	mov	es, word ptr ds:[83A2h]	;@6645C
	mov	bx, word ptr es:[si+2]	;@66460
	test	byte ptr [bx+9EAh], 2	;@66464
	je	@@36	;@66469
	mov	bx, word ptr es:[si+0Ah]	;@6646B
	cmp	word ptr es:[bx], 7	;@6646F
	jg	@@35	;@66473
	cmp	word ptr [bp+6], 0	;@66475
	je	@@36	;@66479
@@35:	push	si	;@6647B
	call	dword ptr ds:[8348h]	;@6647C
	mov	si, ax	;@66480
	jmp	@@61	;@66482
@@36:	mov	es, word ptr ds:[83A2h]	;@66485
	cmp	word ptr es:[si+2], 7	;@66489
	je	@@37	;@6648E
	cmp	word ptr es:[si+2], 8	;@66490
	je	@@37	;@66495
	jmp	@@61	;@66497
@@37:	push	si	;@6649A
	call	dword ptr ds:[8348h]	;@6649B
	mov	si, ax	;@6649F
	jmp	@@61	;@664A1
	mov	es, word ptr ds:[83A2h]	;@664A4
	mov	bx, word ptr es:[si+2]	;@664A8
	test	byte ptr [bx+9EAh], 2	;@664AC
	je	@@39	;@664B1
	mov	bx, word ptr es:[si+0Ah]	;@664B3
	cmp	word ptr es:[bx], 7	;@664B7
	jg	@@38	;@664BB
	cmp	word ptr [bp+6], 0	;@664BD
	je	@@39	;@664C1
@@38:	push	si	;@664C3
	call	dword ptr ds:[8348h]	;@664C4
	mov	si, ax	;@664C8
	jmp	@@61	;@664CA
@@39:	mov	al, byte ptr ds:[1732h]	;@664CD
	cbw	;@664D0
	or	ax, ax	;@664D1
	je	@@40	;@664D3
	jmp	@@61	;@664D5
@@40:	mov	es, word ptr ds:[83A2h]	;@664D8
	cmp	word ptr es:[si+2], 10h	;@664DC
	je	@@41	;@664E1
	jmp	@@61	;@664E3
@@41:	mov	bx, word ptr es:[si+0Ah]	;@664E6
	push	word ptr es:[bx+8]	;@664EA
	push	word ptr es:[si+0Ah]	;@664EE
	mov	ax, 1	;@664F2
	push	ax	;@664F5
	call	dword ptr ds:[8374h]	;@664F6
	mov	es, word ptr ds:[83A2h]	;@664FA
	mov	word ptr es:[si+0Ah], ax	;@664FE
	jmp	@@61	;@66502
	mov	es, word ptr ds:[83A2h]	;@66505
	cmp	word ptr es:[si+2], 7	;@66509
	je	@@42	;@6650E
	cmp	word ptr es:[si+2], 8	;@66510
	je	@@42	;@66515
	jmp	@@61	;@66517
@@42:	mov	es, word ptr ds:[83A2h]	;@6651A
	mov	bx, word ptr es:[si+0Ch]	;@6651E
	cmp	word ptr es:[bx], 2	;@66522
	je	@@43	;@66526
	jmp	@@61	;@66528
@@43:	mov	es, word ptr ds:[83A2h]	;@6652B
	mov	bx, word ptr es:[si+0Ch]	;@6652F
	cmp	word ptr es:[bx+0Ch], 0	;@66533
	jl	@@45	;@66538
	jle	@@44	;@6653A
	jmp	@@61	;@6653C
@@44:	cmp	word ptr es:[bx+0Ah], -1	;@6653F
	jbe	@@45	;@66544
	jmp	@@61	;@66546
@@45:	mov	es, word ptr ds:[83A2h]	;@66549
	mov	bx, word ptr es:[si+0Ch]	;@6654D
	mov	ax, word ptr es:[bx+0Ah]	;@66551
	mov	word ptr [bp-0Ch], ax	;@66555
	cmp	word ptr [bp-0Ch], 10h	;@66558
	je	@@46	;@6655C
	cmp	word ptr [bp-0Ch], 1	;@6655E
	je	@@46	;@66562
	jmp	@@61	;@66564
@@46:	mov	es, word ptr ds:[83A2h]	;@66567
	push	word ptr es:[si+0Ah]	;@6656B
	mov	ax, 1	;@6656F
	push	ax	;@66572
	push	cs	;@66573
	call	GENERATE_EXPRESSION_O148	;@66574
	mov	word ptr [bp-0Eh], dx	;@66577
	mov	word ptr [bp-10h], ax	;@6657A
	cmp	word ptr [bp-0Ch], 10h	;@6657D
	jne	@@49	;@66581
	mov	es, word ptr ds:[83A2h]	;@66583
	cmp	word ptr es:[si], 0Dh	;@66587
	jne	@@47	;@6658B
	mov	word ptr [bp-4], ax	;@6658D
	mov	ax, 0Ah	;@66590
	push	ax	;@66593
	xor	ax, ax	;@66594
	xor	dx, dx	;@66596
	push	ax	;@66598
	push	dx	;@66599
	call	far ptr PM_0C2E0_498	;@6659A
	jmp	@@53	;@6659F
@@47:	mov	es, word ptr ds:[83A2h]	;@665A2
	cmp	word ptr es:[si+2], 8	;@665A6
	jne	@@48	;@665AB
	mov	ax, word ptr [bp-0Eh]	;@665AD
	mov	word ptr [bp-6], ax	;@665B0
	mov	ax, 0Ah	;@665B3
	push	ax	;@665B6
	xor	ax, ax	;@665B7
	xor	dx, dx	;@665B9
	push	ax	;@665BB
	push	dx	;@665BC
	call	far ptr PM_0C2E0_498	;@665BD
	mov	word ptr [bp-4], ax	;@665C2
	jmp	@@54	;@665C5
@@48:	mov	ax, 0ACh	;@665C8
	push	ax	;@665CB
	mov	al, 0	;@665CC
	push	ax	;@665CE
	push	word ptr [bp-0Eh]	;@665CF
	xor	ax, ax	;@665D2
	push	ax	;@665D4
	call	far ptr PM_0C2EA_498	;@665D5
	mov	word ptr [bp-6], ax	;@665DA
	mov	ax, 0C3h	;@665DD
	push	ax	;@665E0
	xor	ax, ax	;@665E1
	xor	dx, dx	;@665E3
	push	ax	;@665E5
	push	dx	;@665E6
	call	far ptr PM_0C2E0_498	;@665E7
	mov	word ptr [bp-4], ax	;@665EC
	jmp	short @@54	;@665EF
@@49:	mov	ax, 9	;@665F1
	push	ax	;@665F4
	xor	ax, ax	;@665F5
	push	ax	;@665F7
	push	word ptr [bp-0Ch]	;@665F8
	call	far ptr PM_0C2E0_498	;@665FB
	mov	di, ax	;@66600
	mov	es, word ptr ds:[83A2h]	;@66602
	cmp	word ptr es:[si], 0Dh	;@66606
	jne	@@50	;@6660A
	mov	ax, 45h	;@6660C
	push	ax	;@6660F
	mov	al, 0	;@66610
	push	ax	;@66612
	push	word ptr [bp-10h]	;@66613
	push	di	;@66616
	call	far ptr PM_0C2EA_498	;@66617
	mov	word ptr [bp-6], ax	;@6661C
	mov	ax, 56h	;@6661F
	push	ax	;@66622
	mov	al, 0	;@66623
	push	ax	;@66625
	push	word ptr [bp-0Eh]	;@66626
	push	di	;@66629
	call	far ptr PM_0C2EA_498	;@6662A
	mov	word ptr [bp-4], ax	;@6662F
	jmp	short @@54	;@66632
@@50:	mov	es, word ptr ds:[83A2h]	;@66634
	cmp	word ptr es:[si+2], 8	;@66638
	jne	@@51	;@6663D
	mov	ax, 47h	;@6663F
	jmp	short @@52	;@66642
@@51:	mov	ax, 49h	;@66644
@@52:	push	ax	;@66647
	mov	al, 0	;@66648
	push	ax	;@6664A
	push	word ptr [bp-0Eh]	;@6664B
	push	di	;@6664E
	call	far ptr PM_0C2EA_498	;@6664F
	mov	word ptr [bp-4], ax	;@66654
	mov	ax, 55h	;@66657
	push	ax	;@6665A
	mov	al, 0	;@6665B
	push	ax	;@6665D
	push	word ptr [bp-10h]	;@6665E
	push	di	;@66661
	call	far ptr PM_0C2EA_498	;@66662
@@53:	mov	word ptr [bp-6], ax	;@66667
@@54:	mov	dx, word ptr [bp-4]	;@6666A
	mov	ax, word ptr [bp-6]	;@6666D
	jmp	@@65	;@66670
	push	si	;@66673
	push	word ptr [bp+6]	;@66674
	call	far ptr PM_0C710	;@66677
	jmp	@@65	;@6667C
	mov	es, word ptr ds:[83A2h]	;@6667F
	mov	bx, word ptr es:[si+0Ah]	;@66683
	mov	ax, word ptr es:[bx]	;@66687
	mov	word ptr [bp-2], ax	;@6668A
	cmp	word ptr [bp-2], 28h	;@6668D
	je	@@55	;@66691
	cmp	word ptr [bp-2], 27h	;@66693
	je	@@55	;@66697
	mov	bx, word ptr es:[si+0Ah]	;@66699
	cmp	word ptr es:[bx+2], 6	;@6669D
	jg	@@55	;@666A2
	jmp	@@61	;@666A4
@@55:	mov	ax, 5	;@666A7
	push	ax	;@666AA
	call	dword ptr ds:[8324h]	;@666AB
	push	ax	;@666AF
	xor	ax, ax	;@666B0
	mov	dx, 1	;@666B2
	push	ax	;@666B5
	push	dx	;@666B6
	call	dword ptr ds:[82D0h]	;@666B7
	mov	di, ax	;@666BB
	mov	ax, 5	;@666BD
	push	ax	;@666C0
	call	dword ptr ds:[8324h]	;@666C1
	push	ax	;@666C5
	xor	ax, ax	;@666C6
	xor	dx, dx	;@666C8
	push	ax	;@666CA
	push	dx	;@666CB
	call	dword ptr ds:[82D0h]	;@666CC
	mov	word ptr [bp-0Ch], ax	;@666D0
	mov	ax, 26h	;@666D3
	push	ax	;@666D6
	mov	es, word ptr ds:[83A2h]	;@666D7
	push	word ptr es:[di+8]	;@666DB
	push	di	;@666DF
	push	word ptr [bp-0Ch]	;@666E0
	call	dword ptr ds:[82D4h]	;@666E3
	mov	word ptr [bp-0Ch], ax	;@666E7
	mov	ax, 25h	;@666EA
	push	ax	;@666ED
	mov	es, word ptr ds:[83A2h]	;@666EE
	push	word ptr es:[di+8]	;@666F2
	push	si	;@666F6
	push	word ptr [bp-0Ch]	;@666F7
	call	dword ptr ds:[82D4h]	;@666FA
	mov	si, ax	;@666FE
	mov	es, word ptr ds:[83A2h]	;@66700
	mov	bx, word ptr es:[si+0Ch]	;@66704
	mov	ax, word ptr es:[bx+0Ah]	;@66708
	mov	word ptr [bp-16h], ax	;@6670C
	mov	bx, word ptr [bp-16h]	;@6670F
	mov	al, byte ptr es:[bx+2]	;@66712
	mov	byte ptr [bp-17h], al	;@66716
	mov	bx, word ptr es:[si+0Ch]	;@66719
	mov	ax, word ptr es:[bx+0Ch]	;@6671D
	mov	word ptr [bp-1Ah], ax	;@66721
	mov	di, word ptr ds:[8913h]	;@66724
	call	far ptr PM_0C2F9	;@66728
	mov	word ptr [bp-1Ch], ax	;@6672D
	call	far ptr PM_0C2F9	;@66730
	mov	word ptr [bp-1Eh], ax	;@66735
	mov	ax, 6	;@66738
	push	ax	;@6673B
	xor	ax, ax	;@6673C
	mov	dx, 1055h	;@6673E
	push	ax	;@66741
	push	dx	;@66742
	call	far ptr PM_0C2E0_498	;@66743
	mov	es, word ptr ds:[8870h]	;@66748
	mov	ax, word ptr ds:[8915h]	;@6674C
	sub	ax, word ptr es:[di+4]	;@6674F
	mov	word ptr es:[di+6], ax	;@66753
	xor	ax, ax	;@66757
	push	ax	;@66759
	mov	es, word ptr ds:[83A2h]	;@6675A
	push	word ptr es:[si+0Ah]	;@6675E
	push	word ptr [bp-1Eh]	;@66762
	push	ax	;@66765
	push	ax	;@66766
	push	ax	;@66767
	push	ax	;@66768
	call	far ptr PM_0C308	;@66769
	mov	word ptr [bp-0Ch], ax	;@6676E
	push	di	;@66771
	push	word ptr [bp-0Ch]	;@66772
	call	far ptr PM_0C30D	;@66775
	call	far ptr PM_0C321	;@6677A
	mov	word ptr [bp-0Ch], ax	;@6677F
	mov	word ptr ds:[8913h], ax	;@66782
	cmp	byte ptr [bp-17h], 0Ch	;@66785
	je	@@56	;@66789
	push	word ptr [bp-16h]	;@6678B
	mov	ax, 1	;@6678E
	push	ax	;@66791
	push	cs	;@66792
	call	GENERATE_EXPRESSION_O148	;@66793
	mov	word ptr [bp-0Eh], dx	;@66796
	mov	word ptr [bp-10h], ax	;@66799
	mov	ax, 2	;@6679C
	push	ax	;@6679F
	mov	al, 0	;@667A0
	push	ax	;@667A2
	push	word ptr [bp-10h]	;@667A3
	xor	ax, ax	;@667A6
	push	ax	;@667A8
	call	far ptr PM_0C2EA_498	;@667A9
	mov	word ptr [bp-10h], ax	;@667AE
	cmp	word ptr [bp-0Eh], 0	;@667B1
	je	@@57	;@667B5
	mov	ax, 2	;@667B7
	push	ax	;@667BA
	mov	al, 0	;@667BB
	push	ax	;@667BD
	push	word ptr [bp-0Eh]	;@667BE
	xor	ax, ax	;@667C1
	push	ax	;@667C3
	call	far ptr PM_0C2EA_498	;@667C4
	mov	word ptr [bp-0Eh], ax	;@667C9
	jmp	short @@57	;@667CC
@@56:	push	word ptr [bp-16h]	;@667CE
	xor	ax, ax	;@667D1
	push	ax	;@667D3
	push	cs	;@667D4
	call	GENERATE_EXPRESSION_O148	;@667D5
@@57:	mov	bx, word ptr ds:[8913h]	;@667D8
	mov	es, word ptr ds:[8870h]	;@667DC
	mov	ax, word ptr ds:[8915h]	;@667E0
	sub	ax, word ptr es:[bx+4]	;@667E3
	mov	word ptr es:[bx+6], ax	;@667E7
	push	di	;@667EB
	push	word ptr [bp-0Ch]	;@667EC
	call	far ptr PM_0C30D	;@667EF
	push	di	;@667F4
	push	word ptr [bp-1Ch]	;@667F5
	xor	ax, ax	;@667F8
	push	ax	;@667FA
	push	ax	;@667FB
	push	ax	;@667FC
	push	ax	;@667FD
	call	far ptr PM_0C2F4	;@667FE
	push	ax	;@66803
	call	far ptr PM_0C30D	;@66804
	push	di	;@66809
	push	word ptr [bp-1Eh]	;@6680A
	call	far ptr PM_0C30D	;@6680D
	call	far ptr PM_0C321	;@66812
	mov	word ptr [bp-0Ch], ax	;@66817
	mov	word ptr ds:[8913h], ax	;@6681A
	cmp	byte ptr [bp-17h], 0Ch	;@6681D
	je	@@58	;@66821
	push	word ptr [bp-1Ah]	;@66823
	mov	ax, 1	;@66826
	push	ax	;@66829
	push	cs	;@6682A
	call	GENERATE_EXPRESSION_O148	;@6682B
	mov	word ptr [bp-12h], dx	;@6682E
	mov	word ptr [bp-14h], ax	;@66831
	mov	ax, 2	;@66834
	push	ax	;@66837
	mov	al, 0	;@66838
	push	ax	;@6683A
	push	word ptr [bp-14h]	;@6683B
	push	word ptr [bp-10h]	;@6683E
	call	far ptr PM_0C2EA_498	;@66841
	mov	word ptr [bp-14h], ax	;@66846
	cmp	word ptr [bp-12h], 0	;@66849
	je	@@59	;@6684D
	mov	ax, 2	;@6684F
	push	ax	;@66852
	mov	al, 0	;@66853
	push	ax	;@66855
	push	word ptr [bp-12h]	;@66856
	push	word ptr [bp-0Eh]	;@66859
	call	far ptr PM_0C2EA_498	;@6685C
	mov	word ptr [bp-12h], ax	;@66861
	jmp	short @@59	;@66864
@@58:	push	word ptr [bp-1Ah]	;@66866
	xor	ax, ax	;@66869
	push	ax	;@6686B
	push	cs	;@6686C
	call	GENERATE_EXPRESSION_O148	;@6686D
@@59:	mov	bx, word ptr ds:[8913h]	;@66870
	mov	es, word ptr ds:[8870h]	;@66874
	mov	ax, word ptr ds:[8915h]	;@66878
	sub	ax, word ptr es:[bx+4]	;@6687B
	mov	word ptr es:[bx+6], ax	;@6687F
	push	di	;@66883
	push	word ptr [bp-0Ch]	;@66884
	call	far ptr PM_0C30D	;@66887
	push	di	;@6688C
	push	word ptr [bp-1Ch]	;@6688D
	call	far ptr PM_0C30D	;@66890
	call	far ptr PM_0C321	;@66895
	mov	word ptr [bp-0Ch], ax	;@6689A
	mov	word ptr ds:[8913h], ax	;@6689D
	push	di	;@668A0
	push	word ptr [bp-0Ch]	;@668A1
	call	far ptr PM_0C30D	;@668A4
	cmp	byte ptr [bp-17h], 0Ch	;@668A9
	je	@@60	;@668AD
	mov	ax, 3	;@668AF
	push	ax	;@668B2
	mov	al, 0	;@668B3
	push	ax	;@668B5
	push	word ptr [bp-10h]	;@668B6
	push	word ptr [bp-14h]	;@668B9
	call	far ptr PM_0C2EA_498	;@668BC
	mov	word ptr [bp-6], ax	;@668C1
	cmp	word ptr [bp-0Eh], 0	;@668C4
	je	@@60	;@668C8
	mov	ax, 3	;@668CA
	push	ax	;@668CD
	mov	al, 0	;@668CE
	push	ax	;@668D0
	push	word ptr [bp-0Eh]	;@668D1
	push	word ptr [bp-12h]	;@668D4
	call	far ptr PM_0C2EA_498	;@668D7
	mov	word ptr [bp-4], ax	;@668DC
@@60:	mov	dx, word ptr [bp-4]	;@668DF
	mov	ax, word ptr [bp-6]	;@668E2
	jmp	short @@65	;@668E5
@@61:	mov	es, word ptr ds:[83A2h]	;@668E7
	cmp	word ptr es:[si], 0Bh	;@668EB
	je	@@62	;@668EF
	cmp	word ptr es:[si], 0Ch	;@668F1
	jne	@@64	;@668F5
@@62:	mov	es, word ptr ds:[83A2h]	;@668F7
	cmp	word ptr es:[si+2], 7	;@668FB
	je	@@63	;@66900
	cmp	word ptr es:[si+2], 8	;@66902
	jne	@@64	;@66907
@@63:	mov	ax, 6	;@66909
	push	ax	;@6690C
	xor	ax, ax	;@6690D
	mov	dx, 55h	;@6690F
	push	ax	;@66912
	push	dx	;@66913
	call	far ptr PM_0C2E0_498	;@66914
@@64:	push	si	;@66919
	call	far ptr PM_00A4B	;@6691A
@@65:	pop	di	;@6691F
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
EMIT_RETURN_VALUE_O148:	push	bp	;@6697F
	mov	bp, sp	;@66980
	sub	sp, 4	;@66982
	push	si	;@66985
	mov	si, word ptr [bp+6]	;@66986
	push	si	;@66989
	call	far ptr PM_0C2FE	;@6698A
	push	ax	;@6698F
	mov	ax, 1	;@66990
	push	ax	;@66993
	push	cs	;@66994
	call	GENERATE_EXPRESSION_O148	;@66995
	mov	word ptr [bp-2], dx	;@66998
	mov	word ptr [bp-4], ax	;@6699B
	mov	es, word ptr ds:[83A2h]	;@6699E
	mov	bx, word ptr es:[si+2]	;@669A2
	sub	bx, 7	;@669A6
	cmp	bx, 9	;@669A9
	ja	@@1	;@669AC
	shl	bx, 1	;@669AE
	jmp	word ptr cs:[bx+0A92h]	;@669B0
@@1:	mov	ax, 0B5h	;@669B5
	jmp	short @@2	;@669B8
	mov	ax, 0B5h	;@669BA
	push	ax	;@669BD
	mov	al, 0	;@669BE
	push	ax	;@669C0
	push	word ptr [bp-4]	;@669C1
	push	word ptr [bp-2]	;@669C4
	jmp	short @@3	;@669C7
	mov	ax, 0B4h	;@669C9
@@2:	push	ax	;@669CC
	mov	al, 0	;@669CD
	push	ax	;@669CF
	push	word ptr [bp-4]	;@669D0
	xor	ax, ax	;@669D3
	push	ax	;@669D5
@@3:	call	far ptr PM_0C2EA_498	;@669D6
	pop	si	;@669DB
	mov	sp, bp	;@669DC
	pop	bp	;@669DE
	retf	2	;@669DF
	db	6Ah, 0Ah, 6Ah, 0Ah, 79h, 0Ah, 79h, 0Ah, 79h, 0Ah, 65h, 0Ah, 65h	;@669E2
	db	0Ah, 65h, 0Ah, 6Ah, 0Ah, 6Ah, 0Ah
EMIT_TEST_ZERO_O148:	push	bp	;@669F6
	mov	bp, sp	;@669F7
	sub	sp, 0Eh	;@669F9
	push	si	;@669FC
	push	di	;@669FD
	mov	si, word ptr [bp+6]	;@669FE
	push	si	;@66A01
	call	far ptr PM_0C2FE	;@66A02
	mov	si, ax	;@66A07
	mov	es, word ptr ds:[83A2h]	;@66A09
	mov	bx, word ptr es:[si+2]	;@66A0D
	dec	bx	;@66A11
	cmp	bx, 0Fh	;@66A12
	jbe	@@1	;@66A15
	jmp	@@10	;@66A17
@@1:	shl	bx, 1	;@66A1A
	jmp	word ptr cs:[bx+0C8Ch]	;@66A1C
	push	si	;@66A21
	mov	ax, 1	;@66A22
	push	ax	;@66A25
	push	cs	;@66A26
	call	GENERATE_EXPRESSION_O148	;@66A27
	mov	word ptr [bp-4], dx	;@66A2A
	mov	word ptr [bp-6], ax	;@66A2D
	mov	ax, 4Dh	;@66A30
	push	ax	;@66A33
	mov	al, 0	;@66A34
	push	ax	;@66A36
	push	word ptr [bp-6]	;@66A37
	push	word ptr [bp-4]	;@66A3A
	call	far ptr PM_0C2EA_498	;@66A3D
	jmp	@@10	;@66A42
	mov	es, word ptr ds:[83A2h]	;@66A45
	mov	ax, word ptr es:[si]	;@66A49
	mov	word ptr [bp-0Eh], ax	;@66A4C
	cmp	word ptr [bp-0Eh], 0Fh	;@66A4F
	jne	@@4	;@66A53
	mov	ax, word ptr es:[si+0Ch]	;@66A55
	mov	word ptr [bp-2], ax	;@66A59
	mov	di, word ptr es:[si+0Ah]	;@66A5C
	cmp	byte ptr es:[si+6], 0	;@66A60
	jle	@@2	;@66A65
	push	word ptr [bp-2]	;@66A67
	mov	ax, 1	;@66A6A
	push	ax	;@66A6D
	push	cs	;@66A6E
	call	GENERATE_EXPRESSION_O148	;@66A6F
	mov	word ptr [bp-4], dx	;@66A72
	mov	word ptr [bp-6], ax	;@66A75
	push	di	;@66A78
	jmp	short @@3	;@66A79
@@2:	push	di	;@66A7B
	mov	ax, 1	;@66A7C
	push	ax	;@66A7F
	push	cs	;@66A80
	call	GENERATE_EXPRESSION_O148	;@66A81
	mov	word ptr [bp-4], dx	;@66A84
	mov	word ptr [bp-6], ax	;@66A87
	push	word ptr [bp-2]	;@66A8A
@@3:	mov	ax, 1	;@66A8D
	push	ax	;@66A90
	push	cs	;@66A91
	call	GENERATE_EXPRESSION_O148	;@66A92
	mov	word ptr [bp-8], dx	;@66A95
	mov	word ptr [bp-0Ah], ax	;@66A98
	mov	ax, 86h	;@66A9B
	push	ax	;@66A9E
	mov	al, 0	;@66A9F
	push	ax	;@66AA1
	push	word ptr [bp-6]	;@66AA2
	push	word ptr [bp-0Ah]	;@66AA5
	call	far ptr PM_0C2EA_498	;@66AA8
	jmp	@@10	;@66AAD
@@4:	push	si	;@66AB0
	call	RESULT_SETS_FLAGS	;@66AB1
	or	ax, ax	;@66AB4
	jne	@@5	;@66AB6
	push	si	;@66AB8
	mov	ax, 1	;@66AB9
	push	ax	;@66ABC
	push	cs	;@66ABD
	call	GENERATE_EXPRESSION_O148	;@66ABE
	mov	word ptr [bp-4], dx	;@66AC1
	mov	word ptr [bp-6], ax	;@66AC4
	mov	ax, 0Ah	;@66AC7
	push	ax	;@66ACA
	xor	ax, ax	;@66ACB
	xor	dx, dx	;@66ACD
	push	ax	;@66ACF
	push	dx	;@66AD0
	call	far ptr PM_0C2E0_498	;@66AD1
	mov	word ptr [bp-0Ch], ax	;@66AD6
	mov	ax, 81h	;@66AD9
	push	ax	;@66ADC
	mov	al, 0	;@66ADD
	push	ax	;@66ADF
	push	word ptr [bp-6]	;@66AE0
	push	word ptr [bp-0Ch]	;@66AE3
	call	far ptr PM_0C2EA_498	;@66AE6
	jmp	@@10	;@66AEB
@@5:	push	si	;@66AEE
	mov	ax, 1	;@66AEF
	push	ax	;@66AF2
	push	cs	;@66AF3
	call	GENERATE_EXPRESSION_O148	;@66AF4
	jmp	@@10	;@66AF7
	mov	es, word ptr ds:[83A2h]	;@66AFA
	mov	ax, word ptr es:[si]	;@66AFE
	mov	word ptr [bp-0Eh], ax	;@66B01
	cmp	word ptr [bp-0Eh], 0Fh	;@66B04
	jne	@@8	;@66B08
	mov	ax, word ptr es:[si+0Ch]	;@66B0A
	mov	word ptr [bp-2], ax	;@66B0E
	mov	di, word ptr es:[si+0Ah]	;@66B11
	cmp	byte ptr es:[si+6], 0	;@66B15
	jle	@@6	;@66B1A
	push	word ptr [bp-2]	;@66B1C
	mov	ax, 1	;@66B1F
	push	ax	;@66B22
	push	cs	;@66B23
	call	GENERATE_EXPRESSION_O148	;@66B24
	mov	word ptr [bp-4], dx	;@66B27
	mov	word ptr [bp-6], ax	;@66B2A
	push	di	;@66B2D
	jmp	short @@7	;@66B2E
@@6:	push	di	;@66B30
	mov	ax, 1	;@66B31
	push	ax	;@66B34
	push	cs	;@66B35
	call	GENERATE_EXPRESSION_O148	;@66B36
	mov	word ptr [bp-4], dx	;@66B39
	mov	word ptr [bp-6], ax	;@66B3C
	push	word ptr [bp-2]	;@66B3F
@@7:	mov	ax, 1	;@66B42
	push	ax	;@66B45
	push	cs	;@66B46
	call	GENERATE_EXPRESSION_O148	;@66B47
	mov	word ptr [bp-8], dx	;@66B4A
	mov	word ptr [bp-0Ah], ax	;@66B4D
	mov	ax, 85h	;@66B50
	push	ax	;@66B53
	mov	al, 0	;@66B54
	push	ax	;@66B56
	push	word ptr [bp-6]	;@66B57
	push	word ptr [bp-0Ah]	;@66B5A
	call	far ptr PM_0C2EA_498	;@66B5D
	jmp	short @@10	;@66B62
@@8:	push	si	;@66B64
	call	RESULT_SETS_FLAGS	;@66B65
	or	ax, ax	;@66B68
	jne	@@9	;@66B6A
	push	si	;@66B6C
	mov	ax, 1	;@66B6D
	push	ax	;@66B70
	push	cs	;@66B71
	call	GENERATE_EXPRESSION_O148	;@66B72
	mov	word ptr [bp-4], dx	;@66B75
	mov	word ptr [bp-6], ax	;@66B78
	mov	ax, 9	;@66B7B
	push	ax	;@66B7E
	xor	ax, ax	;@66B7F
	xor	dx, dx	;@66B81
	push	ax	;@66B83
	push	dx	;@66B84
	call	far ptr PM_0C2E0_498	;@66B85
	mov	word ptr [bp-0Ch], ax	;@66B8A
	mov	ax, 80h	;@66B8D
	push	ax	;@66B90
	mov	al, 0	;@66B91
	push	ax	;@66B93
	push	word ptr [bp-6]	;@66B94
	push	word ptr [bp-0Ch]	;@66B97
	call	far ptr PM_0C2EA_498	;@66B9A
	jmp	short @@10	;@66B9F
@@9:	push	si	;@66BA1
	mov	ax, 1	;@66BA2
	push	ax	;@66BA5
	push	cs	;@66BA6
	call	GENERATE_EXPRESSION_O148	;@66BA7
	jmp	short @@10	;@66BAA
	push	si	;@66BAC
	mov	ax, 1	;@66BAD
	push	ax	;@66BB0
	push	cs	;@66BB1
	call	GENERATE_EXPRESSION_O148	;@66BB2
	mov	word ptr [bp-4], dx	;@66BB5
	mov	word ptr [bp-6], ax	;@66BB8
	push	word ptr [bp-6]	;@66BBB
	mov	ax, 8Ah	;@66BBE
	push	ax	;@66BC1
	mov	al, 0	;@66BC2
	push	ax	;@66BC4
	xor	ax, ax	;@66BC5
	push	ax	;@66BC7
	push	ax	;@66BC8
	call	far ptr PM_0C2EA_498	;@66BC9
	push	ax	;@66BCE
	call	far ptr PM_0C4EA	;@66BCF
@@10:	pop	di	;@66BD4
	pop	si	;@66BD5
	mov	sp, bp	;@66BD6
	pop	bp	;@66BD8
	retf	2	;@66BD9
	db	0AAh, 0Bh, 0AAh, 0Bh, 0F5h, 0Ah, 0F5h, 0Ah, 0F5h, 0Ah, 0F5h, 0Ah	;@66BDC
	db	0D1h, 0Ah, 0D1h, 0Ah, 5Ch, 0Ch, 5Ch, 0Ch, 5Ch, 0Ch, 84h, 0Ch, 0F5h
	db	0Ah, 0F5h, 0Ah, 0D1h, 0Ah, 0D1h, 0Ah
SEGMENT_REGISTER_CODE_O148:	push	bp	;@66BFC
	mov	bp, sp	;@66BFD
	mov	bx, word ptr [bp+6]	;@66BFF
	dec	bx	;@66C02
	cmp	bx, 3	;@66C03
	ja	@@1	;@66C06
	shl	bx, 1	;@66C08
	jmp	word ptr cs:[bx+0CD5h]	;@66C0A
	mov	al, 0Eh	;@66C0F
	jmp	short @@2	;@66C11
	mov	al, 0Dh	;@66C13
	jmp	short @@2	;@66C15
	mov	al, 0Ch	;@66C17
	jmp	short @@2	;@66C19
	mov	al, 0Fh	;@66C1B
	jmp	short @@2	;@66C1D
@@1:	mov	al, 0FFh	;@66C1F
@@2:	pop	bp	;@66C21
	retf	2	;@66C22
	db	0C7h, 0Ch, 0BFh, 0Ch, 0CBh, 0Ch, 0C3h, 0Ch	;@66C25
EMIT_COMPARE_O148:	push	bp	;@66C2D
	mov	bp, sp	;@66C2E
	sub	sp, 16h	;@66C30
	push	si	;@66C33
	push	di	;@66C34
	push	word ptr [bp+8]	;@66C35
	call	far ptr PM_0C2FE	;@66C38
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
	jne	@@2	;@66C5B
	push	si	;@66C5D
	call	IS_IMMEDIATE_OPERAND	;@66C5E
	or	ax, ax	;@66C61
	jne	@@1	;@66C63
	mov	bx, word ptr [bp+8]	;@66C65
	mov	es, word ptr ds:[83A2h]	;@66C68
	cmp	byte ptr es:[bx+6], 0	;@66C6C
	jle	@@2	;@66C71
	cmp	word ptr es:[si], 4	;@66C73
	je	@@2	;@66C77
@@1:	mov	word ptr [bp-16h], si	;@66C79
	mov	si, di	;@66C7C
	mov	di, word ptr [bp-16h]	;@66C7E
	push	word ptr [bp-10h]	;@66C81
	call	far ptr PM_0C2EA	;@66C84
	mov	word ptr [bp-10h], ax	;@66C89
	mov	bx, word ptr [bp+8]	;@66C8C
	mov	es, word ptr ds:[83A2h]	;@66C8F
	mov	al, byte ptr es:[bx+6]	;@66C93
	neg	al	;@66C97
	mov	byte ptr es:[bx+6], al	;@66C99
@@2:	mov	ax, word ptr [bp-10h]	;@66C9D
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
	jbe	@@3	;@66CCC
	jmp	@@21	;@66CCE
@@3:	shl	bx, 1	;@66CD1
	jmp	word ptr cs:[bx+112Ch]	;@66CD3
	mov	es, word ptr ds:[83A2h]	;@66CD8
	cmp	word ptr es:[di], 2	;@66CDC
	jne	@@5	;@66CE0
	cmp	word ptr [bp-10h], 0Ah	;@66CE2
	je	@@4	;@66CE6
	cmp	word ptr [bp-10h], 0Bh	;@66CE8
	jne	@@5	;@66CEC
@@4:	mov	es, word ptr ds:[83A2h]	;@66CEE
	mov	ax, word ptr es:[di+0Ah]	;@66CF2
	or	ax, word ptr es:[di+0Ch]	;@66CF6
	jne	@@5	;@66CFA
	push	si	;@66CFC
	push	cs	;@66CFD
	call	EMIT_TEST_ZERO_O148	;@66CFE
	jmp	@@21	;@66D01
@@5:	mov	bx, word ptr [bp+8]	;@66D04
	mov	es, word ptr ds:[83A2h]	;@66D07
	cmp	byte ptr es:[bx+6], 0	;@66D0B
	jge	@@6	;@66D10
	push	si	;@66D12
	mov	ax, 1	;@66D13
	push	ax	;@66D16
	push	cs	;@66D17
	call	GENERATE_EXPRESSION_O148	;@66D18
	mov	word ptr [bp-2], dx	;@66D1B
	mov	word ptr [bp-4], ax	;@66D1E
	push	di	;@66D21
	mov	ax, 1	;@66D22
	push	ax	;@66D25
	push	cs	;@66D26
	call	GENERATE_EXPRESSION_O148	;@66D27
	mov	word ptr [bp-6], dx	;@66D2A
	mov	word ptr [bp-8], ax	;@66D2D
	jmp	short @@7	;@66D30
@@6:	push	di	;@66D32
	mov	ax, 1	;@66D33
	push	ax	;@66D36
	push	cs	;@66D37
	call	GENERATE_EXPRESSION_O148	;@66D38
	mov	word ptr [bp-6], dx	;@66D3B
	mov	word ptr [bp-8], ax	;@66D3E
	push	si	;@66D41
	mov	ax, 1	;@66D42
	push	ax	;@66D45
	push	cs	;@66D46
	call	GENERATE_EXPRESSION_O148	;@66D47
	mov	word ptr [bp-2], dx	;@66D4A
	mov	word ptr [bp-4], ax	;@66D4D
@@7:	call	far ptr PM_0C2F9	;@66D50
	mov	word ptr [bp-0Eh], ax	;@66D55
	mov	ax, 81h	;@66D58
	push	ax	;@66D5B
	mov	al, 0	;@66D5C
	push	ax	;@66D5E
	push	word ptr [bp-2]	;@66D5F
	push	word ptr [bp-6]	;@66D62
	call	far ptr PM_0C2EA_498	;@66D65
	mov	bx, word ptr ds:[8913h]	;@66D6A
	mov	es, word ptr ds:[8870h]	;@66D6E
	db	26h, 81h, 4Fh, 1Ch, 8, 0	; or word ptr es:[bx+1Ch], 8	;@66D72
	db	8Bh, 5Eh, 0EEh	; mov bx, word ptr [bp-12h]	;@66D78
	sub	bx, 1Dh	;@66D7B
	cmp	bx, 5	;@66D7E
	jbe	@@8	;@66D81
	jmp	@@11	;@66D83
@@8:	shl	bx, 1	;@66D86
	jmp	word ptr cs:[bx+1120h]	;@66D88
	push	word ptr [bp-10h]	;@66D8D
	push	word ptr [bp+6]	;@66D90
	call	SET_BLOCK_JUMP	;@66D93
	call	far ptr PM_0C321	;@66D96
	mov	word ptr [bp-0Ch], ax	;@66D9B
	mov	word ptr ds:[8913h], ax	;@66D9E
	mov	ax, 0Bh	;@66DA1
	jmp	short @@10	;@66DA4
	mov	ax, 0Bh	;@66DA6
	push	ax	;@66DA9
	push	word ptr [bp-0Eh]	;@66DAA
	call	SET_BLOCK_JUMP	;@66DAD
	jmp	short @@11	;@66DB0
	push	word ptr [bp-10h]	;@66DB2
	push	word ptr [bp+6]	;@66DB5
	call	SET_BLOCK_JUMP	;@66DB8
	jmp	short @@11	;@66DBB
	mov	ax, 20h	;@66DBD
	push	ax	;@66DC0
	push	word ptr [bp-14h]	;@66DC1
	call	COMPARE_OP_TO_JUMP	;@66DC4
	push	ax	;@66DC7
	push	word ptr [bp+6]	;@66DC8
	call	SET_BLOCK_JUMP	;@66DCB
	call	far ptr PM_0C321	;@66DCE
	mov	word ptr [bp-0Ch], ax	;@66DD3
	mov	word ptr ds:[8913h], ax	;@66DD6
	mov	ax, 1Fh	;@66DD9
	jmp	short @@9	;@66DDC
	mov	ax, 1Fh	;@66DDE
	push	ax	;@66DE1
	push	word ptr [bp-14h]	;@66DE2
	call	COMPARE_OP_TO_JUMP	;@66DE5
	push	ax	;@66DE8
	push	word ptr [bp+6]	;@66DE9
	call	SET_BLOCK_JUMP	;@66DEC
	call	far ptr PM_0C321	;@66DEF
	mov	word ptr [bp-0Ch], ax	;@66DF4
	mov	word ptr ds:[8913h], ax	;@66DF7
	mov	ax, 20h	;@66DFA
@@9:	push	ax	;@66DFD
	push	word ptr [bp-14h]	;@66DFE
	call	COMPARE_OP_TO_JUMP	;@66E01
@@10:	push	ax	;@66E04
	push	word ptr [bp-0Eh]	;@66E05
	call	SET_BLOCK_JUMP	;@66E08
	push	word ptr [bp-0Ah]	;@66E0B
	push	word ptr [bp-0Ch]	;@66E0E
	call	far ptr PM_0C30D	;@66E11
@@11:	call	far ptr PM_0C321	;@66E16
	mov	word ptr [bp-0Ch], ax	;@66E1B
	mov	word ptr ds:[8913h], ax	;@66E1E
	mov	ax, 81h	;@66E21
	push	ax	;@66E24
	mov	al, 0	;@66E25
	push	ax	;@66E27
	push	word ptr [bp-4]	;@66E28
	push	word ptr [bp-8]	;@66E2B
	call	far ptr PM_0C2EA_498	;@66E2E
	push	word ptr [bp-12h]	;@66E33
	mov	ax, 6	;@66E36
	push	ax	;@66E39
	call	COMPARE_OP_TO_JUMP	;@66E3A
	push	ax	;@66E3D
	push	word ptr [bp+6]	;@66E3E
	call	SET_BLOCK_JUMP	;@66E41
	push	word ptr [bp-0Ch]	;@66E44
	push	word ptr [bp-0Eh]	;@66E47
	call	far ptr PM_0C30D	;@66E4A
	push	word ptr [bp-0Ah]	;@66E4F
	push	word ptr [bp-0Ch]	;@66E52
	call	far ptr PM_0C30D	;@66E55
	jmp	@@22	;@66E5A
	mov	es, word ptr ds:[83A2h]	;@66E5D
	cmp	word ptr es:[di], 2	;@66E61
	jne	@@13	;@66E65
	mov	ax, word ptr es:[di+0Ah]	;@66E67
	or	ax, word ptr es:[di+0Ch]	;@66E6B
	jne	@@13	;@66E6F
	cmp	word ptr es:[si], 0Fh	;@66E71
	jne	@@12	;@66E75
	mov	bx, word ptr es:[si+0Ah]	;@66E77
	cmp	word ptr es:[bx], 4	;@66E7B
	jne	@@12	;@66E7F
	mov	bx, word ptr es:[si+0Ah]	;@66E81
	cmp	word ptr es:[bx+0Ch], -1	;@66E85
	jne	@@12	;@66E8A
	push	word ptr [bp-10h]	;@66E8C
	push	si	;@66E8F
	call	FLAGS_BIT_TEST_JUMP_KIND	;@66E90
	mov	word ptr [bp-10h], ax	;@66E93
	jmp	@@21	;@66E96
@@12:	push	si	;@66E99
	push	cs	;@66E9A
	call	EMIT_TEST_ZERO_O148	;@66E9B
	jmp	@@21	;@66E9E
@@13:	mov	bx, word ptr [bp+8]	;@66EA1
	mov	es, word ptr ds:[83A2h]	;@66EA4
	cmp	byte ptr es:[bx+6], 0	;@66EA8
	jge	@@14	;@66EAD
	push	si	;@66EAF
	mov	ax, 1	;@66EB0
	push	ax	;@66EB3
	push	cs	;@66EB4
	call	GENERATE_EXPRESSION_O148	;@66EB5
	mov	word ptr [bp-2], dx	;@66EB8
	mov	word ptr [bp-4], ax	;@66EBB
	push	di	;@66EBE
	mov	ax, 1	;@66EBF
	push	ax	;@66EC2
	push	cs	;@66EC3
	call	GENERATE_EXPRESSION_O148	;@66EC4
	mov	word ptr [bp-6], dx	;@66EC7
	mov	word ptr [bp-8], ax	;@66ECA
	jmp	short @@15	;@66ECD
@@14:	push	di	;@66ECF
	mov	ax, 1	;@66ED0
	push	ax	;@66ED3
	push	cs	;@66ED4
	call	GENERATE_EXPRESSION_O148	;@66ED5
	mov	word ptr [bp-6], dx	;@66ED8
	mov	word ptr [bp-8], ax	;@66EDB
	push	si	;@66EDE
	mov	ax, 1	;@66EDF
	push	ax	;@66EE2
	push	cs	;@66EE3
	call	GENERATE_EXPRESSION_O148	;@66EE4
	mov	word ptr [bp-2], dx	;@66EE7
	mov	word ptr [bp-4], ax	;@66EEA
@@15:	mov	ax, 81h	;@66EED
	push	ax	;@66EF0
	mov	al, 0	;@66EF1
	push	ax	;@66EF3
	push	word ptr [bp-4]	;@66EF4
	push	word ptr [bp-8]	;@66EF7
	call	far ptr PM_0C2EA_498	;@66EFA
	jmp	@@21	;@66EFF
	mov	es, word ptr ds:[83A2h]	;@66F02
	cmp	word ptr es:[di], 2	;@66F06
	jne	@@16	;@66F0A
	mov	ax, word ptr es:[di+0Ah]	;@66F0C
	or	ax, word ptr es:[di+0Ch]	;@66F10
	jne	@@16	;@66F14
	push	si	;@66F16
	push	cs	;@66F17
	call	EMIT_TEST_ZERO_O148	;@66F18
	jmp	@@21	;@66F1B
@@16:	mov	bx, word ptr [bp+8]	;@66F1E
	mov	es, word ptr ds:[83A2h]	;@66F21
	cmp	byte ptr es:[bx+6], 0	;@66F25
	jge	@@17	;@66F2A
	push	si	;@66F2C
	mov	ax, 1	;@66F2D
	push	ax	;@66F30
	push	cs	;@66F31
	call	GENERATE_EXPRESSION_O148	;@66F32
	mov	word ptr [bp-2], dx	;@66F35
	mov	word ptr [bp-4], ax	;@66F38
	push	di	;@66F3B
	mov	ax, 1	;@66F3C
	push	ax	;@66F3F
	push	cs	;@66F40
	call	GENERATE_EXPRESSION_O148	;@66F41
	mov	word ptr [bp-6], dx	;@66F44
	mov	word ptr [bp-8], ax	;@66F47
	jmp	short @@18	;@66F4A
@@17:	push	di	;@66F4C
	mov	ax, 1	;@66F4D
	push	ax	;@66F50
	push	cs	;@66F51
	call	GENERATE_EXPRESSION_O148	;@66F52
	mov	word ptr [bp-6], dx	;@66F55
	mov	word ptr [bp-8], ax	;@66F58
	push	si	;@66F5B
	mov	ax, 1	;@66F5C
	push	ax	;@66F5F
	push	cs	;@66F60
	call	GENERATE_EXPRESSION_O148	;@66F61
	mov	word ptr [bp-2], dx	;@66F64
	mov	word ptr [bp-4], ax	;@66F67
@@18:	mov	ax, 80h	;@66F6A
	push	ax	;@66F6D
	mov	al, 0	;@66F6E
	push	ax	;@66F70
	push	word ptr [bp-4]	;@66F71
	push	word ptr [bp-8]	;@66F74
	call	far ptr PM_0C2EA_498	;@66F77
	jmp	@@21	;@66F7C
	push	si	;@66F7F
	mov	ax, 1	;@66F80
	push	ax	;@66F83
	push	cs	;@66F84
	call	GENERATE_EXPRESSION_O148	;@66F85
	push	ax	;@66F88
	push	di	;@66F89
	mov	ax, 1	;@66F8A
	push	ax	;@66F8D
	push	cs	;@66F8E
	call	GENERATE_EXPRESSION_O148	;@66F8F
	push	ax	;@66F92
	call	far ptr PM_0C4EA	;@66F93
	jmp	@@21	;@66F98
	mov	es, word ptr ds:[83A2h]	;@66F9B
	mov	al, byte ptr es:[si+6]	;@66F9F
	cbw	;@66FA3
	cwd	;@66FA4
	xor	ax, dx	;@66FA5
	sub	ax, dx	;@66FA7
	push	ax	;@66FA9
	mov	al, byte ptr es:[di+6]	;@66FAA
	cbw	;@66FAE
	cwd	;@66FAF
	xor	ax, dx	;@66FB0
	sub	ax, dx	;@66FB2
	pop	dx	;@66FB4
	cmp	dx, ax	;@66FB5
	jle	@@19	;@66FB7
	push	si	;@66FB9
	mov	ax, 1	;@66FBA
	push	ax	;@66FBD
	push	cs	;@66FBE
	call	GENERATE_EXPRESSION_O148	;@66FBF
	mov	word ptr [bp-2], dx	;@66FC2
	mov	word ptr [bp-4], ax	;@66FC5
	push	di	;@66FC8
	mov	ax, 1	;@66FC9
	push	ax	;@66FCC
	push	cs	;@66FCD
	call	GENERATE_EXPRESSION_O148	;@66FCE
	mov	word ptr [bp-6], dx	;@66FD1
	mov	word ptr [bp-8], ax	;@66FD4
	mov	ax, 0B5h	;@66FD7
	push	ax	;@66FDA
	mov	al, 0	;@66FDB
	push	ax	;@66FDD
	push	word ptr [bp-4]	;@66FDE
	push	word ptr [bp-2]	;@66FE1
	call	far ptr PM_0C2EA_498	;@66FE4
	mov	ax, 0B6h	;@66FE9
	push	ax	;@66FEC
	mov	al, 0	;@66FED
	push	ax	;@66FEF
	push	word ptr [bp-8]	;@66FF0
	push	word ptr [bp-6]	;@66FF3
	jmp	short @@20	;@66FF6
@@19:	push	di	;@66FF8
	mov	ax, 1	;@66FF9
	push	ax	;@66FFC
	push	cs	;@66FFD
	call	GENERATE_EXPRESSION_O148	;@66FFE
	mov	word ptr [bp-6], dx	;@67001
	mov	word ptr [bp-8], ax	;@67004
	push	si	;@67007
	mov	ax, 1	;@67008
	push	ax	;@6700B
	push	cs	;@6700C
	call	GENERATE_EXPRESSION_O148	;@6700D
	mov	word ptr [bp-2], dx	;@67010
	mov	word ptr [bp-4], ax	;@67013
	mov	ax, 0B6h	;@67016
	push	ax	;@67019
	mov	al, 0	;@6701A
	push	ax	;@6701C
	push	word ptr [bp-8]	;@6701D
	push	word ptr [bp-6]	;@67020
	call	far ptr PM_0C2EA_498	;@67023
	mov	ax, 0B5h	;@67028
	push	ax	;@6702B
	mov	al, 0	;@6702C
	push	ax	;@6702E
	push	word ptr [bp-4]	;@6702F
	push	word ptr [bp-2]	;@67032
@@20:	call	far ptr PM_0C2EA_498	;@67035
	mov	ax, 52E2h	;@6703A
	push	ax	;@6703D
	mov	ax, 55h	;@6703E
	push	ax	;@67041
	nop	;@67042
	push	cs	;@67043
	call	EMIT_HELPER_CALL_O148	;@67044
@@21:	mov	bx, word ptr ds:[8913h]	;@67047
	mov	es, word ptr ds:[8870h]	;@6704B
	mov	ax, word ptr ds:[8915h]	;@6704F
	sub	ax, word ptr es:[bx+4]	;@67052
	mov	word ptr es:[bx+6], ax	;@67056
	mov	ax, word ptr [bp-10h]	;@6705A
	mov	word ptr es:[bx+8], ax	;@6705D
	mov	ax, word ptr [bp+6]	;@67061
	mov	word ptr es:[bx+10h], ax	;@67064
@@22:	pop	di	;@67068
	pop	si	;@67069
	mov	sp, bp	;@6706A
	pop	bp	;@6706C
	retf	4	;@6706D
	db	56h, 0Eh, 62h, 0Eh, 3Dh, 0Eh, 3Dh, 0Eh, 8Eh, 0Eh, 6Dh, 0Eh	;@67070
	db	0B2h, 0Fh, 0B2h, 0Fh, 0Dh, 0Fh, 0Dh, 0Fh, 0Dh, 0Fh, 0Dh, 0Fh, 88h	;@6707C
	db	0Dh, 88h, 0Dh, 2Fh, 10h, 2Fh, 10h, 2Fh, 10h, 0F7h, 10h, 0Dh, 0Fh
	db	0Dh, 0Fh, 88h, 0Dh, 4Bh, 10h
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
	jmp	@@14	;@670E2
@@1:	mov	es, word ptr ds:[83A2h]	;@670E5
	mov	ax, word ptr es:[di+0Ch]	;@670E9
	mov	word ptr [bp-2], ax	;@670ED
	mov	bx, word ptr [bp-2]	;@670F0
	cmp	word ptr es:[bx], 2	;@670F3
	je	@@2	;@670F7
	jmp	short @@14	;@670F9
@@2:	mov	bx, word ptr [bp-2]	;@670FB
	mov	es, word ptr ds:[83A2h]	;@670FE
	push	word ptr es:[bx+0Ch]	;@67102
	push	word ptr es:[bx+0Ah]	;@67106
	call	far ptr PM_0C060	;@6710A
	mov	word ptr [bp-4], ax	;@6710F
	cmp	word ptr [bp-4], 0	;@67112
	jge	@@3	;@67116
	jmp	short @@14	;@67118
@@3:	mov	bx, word ptr [bp-4]	;@6711A
	cmp	bx, 0Bh	;@6711D
	ja	@@14	;@67120
	shl	bx, 1	;@67122
	jmp	word ptr cs:[bx+1234h]	;@67124
	cmp	si, 0Ah	;@67129
	jne	@@4	;@6712C
	mov	ax, 0Dh	;@6712E
	jmp	short @@5	;@67131
@@4:	mov	ax, 0Ch	;@67133
@@5:	jmp	short @@15	;@67136
	cmp	si, 0Ah	;@67138
	jne	@@6	;@6713B
	mov	ax, 13h	;@6713D
	jmp	short @@7	;@67140
@@6:	mov	ax, 12h	;@67142
@@7:	jmp	short @@15	;@67145
	cmp	si, 0Ah	;@67147
	jne	@@8	;@6714A
	mov	ax, 0Bh	;@6714C
	jmp	short @@9	;@6714F
@@8:	mov	ax, 0Ah	;@67151
@@9:	jmp	short @@15	;@67154
	cmp	si, 0Ah	;@67156
	jne	@@10	;@67159
	mov	ax, 11h	;@6715B
	jmp	short @@11	;@6715E
@@10:	mov	ax, 10h	;@67160
@@11:	jmp	short @@15	;@67163
	cmp	si, 0Ah	;@67165
	jne	@@12	;@67168
	mov	ax, 0Fh	;@6716A
	jmp	short @@13	;@6716D
@@12:	mov	ax, 0Eh	;@6716F
@@13:	jmp	short @@15	;@67172
@@14:	push	di	;@67174
	push	cs	;@67175
	call	EMIT_TEST_ZERO_O148	;@67176
	mov	ax, si	;@67179
@@15:	pop	di	;@6717B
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
	jmp	short @@4	;@671B3
@@1:	mov	es, word ptr ds:[83A2h]	;@671B5
	mov	bx, word ptr es:[si]	;@671B9
	sub	bx, 8	;@671BC
	cmp	bx, 14h	;@671BF
	ja	@@4	;@671C2
	shl	bx, 1	;@671C4
	jmp	word ptr cs:[bx+12D7h]	;@671C6
	mov	es, word ptr ds:[83A2h]	;@671CB
	mov	bx, word ptr es:[si+0Ch]	;@671CF
	cmp	word ptr es:[bx], 2	;@671D3
	jne	@@2	;@671D7
	mov	bx, word ptr es:[si+0Ch]	;@671D9
	cmp	word ptr es:[bx+0Ch], 0	;@671DD
	jne	@@2	;@671E2
	cmp	word ptr es:[bx+0Ah], 1	;@671E4
	jne	@@2	;@671E9
	mov	ax, 4	;@671EB
	jmp	short @@5	;@671EE
@@2:	mov	ax, 2	;@671F0
	jmp	short @@5	;@671F3
	mov	es, word ptr ds:[83A2h]	;@671F5
	mov	bx, word ptr es:[si+0Ch]	;@671F9
	cmp	word ptr es:[bx], 2	;@671FD
	jne	@@3	;@67201
	mov	bx, word ptr es:[si+0Ch]	;@67203
	cmp	word ptr es:[bx+0Ch], 0	;@67207
	jne	@@3	;@6720C
	cmp	word ptr es:[bx+0Ah], 1	;@6720E
	jne	@@3	;@67213
	mov	ax, 3	;@67215
	jmp	short @@5	;@67218
@@3:	mov	ax, 1	;@6721A
	jmp	short @@5	;@6721D
@@4:	xor	ax, ax	;@6721F
@@5:	pop	si	;@67221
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
EMIT_STACK_CHECK_O148:	push	bp	;@672DA
	mov	bp, sp	;@672DB
	sub	sp, 0Eh	;@672DD
	push	si	;@672E0
	push	di	;@672E1
	push	word ptr ds:[88F2h]	;@672E2
	call	far ptr PM_0C221	;@672E6
	mov	word ptr [bp-2], ax	;@672EB
	mov	bx, word ptr [bp-2]	;@672EE
	mov	es, word ptr ds:[8AB0h]	;@672F1
	push	word ptr ds:[7A62h]	;@672F5
	push	word ptr es:[bx+11h]	;@672F9
	push	ds	;@672FD
	mov	ax, 52E8h	;@672FE
	push	ax	;@67301
	call	far ptr PM_0A709	;@67302
	or	ax, ax	;@67307
	jne	@@1	;@67309
	db	81h, 0Eh, 0C8h, 8Ah, 8, 0	; or word ptr ds:[8AC8h], 8	;@6730B
@@1:	db	80h, 3Eh, 96h, 17h, 0	; cmp byte ptr ds:[1796h], 0	;@67311
	je	@@2	;@67316
	jmp	@@12	;@67318
@@2:	cmp	byte ptr ds:[171Fh], 0	;@6731B
	jne	@@3	;@67320
	jmp	@@12	;@67322
@@3:	cmp	byte ptr ds:[890Eh], 4	;@67325
	jne	@@4	;@6732A
	jmp	@@12	;@6732C
@@4:	call	far ptr PM_0C2F9	;@6732F
	mov	word ptr [bp-0Eh], ax	;@67334
	cmp	word ptr ds:[8902h], 0C8h	;@67337
	jbe	@@5	;@6733D
	call	far ptr PM_0C2F9	;@6733F
	mov	word ptr [bp-4], ax	;@67344
	call	far ptr PM_0C321	;@67347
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
	call	far ptr PM_0C2EA_498	;@67360
	mov	si, ax	;@67365
	mov	ax, 8	;@67367
	push	ax	;@6736A
	mov	al, 0	;@6736B
	push	ax	;@6736D
	mov	ax, 0Bh	;@6736E
	push	ax	;@67371
	xor	ax, ax	;@67372
	push	ax	;@67374
	call	far ptr PM_0C2EA_498	;@67375
	mov	word ptr [bp-8], ax	;@6737A
	mov	ax, 81h	;@6737D
	push	ax	;@67380
	mov	al, 0	;@67381
	push	ax	;@67383
	push	si	;@67384
	push	word ptr [bp-8]	;@67385
	call	far ptr PM_0C2EA_498	;@67388
	mov	ax, 5	;@6738D
	push	ax	;@67390
	push	word ptr [bp-4]	;@67391
	call	SET_BLOCK_JUMP	;@67394
	push	word ptr ds:[8911h]	;@67397
	push	word ptr [bp-6]	;@6739B
	mov	ax, 1	;@6739E
	push	ax	;@673A1
	call	far ptr PM_0C303	;@673A2
@@5:	call	far ptr PM_0C321	;@673A7
	mov	word ptr [bp-6], ax	;@673AC
	mov	word ptr ds:[8913h], ax	;@673AF
	cmp	byte ptr ds:[170Fh], 5	;@673B2
	je	@@9	;@673B7
	cmp	byte ptr ds:[170Fh], 4	;@673B9
	je	@@6	;@673BE
	cmp	byte ptr ds:[170Fh], 3	;@673C0
	je	@@6	;@673C5
	cmp	byte ptr ds:[1733h], 0	;@673C7
	je	@@7	;@673CC
@@6:	mov	word ptr [bp-0Ah], 5	;@673CE
	mov	ax, 52EEh	;@673D3
	jmp	short @@8	;@673D6
@@7:	mov	word ptr [bp-0Ah], 4	;@673D8
	mov	ax, 52F6h	;@673DD
@@8:	push	ax	;@673E0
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
	call	far ptr PM_0C2F4_498	;@673F8
	mov	si, ax	;@673FD
	jmp	short @@10	;@673FF
@@9:	mov	ax, 52EEh	;@67401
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
	call	far ptr PM_0C2F4_498	;@6741C
	mov	si, ax	;@67421
	mov	ax, 0Ch	;@67423
	push	ax	;@67426
	push	word ptr [bp-0Ch]	;@67427
	xor	ax, ax	;@6742A
	push	ax	;@6742C
	mov	al, 10h	;@6742D
	push	ax	;@6742F
	call	far ptr PM_0C2F4_498	;@67430
	mov	word ptr [bp-8], ax	;@67435
	mov	ax, 16h	;@67438
	push	ax	;@6743B
	mov	al, 0	;@6743C
	push	ax	;@6743E
	push	si	;@6743F
	push	word ptr [bp-8]	;@67440
	call	far ptr PM_0C2EA_498	;@67443
	mov	si, ax	;@67448
	mov	word ptr [bp-0Ah], 5	;@6744A
@@10:	mov	ax, 8	;@6744F
	push	ax	;@67452
	mov	al, 0	;@67453
	push	ax	;@67455
	mov	ax, 0Bh	;@67456
	push	ax	;@67459
	xor	ax, ax	;@6745A
	push	ax	;@6745C
	call	far ptr PM_0C2EA_498	;@6745D
	mov	word ptr [bp-8], ax	;@67462
	mov	ax, 81h	;@67465
	push	ax	;@67468
	mov	al, 0	;@67469
	push	ax	;@6746B
	push	si	;@6746C
	push	word ptr [bp-8]	;@6746D
	call	far ptr PM_0C2EA_498	;@67470
	push	word ptr [bp-0Ah]	;@67475
	push	word ptr [bp-0Eh]	;@67478
	call	SET_BLOCK_JUMP	;@6747B
	push	word ptr ds:[8911h]	;@6747E
	push	word ptr [bp-6]	;@67482
	mov	ax, 1	;@67485
	push	ax	;@67488
	call	far ptr PM_0C303	;@67489
	cmp	word ptr ds:[8902h], 0C8h	;@6748E
	jbe	@@11	;@67494
	push	word ptr ds:[8911h]	;@67496
	push	word ptr [bp-4]	;@6749A
	mov	ax, 1	;@6749D
	push	ax	;@674A0
	call	far ptr PM_0C303	;@674A1
@@11:	call	far ptr PM_0C321	;@674A6
	mov	di, ax	;@674AB
	mov	ax, 52FFh	;@674AD
	push	ax	;@674B0
	xor	ax, ax	;@674B1
	push	ax	;@674B3
	nop	;@674B4
	push	cs	;@674B5
	call	EMIT_HELPER_CALL_O148	;@674B6
	mov	es, word ptr ds:[8870h]	;@674B9
	mov	ax, word ptr ds:[8915h]	;@674BD
	sub	ax, word ptr es:[di+4]	;@674C0
	mov	word ptr es:[di+6], ax	;@674C4
	push	word ptr ds:[8911h]	;@674C8
	push	di	;@674CC
	mov	ax, 1	;@674CD
	push	ax	;@674D0
	call	far ptr PM_0C303	;@674D1
	push	word ptr ds:[8911h]	;@674D6
	push	word ptr [bp-0Eh]	;@674DA
	mov	ax, 1	;@674DD
	push	ax	;@674E0
	call	far ptr PM_0C303	;@674E1
@@12:	pop	di	;@674E6
	pop	si	;@674E7
	mov	sp, bp	;@674E8
	pop	bp	;@674EA
	retf	;@674EB
PUSH_STRUCT_VALUE_O148:	push	bp	;@674EC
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
	je	@@1	;@67508
	cmp	si, 2	;@6750A
	je	@@1	;@6750D
	cmp	si, 1	;@6750F
	jne	@@2	;@67512
@@1:	push	di	;@67514
	call	NARROW_STRUCT_TO_SCALAR	;@67515
	mov	ax, 1	;@67518
	jmp	short @@4	;@6751B
@@2:	push	di	;@6751D
	mov	ax, 1	;@6751E
	push	ax	;@67521
	push	cs	;@67522
	call	GENERATE_EXPRESSION_O148	;@67523
	mov	word ptr [bp-2], dx	;@67526
	mov	word ptr [bp-4], ax	;@67529
	mov	ax, 0B5h	;@6752C
	push	ax	;@6752F
	mov	al, 0	;@67530
	push	ax	;@67532
	push	word ptr [bp-4]	;@67533
	push	word ptr [bp-2]	;@67536
	call	far ptr PM_0C2EA_498	;@67539
	test	si, 1	;@6753E
	je	@@3	;@67542
	inc	si	;@67544
@@3:	mov	ax, 0B6h	;@67545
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
	call	far ptr PM_0C2E0_498	;@67557
	push	ax	;@6755C
	call	far ptr PM_0C2EA_498	;@6755D
	mov	ax, 5309h	;@67562
	push	ax	;@67565
	mov	ax, 1050h	;@67566
	push	ax	;@67569
	nop	;@6756A
	push	cs	;@6756B
	call	EMIT_HELPER_CALL_O148	;@6756C
	mov	ax, 0AEh	;@6756F
	push	ax	;@67572
	mov	ax, si	;@67573
	neg	ax	;@67575
	xor	dx, dx	;@67577
	push	dx	;@67579
	push	ax	;@6757A
	call	far ptr PM_0C2E0_498	;@6757B
	xor	ax, ax	;@67580
@@4:	pop	di	;@67582
	pop	si	;@67583
	mov	sp, bp	;@67584
	pop	bp	;@67586
	retf	2	;@67587
GENERATE_STRUCT_ASSIGN_O148:	push	bp	;@6758A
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
	call	far ptr PM_0C2E0_498	;@675BA
	push	si	;@675BF
	mov	ax, 1	;@675C0
	push	ax	;@675C3
	push	cs	;@675C4
	call	GENERATE_EXPRESSION_O148	;@675C5
	mov	word ptr [bp-6], dx	;@675C8
	mov	word ptr [bp-8], ax	;@675CB
	mov	ax, 94h	;@675CE
	push	ax	;@675D1
	mov	al, 0	;@675D2
	push	ax	;@675D4
	push	word ptr [bp-6]	;@675D5
	xor	ax, ax	;@675D8
	push	ax	;@675DA
	call	far ptr PM_0C2EA_498	;@675DB
	mov	ax, 94h	;@675E0
	push	ax	;@675E3
	mov	al, 0	;@675E4
	push	ax	;@675E6
	push	word ptr [bp-8]	;@675E7
	xor	ax, ax	;@675EA
	push	ax	;@675EC
	call	far ptr PM_0C2EA_498	;@675ED
	push	word ptr [bp-2]	;@675F2
	mov	ax, 1	;@675F5
	push	ax	;@675F8
	push	cs	;@675F9
	call	GENERATE_EXPRESSION_O148	;@675FA
	mov	word ptr [bp-0Ah], dx	;@675FD
	mov	word ptr [bp-0Ch], ax	;@67600
	mov	ax, 94h	;@67603
	push	ax	;@67606
	mov	al, 0	;@67607
	push	ax	;@67609
	push	word ptr [bp-0Ah]	;@6760A
	xor	ax, ax	;@6760D
	push	ax	;@6760F
	call	far ptr PM_0C2EA_498	;@67610
	mov	ax, 94h	;@67615
	push	ax	;@67618
	mov	al, 0	;@67619
	push	ax	;@6761B
	push	word ptr [bp-0Ch]	;@6761C
	xor	ax, ax	;@6761F
	push	ax	;@67621
	call	far ptr PM_0C2EA_498	;@67622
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
	call	far ptr PM_0C2E0_498	;@6763B
	push	ax	;@67640
	call	far ptr PM_0C2EA_498	;@67641
	mov	ax, 5310h	;@67646
	push	ax	;@67649
	mov	ax, 1040h	;@6764A
	push	ax	;@6764D
	nop	;@6764E
	push	cs	;@6764F
	call	EMIT_HELPER_CALL_O148	;@67650
	mov	ax, 0AEh	;@67653
	push	ax	;@67656
	xor	ax, ax	;@67657
	mov	dx, 8	;@67659
	push	ax	;@6765C
	push	dx	;@6765D
	call	far ptr PM_0C2E0_498	;@6765E
	cmp	word ptr [bp+6], 0	;@67663
	je	@@1	;@67667
	push	si	;@67669
	push	word ptr [bp+6]	;@6766A
	push	cs	;@6766D
	call	GENERATE_EXPRESSION_O148	;@6766E
	jmp	short @@2	;@67671
@@1:	mov	word ptr [bp-6], 0	;@67673
	mov	word ptr [bp-8], 0	;@67678
	mov	dx, word ptr [bp-6]	;@6767D
	mov	ax, word ptr [bp-8]	;@67680
@@2:	pop	di	;@67683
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
EMIT_HELPER_CALL_O148:	push	bp	;@6770E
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
	call	far ptr PM_0AAA4	;@6773D
	push	ss	;@67742
	lea	ax, [bp-20h]	;@67743
	push	ax	;@67746
	push	ds	;@67747
	push	word ptr [bp+8]	;@67748
	call	far ptr PM_0AAD8	;@6774B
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
	call	far ptr PM_0C2F4_498	;@67774
	pop	di	;@67779
	pop	si	;@6777A
	mov	sp, bp	;@6777B
	pop	bp	;@6777D
	retf	4	;@6777E
EMIT_OPERATOR_HELPER_O148:	push	bp	;@67781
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
	call	EMIT_HELPER_CALL_O148	;@677A4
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
	call	GENERATE_EXPRESSION_O148	;@677D5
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
	call	far ptr PM_0C2E0_498	;@67800
	push	ax	;@67805
	call	far ptr PM_0C2EA_498	;@67806
	mov	word ptr [bp-6], ax	;@6780B
@@2:	push	di	;@6780E
	push	word ptr [bp-4]	;@6780F
	push	word ptr [bp-6]	;@67812
	call	GENERATE_INDIRECT_LOAD	;@67815
	jmp	@@12	;@67818
@@3:	mov	es, word ptr ds:[83A2h]	;@6781B
	mov	bx, word ptr es:[di+2]	;@6781F
	dec	bx	;@67823
	cmp	bx, 0Dh	;@67824
	jbe	@@4	;@67827
	jmp	@@11	;@67829
@@4:	shl	bx, 1	;@6782C
	jmp	word ptr cs:[bx+19D4h]	;@6782E
	mov	ax, si	;@67833
	cmp	ax, 1	;@67835
	je	@@5	;@67838
	cmp	ax, 2	;@6783A
	je	@@6	;@6783D
	jmp	short @@8	;@6783F
@@5:	mov	ax, 9Bh	;@67841
	push	ax	;@67844
	mov	al, 2	;@67845
	push	ax	;@67847
	mov	ax, 8	;@67848
	push	ax	;@6784B
	mov	al, 0	;@6784C
	push	ax	;@6784E
	xor	ax, ax	;@6784F
	push	ax	;@67851
	push	ax	;@67852
	call	far ptr PM_0C2EA_498	;@67853
	push	ax	;@67858
	mov	ax, 8	;@67859
	push	ax	;@6785C
	mov	al, 0	;@6785D
	push	ax	;@6785F
	mov	ax, 1	;@67860
	push	ax	;@67863
	xor	ax, ax	;@67864
	push	ax	;@67866
	call	far ptr PM_0C2EA_498	;@67867
	push	ax	;@6786C
	call	far ptr PM_0C2EA_498	;@6786D
	mov	ax, 9Bh	;@67872
	push	ax	;@67875
	mov	al, 2	;@67876
	push	ax	;@67878
	mov	ax, 8	;@67879
	push	ax	;@6787C
	mov	al, 0	;@6787D
	push	ax	;@6787F
	mov	ax, 1	;@67880
	push	ax	;@67883
	xor	ax, ax	;@67884
	push	ax	;@67886
	call	far ptr PM_0C2EA_498	;@67887
	push	ax	;@6788C
	mov	ax, 8	;@6788D
	push	ax	;@67890
	mov	al, 0	;@67891
	push	ax	;@67893
	mov	ax, 2	;@67894
	push	ax	;@67897
	xor	ax, ax	;@67898
	push	ax	;@6789A
	call	far ptr PM_0C2EA_498	;@6789B
	push	ax	;@678A0
	call	far ptr PM_0C2EA_498	;@678A1
	mov	ax, 0C2h	;@678A6
	push	ax	;@678A9
	xor	ax, ax	;@678AA
	xor	dx, dx	;@678AC
	push	ax	;@678AE
	push	dx	;@678AF
	call	far ptr PM_0C2E0_498	;@678B0
	jmp	short @@7	;@678B5
@@6:	mov	ax, word ptr [bp-4]	;@678B7
@@7:	mov	word ptr [bp-6], ax	;@678BA
	jmp	short @@10	;@678BD
@@8:	jmp	short @@10	;@678BF
	mov	bx, si	;@678C1
	cmp	bx, 3	;@678C3
	ja	@@10	;@678C6
	shl	bx, 1	;@678C8
	jmp	word ptr cs:[bx+19CCh]	;@678CA
	mov	ax, 7	;@678CF
	push	ax	;@678D2
	mov	al, 0	;@678D3
	push	ax	;@678D5
	xor	ax, ax	;@678D6
	jmp	short @@9	;@678D8
	mov	ax, 7	;@678DA
	push	ax	;@678DD
	mov	al, 0	;@678DE
	push	ax	;@678E0
	mov	ax, 1	;@678E1
	jmp	short @@9	;@678E4
	mov	ax, 7	;@678E6
	push	ax	;@678E9
	mov	al, 0	;@678EA
	push	ax	;@678EC
	mov	ax, 2	;@678ED
	jmp	short @@9	;@678F0
	mov	ax, 7	;@678F2
	push	ax	;@678F5
	mov	al, 0	;@678F6
	push	ax	;@678F8
	mov	ax, 3	;@678F9
@@9:	push	ax	;@678FC
	xor	ax, ax	;@678FD
	push	ax	;@678FF
	call	far ptr PM_0C2EA_498	;@67900
	mov	word ptr [bp-6], ax	;@67905
@@10:	mov	word ptr [bp-4], 0	;@67908
@@11:	mov	dx, word ptr [bp-4]	;@6790D
	mov	ax, word ptr [bp-6]	;@67910
@@12:	pop	di	;@67913
	pop	si	;@67914
	mov	sp, bp	;@67915
	pop	bp	;@67917
	dec	bp	;@67918
	ret	6	;@67919
	db	7Fh, 19h, 8Ah, 19h, 96h, 19h, 0A2h, 19h	;@6791C
	db	71h, 19h, 71h, 19h, 0E3h, 18h, 0E3h, 18h, 0E3h, 18h, 0E3h, 18h	;@67924
	db	0BDh, 19h, 0BDh, 19h, 0BDh, 19h, 0BDh, 19h, 0BDh, 19h, 0BDh, 19h
	db	0E3h, 18h, 0E3h, 18h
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
	call	GENERATE_EXPRESSION_O148	;@67959
	mov	word ptr [bp-6], dx	;@6795C
	mov	word ptr [bp-8], ax	;@6795F
	mov	es, word ptr ds:[83A2h]	;@67962
	push	word ptr es:[si+0Ch]	;@67966
	mov	ax, 1	;@6796A
	push	ax	;@6796D
	push	cs	;@6796E
	call	GENERATE_EXPRESSION_O148	;@6796F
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
	call	far ptr PM_005D6	;@67991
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
	call	far ptr PM_0C2EA_498	;@679B8
	mov	word ptr [bp-4], ax	;@679BD
	push	si	;@679C0
	call	far ptr PM_0C6E5_580	;@679C1
	push	ax	;@679C6
	mov	al, 2	;@679C7
	push	ax	;@679C9
	push	word ptr [bp-8]	;@679CA
	push	word ptr [bp-0Ch]	;@679CD
	call	far ptr PM_0C2EA_498	;@679D0
	jmp	@@8	;@679D5
	mov	ax, 98h	;@679D8
	push	ax	;@679DB
	mov	al, 0	;@679DC
	push	ax	;@679DE
	push	word ptr [bp-8]	;@679DF
	xor	ax, ax	;@679E2
	push	ax	;@679E4
	call	far ptr PM_0C2EA_498	;@679E5
	mov	word ptr [bp-4], ax	;@679EA
	mov	ax, 99h	;@679ED
	push	ax	;@679F0
	mov	al, 0	;@679F1
	push	ax	;@679F3
	push	word ptr [bp-6]	;@679F4
	xor	ax, ax	;@679F7
	push	ax	;@679F9
	call	far ptr PM_0C2EA_498	;@679FA
	mov	word ptr [bp-2], ax	;@679FF
	mov	ax, 26h	;@67A02
	push	ax	;@67A05
	mov	al, 12h	;@67A06
	push	ax	;@67A08
	push	word ptr [bp-8]	;@67A09
	push	word ptr [bp-0Ch]	;@67A0C
	call	far ptr PM_0C2EA_498	;@67A0F
	mov	ax, 30h	;@67A14
	push	ax	;@67A17
	mov	al, 22h	;@67A18
	push	ax	;@67A1A
	push	word ptr [bp-6]	;@67A1B
	push	word ptr [bp-0Ah]	;@67A1E
	call	far ptr PM_0C2EA_498	;@67A21
	jmp	@@8	;@67A26
	mov	ax, word ptr [bp-6]	;@67A29
	mov	word ptr [bp-2], ax	;@67A2C
	mov	ax, 98h	;@67A2F
	push	ax	;@67A32
	mov	al, 0	;@67A33
	push	ax	;@67A35
	push	word ptr [bp-8]	;@67A36
	xor	ax, ax	;@67A39
	push	ax	;@67A3B
	call	far ptr PM_0C2EA_498	;@67A3C
	mov	word ptr [bp-4], ax	;@67A41
	push	si	;@67A44
	call	far ptr PM_0C6E5_580	;@67A45
	push	ax	;@67A4A
	mov	al, 2	;@67A4B
	push	ax	;@67A4D
	push	word ptr [bp-8]	;@67A4E
	push	word ptr [bp-0Ch]	;@67A51
	call	far ptr PM_0C2EA_498	;@67A54
	jmp	@@8	;@67A59
	cmp	byte ptr ds:[1732h], 0	;@67A5C
	jne	@@2	;@67A61
	jmp	@@5	;@67A63
@@2:	mov	ax, 99h	;@67A66
	push	ax	;@67A69
	mov	al, 0	;@67A6A
	push	ax	;@67A6C
	push	word ptr [bp-8]	;@67A6D
	xor	ax, ax	;@67A70
	push	ax	;@67A72
	call	far ptr PM_0C2EA_498	;@67A73
	mov	word ptr [bp-4], ax	;@67A78
	mov	ax, 99h	;@67A7B
	push	ax	;@67A7E
	mov	al, 0	;@67A7F
	push	ax	;@67A81
	push	word ptr [bp-6]	;@67A82
	xor	ax, ax	;@67A85
	push	ax	;@67A87
	call	far ptr PM_0C2EA_498	;@67A88
	mov	word ptr [bp-2], ax	;@67A8D
	mov	ax, 0Ah	;@67A90
	push	ax	;@67A93
	xor	ax, ax	;@67A94
	xor	dx, dx	;@67A96
	push	ax	;@67A98
	push	dx	;@67A99
	call	far ptr PM_0C2E0_498	;@67A9A
	mov	word ptr [bp-0Eh], ax	;@67A9F
	mov	ax, 0Dh	;@67AA2
	push	ax	;@67AA5
	mov	ax, 531Dh	;@67AA6
	push	ax	;@67AA9
	mov	ax, 1	;@67AAA
	push	ax	;@67AAD
	call	dword ptr ds:[8368h]	;@67AAE
	push	ax	;@67AB2
	xor	ax, ax	;@67AB3
	push	ax	;@67AB5
	mov	al, 10h	;@67AB6
	push	ax	;@67AB8
	call	far ptr PM_0C2F4_498	;@67AB9
	mov	word ptr [bp-10h], ax	;@67ABE
	mov	es, word ptr ds:[83A2h]	;@67AC1
	cmp	word ptr es:[si], 23h	;@67AC5
	jne	@@3	;@67AC9
	mov	ax, 1Dh	;@67ACB
	jmp	short @@4	;@67ACE
@@3:	mov	ax, 26h	;@67AD0
@@4:	push	ax	;@67AD3
	mov	al, 12h	;@67AD4
	push	ax	;@67AD6
	push	word ptr [bp-8]	;@67AD7
	push	word ptr [bp-0Ch]	;@67ADA
	call	far ptr PM_0C2EA_498	;@67ADD
	mov	ax, 24h	;@67AE2
	push	ax	;@67AE5
	mov	al, 20h	;@67AE6
	push	ax	;@67AE8
	push	word ptr [bp-0Eh]	;@67AE9
	push	word ptr [bp-0Ah]	;@67AEC
	call	far ptr PM_0C2EA_498	;@67AEF
	mov	di, ax	;@67AF4
	mov	ax, 45h	;@67AF6
	push	ax	;@67AF9
	mov	al, 0	;@67AFA
	push	ax	;@67AFC
	push	di	;@67AFD
	push	word ptr [bp-10h]	;@67AFE
	call	far ptr PM_0C2EA_498	;@67B01
	mov	di, ax	;@67B06
	mov	ax, 28h	;@67B08
	push	ax	;@67B0B
	mov	al, 2	;@67B0C
	push	ax	;@67B0E
	push	word ptr [bp-6]	;@67B0F
	push	di	;@67B12
	call	far ptr PM_0C2EA_498	;@67B13
	jmp	@@8	;@67B18
@@5:	mov	es, word ptr ds:[83A2h]	;@67B1B
	push	word ptr es:[si+0Ah]	;@67B1F
	mov	al, 0Fh	;@67B23
	push	ax	;@67B25
	call	GENERATE_ADDRESS_OF	;@67B26
	mov	word ptr [bp-6], dx	;@67B29
	mov	word ptr [bp-8], ax	;@67B2C
	mov	ax, 6	;@67B2F
	push	ax	;@67B32
	xor	ax, ax	;@67B33
	mov	dx, 40h	;@67B35
	push	ax	;@67B38
	push	dx	;@67B39
	call	far ptr PM_0C2E0_498	;@67B3A
	mov	ax, 0BEh	;@67B3F
	push	ax	;@67B42
	mov	al, 0	;@67B43
	push	ax	;@67B45
	push	word ptr [bp-8]	;@67B46
	push	word ptr [bp-6]	;@67B49
	call	far ptr PM_0C2EA_498	;@67B4C
	mov	ax, 0B5h	;@67B51
	push	ax	;@67B54
	mov	al, 0	;@67B55
	push	ax	;@67B57
	push	word ptr [bp-0Ch]	;@67B58
	push	word ptr [bp-0Ah]	;@67B5B
	call	far ptr PM_0C2EA_498	;@67B5E
	mov	es, word ptr ds:[83A2h]	;@67B63
	cmp	word ptr es:[si], 24h	;@67B67
	jne	@@6	;@67B6B
	mov	ax, 5327h	;@67B6D
	jmp	short @@7	;@67B70
@@6:	mov	ax, 532Dh	;@67B72
@@7:	push	ax	;@67B75
	mov	ax, 1055h	;@67B76
	push	ax	;@67B79
	push	cs	;@67B7A
	call	EMIT_HELPER_CALL_O148	;@67B7B
	mov	ax, 0C2h	;@67B7E
	push	ax	;@67B81
	xor	ax, ax	;@67B82
	xor	dx, dx	;@67B84
	push	ax	;@67B86
	push	dx	;@67B87
	call	far ptr PM_0C2E0_498	;@67B88
	mov	word ptr [bp-4], ax	;@67B8D
	mov	ax, 0C3h	;@67B90
	push	ax	;@67B93
	xor	ax, ax	;@67B94
	xor	dx, dx	;@67B96
	push	ax	;@67B98
	push	dx	;@67B99
	call	far ptr PM_0C2E0_498	;@67B9A
	mov	word ptr [bp-2], ax	;@67B9F
@@8:	mov	dx, word ptr [bp-2]	;@67BA2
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
	call	GENERATE_EXPRESSION_O148	;@67BEA
	mov	word ptr [bp-6], dx	;@67BED
	mov	word ptr [bp-8], ax	;@67BF0
	mov	es, word ptr ds:[83A2h]	;@67BF3
	push	word ptr es:[si+0Ch]	;@67BF7
	mov	ax, 1	;@67BFB
	push	ax	;@67BFE
	push	cs	;@67BFF
	call	GENERATE_EXPRESSION_O148	;@67C00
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
	call	far ptr PM_005D6	;@67C22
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
	call	far ptr PM_0C2EA_498	;@67C44
	mov	word ptr [bp-4], ax	;@67C49
	mov	word ptr [bp-2], 0	;@67C4C
	push	si	;@67C51
	call	far ptr PM_0C6E5_580	;@67C52
	push	ax	;@67C57
	mov	al, 2	;@67C58
	push	ax	;@67C5A
	push	word ptr [bp-8]	;@67C5B
	push	word ptr [bp-0Ch]	;@67C5E
	call	far ptr PM_0C2EA_498	;@67C61
	jmp	@@8	;@67C66
	mov	ax, 98h	;@67C69
	push	ax	;@67C6C
	mov	al, 0	;@67C6D
	push	ax	;@67C6F
	push	word ptr [bp-8]	;@67C70
	xor	ax, ax	;@67C73
	push	ax	;@67C75
	call	far ptr PM_0C2EA_498	;@67C76
	mov	word ptr [bp-4], ax	;@67C7B
	mov	ax, 99h	;@67C7E
	push	ax	;@67C81
	mov	al, 0	;@67C82
	push	ax	;@67C84
	push	word ptr [bp-6]	;@67C85
	xor	ax, ax	;@67C88
	push	ax	;@67C8A
	call	far ptr PM_0C2EA_498	;@67C8B
	mov	word ptr [bp-2], ax	;@67C90
	mov	ax, 1Dh	;@67C93
	push	ax	;@67C96
	mov	al, 12h	;@67C97
	push	ax	;@67C99
	push	word ptr [bp-8]	;@67C9A
	push	word ptr [bp-0Ch]	;@67C9D
	call	far ptr PM_0C2EA_498	;@67CA0
	mov	ax, 24h	;@67CA5
	push	ax	;@67CA8
	mov	al, 22h	;@67CA9
	push	ax	;@67CAB
	push	word ptr [bp-6]	;@67CAC
	push	word ptr [bp-0Ah]	;@67CAF
	call	far ptr PM_0C2EA_498	;@67CB2
	jmp	@@8	;@67CB7
	mov	ax, word ptr [bp-6]	;@67CBA
	mov	word ptr [bp-2], ax	;@67CBD
	mov	ax, 98h	;@67CC0
	push	ax	;@67CC3
	mov	al, 0	;@67CC4
	push	ax	;@67CC6
	push	word ptr [bp-8]	;@67CC7
	xor	ax, ax	;@67CCA
	push	ax	;@67CCC
	call	far ptr PM_0C2EA_498	;@67CCD
	mov	word ptr [bp-4], ax	;@67CD2
	push	si	;@67CD5
	call	far ptr PM_0C6E5_580	;@67CD6
	push	ax	;@67CDB
	mov	al, 2	;@67CDC
	push	ax	;@67CDE
	push	word ptr [bp-8]	;@67CDF
	push	word ptr [bp-0Ch]	;@67CE2
	call	far ptr PM_0C2EA_498	;@67CE5
	jmp	@@8	;@67CEA
	cmp	byte ptr ds:[1732h], 0	;@67CED
	jne	@@2	;@67CF2
	jmp	@@5	;@67CF4
@@2:	mov	ax, 99h	;@67CF7
	push	ax	;@67CFA
	mov	al, 0	;@67CFB
	push	ax	;@67CFD
	push	word ptr [bp-8]	;@67CFE
	xor	ax, ax	;@67D01
	push	ax	;@67D03
	call	far ptr PM_0C2EA_498	;@67D04
	mov	word ptr [bp-4], ax	;@67D09
	mov	ax, 99h	;@67D0C
	push	ax	;@67D0F
	mov	al, 0	;@67D10
	push	ax	;@67D12
	push	word ptr [bp-6]	;@67D13
	xor	ax, ax	;@67D16
	push	ax	;@67D18
	call	far ptr PM_0C2EA_498	;@67D19
	mov	word ptr [bp-2], ax	;@67D1E
	mov	ax, 0Ah	;@67D21
	push	ax	;@67D24
	xor	ax, ax	;@67D25
	xor	dx, dx	;@67D27
	push	ax	;@67D29
	push	dx	;@67D2A
	call	far ptr PM_0C2E0_498	;@67D2B
	mov	word ptr [bp-10h], ax	;@67D30
	mov	ax, 0Dh	;@67D33
	push	ax	;@67D36
	mov	ax, 531Dh	;@67D37
	push	ax	;@67D3A
	mov	ax, 1	;@67D3B
	push	ax	;@67D3E
	call	dword ptr ds:[8368h]	;@67D3F
	push	ax	;@67D43
	xor	ax, ax	;@67D44
	push	ax	;@67D46
	mov	al, 10h	;@67D47
	push	ax	;@67D49
	call	far ptr PM_0C2F4_498	;@67D4A
	mov	word ptr [bp-0Eh], ax	;@67D4F
	mov	es, word ptr ds:[83A2h]	;@67D52
	cmp	word ptr es:[si], 23h	;@67D56
	jne	@@3	;@67D5A
	mov	ax, 1Dh	;@67D5C
	jmp	short @@4	;@67D5F
@@3:	mov	ax, 26h	;@67D61
@@4:	push	ax	;@67D64
	mov	al, 12h	;@67D65
	push	ax	;@67D67
	push	word ptr [bp-8]	;@67D68
	push	word ptr [bp-0Ch]	;@67D6B
	call	far ptr PM_0C2EA_498	;@67D6E
	mov	ax, 24h	;@67D73
	push	ax	;@67D76
	mov	al, 20h	;@67D77
	push	ax	;@67D79
	push	word ptr [bp-10h]	;@67D7A
	push	word ptr [bp-0Ah]	;@67D7D
	call	far ptr PM_0C2EA_498	;@67D80
	mov	di, ax	;@67D85
	mov	ax, 45h	;@67D87
	push	ax	;@67D8A
	mov	al, 0	;@67D8B
	push	ax	;@67D8D
	push	di	;@67D8E
	push	word ptr [bp-0Eh]	;@67D8F
	call	far ptr PM_0C2EA_498	;@67D92
	mov	di, ax	;@67D97
	mov	ax, 1Fh	;@67D99
	push	ax	;@67D9C
	mov	al, 2	;@67D9D
	push	ax	;@67D9F
	push	word ptr [bp-6]	;@67DA0
	push	di	;@67DA3
	call	far ptr PM_0C2EA_498	;@67DA4
	jmp	@@8	;@67DA9
@@5:	mov	es, word ptr ds:[83A2h]	;@67DAC
	push	word ptr es:[si+0Ah]	;@67DB0
	mov	al, 0Fh	;@67DB4
	push	ax	;@67DB6
	call	GENERATE_ADDRESS_OF	;@67DB7
	mov	word ptr [bp-6], dx	;@67DBA
	mov	word ptr [bp-8], ax	;@67DBD
	mov	ax, 6	;@67DC0
	push	ax	;@67DC3
	xor	ax, ax	;@67DC4
	mov	dx, 40h	;@67DC6
	push	ax	;@67DC9
	push	dx	;@67DCA
	call	far ptr PM_0C2E0_498	;@67DCB
	mov	ax, 0BEh	;@67DD0
	push	ax	;@67DD3
	mov	al, 0	;@67DD4
	push	ax	;@67DD6
	push	word ptr [bp-8]	;@67DD7
	push	word ptr [bp-6]	;@67DDA
	call	far ptr PM_0C2EA_498	;@67DDD
	mov	ax, 0B5h	;@67DE2
	push	ax	;@67DE5
	mov	al, 0	;@67DE6
	push	ax	;@67DE8
	push	word ptr [bp-0Ch]	;@67DE9
	push	word ptr [bp-0Ah]	;@67DEC
	call	far ptr PM_0C2EA_498	;@67DEF
	mov	es, word ptr ds:[83A2h]	;@67DF4
	cmp	word ptr es:[si], 24h	;@67DF8
	jne	@@6	;@67DFC
	mov	ax, 5327h	;@67DFE
	jmp	short @@7	;@67E01
@@6:	mov	ax, 532Dh	;@67E03
@@7:	push	ax	;@67E06
	mov	ax, 1055h	;@67E07
	push	ax	;@67E0A
	push	cs	;@67E0B
	call	EMIT_HELPER_CALL_O148	;@67E0C
	mov	ax, 0C2h	;@67E0F
	push	ax	;@67E12
	xor	ax, ax	;@67E13
	xor	dx, dx	;@67E15
	push	ax	;@67E17
	push	dx	;@67E18
	call	far ptr PM_0C2E0_498	;@67E19
	mov	word ptr [bp-4], ax	;@67E1E
	mov	ax, 0C3h	;@67E21
	push	ax	;@67E24
	xor	ax, ax	;@67E25
	xor	dx, dx	;@67E27
	push	ax	;@67E29
	push	dx	;@67E2A
	call	far ptr PM_0C2E0_498	;@67E2B
	mov	word ptr [bp-2], ax	;@67E30
@@8:	mov	dx, word ptr [bp-2]	;@67E33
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
	call	GENERATE_EXPRESSION_O148	;@67E81
	jmp	@@10	;@67E84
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
	call	far ptr PM_0C2F4_498	;@67EA8
	jmp	short @@3	;@67EAD
@@2:	mov	ax, 8	;@67EAF
	push	ax	;@67EB2
	mov	al, 0	;@67EB3
	push	ax	;@67EB5
	mov	ax, 0Fh	;@67EB6
	push	ax	;@67EB9
	xor	ax, ax	;@67EBA
	push	ax	;@67EBC
	call	far ptr PM_0C2EA_498	;@67EBD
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
	call	far ptr PM_0C2E0_498	;@67ED8
	mov	word ptr [bp-6], ax	;@67EDD
	mov	word ptr [bp-4], di	;@67EE0
	jmp	short @@9	;@67EE3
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
	call	far ptr PM_0C2F4_498	;@67F0C
	mov	word ptr [bp-2], ax	;@67F11
@@7:	mov	al, byte ptr [bp+4]	;@67F14
	mov	ah, 0	;@67F17
	sub	ax, 0Dh	;@67F19
	mov	bx, ax	;@67F1C
	cmp	bx, 3	;@67F1E
	ja	@@9	;@67F21
	shl	bx, 1	;@67F23
	jmp	word ptr cs:[bx+2004h]	;@67F25
	mov	word ptr [bp-6], di	;@67F2A
	jmp	short @@8	;@67F2D
	mov	ax, word ptr [bp-2]	;@67F2F
	mov	word ptr [bp-6], ax	;@67F32
	mov	word ptr [bp-4], di	;@67F35
	jmp	short @@9	;@67F38
	mov	ax, word ptr [bp-2]	;@67F3A
	mov	word ptr [bp-6], ax	;@67F3D
@@8:	mov	word ptr [bp-4], 0	;@67F40
@@9:	mov	dx, word ptr [bp-4]	;@67F45
	mov	ax, word ptr [bp-6]	;@67F48
@@10:	pop	di	;@67F4B
	pop	si	;@67F4C
	mov	sp, bp	;@67F4D
	pop	bp	;@67F4F
	dec	bp	;@67F50
	ret	4	;@67F51
	db	0EAh, 1Fh, 0DAh, 1Fh, 0DFh, 1Fh, 0DFh, 1Fh	;@67F54
DEFAULT_SEGMENT_NODE_O148:	push	bp	;@67F5C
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
	call	far ptr PM_0C2EA_498	;@67FA2
	jmp	short @@5	;@67FA7
@@2:	mov	ax, 8	;@67FA9
	push	ax	;@67FAC
	mov	al, 0	;@67FAD
	push	ax	;@67FAF
	mov	ax, 0Fh	;@67FB0
	push	ax	;@67FB3
	xor	ax, ax	;@67FB4
	push	ax	;@67FB6
	call	far ptr PM_0C2EA_498	;@67FB7
	jmp	short @@5	;@67FBC
@@3:	mov	ax, 8	;@67FBE
	push	ax	;@67FC1
	mov	al, 0	;@67FC2
	push	ax	;@67FC4
	mov	ax, 0Ch	;@67FC5
	push	ax	;@67FC8
	xor	ax, ax	;@67FC9
	push	ax	;@67FCB
	call	far ptr PM_0C2EA_498	;@67FCC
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
	call	DEFAULT_SEGMENT_NODE_O148	;@6800B
	mov	word ptr [bp+6], ax	;@6800E
@@2:	push	si	;@68011
	call	far ptr PM_0C6E5_580	;@68012
	push	ax	;@68017
	mov	al, 0	;@68018
	push	ax	;@6801A
	push	word ptr [bp+4]	;@6801B
	push	word ptr [bp+6]	;@6801E
	call	far ptr PM_0C2EA_498	;@68021
	mov	word ptr [bp-4], ax	;@68026
	jmp	@@6	;@68029
	cmp	word ptr [bp+6], 0	;@6802C
	jne	@@3	;@68030
	push	si	;@68032
	push	cs	;@68033
	call	DEFAULT_SEGMENT_NODE_O148	;@68034
	mov	word ptr [bp+6], ax	;@68037
@@3:	mov	ax, 1Bh	;@6803A
	push	ax	;@6803D
	mov	al, 0	;@6803E
	push	ax	;@68040
	push	word ptr [bp+4]	;@68041
	push	word ptr [bp+6]	;@68044
	call	far ptr PM_0C2EA_498	;@68047
	mov	word ptr [bp-2], ax	;@6804C
	mov	ax, 16h	;@6804F
	push	ax	;@68052
	mov	al, 0	;@68053
	push	ax	;@68055
	push	word ptr [bp+4]	;@68056
	push	word ptr [bp+6]	;@68059
	call	far ptr PM_0C2EA_498	;@6805C
	mov	word ptr [bp-4], ax	;@68061
	jmp	short @@6	;@68064
	mov	es, word ptr ds:[83A2h]	;@68066
	mov	si, word ptr es:[si+0Ah]	;@6806A
	cmp	word ptr es:[si+2], 0Dh	;@6806E
	jne	@@4	;@68073
	mov	ax, word ptr [bp+4]	;@68075
	mov	word ptr [bp-4], ax	;@68078
	mov	ax, 8	;@6807B
	push	ax	;@6807E
	mov	al, 0	;@6807F
	push	ax	;@68081
	push	word ptr es:[si+8]	;@68082
	call	dword ptr ds:[8320h]	;@68086
	push	ax	;@6808A
	push	cs	;@6808B
	call	SEGMENT_REGISTER_CODE_O148	;@6808C
	cbw	;@6808F
	push	ax	;@68090
	xor	ax, ax	;@68091
	push	ax	;@68093
	call	far ptr PM_0C2EA_498	;@68094
	mov	word ptr [bp-2], ax	;@68099
	jmp	short @@6	;@6809C
@@4:	mov	es, word ptr ds:[83A2h]	;@6809E
	cmp	word ptr es:[si+2], 0Eh	;@680A2
	jne	@@5	;@680A7
	mov	ax, word ptr [bp+4]	;@680A9
	mov	word ptr [bp-2], ax	;@680AC
	mov	ax, 0Ah	;@680AF
	push	ax	;@680B2
	xor	ax, ax	;@680B3
	xor	dx, dx	;@680B5
	push	ax	;@680B7
	push	dx	;@680B8
	call	far ptr PM_0C2E0_498	;@680B9
	mov	word ptr [bp-4], ax	;@680BE
	jmp	short @@6	;@680C1
@@5:	mov	ax, word ptr [bp+6]	;@680C3
	mov	dx, word ptr [bp+4]	;@680C6
	mov	word ptr [bp-2], ax	;@680C9
	mov	word ptr [bp-4], dx	;@680CC
@@6:	mov	dx, word ptr [bp-2]	;@680CF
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
	call	GENERATE_EXPRESSION_O148	;@68135
	mov	word ptr [bp-0Ah], dx	;@68138
	mov	word ptr [bp-0Ch], ax	;@6813B
	mov	es, word ptr ds:[83A2h]	;@6813E
	push	word ptr es:[si+0Ah]	;@68142
	mov	ax, 1	;@68146
	push	ax	;@68149
	push	cs	;@6814A
	call	GENERATE_EXPRESSION_O148	;@6814B
	mov	word ptr [bp-6], dx	;@6814E
	mov	word ptr [bp-8], ax	;@68151
	push	si	;@68154
	call	far ptr PM_0C6E5_580	;@68155
	push	ax	;@6815A
	mov	al, 2	;@6815B
	push	ax	;@6815D
	push	word ptr [bp-8]	;@6815E
	push	word ptr [bp-0Ch]	;@68161
	call	far ptr PM_0C2EA_498	;@68164
	mov	ax, 98h	;@68169
	push	ax	;@6816C
	mov	al, 0	;@6816D
	push	ax	;@6816F
	push	word ptr [bp-6]	;@68170
	xor	ax, ax	;@68173
	push	ax	;@68175
	call	far ptr PM_0C2EA_498	;@68176
	mov	word ptr [bp-2], ax	;@6817B
	mov	ax, 99h	;@6817E
	push	ax	;@68181
	mov	al, 0	;@68182
	push	ax	;@68184
	push	word ptr [bp-8]	;@68185
	xor	ax, ax	;@68188
	push	ax	;@6818A
	call	far ptr PM_0C2EA_498	;@6818B
	mov	word ptr [bp-4], ax	;@68190
@@3:	mov	dx, word ptr [bp-2]	;@68193
	mov	ax, word ptr [bp-4]	;@68196
	pop	si	;@68199
	mov	sp, bp	;@6819A
	pop	bp	;@6819C
	dec	bp	;@6819D
	ret	2	;@6819E
O148	ends

G681A1	segment byte public 'CODE'
	db	0EDh, 3, 0BEh, 3, 96h, 3, 49h, 3, 39h, 3, 0B4h, 2, 0F2h, 1, 2	;@681A1
	db	1, 0C4h, 0, 18h, 0, 0F6h, 7, 0E3h, 7, 0DBh, 7, 2Ah, 7, 15h, 7
	db	2, 7, 0DDh, 6, 0CAh, 6, 0AEh, 6, 9Ah, 6, 88h, 6, 70h, 6, 4Dh, 6
	db	0E4h, 4, 0BCh, 4, 98h, 4, 86h, 4, 77h, 4, 61h, 4, 4Fh, 4, 27h
	db	4, 15h, 4, 99h, 0Bh, 84h, 0Bh, 5Bh, 0Bh, 0F0h, 0Ah, 0B5h, 0Ah
	db	89h, 0Ah, 3Dh, 0Ah, 0CDh, 9, 0C7h, 9, 8Ah, 9, 6Fh, 9, 57h, 9, 48h
	db	9, 43h, 9, 3Ah, 9, 0Fh, 9, 0F4h, 8, 0C5h, 8, 0C0h, 8, 0B7h, 8
	db	0B1h, 8, 0A2h, 8, 77h, 8, 5Ch, 8, 2Dh, 8, 28h, 8, 1Ch, 8, 0ADh
	db	0Fh, 8, 0Fh, 0FDh, 0Eh, 0E1h, 0Eh, 0C9h, 0Eh, 0C4h, 0Eh, 0A2h
	db	0Eh, 81h, 0Eh, 49h, 0Eh, 18h, 0Eh, 3, 0Eh, 37h, 0Dh, 0EBh, 0Ch
	db	82h, 0Ch, 7Ch, 0Ch, 4Dh, 0Ch, 38h, 0Ch, 10h, 0Ch, 0FAh, 13h, 0F2h
	db	13h, 0E2h, 13h, 0B5h, 13h, 99h, 13h, 0BDh, 11h, 0E8h, 10h, 0D6h
	db	10h, 97h, 10h, 46h, 10h, 2Ah, 10h, 0FEh, 17h, 0F0h, 17h, 11h, 17h
	db	0F4h, 16h, 0EEh, 16h, 0D5h, 16h, 0C3h, 16h, 0A0h, 16h, 8Eh, 16h
	db	6Dh, 16h, 2Eh, 16h, 10h, 16h, 0Ah, 16h, 0ECh, 15h, 94h, 15h, 84h
	db	15h, 59h, 15h, 54h, 15h, 3Ch, 15h, 23h, 15h, 10h, 15h, 0F6h, 14h
	db	0E3h, 14h, 0CFh, 14h, 0ABh, 14h, 5Ah, 14h, 55h, 14h, 3Bh, 14h
	db	28h, 14h, 13h, 14h, 0EDh, 1Bh, 0C6h, 1Bh, 0B4h, 1Bh, 0A2h, 1Bh
	db	90h, 1Bh, 6Ch, 1Bh, 4Dh, 1Bh, 3Bh, 1Bh, 26h, 1Bh, 7, 1Bh, 0F8h
	db	1Ah, 0EFh, 1Ah, 0D4h, 1Ah, 0C2h, 1Ah, 0ADh, 1Ah, 98h, 1Ah, 83h
	db	1Ah, 74h, 1Ah, 6Bh, 1Ah, 44h, 1Ah, 0B3h, 19h, 63h, 19h, 54h, 19h
	db	4Eh, 19h, 3Ah, 19h, 20h, 19h, 1Ah, 19h, 6, 19h, 0B9h, 18h, 0B3h
	db	18h, 27h, 18h, 0BFh, 1Fh, 8Bh, 1Fh, 70h, 1Fh, 5Bh, 1Fh, 0DEh, 1Eh
	db	0CCh, 1Eh, 0A2h, 1Eh, 90h, 1Eh, 7Eh, 1Eh, 57h, 1Eh, 45h, 1Eh, 33h
	db	1Eh, 21h, 1Eh, 0FDh, 1Dh, 0DEh, 1Dh, 0CCh, 1Dh, 0B7h, 1Dh, 98h
	db	1Dh, 89h, 1Dh, 80h, 1Dh, 65h, 1Dh, 53h, 1Dh, 3Eh, 1Dh, 29h, 1Dh
	db	14h, 1Dh, 5, 1Dh, 0F7h, 1Ch, 0D5h, 1Ch, 4Dh, 1Ch, 3Bh, 1Ch, 11h
	db	1Ch, 0FFh, 1Bh, '>")"', 17h, 22h, 8, '"l!G!', 0Fh, 21h, 0FAh, 20h
	db	0D4h, 20h, 0C5h, 20h, 7Fh, ' j U ', 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G681A1	ends

O149	segment para public 'CODE'
	assume	cs:O149
BYTE_POOL_LENGTH_O149:	push	bp	;@68340
	mov	bp, sp	;@68341
	mov	ax, word ptr ds:[88D0h]	;@68343
	pop	bp	;@68346
	retf	;@68347
EMIT_VALUE_O149:	push	bp	;@68348
	mov	bp, sp	;@68349
	push	si	;@6834B
	push	ds	;@6834C
	mov	ax, 88CCh	;@6834D
	push	ax	;@68350
	mov	ax, 1	;@68351
	push	ax	;@68354
	call	far ptr PM_0BF8F	;@68355
	mov	si, ax	;@6835A
	mov	es, word ptr ds:[88CCh]	;@6835C
	mov	al, byte ptr [bp+6]	;@68360
	mov	byte ptr es:[si], al	;@68363
	pop	si	;@68366
	pop	bp	;@68367
	retf	2	;@68368
MERGE_DUPLICATE_BYTES_O149:	push	bp	;@6836B
	mov	bp, sp	;@6836C
	sub	sp, 6	;@6836E
	push	si	;@68371
	push	di	;@68372
	mov	ax, word ptr ds:[88D0h]	;@68373
	sub	ax, word ptr [bp+6]	;@68376
	mov	word ptr [bp-2], ax	;@68379
	mov	ax, word ptr [bp+6]	;@6837C
	cmp	ax, word ptr [bp-2]	;@6837F
	jb	@@1	;@68382
	cmp	word ptr [bp-2], 0	;@68384
	jne	@@2	;@68388
@@1:	jmp	@@6	;@6838A
@@2:	dec	word ptr [bp-2]	;@6838D
	mov	ax, word ptr [bp+6]	;@68390
	sub	ax, word ptr [bp-2]	;@68393
	mov	word ptr [bp-4], ax	;@68396
	push	ds	;@68399
	cld	;@6839A
	mov	es, word ptr ds:[88CCh]	;@6839B
	xor	di, di	;@6839F
	mov	si, word ptr [bp+6]	;@683A1
	mov	ds, word ptr ds:[88CCh]	;@683A4
	mov	cx, word ptr [bp-4]	;@683A8
	lodsb	;@683AB
@@3:	repne scasb	;@683AC
	jne	@@5	;@683AE
	mov	dx, cx	;@683B0
	mov	cx, word ptr [bp-2]	;@683B2
	jcxz	@@4	;@683B5
	mov	bx, di	;@683B7
	push	si	;@683B9
	repe cmpsb	;@683BA
	pop	si	;@683BC
	mov	di, bx	;@683BD
	mov	cx, dx	;@683BF
	jne	@@3	;@683C1
@@4:	dec	di	;@683C3
	mov	word ptr [bp-6], di	;@683C4
	pop	ds	;@683C7
	mov	word ptr ds:[88D2h], 0	;@683C8
	mov	ax, word ptr [bp+6]	;@683CE
	mov	word ptr ds:[88D0h], ax	;@683D1
	mov	ax, word ptr [bp-6]	;@683D4
	jmp	short @@7	;@683D7
@@5:	pop	ds	;@683D9
@@6:	mov	ax, word ptr [bp+6]	;@683DA
@@7:	pop	di	;@683DD
	pop	si	;@683DE
	mov	sp, bp	;@683DF
	pop	bp	;@683E1
	retf	2	;@683E2
O149	ends

G683E5	segment byte public 'CODE'
	db	18h, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	;@683E5
	db	0, 0, 0, 0, 0, 0
G683E5	ends

O151	segment para public 'CODE'
	assume	cs:O151
GENERATE_FUNCTION_CODE_O151:	push	bp	;@68400
	mov	bp, sp	;@68401
	dec	sp	;@68403
	dec	sp	;@68404
	push	si	;@68405
	nop	;@68406
	push	cs	;@68407
	call	BACKEND_NOOP_HOOK_O151	;@68408
	cmp	byte ptr ds:[1723h], 0	;@6840B
	je	@@1	;@68410
	call	far ptr PM_0C5FF	;@68412
	call	far ptr PM_0C604	;@68417
@@1:	call	far ptr PM_MAKE_INITIALIZED_TEMP	;@6841C
	nop	;@68421
	push	cs	;@68422
	call	LOWER_SWITCHES_O151	;@68423
	cmp	byte ptr ds:[1723h], 0	;@68426
	je	@@2	;@6842B
	call	far ptr PM_0C40A	;@6842D
@@2:	call	far ptr PM_0C400	;@68432
	cmp	byte ptr ds:[1727h], 0	;@68437
	je	@@3	;@6843C
	call	far ptr PM_0C40F	;@6843E
	mov	word ptr [bp-2], ax	;@68443
	call	far ptr PM_0C440	;@68446
	push	word ptr [bp-2]	;@6844B
	call	far ptr PM_0C414	;@6844E
@@3:	call	far ptr PM_0C428	;@68453
	mov	ax, 1	;@68458
	push	ax	;@6845B
	call	far ptr PM_0C44F	;@6845C
	cmp	byte ptr ds:[1727h], 0	;@68461
	je	@@4	;@68466
	call	far ptr PM_0C440	;@68468
@@4:	call	far ptr PM_0C49F	;@6846D
	cmp	byte ptr ds:[1723h], 0	;@68472
	je	@@5	;@68477
	call	far ptr PM_FORMAT_SPECIAL_MEMBER	;@68479
	call	far ptr PM_FORMAT_SPECIAL_MEMBER_568	;@6847E
@@5:	cmp	word ptr ds:[8908h], 0	;@68483
	je	@@10	;@68488
	xor	si, si	;@6848A
	cmp	byte ptr ds:[1796h], 1	;@6848C
	je	@@6	;@68491
	cmp	byte ptr ds:[1796h], 2	;@68493
	je	@@6	;@68498
	cmp	byte ptr ds:[1796h], 4	;@6849A
	jne	@@7	;@6849F
@@6:	test	word ptr ds:[890Fh], 1	;@684A1
	je	@@9	;@684A7
	mov	si, 0FFFEh	;@684A9
	jmp	short @@9	;@684AC
@@7:	cmp	byte ptr ds:[1796h], 3	;@684AE
	je	@@8	;@684B3
	cmp	byte ptr ds:[1796h], 5	;@684B5
	jne	@@9	;@684BA
@@8:	test	word ptr ds:[890Fh], 80h	;@684BC
	je	@@9	;@684C2
	mov	si, 0FFFEh	;@684C4
@@9:	push	word ptr ds:[8908h]	;@684C7
	push	si	;@684CB
	xor	ax, ax	;@684CC
	push	ax	;@684CE
	call	far ptr PM_0C49F_4F8	;@684CF
	push	word ptr ds:[8908h]	;@684D4
	mov	ax, word ptr ds:[8902h]	;@684D8
	neg	ax	;@684DB
	push	ax	;@684DD
	mov	ax, 1	;@684DE
	push	ax	;@684E1
	call	far ptr PM_0C49F_4F8	;@684E2
	add	word ptr ds:[8902h], si	;@684E7
	call	far ptr PM_0C4A9	;@684EB
@@10:	call	far ptr PM_0C490	;@684F0
	call	far ptr PM_STREAM_GET_TOKEN	;@684F5
	push	word ptr [bp+8]	;@684FA
	push	word ptr [bp+6]	;@684FD
	call	far ptr PM_0C495	;@68500
	call	far ptr PM_MAKE_MEMBER_POINTER_4C0	;@68505
	call	far ptr PM_0C3F7	;@6850A
	call	far ptr PM_0C445	;@6850F
	call	far ptr PM_0C4A4	;@68514
	pop	si	;@68519
	mov	sp, bp	;@6851A
	pop	bp	;@6851C
	retf	4	;@6851D
BACKEND_NOOP_HOOK_O151:	push	bp	;@68520
	mov	bp, sp	;@68521
	pop	bp	;@68523
	retf	;@68524
LOWER_SWITCHES_O151:	push	bp	;@68525
	mov	bp, sp	;@68526
	push	si	;@68528
	push	di	;@68529
	mov	word ptr ds:[8D36h], 0	;@6852A
	mov	si, word ptr ds:[88FCh]	;@68530
	jmp	short @@3	;@68534
@@1:	mov	es, word ptr ds:[8870h]	;@68536
	mov	di, word ptr es:[si+0Ch]	;@6853A
	cmp	word ptr es:[si], 4	;@6853E
	jne	@@2	;@68542
	push	si	;@68544
	call	far ptr PM_MAKE_INITIALIZED_TEMP_4C0	;@68545
@@2:	mov	si, di	;@6854A
@@3:	or	si, si	;@6854C
	jne	@@1	;@6854E
	pop	di	;@68550
	pop	si	;@68551
	pop	bp	;@68552
	retf	;@68553
O151	ends

G68554	segment byte public 'CODE'
	db	17h, 1, 12h, 1, 0Dh, 1, 8, 1, 3, 1, 0F8h, 0, 0F3h, 0, 0EEh, 0	;@68554
	db	0E5h, 0, 0D2h, 0, 81h, 0, 7Ch, 0, 70h, 0, 6Bh, 0, 5Fh, 0, 56h
	db	0, 51h, 0, 49h, 0, 41h, 0, 35h, 0, 30h, 0, 1Fh, 0, 1Ah, 0, 15h
	db	0, 48h, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G68554	ends
	end
