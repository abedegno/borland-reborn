; CMDLINE.ASM: the command line, response files and TLINK.CFG: the options and the names of the files. Not in the IDE,
; which fills in the options itself (GET_OPTIONS in IDEHOST).
	include	LINKER.INC

CODE_BEGIN
; GET_CHAR: the next character of the command line or of the open response file /
; TLINK.CFG (RESPONSE_FILE_HANDLE); AH = the character as read, AL = the same with A-Z in
; lower case. A character pushed back in [PUSHED_BACK_CHAR] comes first, unchanged in both
; AL and AH. Gives ',' once END_OF_INPUT is set, ';' at (and after) the end of the command
; tail, and ' ' at the end of a response file, which it closes (CONFIG_FILE_STATE 1 -> 0
; for TLINK.CFG).
GET_CHAR:	cmp	byte ptr ds:[PUSHED_BACK_CHAR], 0FFh	;@00360
	je	@@1	;@00365
	mov	al, 0FFh	;@00367
	xchg	byte ptr ds:[PUSHED_BACK_CHAR], al	;@00369
	mov	ah, al	;@0036D
	ret	;@0036F
@@1:	push	dx	;@00370
	push	cx	;@00371
	push	bx	;@00372
	mov	al, 2Ch	;@00373
	cmp	byte ptr ds:[END_OF_INPUT], 1	;@00375
	je	@@4	;@0037A
	mov	bx, word ptr ds:[RESPONSE_FILE_HANDLE]	;@0037C
	cmp	bx, -1	;@00380
	jne	@@2	;@00383
	mov	es, word ptr ds:[PSP_SEGMENT]	;@00385
	mov	bx, word ptr ds:[CMDLINE_TAIL_OFFSET]	;@00389
	mov	cl, byte ptr es:[bx]	;@0038D
	sub	ch, ch	;@00390
	mov	bx, word ptr ds:[CMDLINE_INDEX]	;@00392
	cmp	bx, cx	;@00396
	mov	al, 3Bh	;@00398
	ja	@@4	;@0039A
	mov	al, byte ptr es:[bx+PSP_COMMAND_TAIL]	;@0039C
	inc	word ptr ds:[CMDLINE_INDEX]	;@003A1
	jmp	short @@4	;@003A5
@@2:	mov	ah, 3Fh	;@003A7
	mov	cx, 1	;@003A9
	mov	dx, RESPONSE_CHAR_BUFFER	;@003AC
	int	21h	;@003AF
	cld	;@003B1
	and	ax, ax	;@003B2
	mov	al, byte ptr ds:[RESPONSE_CHAR_BUFFER]	;@003B4
	jne	@@4	;@003B7
	mov	word ptr ds:[RESPONSE_FILE_HANDLE], 0FFFFh	;@003B9
	call	CLOSE_FILE	;@003BF
ifndef	TC101
	cmp	byte ptr ds:[CONFIG_FILE_STATE], 1	;@003C2
	jne	@@3	;@003C7
	dec	byte ptr ds:[CONFIG_FILE_STATE]	;@003C9
endif
@@3:	mov	al, 20h	;@003CD
@@4:	pop	bx	;@003CF
	pop	cx	;@003D0
	pop	dx	;@003D1
	mov	ah, al	;@003D2
	cmp	al, 41h	;@003D4
	jb	@@5	;@003D6
	cmp	al, 5Ah	;@003D8
	ja	@@5	;@003DA
	add	al, 20h	;@003DC
@@5:	ret	;@003DE
; GET_HEX_DIGIT: the next character as a digit value (0-9, then letters from 10).
GET_HEX_DIGIT:	call	GET_CHAR	;@003DF
	sub	al, 30h	;@003E2
	cmp	al, 9	;@003E4
ifdef	TC101
	jbe	@@7	;~003BB
else
	jbe	@@1	;@003E6
endif
	sub	al, 27h	;@003E8
ifndef	TC101
@@1:	ret	;@003EA
; TEN: the word 10, GET_NUMBER's multiplier.
TEN	db	0Ah, 0	;@003EB
; GET_NUMBER: a decimal number from the command line in BX; carry set when there is
; none or it overflows (but 65536 gives 0, which for /P is no limit).
GET_NUMBER:	xor	bx, bx	;@003ED
	call	GET_CHAR	;@003EF
	cmp	al, 30h	;@003F2
	jb	@@5	;@003F4
	cmp	al, 39h	;@003F6
	ja	@@5	;@003F8
@@1:	and	ax, 0Fh	;@003FA
	xchg	ax, bx	;@003FD
	mul	word ptr cs:TEN	;@003FE
	jb	@@5	;@00403
	add	bx, ax	;@00405
	jb	@@3	;@00407
	call	GET_CHAR	;@00409
	cmp	al, 30h	;@0040C
	jb	@@2	;@0040E
	cmp	al, 39h	;@00410
	jbe	@@1	;@00412
@@2:	mov	byte ptr ds:[PUSHED_BACK_CHAR], ah	;@00414
	clc	;@00418
	jmp	short @@7	;@00419
@@3:	call	GET_CHAR	;@0041B
	cmp	al, 30h	;@0041E
	jb	@@6	;@00420
	cmp	al, 39h	;@00422
	ja	@@6	;@00424
@@4:	mov	byte ptr ds:[PUSHED_BACK_CHAR], ah	;@00426
@@5:	stc	;@0042A
	jmp	short @@7	;@0042B
@@6:	cmp	bx, 0	;@0042D
	jne	@@4	;@00430
