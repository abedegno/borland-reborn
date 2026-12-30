; /* target: ovr323 */ /* place: CODE0 ovr323:B139 */ /* bcx place: CODE0 ovr323:AFAC */ /* opts: /ml /m2 /dIDE */ (for BC.EXE: bc20/bc/tools/ideasm.py, for BCX.OVY: bc20/bcx/tools/ovycheck.py)
; IDEHOST.ASM: the linker's side towards the IDE, in place of the command line, the files of DOS and the messages on the screen.
; Only in the IDE.
;
; The IDE calls STARTLINKER (CALLLINK.C). Its functions run with DS and SS = DGROUP: OUTCALL.
	include	LINKER.INC

CODE_BEGIN
; FAIL_OUT_OF_MEMORY: the heap's hook. _REPORT_FATAL shows message 3 and does not come back: it jumps to ERROR_JUMP_BUFFER.
; match: DS is the program's DGROUP here, so the restored DS comes from ds:, not ss: as after OUTCALL.
FAIL_OUT_OF_MEMORY:	xor	ax, ax	;+B139
	mov	word ptr ss:LINKMODULE, ax	;+B13B
	mov	word ptr ss:LINKMODULE+2, ax	;+B13F
	xor	si, si	;+B143
	push	si	;+B145
	mov	ax, M_OUT_OF_MEMORY	;+B146
	push	ax	;+B149
ifndef	IDE3
	mov	ss:COMPILER_USE, 0	;+B14A
endif
	push	ss	;+B150
	pop	ds	;+B151
ifdef	IDE3
	mov	ds:COMPILER_USE, 0
	call	far ptr	_REPORT_FATAL
else
	xchg	bp, word ptr ss:IDE_BP	;+B152
	call	far ptr	_REPORT_FATAL	;+B157
	xchg	bp, word ptr ss:IDE_BP	;+B15C
	mov	ds, word ptr ds:LINKER_TABLES_SEGMENT	;+B161
endif
	ret	;+B165
; INT_21: DOS, with BX kept. (Nothing calls it.)
INT_21:	push	bx	;+B166
	int	21h	;+B167
	pop	bx	;+B169
	ret	;+B16A
; MAKE_FILE: create the file at (word at ES:BX):DX; AX = its handle. With too many files open, the file cache gives one back
; (CLOSE_CACHED_FILES) and it tries again; else message 1, "Unable to open file".
MAKE_FILE:	push	cx	;+B16B
@@1:	push	bp	;+B16C
	push	es	;+B16D
	push	ax	;+B16E
	push	bx	;+B16F
	push	dx	;+B170
	les	bx, ds:[DATA_SEGMENT_PTR]	;+B171
	push	es	;+B175
	push	bx	;+B176
	push	dx	;+B177
	mov	ax, 3	;+B178
	push	ax	;+B17B
	OUTCALL	IDE_CREATE	;+B17C
	pop	dx	;+B192
	pop	bx	;+B193
	pop	cx	;+B194
	pop	es	;+B195
	pop	bp	;+B196
	cmp	ax, 0FFFFh	;+B197
	je	@@2	;+B19A
	pop	cx	;+B19C
	ret	;+B19D
@@2:	cmp	word ptr ss:FILEERROR, 4	;+B19E
	jne	@@3	;+B1A4
	push	bx	;+B1A6
	push	cx	;+B1A7
	push	dx	;+B1A8
	push	es	;+B1A9
	push	ds	;+B1AA
	mov	ds, TABLES_SEGMENT	;+B1AB
	call	CLOSE_CACHED_FILES	;+B1B0
	pop	ds	;+B1B3
	pop	es	;+B1B4
	pop	dx	;+B1B5
	pop	ax	;+B1B6
	pop	bx	;+B1B7
	jae	@@1	;+B1B8
@@3:	pop	cx	;+B1BA
	les	bx, ds:[DATA_SEGMENT_PTR]	;+B1BB
	mov	ds, word ptr es:[bx]	;+B1BF
	mov	si, dx	;+B1C2
	mov	es, TABLES_SEGMENT	;+B1C4
	mov	di, MESSAGE_NAME_1	;+B1C9
