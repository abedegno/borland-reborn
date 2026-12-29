; EXTDICT.ASM: a library's extended dictionary: which modules need which, so that the library is not searched symbol by symbol.
; Not in the IDE.
	include	LINKER.INC

CODE_BEGIN
; COMMON_SEGDEFS: the segment definitions that the extended dictionary gives with one byte, C0h to C7h: the index of the
; name (E0h and E1h: the module's name with _TEXT or _DATA), the index of the class, the ACBP.
COMMON_SEGDEFS	label	byte
	db	1, 5, 28h, 2, 6, 48h, 3, 7, 48h, 0, 0, 0, 0E0h
	db	5, 28h, 0E1h, 6, 48h, 0, 0, 0, 0, 0, 0
; DEFAULT_SEGMENT_NAMES: the names `_TEXT` and `_DATA`.
DEFAULT_SEGMENT_NAMES	dw	NAME_TEXT, NAME_DATA	;@04458
; NAME_TEXT: the name `_TEXT` (5 characters, no count).
NAME_TEXT	db	'_TEXT'	;@0445C
; NAME_DATA: the name `_DATA`.
NAME_DATA	db	'_DATA'	;@04461
; FIND_EXTENDED_DICTIONARY: (LIBRARY_HEADER, unless NO_EXT_DICTIONARY) find, read and take in the
; library's extended dictionary: it lies from the end of the dictionary (at CX:DX, block count at SI)
; to the end of the file; the dictionary and it are read together into EXT_DICT_BUFFER, the 2BADh
; signature checked, READ_EXTENDED_DICTIONARY called and FL_FLAGS set to 1 (carry clear). Carry when
; there is none worth reading; after a failed seek or allocation it also seeks back to
; LIBRARY_SAVED_POS and sets NO_EXT_DICTIONARY, and after a failed read or a bad signature it first
; frees the buffer (RELEASE_BUFFER).
FIND_EXTENDED_DICTIONARY:	mov	word ptr ds:[DICTIONARY_POS], dx	;@04466
	mov	word ptr ds:[DICTIONARY_POS+2], cx	;@0446A
	lodsw	;@0446E
	cmp	ax, 80h	;@0446F
	jae	@@2	;@04472
	shl	ax, 1	;@04474
	xchg	al, ah	;@04476
	mov	word ptr ds:[DICTIONARY_SIZE], ax	;@04478
	mov	word ptr ds:[EXT_DICT_OFFSET], ax	;@0447B
	add	dx, ax	;@0447E
	adc	cx, 0	;@04480
	mov	ax, word ptr ds:[LIBRARY_FILE_SIZE]	;@04483
	mov	bx, word ptr ds:[LIBRARY_FILE_SIZE+2]	;@04486
	or	bx, bx	;@0448A
	jne	@@1	;@0448C
	cmp	ax, INPUT_BUFFER_SIZE	;@0448E
	jb	@@2	;@04491
@@1:	sub	ax, dx	;@04493
	sbb	bx, cx	;@04495
	jne	@@2	;@04497
	and	ax, ax	;@04499
	je	@@2	;@0449B
	mov	word ptr ds:[EXT_DICT_SIZE], ax	;@0449D
	add	ax, word ptr ds:[DICTIONARY_SIZE]	;@044A0
	mov	word ptr ds:[EXT_DICT_READ_SIZE], ax	;@044A4
	jae	@@4	;@044A7
@@2:	stc	;@044A9
	ret	;@044AA
@@3:	mov	dx, word ptr ds:[LIBRARY_SAVED_POS]	;@044AB
	mov	cx, word ptr ds:[LIBRARY_SAVED_POS+2]	;@044AF
	mov	ax, 4200h	;@044B3
	mov	bx, word ptr ds:[INPUT_FILE_HANDLE]	;@044B6
	call	DOS_CALL	;@044BA
	mov	byte ptr ds:[NO_EXT_DICTIONARY], 1	;@044BD
	jmp	@@2	;@044C2
@@4:	mov	ax, word ptr ds:[INPUT_BUFFER_END]	;@044C4
	sub	ax, INPUT_BUFFER	;@044C7
	sub	dx, dx	;@044CA
	mov	word ptr ds:[LIBRARY_SAVED_POS], ax	;@044CC
	mov	word ptr ds:[LIBRARY_SAVED_POS+2], dx	;@044CF
	mov	ax, 4200h	;@044D3
	mov	bx, word ptr ds:[INPUT_FILE_HANDLE]	;@044D6
	mov	dx, word ptr ds:[DICTIONARY_POS]	;@044DA
	mov	cx, word ptr ds:[DICTIONARY_POS+2]	;@044DE
	call	DOS_CALL	;@044E2
	jb	@@3	;@044E5
	push	ds	;@044E7
	mov	ax, EXT_DICT_BUFFER	;@044E8
	push	ax	;@044EB
	push	word ptr ds:[EXT_DICT_READ_SIZE]	;@044EC
	cmp	byte ptr ds:[EXT_DICT_ALLOCATED], 1	;@044F0
	je	@@5	;@044F5
	call	far ptr POOL_INIT	;@044F7
	jmp	short @@6	;@044FC
@@5:	call	far ptr RESIZE_POOL_BLOCK	;@044FE
@@6:	and	ax, ax	;@04503
	jne	@@3	;@04505
	mov	byte ptr ds:[EXT_DICT_ALLOCATED], 1	;@04507
	push	ds	;@0450C
	mov	ah, 3Fh	;@0450D
	mov	bx, word ptr ds:[INPUT_FILE_HANDLE]	;@0450F
	mov	cx, word ptr ds:[EXT_DICT_READ_SIZE]	;@04513
	xor	dx, dx	;@04517
	mov	ds, word ptr ds:[EXT_DICT_BUFFER]	;@04519
	call	DOS_CALL	;@0451D
	pop	ds	;@04520
	jb	@@7	;@04521
	cmp	ax, word ptr ds:[EXT_DICT_READ_SIZE]	;@04523
	jne	@@7	;@04527
	les	bx, dword ptr ds:[EXT_DICT_OFFSET]	;@04529
	cmp	word ptr es:[bx], 2BADh	;@0452D
	jne	@@7	;@04532
	call	READ_EXTENDED_DICTIONARY	;@04534
	jb	@@7	;@04537
	mov	di, word ptr ds:[CURRENT_LIBRARY_ENTRY]	;@04539
	mov	byte ptr [di+FL_FLAGS], 1	;@0453D
	ret	;@04541
@@7:	call	RELEASE_BUFFER	;@04542
	jmp	@@3	;@04545
; RELEASE_BUFFER: give back EXT_DICT_BUFFER when this module allocated it (EXT_DICT_ALLOCATED).
RELEASE_BUFFER:	cmp	byte ptr ds:[EXT_DICT_ALLOCATED], 1	;@04548
	jne	@@1	;@0454D
	push	ds	;@0454F
	mov	ax, EXT_DICT_BUFFER	;@04550
	push	ax	;@04553
	xor	ax, ax	;@04554
	push	ax	;@04556
	call	far ptr RESIZE_POOL_BLOCK	;@04557
@@1:	ret	;@0455C
; READ_PACKED_NUMBER: read a number of one to three bytes at SI (a set top bit means more
; bytes follow).
READ_PACKED_NUMBER:	lodsb	;@0455D
	cbw	;@0455E
	and	al, al	;@0455F
	js	@@1	;@04561
	ret	;@04563
@@1:	push	bx	;@04564
	mov	bl, al	;@04565
	lodsb	;@04567
	mov	bh, al	;@04568
	shl	bl, 1	;@0456A
	shr	bx, 1	;@0456C
	and	al, al	;@0456E
	jns	@@2	;@04570
	lodsb	;@04572
	and	bh, 3Fh	;@04573
	ror	al, 1	;@04576
	ror	al, 1	;@04578
	or	bh, al	;@0457A
@@2:	mov	ax, bx	;@0457C
	pop	bx	;@0457E
	ret	;@0457F
; READ_EXTENDED_DICTIONARY: take in the extended dictionary just read (signed 2BADh): for each library
; module it lists, make the MODULE_ENTRY and declare the module's segments, groups, publics and
; externals (its pass 1 information), so that the library can be resolved without reading the
; modules. Always returns carry clear.
READ_EXTENDED_DICTIONARY:	push	ds	;@04580
	pop	es	;@04581
	mov	di, MODULE_NAME	;@04582
	mov	cx, size MODULE_ENTRY	;@04585
	mov	al, 0	;@04588
	rep stosb	;@0458A
	lds	si, dword ptr ds:[EXT_DICT_OFFSET]	;@0458C
	push	word ptr [si+2]	;@04590
	add	si, 8	;@04593
	lodsw	;@04596
	mov	cx, ax	;@04597
	lodsw	;@04599
	mov	word ptr es:[XDICT_LNAME_TABLE], si	;@0459A
	mov	bx, si	;@0459F
	add	bx, ax	;@045A1
	push	bx	;@045A3
	jcxz	@@1	;@045A4
	mov	ah, 80h	;@045A6
	call	@@12	;@045A8
@@1:	pop	si	;@045AB
	lodsw	;@045AC
	mov	cx, ax	;@045AD
	lodsw	;@045AF
	mov	word ptr es:[XDICT_EXTERN_TABLE], si	;@045B0
	mov	bx, si	;@045B5
	add	bx, ax	;@045B7
	push	bx	;@045B9
	jcxz	@@2	;@045BA
	mov	ah, 0	;@045BC
	call	@@12	;@045BE
@@2:	pop	si	;@045C1
	pop	bp	;@045C2
@@3:	push	bp	;@045C3
	lodsw	;@045C4
	mov	cl, 40h	;@045C5
	call	@@14	;@045C7
	mov	word ptr es:[XDICT_MODULE_NAME], ax	;@045CA
	mov	di, MODULE_NAME	;@045CE
	mov	ax, bx	;@045D1
	stosw	;@045D3
	mov	ax, word ptr es:[SEGMENT_TABLE_END]	;@045D4
	stosw	;@045D8
	mov	ax, word ptr es:[EXTERN_TABLE_END]	;@045D9
	stosw	;@045DD
	mov	ax, word ptr es:[MODULE_GROUPS_END]	;@045DE
	stosw	;@045E2
	mov	ax, word ptr es:[DEBUG_SCOPE_TABLE_END]	;@045E3
	stosw	;@045E7
	mov	ax, 1	;@045E8
	stosw	;@045EB
	mov	ax, dx	;@045EC
	stosw	;@045EE
	lodsb	;@045EF
	cbw	;@045F0
	and	al, al	;@045F1
	jns	@@4	;@045F3
	sub	al, 80h	;@045F5
	mov	ah, al	;@045F7
	lodsb	;@045F9
@@4:	stosw	;@045FA
	xor	ax, ax	;@045FB
	stosb	;@045FD
	stosw	;@045FE
	dec	ax	;@045FF
	stosw	;@04600
	inc	ax	;@04601
	stosb	;@04602
	stosw	;@04603
	lodsw	;@04604
	push	ax	;@04605
	and	ax, 7	;@04606
	je	@@5	;@04609
	call	@@19	;@0460B
@@5:	pop	ax	;@0460E
	shr	al, 1	;@0460F
	shr	al, 1	;@04611
	shr	al, 1	;@04613
	push	ax	;@04615
	and	ax, 3	;@04616
	je	@@6	;@04619
	call	@@26	;@0461B
@@6:	pop	ax	;@0461E
	mov	al, ah	;@0461F
	push	ax	;@04621
	and	ax, 0Fh	;@04622
	je	@@7	;@04625
	call	@@40	;@04627
@@7:	pop	ax	;@0462A
	shr	ax, 1	;@0462B
	shr	ax, 1	;@0462D
	shr	ax, 1	;@0462F
	shr	ax, 1	;@04631
	and	ax, 7	;@04633
	je	@@8	;@04636
	call	@@33	;@04638
@@8:	push	si	;@0463B
	push	es	;@0463C
	pop	ds	;@0463D
ifdef	TC101
	mov	di, 18h	;~03BCE
	push	di	;~03BD1
	mov	di, MODULE_POOLS	;~03BD2
	call	ALLOC_FROM_POOL	;~03BD5
else
	push	bx	;@0463E
	mov	bx, word ptr ds:[MODULE_LIST_CURRENT_POOL]	;@0463F
	les	di, dword ptr [bx+PL_FREE]	;@04643
	add	di, 18h	;@04646
	cmp	di, word ptr [bx]	;@04649
	jbe	@@9	;@0464B
	call	POOL_ALLOC_CHAIN	;@0464D
	pop	bx	;@04650
endif
	jae	@@10	;@04651
	call	FAIL_POOL_FULL	;@04653
ifndef	TC101
@@9:	xchg	word ptr [bx+PL_FREE], di	;@04656
	pop	bx	;@04659
endif
@@10:	mov	si, MODULE_NAME	;@0465A
	mov	cx, 18h	;@0465D
	shr	cx, 1	;@04660
	rep movsw	;@04662
	rcl	cx, 1	;@04664
	rep movsb	;@04666
	push	ds	;@04668
	pop	es	;@04669
	mov	ds, word ptr ds:[EXT_DICT_BUFFER]	;@0466A
	pop	si	;@0466E
	pop	bp	;@0466F
	dec	bp	;@04670
	je	@@11	;@04671
	jmp	@@3	;@04673
@@11:	push	es	;@04676
	pop	ds	;@04677
	clc	;@04678
	ret	;@04679
@@12:	push	ds	;@0467A
	push	es	;@0467B
	pop	ds	;@0467C
	pop	es	;@0467D
	mov	di, si	;@0467E
	add	si, cx	;@04680
	add	si, cx	;@04682
@@13:	push	ax	;@04684
	push	cx	;@04685
	push	di	;@04686
	mov	word ptr ds:[HASH_NAME_SEGMENT], es	;@04687
	call	LOOKUP_COUNTED_NAME	;@0468B
	mov	es, word ptr ds:[EXT_DICT_BUFFER]	;@0468E
	pop	di	;@04692
	mov	ax, bx	;@04693
	stosw	;@04695
	pop	cx	;@04696
	pop	ax	;@04697
	loop	@@13	;@04698
	push	ds	;@0469A
	push	es	;@0469B
	pop	ds	;@0469C
	pop	es	;@0469D
	ret	;@0469E
@@14:	push	si	;@0469F
	push	ds	;@046A0
	push	es	;@046A1
	pop	ds	;@046A2
	pop	es	;@046A3
	mov	si, ax	;@046A4
	push	si	;@046A6
	mov	bl, byte ptr es:[si]	;@046A7
	and	bx, 3Fh	;@046AA
	push	word ptr es:[bx+si+1]	;@046AD
	cmp	byte ptr es:[bx+si], 21h	;@046B1
	jne	@@15	;@046B5
	dec	byte ptr es:[si]	;@046B7
@@15:	mov	ah, cl	;@046BA
	and	byte ptr es:[si], 3Fh	;@046BC
	mov	word ptr ds:[HASH_NAME_SEGMENT], es	;@046C0
	call	LOOKUP_COUNTED_NAME	;@046C4
	push	ds	;@046C7
	pop	es	;@046C8
	pop	dx	;@046C9
	pop	ax	;@046CA
	pop	si	;@046CB
	mov	ds, word ptr ds:[EXT_DICT_BUFFER]	;@046CC
	ret	;@046D0
@@16:	lodsb	;@046D1
	cbw	;@046D2
	cmp	al, 0E0h	;@046D3
	jae	@@17	;@046D5
	dec	si	;@046D7
	lodsb	;@046D8
	cbw	;@046D9
	and	al, al	;@046DA
	jns	@@17	;@046DC
	sub	al, 80h	;@046DE
	mov	ah, al	;@046E0
	lodsb	;@046E2
@@17:	and	ax, ax	;@046E3
	js	@@18	;@046E5
	mov	bx, ax	;@046E7
	shl	bx, 1	;@046E9
	add	bx, word ptr es:[XDICT_LNAME_TABLE]	;@046EB
	mov	bx, word ptr [bx]	;@046F0
	ret	;@046F2
@@18:	push	si	;@046F3
	push	di	;@046F4
	mov	bl, al	;@046F5
	mov	si, word ptr es:[XDICT_MODULE_NAME]	;@046F7
	lodsb	;@046FC
	and	ax, 3Fh	;@046FD
	mov	cx, ax	;@04700
ifdef	TC101
	mov	di, 173h	;~03C85
else
	mov	di, 273h	;@04702
endif
	rep movsb	;@04705
	and	bx, 7	;@04707
	shl	bx, 1	;@0470A
	mov	si, word ptr cs:DEFAULT_SEGMENT_NAMES[bx]	;@0470C
	push	cs	;@04711
	pop	ds	;@04712
	mov	cx, 5	;@04713
	rep movsb	;@04716
	push	es	;@04718
	pop	ds	;@04719
ifdef	TC101
	mov	si, 172h	;~03C9D
else
	mov	si, 272h	;@0471A
endif
	mov	ax, di	;@0471D
	sub	ax, si	;@0471F
	dec	ax	;@04721
	mov	byte ptr [si], al	;@04722
	mov	ah, 80h	;@04724
	call	GET_NAME_DS	;@04726
	push	ds	;@04729
	pop	es	;@0472A
	mov	ds, word ptr ds:[EXT_DICT_BUFFER]	;@0472B
	pop	di	;@0472F
	pop	si	;@04730
	ret	;@04731
@@19:	cmp	ax, 7	;@04732
	jb	@@20	;@04735
	lodsb	;@04737
	cbw	;@04738
	and	al, al	;@04739
	jns	@@20	;@0473B
	sub	al, 80h	;@0473D
	mov	ah, al	;@0473F
	lodsb	;@04741
@@20:	push	ax	;@04742
	mov	al, byte ptr [si]	;@04743
	and	al, 0E0h	;@04745
	cmp	al, 0C0h	;@04747
	jne	@@21	;@04749
	lodsb	;@0474B
	and	ax, 7	;@0474C
	mov	di, ax	;@0474F
	shl	ax, 1	;@04751
	add	di, ax	;@04753
	add	di, offset COMMON_SEGDEFS	;@04755
	mov	al, byte ptr cs:[di+1]	;@04759
	cbw	;@0475D
	call	@@17	;@0475E
	push	bx	;@04761
	mov	al, byte ptr cs:[di]	;@04762
	cbw	;@04765
	call	@@17	;@04766
	push	bx	;@04769
	mov	al, byte ptr cs:[di+2]	;@0476A
	jmp	short @@22	;@0476E
@@21:	call	@@16	;@04770
	push	bx	;@04773
	call	@@16	;@04774
	push	bx	;@04777
	lodsb	;@04778
@@22:	push	ax	;@04779
	and	al, 0E0h	;@0477A
	jne	@@23	;@0477C
	lodsw	;@0477E
	push	ax	;@0477F
@@23:	call	READ_PACKED_NUMBER	;@04780
	push	ax	;@04783
	push	es	;@04784
	pop	ds	;@04785
	call	ALLOCATE_SEGMENT	;@04786
	mov	ax, word ptr ds:[MODULE_POOL_TOP]	;@04789
	mov	word ptr es:[di+SD_MODULE], ax	;@0478C
	pop	word ptr es:[di+SD_LENGTH]	;@04790
	pop	ax	;@04794
	mov	byte ptr es:[di+SD_ACBP], al	;@04795
	test	al, 0E0h	;@04799
	jne	@@24	;@0479B
ifndef	TC101
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@0479D
endif
	pop	word ptr es:[di+SG_FRAME]	;@047A1
@@24:	pop	bx	;@047A4
	pop	dx	;@047A5
ifndef	TC101
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@047A6
endif
	call	NUMBER_NAME_AND_CLASS	;@047AA
	push	ds	;@047AD
	pop	es	;@047AE
	mov	ds, word ptr ds:[EXT_DICT_BUFFER]	;@047AF
	pop	ax	;@047B3
	dec	ax	;@047B4
	je	@@25	;@047B5
	jmp	@@20	;@047B7
@@25:	ret	;@047B9
@@26:	cmp	ax, 3	;@047BA
	jb	@@27	;@047BD
	lodsb	;@047BF
	cbw	;@047C0
	and	al, al	;@047C1
	jns	@@27	;@047C3
	sub	al, 80h	;@047C5
	mov	ah, al	;@047C7
	lodsb	;@047C9
@@27:	xchg	ax, cx	;@047CA
@@28:	push	cx	;@047CB
	lodsw	;@047CC
	mov	cx, ax	;@047CD
	and	ax, 0Fh	;@047CF
	mov	bx, cx	;@047D2
	mov	cl, 4	;@047D4
	shr	bx, cl	;@047D6
	shl	bx, 1	;@047D8
	add	bx, word ptr es:[XDICT_LNAME_TABLE]	;@047DA
	mov	dx, word ptr [bx]	;@047DF
	push	es	;@047E1
	pop	ds	;@047E2
	mov	di, 4	;@047E3
	push	di	;@047E6
	mov	di, MODULE_GROUPS_END-2	;@047E7
	call	ALLOC_FROM_POOL	;@047EA
	jae	@@29	;@047ED
	call	FAIL_POOL_FULL	;@047EF
@@29:	mov	word ptr es:[di], dx	;@047F2
	mov	cx, 0FFFFh	;@047F5
	jmp	short @@32	;@047F8
@@30:	mov	es, word ptr ds:[EXT_DICT_BUFFER]	;@047FA
	sub	bx, bx	;@047FE
	add	bl, byte ptr es:[si]	;@04800
	jge	@@31	;@04803
	inc	si	;@04805
	sub	bl, 80h	;@04806
	mov	bh, bl	;@04809
	mov	bl, byte ptr es:[si]	;@0480B
@@31:	inc	si	;@0480E
	call	ADD_GROUP_SEGMENT	;@0480F
@@32:	dec	ax	;@04812
	jge	@@30	;@04813
	mov	es, word ptr ds:[MODULE_GROUPS_SEG]	;@04815
	mov	word ptr es:[di+GD_FIRST_SEGMENT], cx	;@04819
	push	ds	;@0481D
	pop	es	;@0481E
	mov	ds, word ptr ds:[EXT_DICT_BUFFER]	;@0481F
	pop	cx	;@04823
	loop	@@28	;@04824
	ret	;@04826
@@33:	cmp	ax, 7	;@04827
	jb	@@34	;@0482A
	lodsb	;@0482C
	cbw	;@0482D
	and	al, al	;@0482E
	jns	@@34	;@04830
	sub	al, 80h	;@04832
	mov	ah, al	;@04834
	lodsb	;@04836
@@34:	mov	cx, ax	;@04837
@@35:	push	cx	;@04839
	sub	bx, bx	;@0483A
	add	bl, byte ptr [si]	;@0483C
	jge	@@36	;@0483E
	inc	si	;@04840
	sub	bl, 80h	;@04841
	mov	bh, bl	;@04844
	mov	bl, byte ptr [si]	;@04846
@@36:	inc	si	;@04848
	and	bx, bx	;@04849
	je	@@37	;@0484B
	dec	bx	;@0484D
	shl	bx, 1	;@0484E
	add	bx, word ptr es:[XDICT_EXTERN_TABLE]	;@04850
	mov	bx, word ptr [bx]	;@04855
	jmp	short @@39	;@04857
@@37:	lodsb	;@04859
	cbw	;@0485A
	and	al, al	;@0485B
	jns	@@38	;@0485D
	sub	al, 80h	;@0485F
	mov	ah, al	;@04861
	lodsb	;@04863
@@38:	mov	cl, 0	;@04864
	call	@@14	;@04866
@@39:	push	es	;@04869
	pop	ds	;@0486A
	push	bx	;@0486B
	and	bx, 3	;@0486C
	shl	bx, 1	;@0486F
	shl	bx, 1	;@04871
	shl	bx, 1	;@04873
	mov	es, word ptr [bx+NAME_POOL_SEGMENTS]	;@04875
	pop	bx	;@04879
	mov	dl, 10h	;@0487A
	call	ADDEXTERN	;@0487C
	push	ds	;@0487F
	pop	es	;@04880
	mov	ds, word ptr ds:[EXT_DICT_BUFFER]	;@04881
	pop	cx	;@04885
	loop	@@35	;@04886
	ret	;@04888
@@40:	cmp	ax, 0Fh	;@04889
	jb	@@41	;@0488C
	lodsb	;@0488E
	cbw	;@0488F
	and	al, al	;@04890
	jns	@@41	;@04892
	sub	al, 80h	;@04894
	mov	ah, al	;@04896
	lodsb	;@04898
@@41:	push	ax	;@04899
	lodsw	;@0489A
	mov	cl, 0	;@0489B
	call	@@14	;@0489D
	push	bx	;@048A0
	cmp	byte ptr [si], 80h	;@048A1
	sbb	si, -2	;@048A4
	sub	bx, bx	;@048A7
	add	bl, byte ptr [si]	;@048A9
	jge	@@42	;@048AB
	inc	si	;@048AD
	sub	bl, 80h	;@048AE
	mov	bh, bl	;@048B1
	mov	bl, byte ptr [si]	;@048B3
@@42:	inc	si	;@048B5
	mov	dl, 0	;@048B6
	or	bx, bx	;@048B8
	jne	@@43	;@048BA
	mov	dl, 2	;@048BC
	lodsw	;@048BE
@@43:	lodsw	;@048BF
	push	es	;@048C0
	pop	ds	;@048C1
	mov	byte ptr ds:[PUBLIC_FLAGS], dl	;@048C2
	mov	word ptr ds:[PUBLIC_OFFSET], ax	;@048C6
	mov	word ptr ds:[PUBLIC_OFFSET+2], 0	;@048C9
	test	dl, 2	;@048CF
	jne	@@44	;@048D2
	dec	bx	;@048D4
	xchg	ax, bx	;@048D5
	mov	ah, size SEGMENT_ENTRY	;@048D6
	mul	ah	;@048D8
	xchg	ax, bx	;@048DA
	add	bx, word ptr ds:[MODULE_SEGMENT_BASE]	;@048DB
@@44:	mov	word ptr ds:[PUBDEF_BASE_SEGMENT], bx	;@048DF
	pop	bx	;@048E3
	push	bx	;@048E4
	and	bx, 3	;@048E5
	shl	bx, 1	;@048E8
	shl	bx, 1	;@048EA
	shl	bx, 1	;@048EC
	mov	es, word ptr [bx+NAME_POOL_SEGMENTS]	;@048EE
	pop	bx	;@048F2
	call	DEF_PUBLIC	;@048F3
	push	ds	;@048F6
	pop	es	;@048F7
	mov	ds, word ptr ds:[EXT_DICT_BUFFER]	;@048F8
	pop	ax	;@048FC
	dec	ax	;@048FD
	jne	@@41	;@048FE
	ret	;@04900
CODE_END
	end