endif
@@7:	ret	;@00432
; NEXT_CMDLINE_CHAR: the command-line lexer. Returns the next character in AL with its
; class in AH: 1 separator (carry set), 2 file-name character (ZF set), 3 end of field (',',
; ';' which also sets END_OF_INPUT, or a line end outside TLINK.CFG not after '+'). Options
; met on the way ('/', the switch character, or '-' after a separator; /m /s /x /l /i /n /c
; /d /e /3 /t /b /v /Txx /D /C /Z2 /L /P /A /ye /yx /o /o#xx; letters case-sensitive) are
; acted on and skipped. In the object and library fields /o, /o-, /v+, /v- give a marker
; name: FFh then 1, 2, 3 or 4; after /o the text up to a separator, or a '(...)' list, stays
; in it. '.' sets and '\' clears NAME_HAS_EXTENSION. Fatal for a bad character or an unknown
; option; /h /H /? show the usage (SHOW_SYNTAX).
NEXT_CMDLINE_CHAR:	push	bx	;@00433
@@1:	mov	al, byte ptr ds:[AFTER_SEPARATOR]	;@00434
	mov	byte ptr ds:[PREV_AFTER_SEPARATOR], al	;@00437
	mov	byte ptr ds:[AFTER_SEPARATOR], 0FFh	;@0043A
	call	GET_CHAR	;@0043F
	cmp	word ptr ds:[OVERLAY_TOKEN_PENDING], 0	;@00442
	jne	@@10	;@00447
	cmp	word ptr ds:[DEBUG_TOKEN_PENDING], 0	;@00449
ifdef	TC101
	jne	@@108	;~003DB
else
	jne	@@8	;@0044E
endif
	cmp	al, byte ptr ds:[SWITCH_CHAR]	;@00450
	jne	@@2	;@00454
	mov	ah, 1	;@00456
	jmp	@@27	;@00458
@@2:	sub	bh, bh	;@0045B
	mov	bl, al	;@0045D
	mov	ah, byte ptr cs:OPTION_CHAR_CLASS[bx]	;@0045F
	cmp	ah, 0	;@00464
	jne	@@3	;@00467
ifdef	TC101
	jmp	@@128	;~003F6
else
	jmp	@@81	;@00469
endif
@@3:	cmp	ah, 2	;@0046C
	jae	@@4	;@0046F
	jmp	@@21	;@00471
@@4:	jbe	@@5	;@00474
	jmp	@@17	;@00476
@@5:	mov	byte ptr ds:[LINE_CONTINUED], 0	;@00479
	cmp	al, 2Eh	;@0047E
	jne	@@6	;@00480
	jmp	@@19	;@00482
@@6:	cmp	al, 5Ch	;@00485
	jne	@@7	;@00487
	jmp	@@20	;@00489
@@7:	cmp	ah, 2	;@0048C
	pop	bx	;@0048F
	ret	;@00490
ifndef	TC101
@@8:	mov	byte ptr ds:[PUSHED_BACK_CHAR], ah	;@00491
endif
@@108:	mov	bx, word ptr ds:[DEBUG_TOKEN_PENDING]	;@00495
	cmp	bh, 0	;@00499
ifdef	TC101
	jne	@@109	;~00425
else
	jne	@@9	;@0049C
endif
	mov	al, bl	;@0049E
	mov	ah, 2	;@004A0
	mov	bh, 1	;@004A2
	mov	word ptr ds:[DEBUG_TOKEN_PENDING], bx	;@004A4
	jmp	@@7	;@004A8
ifdef	TC101
@@109:	mov	byte ptr ds:[PUSHED_BACK_CHAR], ah	;~00433
endif
@@9:	mov	ah, 1	;@004AA
	mov	word ptr ds:[DEBUG_TOKEN_PENDING], 0	;@004AC
	jmp	@@7	;@004B2
@@10:	mov	bx, word ptr ds:[OVERLAY_TOKEN_PENDING]	;@004B4
	cmp	bh, 0	;@004B8
	je	@@12	;@004BB
	mov	byte ptr ds:[IN_OVERLAY_PARENS], 0	;@004BD
	cmp	al, 28h	;@004C2
	jne	@@11	;@004C4
	mov	byte ptr ds:[IN_OVERLAY_PARENS], 1	;@004C6
@@11:	mov	byte ptr ds:[PUSHED_BACK_CHAR], al	;@004CB
	mov	ah, bh	;@004CE
	mov	bh, 0	;@004D0
	mov	word ptr ds:[OVERLAY_TOKEN_PENDING], bx	;@004D2
@@12:	mov	al, ah	;@004D6
	sub	bh, bh	;@004D8
	mov	bl, al	;@004DA
	mov	ah, byte ptr cs:OPTION_CHAR_CLASS[bx]	;@004DC
	cmp	byte ptr ds:[IN_OVERLAY_PARENS], 1	;@004E1
	jne	@@13	;@004E6
	mov	ah, 1	;@004E8
	cmp	al, 29h	;@004EA
ifdef	TC101
	je	@@16	;~00479
else
	je	@@15	;@004EC
endif
	jmp	short @@14	;@004EE
@@13:	cmp	ah, 1	;@004F0
ifdef	TC101
	je	@@16	;~00480
else
	je	@@15	;@004F3
endif
	cmp	ah, 3	;@004F5
ifdef	TC101
	je	@@16	;~00485
else
	je	@@15	;@004F8
endif
@@14:	mov	ah, 2	;@004FA
	jmp	@@7	;@004FC
ifndef	TC101
@@15:	cmp	al, 2Bh	;@004FE
	jne	@@16	;@00500
	mov	byte ptr ds:[PUSHED_BACK_CHAR], al	;@00502
endif
@@16:	mov	word ptr ds:[OVERLAY_TOKEN_PENDING], 0	;@00505
	jmp	@@7	;@0050B
@@17:	cmp	al, 3Bh	;@0050E
ifdef	TC101
	jne	@@7	;~00495
else
	je	@@18	;@00510
	jmp	@@7	;@00512
endif
@@18:	mov	byte ptr ds:[END_OF_INPUT], 1	;@00515
	jmp	@@7	;@0051A
@@19:	mov	byte ptr ds:[NAME_HAS_EXTENSION], 1	;@0051D
	jmp	@@7	;@00522
@@20:	mov	byte ptr ds:[NAME_HAS_EXTENSION], 0	;@00525
	jmp	@@7	;@0052A
@@21:	cmp	al, 2Fh	;@0052D
	je	@@27	;@0052F
	cmp	al, 2Dh	;@00531
	jne	@@22	;@00533
	cmp	byte ptr ds:[PREV_AFTER_SEPARATOR], 1	;@00535
	je	@@27	;@0053A
	mov	ah, 2	;@0053C
	jmp	@@5	;@0053E
@@22:	mov	byte ptr ds:[AFTER_SEPARATOR], 1	;@00541
	cmp	al, 2Bh	;@00546
	je	@@26	;@00548
	cmp	al, 0Ah	;@0054A
ifdef	TC101
	je	@@24	;~004CE
else
	je	@@23	;@0054C
	jmp	@@7	;@0054E
@@23:	cmp	byte ptr ds:[CONFIG_FILE_STATE], 1	;@00551
	jne	@@24	;@00556
endif
	jmp	@@7	;@00558
@@24:	cmp	byte ptr ds:[LINE_CONTINUED], 1	;@0055B
	jne	@@25	;@00560
	jmp	@@7	;@00562
@@25:	mov	al, 2Ch	;@00565
	mov	ah, 3	;@00567
	jmp	@@7	;@00569
@@26:	mov	byte ptr ds:[LINE_CONTINUED], 1	;@0056C
	jmp	@@7	;@00571
@@27:	call	GET_CHAR	;@00574
	push	ax	;@00577
ifdef	TC101
	cmp	al, 6Fh	;~004F0
	jne	@@110	;~004F2
	jmp	@@92	;~004F4
@@110:	cmp	al, 76h	;~004F7
	jne	@@111	;~004F9
	jmp	@@82	;~004FB
@@111:	cmp	al, 79h	;~004FE
else
	mov	byte ptr ds:[LINE_CONTINUED], 0	;@00578
	cmp	ah, 6Fh	;@0057D
	jne	@@28	;@00580
	jmp	@@92	;@00582
@@28:	cmp	ah, 76h	;@00585
	jne	@@29	;@00588
	jmp	@@82	;@0058A
@@29:	cmp	ah, 79h	;@0058D
	jne	@@30	;@00590
	jmp	@@78	;@00592
@@30:	cmp	ah, 54h	;@00595
	jne	@@31	;@00598
	jmp	@@66	;@0059A
@@31:	cmp	ah, 44h	;@0059D
	jne	@@32	;@005A0
	jmp	@@75	;@005A2
@@32:	cmp	ah, 43h	;@005A5
	jne	@@33	;@005A8
	jmp	@@87	;@005AA
@@33:	cmp	ah, 5Ah	;@005AD
	jne	@@34	;@005B0
	jmp	@@90	;@005B2
@@34:	cmp	ah, 4Ch	;@005B5
	jne	@@35	;@005B8
	jmp	@@98	;@005BA
@@35:	cmp	ah, 50h	;@005BD
	jne	@@36	;@005C0
	jmp	@@101	;@005C2
@@36:	cmp	ah, 41h	;@005C5
endif
	jne	@@37	;@005C8
ifdef	TC101
	jmp	@@66	;~00502
else
	jmp	@@105	;@005CA
endif
@@37:	call	GET_CHAR	;@005CD
	xor	bh, bh	;@005D0
	mov	bl, al	;@005D2
	cmp	byte ptr cs:OPTION_CHAR_CLASS[bx], 2	;@005D4
	je	@@37	;@005DA
	mov	byte ptr ds:[PUSHED_BACK_CHAR], al	;@005DC
	pop	cx	;@005DF
	xor	ax, ax	;@005E0
	mov	bx, 1	;@005E2
ifdef	TC101
	cmp	cl, 67h	;~0051D
	jne	@@112	;~00520
	jmp	@@126	;~00522
@@112:	cmp	cl, 6Dh	;~00525
	jne	@@113	;~00528
	jmp	@@54	;~0052A
@@113:	cmp	cl, 76h	;~0052D
	je	@@49	;~00530
	cmp	cl, 63h	;~00532
	je	@@50	;~00535
	cmp	cl, 69h	;~00537
	je	@@51	;~0053A
	cmp	cl, 6Ch	;~0053C
	je	@@52	;~0053F
	cmp	cl, 78h	;~00541
	je	@@53	;~00544
	cmp	cl, 73h	;~00546
	jne	@@114	;~00549
	db	0E9h	;~0054B
	dw	@@55-$-2	; jmp near ptr: TASM would make it short
@@114:	cmp	cl, 64h	;~0054E
else
	cmp	ch, 6Dh	;@005E5
	jne	@@38	;@005E8
	jmp	@@54	;@005EA
@@38:	cmp	ch, 76h	;@005ED
	je	@@49	;@005F0
	cmp	ch, 63h	;@005F2
	je	@@50	;@005F5
	cmp	ch, 69h	;@005F7
	je	@@51	;@005FA
	cmp	ch, 6Ch	;@005FC
	je	@@52	;@005FF
	cmp	ch, 78h	;@00601
	je	@@53	;@00604
	cmp	ch, 73h	;@00606
	jne	@@39	;@00609
endif
ifdef	TLINKX
	db	0E9h	;=005EB
	dw	@@55-$-2	; jmp near ptr @@54: a near jump TASM's one pass would make short + nop
else
ifndef	TC101
	jmp	@@55	;@0060B
endif
endif
ifndef	TC101
@@39:	cmp	ch, 64h	;@0060E
	jne	@@40	;@00611
	jmp	@@56	;@00613
endif
ifdef	TLINKX
@@40:	cmp	ch, 33h	;=005F6
else
ifdef	TC101
	jne	@@115	;~00551
	jmp	@@56	;~00553
@@115:	cmp	cl, 62h	;~00556
else
@@40:
	cmp	ch, 62h	;@00616
	jne	@@41	;@00619
	jmp	@@57	;@0061B
@@41:	cmp	ch, 33h	;@0061E
endif
endif
ifdef	TC101
	jne	@@116	;~00559
	jmp	@@57	;~0055B
@@116:	cmp	cl, 33h	;~0055E
	jne	@@117	;~00561
	jmp	@@58	;~00563
@@117:	cmp	cl, 65h	;~00566
	jne	@@118	;~00569
	jmp	@@59	;~0056B
@@118:	cmp	cl, 32h	;~0056E
	jne	@@119	;~00571
	jmp	@@122	;~00573
@@119:	cmp	cl, 77h	;~00576
	jne	@@120	;~00579
	jmp	@@123	;~0057B
@@120:	cmp	cl, 74h	;~0057E
	jne	@@121	;~00581
	db	0E9h	;~00583
	dw	@@124-$-2	; jmp near ptr: TASM would make it short
@@121:	cmp	cl, 6Eh	;~00586
	je	@@48	;~00589
	jmp	@@127	;~0058B
else
	jne	@@42	;@00621
	jmp	@@58	;@00623
@@42:	cmp	ch, 65h	;@00626
	jne	@@43	;@00629
	jmp	@@59	;@0062B
@@43:	cmp	ch, 6Eh	;@0062E
	je	@@48	;@00631
	cmp	ch, 74h	;@00633
	jne	@@44	;@00636
	jmp	@@72	;@00638
@@44:	cmp	ch, 68h	;@0063B
	jne	@@45	;@0063E
	jmp	@@107	;@00640
@@45:	cmp	ch, 48h	;@00643
	jne	@@46	;@00646
	jmp	@@107	;@00648
@@46:	cmp	ch, 3Fh	;@0064B
	jne	@@47	;@0064E
	jmp	@@107	;@00650
@@47:	jmp	@@80	;@00653
endif
@@48:	mov	byte ptr ds:[NO_DEFAULT_LIBRARIES], bl	;@00656
	jmp	@@1	;@0065A
@@49:	mov	byte ptr ds:[FULL_DEBUG_OPTION], 1	;@0065D
	jmp	@@1	;@00662
@@50:	mov	byte ptr ds:[CASE_SENSITIVE], bl	;@00665
	jmp	@@1	;@00669
@@51:	mov	byte ptr ds:[INIT_ALL_SEGMENTS], bl	;@0066C
	jmp	@@1	;@00670
@@52:	mov	byte ptr ds:[MAP_LINE_NUMBERS], bl	;@00673
	jmp	@@1	;@00677
@@53:	mov	byte ptr ds:[MAP_FILE_WANTED], al	;@0067A
	mov	byte ptr ds:[MAP_LINE_NUMBERS], al	;@0067D
	mov	byte ptr ds:[MAP_PUBLICS_WANTED], al	;@00680
	mov	byte ptr ds:[MAP_DETAILED_SEGMENTS], al	;@00683
	jmp	@@1	;@00686
@@54:	mov	byte ptr ds:[MAP_FILE_WANTED], bl	;@00689
	mov	byte ptr ds:[MAP_PUBLICS_WANTED], bl	;@0068D
	jmp	@@1	;@00691
@@55:	mov	byte ptr ds:[MAP_FILE_WANTED], bl	;@00694
	mov	byte ptr ds:[MAP_PUBLICS_WANTED], bl	;@00698
	mov	byte ptr ds:[MAP_DETAILED_SEGMENTS], bl	;@0069C
	jmp	@@1	;@006A0
@@56:	mov	byte ptr ds:[WARN_DUPLICATE_SYMBOLS], bl	;@006A3
ifndef	TLINKX
	jmp	@@1	;@006A7
@@57:	mov	word ptr ds:[MODULE_CACHE_ENABLED], ax	;@006AA
endif
	jmp	@@1	;@006AD
@@58:	mov	byte ptr ds:[USE32_PROCESSING], bl	;@006B0
	jmp	@@1	;@006B4
@@59:	mov	byte ptr ds:[NO_EXT_DICTIONARY], bl	;@006B7
	jmp	@@1	;@006BB
ifdef	TC101
; /2 and /w, for OS/2 and Windows programs, are not in the help. 3.00 turns NEW_EXE_OUTPUT on for them; nothing in 3.01 uses what they set.
@@122:
ifdef	TC100
	mov	byte ptr ds:[NEW_EXE_OUTPUT], bl
endif
	mov	byte ptr ds:[OS2_OPTION], bl	;~005F6
	jmp	@@1	;~005FA
ifdef	TC100
@@123:	mov	byte ptr ds:[NEW_EXE_OUTPUT], bl
	mov	byte ptr ds:[WINDOWS_OPTION], bl
else
@@123:	mov	byte ptr ds:[OS2_OPTION], bl	;~005FD
endif
	jmp	@@1	;~00601
@@124:	mov	byte ptr ds:[OUTPUT_FILE_KIND], bl	;~00604
	cmp	byte ptr ds:[OUTPUT_EXT_DEFAULTED], 1	;~00608
	jne	@@125	;~0060D
	les	bx, dword ptr ds:[DATA_SEGMENT_PTR]	;~0060F
	mov	es, word ptr es:[bx]	;~00613
	mov	di, word ptr ds:[OUTPUT_NAME_LIST]	;~00616
	add	di, 2	;~0061A
	xor	al, al	;~0061D
	mov	cx, 64h	;~0061F
	repne scasb	;~00622
	mov	word ptr es:[di-4], 6F63h	;~00624
	mov	byte ptr es:[di-2], 6Dh	;~0062A
@@125:	jmp	@@1	;~0062F
@@126:	mov	byte ptr ds:[PACK_CODE_SEGMENTS], bh	;~00632
	jmp	@@1	;~00636
endif
@@60:	call	GET_CHAR	;@006BE
	cmp	al, 2Bh	;@006C1
	je	@@61	;@006C3
	cmp	al, 2Dh	;@006C5
	je	@@62	;@006C7
	mov	byte ptr ds:[PUSHED_BACK_CHAR], ah	;@006C9
@@61:	mov	byte ptr ds:[EXT_MEMORY_ENABLED], 1	;@006CD
	jmp	@@1	;@006D2
@@62:	mov	byte ptr ds:[EXT_MEMORY_ENABLED], 0	;@006D5
	jmp	@@1	;@006DA
@@63:	call	GET_CHAR	;@006DD
	cmp	al, 2Bh	;@006E0
	je	@@64	;@006E2
	cmp	al, 2Dh	;@006E4
	je	@@65	;@006E6
	mov	byte ptr ds:[PUSHED_BACK_CHAR], ah	;@006E8
@@64:	mov	byte ptr ds:[EMS_ENABLED], 1	;@006EC
	jmp	@@1	;@006F1
@@65:	mov	byte ptr ds:[EMS_ENABLED], 0	;@006F4
	jmp	@@1	;@006F9
@@66:	pop	cx	;@006FC
ifndef	TC101
	mov	bx, 1	;@006FD
endif
	call	GET_CHAR	;@00700
ifdef	TC101
	cmp	al, 78h	;~0067B
	je	@@60	;~0067D
else
	cmp	al, 64h	;@00703
	je	@@67	;@00705
	cmp	al, 77h	;@00707
	je	@@68	;@00709
	cmp	al, 6Fh	;@0070B
	je	@@69	;@0070D
	cmp	al, 70h	;@0070F
	je	@@70	;@00711
	jmp	@@80	;@00713
@@67:	mov	byte ptr ds:[OUTPUT_PLATFORM], 1	;@00716
	jmp	short @@71	;@0071B
@@68:	mov	byte ptr ds:[OUTPUT_PLATFORM], 2	;@0071D
	jmp	short @@71	;@00722
@@69:	mov	byte ptr ds:[OUTPUT_PLATFORM], 3	;@00724
	jmp	short @@71	;@00729
@@70:	mov	byte ptr ds:[OUTPUT_PLATFORM], 4	;@0072B
@@71:	call	GET_CHAR	;@00730
	cmp	al, 63h	;@00733
	je	@@72	;@00735
endif
	cmp	al, 65h	;@00737
ifdef	TC101
	je	@@63	;~00681
@@127:	call	FATAL_INLINE	;~00683
	db	14, 'Unknown option'	;~00686
@@128:	call	FATAL_INLINE	;~00695
	db	27, 'Bad character in parameters'	;~00698
else
	je	@@73	;@00739
	cmp	al, 64h	;@0073B
	je	@@74	;@0073D
	mov	byte ptr ds:[PUSHED_BACK_CHAR], ah	;@0073F
	jmp	@@1	;@00743
@@72:	mov	byte ptr ds:[OUTPUT_PLATFORM], 1	;@00746
	mov	byte ptr ds:[OUTPUT_FILE_KIND], 1	;@0074B
	mov	ax, 6F63h	;@00750
	mov	bl, 6Dh	;@00753
	call	SET_OUTPUT_EXT	;@00755
	jmp	@@1	;@00758
@@73:	mov	byte ptr ds:[OUTPUT_FILE_KIND], 2	;@0075B
	jmp	@@1	;@00760
@@74:	mov	byte ptr ds:[OUTPUT_FILE_KIND], 3	;@00763
	mov	ax, 6C64h	;@00768
	mov	bl, 6Ch	;@0076B
	call	SET_OUTPUT_EXT	;@0076D
	jmp	@@1	;@00770
@@75:	pop	cx	;@00773
	mov	bx, 1	;@00774
	call	GET_CHAR	;@00777
	cmp	al, 2Bh	;@0077A
	je	@@76	;@0077C
	cmp	al, 2Dh	;@0077E
	je	@@77	;@00780
	mov	byte ptr ds:[PUSHED_BACK_CHAR], ah	;@00782
@@76:	mov	byte ptr ds:[HONOR_DOSSEG], bl	;@00786
	jmp	@@1	;@0078A
@@77:	mov	byte ptr ds:[HONOR_DOSSEG], bh	;@0078D
	jmp	@@1	;@00791
@@78:	pop	cx	;@00794
	call	GET_CHAR	;@00795
	cmp	al, 78h	;@00798
	jne	@@79	;@0079A
	jmp	@@60	;@0079C
@@79:	cmp	al, 65h	;@0079F
	jne	@@80	;@007A1
	jmp	@@63	;@007A3
@@80:	xor	ax, ax	;@007A6
	push	ax	;@007A8
	mov	ax, M_UNKNOWN_OPTION	;@007A9
	push	ax	;@007AC
	call	FATAL	;@007AD
@@81:	xor	ax, ax	;@007B0
	push	ax	;@007B2
	mov	ax, M_BAD_PARAM_CHAR	;@007B3
	push	ax	;@007B6
	call	FATAL	;@007B7
endif
@@82:	call	GET_CHAR	;@007BA
	cmp	al, 2Dh	;@007BD
	je	@@84	;@007BF
	cmp	al, 2Bh	;@007C1
	je	@@83	;@007C3
	mov	byte ptr ds:[PUSHED_BACK_CHAR], ah	;@007C5
	jmp	@@37	;@007C9
@@83:	mov	bx, 3	;@007CC
	jmp	short @@85	;@007CF
@@84:	mov	bx, 4	;@007D1
@@85:	cmp	byte ptr ds:[FIELD_ALLOWS_OVERLAYS], 1	;@007D4
	je	@@86	;@007D9
ifndef	TC101
	pop	cx	;@007DB
endif
	jmp	@@1	;@007DC
@@86:	mov	word ptr ds:[DEBUG_TOKEN_PENDING], bx	;@007DF
	pop	cx	;@007E3
	jmp	short @@96	;@007E4
ifndef	TC101
@@87:	pop	cx	;@007E6
	call	GET_CHAR	;@007E7
	cmp	al, 2Dh	;@007EA
	je	@@89	;@007EC
	cmp	al, 2Bh	;@007EE
	je	@@88	;@007F0
	mov	byte ptr ds:[PUSHED_BACK_CHAR], ah	;@007F2
@@88:	mov	byte ptr ds:[CASE_SENSITIVE_EXPORTS], 1	;@007F6
	jmp	@@1	;@007FB
@@89:	mov	byte ptr ds:[CASE_SENSITIVE_EXPORTS], 0	;@007FE
	jmp	@@1	;@00803
@@90:	pop	cx	;@00806
	call	GET_CHAR	;@00807
	cmp	al, 32h	;@0080A
	je	@@91	;@0080C
	mov	byte ptr ds:[PUSHED_BACK_CHAR], ah	;@0080E
	jmp	@@1	;@00812
@@91:	mov	byte ptr ds:[OPTION_Z2], 1	;@00815
	jmp	@@1	;@0081A
endif
@@92:	pop	cx	;@0081D
	call	GET_CHAR	;@0081E
	cmp	al, 23h	;@00821
	je	@@97	;@00823
	cmp	byte ptr ds:[FIELD_ALLOWS_OVERLAYS], 1	;@00825
	jne	@@93	;@0082A
	cmp	al, 2Dh	;@0082C
	jne	@@94	;@0082E
	mov	bh, 2	;@00830
	jmp	short @@95	;@00832
@@93:	mov	byte ptr ds:[PUSHED_BACK_CHAR], ah	;@00834
	jmp	@@1	;@00838
@@94:	or	byte ptr ds:[OVERLAYS_ENABLED], 1	;@0083B
	mov	bh, 1	;@00840
	mov	byte ptr ds:[PUSHED_BACK_CHAR], ah	;@00842
@@95:	mov	bl, 1	;@00846
	mov	word ptr ds:[OVERLAY_TOKEN_PENDING], bx	;@00848
@@96:	mov	al, 0FFh	;@0084C
	mov	ah, 2	;@0084E
	dec	byte ptr ds:[FIELD_NAME_COUNT]	;@00850
	mov	byte ptr ds:[NAME_HAS_EXTENSION], 1	;@00854
	jmp	@@7	;@00859
@@97:	call	GET_HEX_DIGIT	;@0085C
	mov	cl, 4	;@0085F
	shl	ax, cl	;@00861
	mov	bl, al	;@00863
	call	GET_HEX_DIGIT	;@00865
	add	al, bl	;@00868
	mov	ah, al	;@0086A
	mov	al, 0CDh	;@0086C
	mov	word ptr ds:[OVERLAY_INT_INSTRUCTION], ax	;@0086E
	jmp	@@1	;@00871
ifndef	TC101
@@98:	pop	cx	;@00874
	mov	cx, 80h	;@00875
	mov	ax, cx	;@00878
	call	ALLOC_NEAR_BYTES	;@0087A
	mov	word ptr ds:[LIB_SEARCH_PATHS], di	;@0087D
	dec	cx	;@00881
	push	ds	;@00882
	pop	es	;@00883
@@99:	call	GET_CHAR	;@00884
	push	ds	;@00887
	pop	es	;@00888
	xor	bx, bx	;@00889
	mov	bl, al	;@0088B
	cmp	byte ptr cs:OPTION_CHAR_CLASS[bx], 1	;@0088D
	je	@@100	;@00893
	stosb	;@00895
	loop	@@99	;@00896
@@100:	mov	byte ptr ds:[PUSHED_BACK_CHAR], ah	;@00898
	xor	ax, ax	;@0089C
	stosb	;@0089E
	mov	word ptr ds:[TABLE_ALLOC_PTR], di	;@0089F
	jmp	@@1	;@008A3
@@101:	pop	cx	;@008A6
	call	GET_CHAR	;@008A7
	cmp	al, 2Dh	;@008AA
	je	@@102	;@008AC
	cmp	al, 3Dh	;@008AE
	je	@@103	;@008B0
	mov	byte ptr ds:[PUSHED_BACK_CHAR], ah	;@008B2
	mov	byte ptr ds:[PACK_CODE_SEGMENTS], 1	;@008B6
	jmp	@@1	;@008BB
@@102:	mov	byte ptr ds:[PACK_CODE_SEGMENTS], 0	;@008BE
	jmp	@@1	;@008C3
@@103:	call	GET_NUMBER	;@008C6
	jb	@@104	;@008C9
	mov	word ptr ds:[PACK_CODE_LIMIT], bx	;@008CB
	mov	byte ptr ds:[PACK_CODE_SEGMENTS], 1	;@008CF
	jmp	@@1	;@008D4
@@104:	xor	ax, ax	;@008D7
	push	ax	;@008D9
	mov	ax, M_BAD_PACK_SIZE	;@008DA
	push	ax	;@008DD
	call	ERROR	;@008DE
	mov	byte ptr ds:[PACK_CODE_SEGMENTS], 0	;@008E1
	jmp	@@1	;@008E6
@@105:	pop	cx	;@008E9
	call	GET_CHAR	;@008EA
	cmp	al, 3Dh	;@008ED
	jne	@@106	;@008EF
	call	GET_NUMBER	;@008F1
	jb	@@106	;@008F4
	mov	word ptr ds:[NE_SEGMENT_ALIGNMENT], bx	;@008F6
	jmp	@@1	;@008FA
@@106:	xor	ax, ax	;@008FD
	push	ax	;@008FF
	mov	ax, M_BAD_ALIGN_SIZE	;@00900
	push	ax	;@00903
	call	ERROR	;@00904
	jmp	@@1	;@00907
@@107:	jmp	SHOW_SYNTAX	;@0090A
endif
; OPTION_CHAR_CLASS: the class of each character of the command line and TLINK.CFG, as NEXT_CMDLINE_CHAR gives it: 0 not
; allowed, 1 a separator or the mark of an option, 2 part of a file name, 3 the end of a field; then the name 'tlink.cfg'.
OPTION_CHAR_CLASS	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0	;@0090D
	db	0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 2, 0, 2, 2, 2, 2, 2, 2, 2
	db	0, 1, 3, 1, 2, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 3, 0, 0, 0
	db	0, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
	db	2, 2, 2, 2, 2, 2, 2, 0, 2, 0, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
	db	2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 0, 2
	db	2, 0
ifdef	TC101
; READ_FIELD: one comma-separated command field into a list of names, as 4.0's below; its state is in FIELD_... variables
; instead of on the stack, and it does not look for TLINK.CFG.
READ_FIELD:	mov	word ptr ds:[FIELD_DEFAULT_LIST], bx	;~007B6
	mov	word ptr ds:[FIELD_DEFAULT_EXT], si	;~007BA
	mov	word ptr ds:[FIELD_LIST_TAIL], di	;~007BE
	mov	byte ptr ds:[FIELD_NAME_COUNT], 0	;~007C2
	mov	byte ptr ds:[FIELD_EXT_ADDED], 0	;~007C7
else
	db	'tlink.cfg', 0
endif
; READ_FIELD frame: push bp / mov bp,sp / sub sp,8Ah; register inputs BX, SI, DI saved to locals; 5 calls. It reads one command-line field (TLINK.CFG first while CONFIG_FILE_STATE is FFh).
RC_DEFAULT_LIST	equ	-2	; BX on entry: list whose first name gives a missing field its default name (OBJ_FILE_LIST, OUTPUT_NAME_LIST or 0); cleared once used
RC_DEFAULT_EXT	equ	-4	; SI on entry: CS address of the 4-byte default extension (in EXTENSIONS), copied after a name without one
RC_LIST_TAIL	equ	-6	; DI on entry: DS address of the field's list head (OBJ_FILE_LIST to DEF_FILE_LIST); then the last name record, new ones are linked to it
RC_EXT_ADDED	equ	-8	; byte: 1 once a default extension was appended; returned in BL, kept by the caller as OUTPUT_EXT_DEFAULTED
RC_CFG_PATH	equ	-8Ah	; 82h-byte buffer: TLINK.CFG's path, from LOCATE_FILE or the program directory (FIND_PROGRAM_PATH)
ifndef	TC101
; READ_FIELD: one comma-separated command field into a list of name records (DI = the
; list head, OBJ_FILE_LIST to DEF_FILE_LIST; SI = CS address of the default extension; BX = a list whose first
; name, up to its '.', is used when the field is empty, or 0). While CONFIG_FILE_STATE is
; FFh (TLINK.CFG not found yet, so it looks again on each call) it first looks for TLINK.CFG
; (LOCATE_FILE, then the program's directory on DOS 3+) and opens it as the response input.
; Opens '@file' response files (not nested), adds the default extension to names without
; one, counts names in FIELD_NAME_COUNT. Returns BL = 1 when an extension was added. Called
; five times by GET_OPTIONS.
READ_FIELD:	push	bp	;@00997
	mov	bp, sp	;@00998
	sub	sp, 8Ah	;@0099A
	mov	word ptr [bp+RC_DEFAULT_LIST], bx	;@0099E
	mov	word ptr [bp+RC_DEFAULT_EXT], si	;@009A1
	mov	byte ptr [bp+RC_EXT_ADDED], 0	;@009A4
	mov	word ptr [bp+RC_LIST_TAIL], di	;@009A8
	mov	byte ptr ds:[FIELD_NAME_COUNT], 0	;@009AB
	cmp	byte ptr ds:[CONFIG_FILE_STATE], 0FFh	;@009B0
	je	@@1	;@009B5
	jmp	@@4	;@009B7
@@1:	push	cs	;@009BA
	mov	ax, offset OPTION_CHAR_CLASS+80h	;@009BB
	push	ax	;@009BE
	call	LOCATE_FILE	;@009BF
	jb	@@2	;@009C2
	push	ss	;@009C4
	lea	ax, [bp+RC_CFG_PATH]	;@009C5
	push	ax	;@009C9
	push	cs	;@009CA
	mov	ax, offset OPTION_CHAR_CLASS+80h	;@009CB
	push	ax	;@009CE
	call	far ptr STRING_COPY	;@009CF
	jmp	short @@3	;@009D4
@@2:	mov	ah, 30h	;@009D6
	int	21h	;@009D8
	cmp	al, 3	;@009DA
	jb	@@4	;@009DC
	call	FIND_PROGRAM_PATH	;@009DE
	jb	@@4	;@009E1
	push	ss	;@009E3
	lea	cx, [bp+RC_CFG_PATH]	;@009E4
	push	cx	;@009E8
	push	ss	;@009E9
	push	cx	;@009EA
	push	dx	;@009EB
	push	ax	;@009EC
	call	far ptr STRING_COPY	;@009ED
	call	far ptr STRING_LENGTH	;@009F2
	push	ss	;@009F7
	pop	es	;@009F8
	lea	di, [bp+RC_CFG_PATH]	;@009F9
	add	di, ax	;@009FD
	mov	cx, ax	;@009FF
	mov	al, 5Ch	;@00A01
	std	;@00A03
	repne scasb	;@00A04
	cld	;@00A06
	jne	@@4	;@00A07
	add	di, 2	;@00A09
	push	ds	;@00A0C
	push	cs	;@00A0D
	pop	ds	;@00A0E
	mov	si, offset OPTION_CHAR_CLASS+80h	;@00A0F
	mov	cx, 0Ah	;@00A12
	rep movsb	;@00A15
	xor	ax, ax	;@00A17
	stosb	;@00A19
	pop	ds	;@00A1A
	push	ss	;@00A1B
	lea	ax, [bp+RC_CFG_PATH]	;@00A1C
	push	ax	;@00A20
	call	LOCATE_FILE	;@00A21
	jb	@@4	;@00A24
@@3:	mov	byte ptr ds:[CONFIG_FILE_STATE], 1	;@00A26
	push	ds	;@00A2B
	push	ss	;@00A2C
	pop	ds	;@00A2D
	lea	dx, [bp+RC_CFG_PATH]	;@00A2E
	mov	ax, 3D00h	;@00A32
	call	OPEN_INPUT	;@00A35
	pop	ds	;@00A38
	mov	word ptr ds:[RESPONSE_FILE_HANDLE], ax	;@00A39
	mov	byte ptr ds:[END_OF_INPUT], 0	;@00A3C
	mov	byte ptr ds:[AFTER_SEPARATOR], 1	;@00A41
endif
@@4:	mov	byte ptr ds:[NAME_HAS_EXTENSION], 0	;@00A46
@@5:	call	NEXT_CMDLINE_CHAR	;@00A4B
	jb	@@5	;@00A4E
	lahf	;@00A50
ifdef	TC101
	je	@@18	;~007D7
	cmp	word ptr ds:[FIELD_DEFAULT_LIST], 0	;~007D9
	jne	@@18	;~007DE
	jmp	@@20	;~007E0
@@17:	jmp	FAIL_OUT_OF_MEMORY	;~007E3
@@18:	mov	di, word ptr ds:[TABLE_ALLOC_PTR]	;~007E6
	lea	bx, [di+64h]	;~007EA
	cmp	bx, word ptr ds:[TABLE_ALLOC_LIMIT]	;~007ED
	ja	@@17	;~007F1
else
	je	@@6	;@00A51
	cmp	word ptr [bp+RC_DEFAULT_LIST], 0	;@00A53
	jne	@@6	;@00A57
	jmp	@@16	;@00A59
@@6:	push	ax	;@00A5C
	mov	ax, 64h	;@00A5D
	call	ALLOC_NEAR_BYTES	;@00A60
	pop	ax	;@00A63
endif
	push	ds	;@00A64
	pop	es	;@00A65
	mov	bx, di	;@00A66
	cmp	al, 40h	;@00A68
	je	@@7	;@00A6A
ifdef	TC101
	mov	bx, word ptr ds:[FIELD_LIST_TAIL]	;~007FB
else
	mov	bx, word ptr [bp+RC_LIST_TAIL]	;@00A6C
endif
	mov	word ptr [bx], di	;@00A6F
ifdef	TC101
	mov	word ptr ds:[FIELD_LIST_TAIL], di	;~00801
else
	mov	word ptr [bp+RC_LIST_TAIL], di	;@00A71
endif
	push	ax	;@00A74
	xor	ax, ax	;@00A75
	stosw	;@00A77
	pop	ax	;@00A78
	mov	bx, di	;@00A79
@@7:	sahf	;@00A7B
ifdef	TC101
	je	@@19	;~0080D
	mov	si, word ptr ds:[FIELD_DEFAULT_LIST]	;~0080F
else
	je	@@11	;@00A7C
	mov	si, word ptr [bp+RC_DEFAULT_LIST]	;@00A7E
endif
@@8:	cmp	byte ptr [si+2], 0FFh	;@00A81
	jne	@@9	;@00A85
	mov	si, word ptr [si]	;@00A87
	or	si, si	;@00A89
	jne	@@8	;@00A8B
@@9:	inc	si	;@00A8D
	inc	si	;@00A8E
@@10:	lodsb	;@00A8F
	stosb	;@00A90
	cmp	al, 2Eh	;@00A91
	jne	@@10	;@00A93
	cmp	byte ptr [si], 2Eh	;@00A95
	je	@@10	;@00A98
	cmp	byte ptr [si], 5Ch	;@00A9A
	je	@@10	;@00A9D
	mov	word ptr ds:[TABLE_ALLOC_PTR], di	;@00A9F
ifdef	TC101
	mov	word ptr ds:[FIELD_DEFAULT_LIST], 0	;~00835
else
	mov	word ptr [bp+RC_DEFAULT_LIST], 0	;@00AA3
endif
	jmp	short @@14	;@00AA8
ifdef	TC101
@@19:	mov	word ptr ds:[FIELD_DEFAULT_LIST], 0	;~0083D
else
@@11:	mov	word ptr [bp+RC_DEFAULT_LIST], 0	;@00AAA
endif
@@12:	stosb	;@00AAF
	push	es	;@00AB0
	call	NEXT_CMDLINE_CHAR	;@00AB1
	pop	es	;@00AB4
	je	@@12	;@00AB5
	xor	al, al	;@00AB7
	stosb	;@00AB9
	cmp	byte ptr [bx], 40h	;@00ABA
	jne	@@13	;@00ABD
	cmp	word ptr ds:[RESPONSE_FILE_HANDLE], -1	;@00ABF
	jne	@@13	;@00AC4
	mov	word ptr ds:[TABLE_ALLOC_PTR], bx	;@00AC6
	lea	dx, [bx+1]	;@00ACA
	mov	ax, 3D00h	;@00ACD
	call	OPEN_INPUT	;@00AD0
	mov	word ptr ds:[RESPONSE_FILE_HANDLE], ax	;@00AD3
	mov	byte ptr ds:[END_OF_INPUT], 0	;@00AD6
	mov	al, 1	;@00ADB
	mov	byte ptr ds:[AFTER_SEPARATOR], al	;@00ADD
	jmp	@@4	;@00AE0
@@13:	cmp	byte ptr ds:[NAME_HAS_EXTENSION], 1	;@00AE3
	je	@@15	;@00AE8
@@14:	dec	di	;@00AEA
	mov	cx, 4	;@00AEB
ifdef	TC101
	mov	si, word ptr ds:[FIELD_DEFAULT_EXT]	;~00882
else
	mov	si, word ptr [bp+RC_DEFAULT_EXT]	;@00AEE
endif
	push	ds	;@00AF1
	push	cs	;@00AF2
	pop	ds	;@00AF3
	rep movsb	;@00AF4
	pop	ds	;@00AF6
	xor	al, al	;@00AF7
	stosb	;@00AF9
ifdef	TC101
	mov	byte ptr ds:[FIELD_EXT_ADDED], 1	;~0088F
else
	mov	byte ptr [bp+RC_EXT_ADDED], 1	;@00AFA
endif
@@15:	inc	byte ptr ds:[FIELD_NAME_COUNT]	;@00AFE
	mov	word ptr ds:[TABLE_ALLOC_PTR], di	;@00B02
@@20:	cmp	ah, 2	;@00B06
ifdef	TC101
	jae	@@21	;~0089F
else
	jae	@@16	;@00B09
endif
	jmp	@@4	;@00B0B
ifdef	TC101
@@21:	mov	bl, byte ptr ds:[FIELD_EXT_ADDED]	;~008A4
else
@@16:	mov	bl, byte ptr [bp+RC_EXT_ADDED]	;@00B0E
	mov	sp, bp	;@00B11
	pop	bp	;@00B13
endif
	ret	;@00B14
; GET_OPTIONS: the option defaults (/P on with 2000h, /A 200h, the switch character), points
; DATA_SEGMENT_PTR at DATA_SEGMENT, then the five command fields with READ_FIELD: object
; files (.obj; no names -> SHOW_SYNTAX), output (.exe, .com or .dll; default name from the
; first object file), map (.map; default from the output name), libraries (.lib) and the .def
; file. TLINK.CFG and '@' response files are read as part of these fields.
ifdef	TLINKX
GET_OPTIONS:	mov	di, 120h	;=00AE7
else
ifdef	TC101
GET_OPTIONS:	mov	di, 34h	;~008A9
else
GET_OPTIONS:	mov	di, 11Eh	;@00B15
endif
endif
ifdef	TC101
ifdef	TC100
	mov	cx, 0Eh
else
	mov	cx, 1Ch	;~008AC
endif
else
	mov	cx, 28h	;@00B18
endif
	xor	ax, ax	;@00B1B
	push	ds	;@00B1D
	pop	es	;@00B1E
ifdef	TC100
	rep stosw
else
	rep stosb	;@00B1F
endif
ifndef	TC101
	mov	byte ptr ds:[PACK_CODE_SEGMENTS], 1	;@00B21
	mov	word ptr ds:[PACK_CODE_LIMIT], 2000h	;@00B26
	mov	word ptr ds:[NE_SEGMENT_ALIGNMENT], 200h	;@00B2C
endif
	mov	word ptr ds:[DATA_SEGMENT_PTR], offset DATA_SEGMENT	;@00B32
ifdef	TLINKX
	mov	word ptr ds:[DATA_SEGMENT_PTR+2], 1Fh	;=00B0A
else
	mov	word ptr ds:[DATA_SEGMENT_PTR+2], seg CORE_START	;@00B38
ifdef	TC101
	mov	byte ptr ds:[PACK_CODE_SEGMENTS], 1	;~008C1
endif
endif
	call	FIND_OPTION_CHAR	;@00B3E
	mov	byte ptr ds:[SWITCH_CHAR], al	;@00B41
	xor	ax, ax	;@00B44
	mov	word ptr ds:[OVERLAY_TOKEN_PENDING], ax	;@00B46
	mov	word ptr ds:[DEBUG_TOKEN_PENDING], ax	;@00B49
	mov	byte ptr ds:[END_OF_INPUT], al	;@00B4C
	dec	ax	;@00B4F
	mov	byte ptr ds:[PREV_AFTER_SEPARATOR], al	;@00B50
	mov	byte ptr ds:[AFTER_SEPARATOR], al	;@00B53
	mov	word ptr ds:[CMDLINE_INDEX], 1	;@00B56
	mov	byte ptr ds:[FIELD_ALLOWS_OVERLAYS], 1	;@00B5C
	mov	si, offset EXT_OBJ	;@00B61
	mov	di, OBJ_FILE_LIST	;@00B64
	xor	bx, bx	;@00B67
	call	READ_FIELD	;@00B69
	cmp	byte ptr ds:[FIELD_NAME_COUNT], 0	;@00B6C
	je	SHOW_SYNTAX	;@00B71
	mov	byte ptr ds:[FIELD_ALLOWS_OVERLAYS], 0	;@00B73
ifdef	TC101
	mov	si, offset EXT_EXE	;~00900
else
	mov	si, offset EXT_COM	;@00B78
endif
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 1	;@00B7B
ifdef	TC101
	jne	@@1	;~00908
else
	je	@@1	;@00B80
endif
ifdef	TC101
	mov	si, offset EXT_COM	;~0090A
else
	mov	si, offset EXT_DLL	;@00B82
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 3	;@00B85
	je	@@1	;@00B8A
	mov	si, offset EXT_EXE	;@00B8C
endif
@@1:	mov	di, OUTPUT_NAME_LIST	;@00B8F
	mov	bx, word ptr ds:[OBJ_FILE_LIST]	;@00B92
	call	READ_FIELD	;@00B96
	mov	byte ptr ds:[OUTPUT_EXT_DEFAULTED], bl	;@00B99
	mov	byte ptr ds:[OUTPUT_NAME_KNOWN], 1	;@00B9D
	mov	si, offset EXT_MAP	;@00BA2
	mov	di, MAP_NAME_LIST	;@00BA5
	mov	bx, word ptr ds:[OUTPUT_NAME_LIST]	;@00BA8
	call	READ_FIELD	;@00BAC
	mov	byte ptr ds:[FIELD_ALLOWS_OVERLAYS], 1	;@00BAF
	mov	si, offset EXT_LIB	;@00BB4
	mov	di, LIBRARY_LIST	;@00BB7
ifndef	TC101
	xor	bx, bx	;@00BBA
	call	READ_FIELD	;@00BBC
	mov	byte ptr ds:[FIELD_ALLOWS_OVERLAYS], 0	;@00BBF
	mov	si, offset EXT_DEF	;@00BC4
	mov	di, DEF_FILE_LIST	;@00BC7
endif
	xor	bx, bx	;@00BCA
	call	READ_FIELD	;@00BCC
	ret	;@00BCF
; SHOW_SYNTAX: print TLINK's usage text and end (END_FAILED); for /h, /H, /? and when the
; command gives no object file.
SHOW_SYNTAX:	call BEGIN_CONSOLE_COPY	;@00BD0
	call	PUT_INLINE	;@00BD3
ifdef	TC101
	db	51, 'Syntax:  TLINK objfiles, exefile, mapfile, libfiles'	;~00944
else
	db	';Syntax: TLINK objfiles, exefile, mapfile, libfile', 's, deffile'	;@00BD6
endif
	call	END_LINE	;@00C12
	call	PUT_INLINE	;@00C15
	db	'&@xxxx indicates use response file xxxx'	;@00C18
	call	END_LINE	;@00C3F
	call	PUT_INLINE	;@00C42
	db	'#Options: /m = map file with publics'	;@00C45
	call	END_LINE	;@00C69
	call	PUT_INLINE	;@00C6C
	db	'          /x = no map file at all'	;@00C6F
	call	END_LINE	;@00C90
	call	PUT_INLINE	;@00C93
	db	'%         /i = initialize all segments'	;@00C96
	call	END_LINE	;@00CBC
	call	PUT_INLINE	;@00CBF
	db	')         /l = include source line numbers'	;@00CC2
	call	END_LINE	;@00CEC
	call	PUT_INLINE	;@00CEF
ifdef	TC101
	db	38, '         /s = detailed map of segments'	;~00A58
else
	db	'*         /L = specify library search paths'	;@00CF2
endif
	call	END_LINE	;@00D1D
	call	PUT_INLINE	;@00D20
ifdef	TC101
	db	34, '         /n = no default libraries'	;~00A85
else
	db	'&         /s = detailed map of segments'	;@00D23
endif
	call	END_LINE	;@00D4A
	call	PUT_INLINE	;@00D4D
ifdef	TC101
	db	52, '         /d = warn if duplicate symbols in libraries'	;~00AAE
else
	db	'"         /n = no default libraries'	;@00D50
endif
	call	END_LINE	;@00D73
	call	PUT_INLINE	;@00D76
ifdef	TC101
	db	47, '         /c = lower case significant in symbols'	;~00AE9
else
	db	'4         /d = warn if duplicate symbols in librar', 'ies'	;@00D79
endif
	call	END_LINE	;@00DAE
	call	PUT_INLINE	;@00DB1
ifdef	TC101
	db	38, '         /3 = enable 32-bit processing'	;~00B1F
else
	db	'/         /c = lower case significant in symbols'	;@00DB4
endif
	call	END_LINE	;@00DE4
	call	PUT_INLINE	;@00DE7
ifdef	TC101
	db	53, '         /v = include full symbolic debug information'	;~00B4C
else
	db	'&         /3 = enable 32-bit processing'	;@00DEA
endif
	call	END_LINE	;@00E11
	call	PUT_INLINE	;@00E14
ifdef	TC101
	db	40, '         /e = ignore Extended Dictionary'	;~00B88
else
	db	'5         /v = include full symbolic debug informa', 'tion'	;@00E17
endif
	call	END_LINE	;@00E4D
	call	PUT_INLINE	;@00E50
ifdef	TC101
	db	29, '         /t = create COM file'	;~00BB7
else
	db	'(         /e = ignore Extended Dictionary'	;@00E53
endif
	call	END_LINE	;@00E7C
	call	PUT_INLINE	;@00E7F
ifdef	TC101
	db	28, '         /o = overlay switch'	;~00BDB
else
	db	'+         /t = create COM file (same as /Tc)'	;@00E82
endif
	call	END_LINE	;@00EAE
ifndef	TC101
	call	PUT_INLINE	;@00EB1
	db	1Ch, '         /o = overlay switch'	;@00EB4
	call	END_LINE	;@00ED1
	call	PUT_INLINE	;@00ED4
	db	'(         /P[=NNNNN] = pack code segments'	;@00ED7
	call	END_LINE	;@00F00
	call	PUT_INLINE	;@00F03
	db	'6         /A=NNNN = set NewExe segment alignment f', 'actor'	;@00F06
	call	END_LINE	;@00F3D
	call	PUT_INLINE	;@00F40
	db	27h, '         /ye = expanded memory swapping'	;@00F43
	call	END_LINE	;@00F6B
	call	PUT_INLINE	;@00F6E
	db	27h, '         /yx = extended memory swapping'	;@00F71
	call	END_LINE	;@00F99
	call	PUT_INLINE	;@00F9C
	db	'1         /C  = case sensitive exports and imports'	;@00F9F
	call	END_LINE	;@00FD1
	call	PUT_INLINE	;@00FD4
	db	'(         /Txx = specify output file type'	;@00FD7
	call	END_LINE	;@01000
	call	PUT_INLINE	;@01003
	db	22h, 9, '       /Tdx = DOS image (default)'	;@01006
	call	END_LINE	;@01029
endif
	call	PUT_INLINE	;@0102C
ifdef	TC101
	db	39, '         /ye = expanded memory swapping'	;~00BFE
else
	db	1Ch, 9, '       /Twx = Windows image'	;@0102F
endif
	call	END_LINE	;@0104C
	call	PUT_INLINE	;@0104F
ifdef	TC101
	db	39, '         /yx = extended memory swapping'	;~00C2C
else
	db	'9                (third letter can be c=COM, e=EXE', ', d=DLL)'	;@01052
endif
	call	END_LINE	;@0108C
	mov	word ptr ds:[OUTPUT_POINTER], di	;@0108F
ifdef	TC101
	call	FATAL_INLINE	;~00C5B
	db	1, 0	;~00C5E
else
	call	END_CONSOLE	;@01093
	call	END_FAILED	;@01096
endif
; EXTENSIONS: the extensions TLINK knows, 4 bytes each.
EXTENSIONS	label	byte
EXT_OBJ	db	'.obj'	;@01099
EXT_EXE	db	'.exe'	;@0109D
ifndef	TC101
EXT_DLL	db	'.dll'	;@010A1
endif
EXT_MAP	db	'.map'	;@010A5
EXT_LIB	db	'.lib'	;@010A9
EXT_DEF	db	'.def'	;@010AD
EXT_COM	db	'.com'	;@010B1
CODE_END
	end