@@4:	lodsb	;+B1CC
	or	al, al	;+B1CD
	je	@@5	;+B1CF
	stosb	;+B1D1
	jmp	short @@4	;+B1D2
@@5:	xor	al, al	;+B1D4
	stosb	;+B1D6
	push	es	;+B1D7
	mov	ax, MESSAGE_NAME_1	;+B1D8
	push	ax	;+B1DB
ifdef	IDE3
	STOP	M_CANT_OPEN_FILE, 4
else
	mov	cx, 4	;+B1DC
	push	cx	;+B1DF
	mov	ax, M_CANT_OPEN_FILE	;+B1E0
	push	ax	;+B1E3
	call	FATAL	;+B1E4
endif
; OPEN_INPUT: the same for a file that exists; AL = the mode.
OPEN_INPUT:	push	cx	;+B1E7
@@1:	push	bp	;+B1E8
	push	es	;+B1E9
	push	ax	;+B1EA
	push	bx	;+B1EB
	push	dx	;+B1EC
	push	es	;+B1ED
	push	bx	;+B1EE
	push	dx	;+B1EF
	mov	ah, 0	;+B1F0
	push	ax	;+B1F2
	OUTCALL	IDE_OPEN	;+B1F3
	pop	dx	;+B209
	pop	bx	;+B20A
	pop	cx	;+B20B
	pop	es	;+B20C
	pop	bp	;+B20D
	cmp	ax, 0FFFFh	;+B20E
	je	@@2	;+B211
	pop	cx	;+B213
	ret	;+B214
@@2:	cmp	word ptr ss:FILEERROR, 4	;+B215
	jne	@@3	;+B21B
	push	bx	;+B21D
	push	cx	;+B21E
	push	dx	;+B21F
	push	es	;+B220
	push	ds	;+B221
	mov	ds, TABLES_SEGMENT	;+B222
	call	CLOSE_CACHED_FILES	;+B227
	pop	ds	;+B22A
	pop	es	;+B22B
	pop	dx	;+B22C
	pop	ax	;+B22D
	pop	bx	;+B22E
	jae	@@1	;+B22F
@@3:	pop	cx	;+B231
	mov	ds, word ptr es:[bx]	;+B232
	mov	si, dx	;+B235
	mov	es, TABLES_SEGMENT	;+B237
	mov	di, MESSAGE_NAME_1	;+B23C
@@4:	lodsb	;+B23F
	or	al, al	;+B240
	je	@@5	;+B242
	stosb	;+B244
	jmp	short @@4	;+B245
@@5:	xor	al, al	;+B247
	stosb	;+B249
	push	es	;+B24A
	mov	ax, MESSAGE_NAME_1	;+B24B
	push	ax	;+B24E
ifdef	IDE3
	STOP	M_CANT_OPEN_FILE, 4
else
	mov	cx, 4	;+B24F
	push	cx	;+B252
	mov	ax, M_CANT_OPEN_FILE	;+B253
	push	ax	;+B256
	call	FATAL	;+B257
endif
; SEEK_FILE: move the pointer of file BX to CX:DX, from the start (AL = 0), here (1) or the end (2). DX:AX = the new place.
SEEK_FILE:	push	bx	;+B25A
	push	cx	;+B25B
	push	dx	;+B25C
	xor	ah, ah	;+B25D
	push	ax	;+B25F
	OUTCALL	IDE_LSEEK	;+B260
	ret	;+B276
; DOS_CALL: read CX bytes of file BX to DX in the tables. The IDE gets a far pointer to the segment, not the segment itself,
; because the tables could move.
DOS_CALL:
	push	bx	;+B277
	push	ss	;+B278
	mov	ax, offset LINKER_TABLES_SEGMENT	;+B279
	push	ax	;+B27C
	push	dx	;+B27D
	push	cx	;+B27E
	OUTCALL	IDE_READ	;+B27F
	ret	;+B295
; FILE_WRITE: write CX bytes at DX in the tables to file BX; message 2, "Write failed, disk full?", when not all were written.
FILE_WRITE:	push	cx	;+B296
	push	bx	;+B297
	push	ss	;+B298
	mov	ax, offset LINKER_TABLES_SEGMENT	;+B299
	push	ax	;+B29C
	push	dx	;+B29D
	push	cx	;+B29E
	OUTCALL	IDE_WRITE	;+B29F
	pop	cx	;+B2B5
	cmp	ax, cx	;+B2B6
	jne	@@1	;+B2B8
	ret	;+B2BA
@@1:
ifdef	IDE3
	STOP	M_WRITE_FAILED
else
	xor	cx, cx	;+B2BB
	push	cx	;+B2BD
	mov	ax, M_WRITE_FAILED	;+B2BE
	push	ax	;+B2C1
	call	FATAL	;+B2C2
endif
; CLEAR_TABLES: fill the 0A000h bytes of the tables with 0FFh. (TLINK.EXE does it in its own CLEAR_TABLES.)
CLEAR_TABLES:	xor	ax, ax	;+B2C5
	mov	di, ax	;+B2C7
	dec	ax	;+B2C9
	mov	cx, 5000h	;+B2CA
	mov	es, TABLES_SEGMENT	;+B2CD
	rep	stosw	;+B2D2
	ret	;+B2D4
; LEAVE_LINKER: back to the caller of LINK_FILES from any depth, AX = the result.
LEAVE_LINKER:	mov	ds, TABLES_SEGMENT	;+B2D5
	mov	sp, word ptr ds:[LINK_FILES_SP]	;+B2DA
	pop	ds	;+B2DE
	pop	bp	;+B2DF
	ret	;+B2E0
; CLOSE_ALL_FILES: the files of the cache but for the input file, and the four others.
CLOSE_ALL_FILES:	mov	cx, word ptr ds:[FILE_COUNT]	;+B2E1
	jcxz	@@3	;+B2E5
	push	ds	;+B2E7
	pop	es	;+B2E8
	mov	si, word ptr ds:[FILE_TABLE]	;+B2E9
@@1:	mov	bx, word ptr [si]	;+B2ED
	and	bx, bx	;+B2EF
	je	@@2	;+B2F1
	cmp	bx, word ptr es:[INPUT_FILE_HANDLE]	;+B2F3
	je	@@2	;+B2F8
	push	si	;+B2FA
	push	ds	;+B2FB
	push	cx	;+B2FC
	push	bx	;+B2FD
	OUTCALL	IDE_CLOSE	;+B2FE
	pop	cx	;+B314
	pop	ds	;+B315
	pop	si	;+B316
@@2:	add	si, FILE_ENTRY_SIZE	;+B317
	loop	@@1	;+B31A
	push	es	;+B31C
	pop	ds	;+B31D
@@3:	mov	bx, word ptr ds:[RESPONSE_FILE_HANDLE]	;+B31E
	cmp	bx, 0FFFFh	;+B322
	je	@@4	;+B325
	push	bx	;+B327
	OUTCALL	IDE_CLOSE	;+B328
	mov	word ptr ds:[RESPONSE_FILE_HANDLE], 0FFFFh	;+B33E
@@4:	mov	bx, word ptr ds:[OUTPUT_FILE_HANDLE]	;+B344
	cmp	bx, 0FFFFh	;+B348
	je	@@5	;+B34B
	push	bx	;+B34D
	OUTCALL	IDE_CLOSE	;+B34E
	mov	word ptr ds:[OUTPUT_FILE_HANDLE], 0FFFFh	;+B364
@@5:	mov	bx, word ptr ds:[MAP_FILE_HANDLE]	;+B36A
	cmp	bx, 0FFFFh	;+B36E
	je	@@6	;+B371
	push	bx	;+B373
	OUTCALL	IDE_CLOSE	;+B374
	mov	word ptr ds:[MAP_FILE_HANDLE], 0FFFFh	;+B38A
@@6:	mov	bx, word ptr ds:[INPUT_FILE_HANDLE]	;+B390
	cmp	bx, 0FFFFh	;+B394
	je	@@7	;+B397
	push	bx	;+B399
	OUTCALL	IDE_CLOSE	;+B39A
	mov	word ptr ds:[INPUT_FILE_HANDLE], 0FFFFh	;+B3B0
@@7:	ret	;+B3B6
; FINISH_LINK: close the files; AX = FFFFh or EXIT_CODE 1: the output is not good, delete it. Then LEAVE_LINKER.
FINISH_LINK:	push	ax	;+B3B7
	call	CLOSE_ALL_FILES	;+B3B8
	pop	ax	;+B3BB
	cmp	ax, 0FFFFh	;+B3BC
	je	@@1	;+B3BF
	cmp	byte ptr ds:[EXIT_CODE], 1	;+B3C1
	jne	@@2	;+B3C6
@@1:	call	DELETE_OUTPUT	;+B3C8
@@2:	call	LEAVE_LINKER	;+B3CB
	ret	;+B3CE
; GET_OPTIONS: copy the parameters that the IDE has set (LINK_PARAMETERS in DGROUP) to the options, and make the four switches
; of the map from LP_MAP_KIND. AX = 0, or M_BAD_PARAM_VERSION when the version is not 3 ("Bad version number in parameter block").
GET_OPTIONS:	push	ds	;+B3CF
	pop	es	;+B3D0
	mov	ax, ss	;+B3D1
	mov	ds, ax	;+B3D3
	mov	si, offset LINK_PARAMETERS	;+B3D5
	mov	di, LP_VERSION	;+B3D8
ifdef	IDE3
	mov	cx, 0Fh
	rep	movsw
else
	mov	cx, 2Ah	;+B3DB
	rep	movsb	;+B3DE
endif
	push	es	;+B3E0
	pop	ds	;+B3E1
ifdef	IDE3
	cmp	word ptr ds:[LP_VERSION], 2
else
	cmp	word ptr ds:[LP_VERSION], 3	;+B3E2
endif
	jne	@@3	;+B3E7
	mov	al, byte ptr ds:[LP_MAP_KIND]	;+B3E9
	xor	bx, bx	;+B3EC
	mov	cx, bx	;+B3EE
	and	al, al	;+B3F0
	je	@@1	;+B3F2
	mov	ch, byte ptr ds:[MAP_LINE_NUMBERS]	;+B3F4
	inc	bl	;+B3F8
	dec	al	;+B3FA
	je	@@1	;+B3FC
	inc	bh	;+B3FE
	dec	al	;+B400
	je	@@1	;+B402
	inc	cl	;+B404
@@1:	mov	byte ptr ds:[MAP_FILE_WANTED], bl	;+B406
	mov	byte ptr ds:[MAP_PUBLICS_WANTED], bh	;+B40A
	mov	byte ptr ds:[MAP_DETAILED_SEGMENTS], cl	;+B40E
	mov	byte ptr ds:[MAP_LINE_NUMBERS], ch	;+B412
	xor	ax, ax	;+B416
@@2:	ret	;+B418
@@3:	mov	ax, M_BAD_PARAM_VERSION	;+B419
	jmp	short @@2	;+B41C
; BREAKLINK: (far) while the linker runs: message M_USER_BREAK, "User Break", and out of the linker.
BREAKLINK:	cmp	ds:COMPILER_USE, 2	;+B41E
	jne	@@1	;+B423
ifdef	IDE3
	mov	es, ds:LINKER_TABLES_SEGMENT
endif
	mov	word ptr ds:LINKMODULE, 0	;+B425
	mov	word ptr ds:LINKMODULE+2, 0	;+B42B
	mov	word ptr ds:CURRENT_FILE_NAME, 0	;+B431
	mov	ax, M_USER_BREAK	;+B437
	push	ax	;+B43A
ifdef	IDE3
	call	far ptr	_REPORT_ERROR
	add	sp, 2
	push	ds
else
	push	ss	;+B43B
	pop	ds	;+B43C
	xchg	bp, word ptr ss:IDE_BP	;+B43D
	call	far ptr	_REPORT_ERROR	;+B442
	xchg	bp, word ptr ss:IDE_BP	;+B447
	mov	ds, word ptr ds:LINKER_TABLES_SEGMENT	;+B44C
	add	sp, 2	;+B450
	push	ss	;+B453
endif
	mov	bx, offset ERROR_JUMP_BUFFER	;+B454
	push	bx	;+B457
	mov	ax, M_USER_BREAK	;+B458
	push	ax	;+B45B
ifdef	IDE3
	push	ss
	pop	ds
	xchg	bp, ss:IDE_BP
	call	far ptr LONG_JUMP
	xchg	bp, ss:IDE_BP
	mov	ds, ds:LINKER_TABLES_SEGMENT
else
	OUTCALL	LONG_JUMP	;+B45C
endif
@@1:	retf	;+B472
; NOMEMORYINLINKER: (far) likewise message 3, "Out of memory"; gives back the memory first.
NOMEMORYINLINKER:	cmp	ds:COMPILER_USE, 2	;+B473
	jne	@@1	;+B478
	mov	ax, word ptr ss:TABLES_OWNER_TAG	;+B47A
	push	ax	;+B47E
ifdef	IDE3
	call	far ptr	FREE_OWNER_TAG
	mov	es, ds:LINKER_TABLES_SEGMENT
	mov	word ptr ds:LINKMODULE, 0
	mov	word ptr ds:LINKMODULE+2, 0
	mov	word ptr ds:CURRENT_FILE_NAME, 0
	mov	ax, M_OUT_OF_MEMORY
	push	ax
	call	far ptr _REPORT_ERROR
	add	sp, 2
	push	ds
	mov	bx, offset ERROR_JUMP_BUFFER
	push	bx
	mov	ax, M_OUT_OF_MEMORY
	push	ax
	push	ss
	pop	ds
	xchg	bp, ss:IDE_BP
	call	far ptr LONG_JUMP
	xchg	bp, ss:IDE_BP
	mov	ds, ds:LINKER_TABLES_SEGMENT
else
	push	ss	;+B47F
	pop	ds	;+B480
	xchg	bp, word ptr ss:IDE_BP	;+B481
	call	far ptr	FREE_OWNER_TAG	;+B486
	xchg	bp, word ptr ss:IDE_BP	;+B48B
	mov	ds, word ptr ds:LINKER_TABLES_SEGMENT	;+B490
	mov	word ptr ss:LINKMODULE, 0	;+B494
	mov	word ptr ss:LINKMODULE+2, 0	;+B49B
	mov	word ptr ss:CURRENT_FILE_NAME, 0	;+B4A2
	mov	ax, M_OUT_OF_MEMORY	;+B4A9
	push	ax	;+B4AC
	OUTCALL	_REPORT_ERROR	;+B4AD
	add	sp, 2	;+B4C3
	push	ss	;+B4C6
	mov	bx, offset ERROR_JUMP_BUFFER	;+B4C7
	push	bx	;+B4CA
	mov	ax, M_OUT_OF_MEMORY	;+B4CB
	push	ax	;+B4CE
	OUTCALL	LONG_JUMP	;+B4CF
endif
@@1:	retf	;+B4E5
; STARTLINKER: (far) the linker for the IDE. AX = 0, or the message that stopped it. COMPILER_USE is 2 meanwhile. The memory
; that it takes has owner tags of its own, so that it can be given back whatever happens; _REPORT_FATAL and the two routines
; above come back through ERROR_JUMP_BUFFER.
STARTLINKER:	push	bp	;+B4E6
	mov	bp, sp	;+B4E7
	mov	word ptr ss:IDE_BP, sp	;+B4E9
	push	si	;+B4EE
	push	di	;+B4EF
	mov	word ptr ss:LINKMODULE, 0	;+B4F0
	mov	word ptr ss:LINKMODULE+2, 0	;+B4F7
	mov	ss:LINKLIMITNUMBER, M_TOO_MANY_MESSAGES	;+B4FE
	mov	ss:COMPILER_USE, 2	;+B505
	call	far ptr	BEGINLINKERMESSAGES	;+B50B
	call	far ptr	RESET_WARNINGS_TO_DEFAULT	;+B510
	mov	ss:OUTPUT_STARTED, 0	;+B515
	mov	bx, DGROUP	;+B51B
	push	bx	;+B51E
	mov	bx, offset ERROR_JUMP_BUFFER	;+B51F
	push	bx	;+B522
	call	far ptr	SET_JUMP	;+B523
	or	ax, ax	;+B528
	je	@@2	;+B52A
	mov	ds, TABLES_SEGMENT	;+B52C
	cmp	ss:OUTPUT_STARTED, 0	;+B531
	je	@@1	;+B537
	push	ax	;+B539
	call	CLOSE_ALL_FILES	;+B53A
	call	DELETE_OUTPUT	;+B53D
	pop	ax	;+B540
@@1:	jmp	short @@3	;+B541
@@2:	call	far ptr	GET_DEFAULT_OWNER_TAG	;+B543
	mov	word ptr ss:IDE_OWNER_TAG, ax	;+B548
	call	far ptr	ALLOCATE_OWNER_TAG	;+B54C
	mov	word ptr ss:LINKER_OWNER_TAG, ax	;+B551
	push	ax	;+B555
	call	far ptr	SET_DEFAULT_OWNER_TAG	;+B556
	push	ss	;+B55B
	mov	bx, offset LINKER_TABLES_SEGMENT	;+B55C
	push	bx	;+B55F
	mov	bx, 0A000h	;+B560
	push	bx	;+B563
	call	far ptr	POOL_INIT_LOW	;+B564
	call	far ptr	ALLOCATE_OWNER_TAG	;+B569
	mov	word ptr ss:TABLES_OWNER_TAG, ax	;+B56E
	push	ax	;+B572
	call	far ptr	SET_DEFAULT_OWNER_TAG	;+B573
	mov	ds, TABLES_SEGMENT	;+B578
	call	CLEAR_TABLES	;+B57D
	call	LINK_FILES	;+B580
@@3:	cmp	ax, 0	;+B583
	jne	@@4	;+B586
	mov	al, byte ptr ds:[EXIT_CODE]	;+B588
@@4:	push	ax	;+B58B
	push	ss	;+B58C
	pop	ds	;+B58D
	mov	bp, word ptr ds:IDE_BP	;+B58E
	mov	ax, word ptr ds:TABLES_OWNER_TAG	;+B592
	push	ax	;+B595
	call	far ptr	FREE_OWNER_TAG	;+B596
	mov	ax, word ptr ds:LINKER_OWNER_TAG	;+B59B
	push	ax	;+B59E
	call	far ptr	FREE_OWNER_TAG	;+B59F
	mov	ds:COMPILER_USE, 0	;+B5A4
	mov	word ptr ds:LINKMODULE, 0	;+B5A9
	mov	word ptr ds:LINKMODULE+2, 0	;+B5AF
	push	word ptr ds:IDE_OWNER_TAG	;+B5B5
	call	far ptr	SET_DEFAULT_OWNER_TAG	;+B5B9
	pop	ax	;+B5BE
	pop	di	;+B5BF
	pop	si	;+B5C0
	pop	bp	;+B5C1
	retf	;+B5C2
; LINK_FILES: the tables are the first 0A000h bytes of the block that STARTLINKER took. What it puts in AX, BX and DX is not used (read).
LINK_FILES:	push	bp	;+B5C3
	mov	bp, sp	;+B5C4
	push	ds	;+B5C6
	cld	;+B5C7
	mov	word ptr ds:[LINK_FILES_SP], sp	;+B5C8
	mov	bx, 0A00h	;+B5CC
	mov	ds, TABLES_SEGMENT	;+B5CF
	add	bx, TABLES_SEGMENT	;+B5D4
	mov	ax, 800h	;+B5D9
	mov	dx, 0A00h	;+B5DC
	mov	word ptr ds:[TABLE_ALLOC_PTR], 9800h	;+B5DF
	mov	word ptr ds:[TABLE_ALLOC_LIMIT], 0A000h	;+B5E5
	call	RUN	;+B5EB
	call	FINISH_LINK	;+B5EE
	ret	;+B5F1
ifdef	IDE3
; LASTLINKERERROR: AX = the number of the last error message, M_USER_BREAK. The warnings are after it.
LASTLINKERERROR:	mov	ax, M_USER_BREAK
	retf
endif
CODE_END
	end
