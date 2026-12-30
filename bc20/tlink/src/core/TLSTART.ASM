; /* target: ovr323 */ /* place: CODE0 ovr323:0000 */ /* opts: /ml /m2 /dIDE */ (for BC.EXE: bc20/bc/tools/ideasm.py, for BCX.OVY: bc20/bcx/tools/ovycheck.py)
; TLSTART.ASM: the entry point, the memory and the order of the work: RUN calls the options, the memory set-up and the link.
; In the IDE only RUN and the signature are left: IDEHOST has the rest.
	include	LINKER.INC
ifndef	IDE
ifndef	TLINKX
	extrn	TABLES_START:byte	; TLDATA.ASM. match: extrn, not global, which would put its first relocation after the others
endif
endif

CODE_BEGIN
; CORE_START: the first byte of the core: '$*$*$*' and the bytes after it. Only its segment is
; used (GET_OPTIONS stores it in DATA_SEGMENT_PTR+2; STARTUP first sets that to FFFFh).
ifdef	TLINKX
; CORE_START: the first byte of the core: '$*$*$*' and the bytes after it. Only its segment is
; used by nothing here: GET_OPTIONS stores the selector 1Fh in DATA_SEGMENT_PTR+2 instead,
; after STARTUP first sets it to FFFFh.
CORE_START	db	'$*$*$*', 0, 2Eh, 5, 3, 'TLINK', 0	;=00000
; DATA_SEGMENT: the paragraph of TLINK's tables (TLBSS), loaded into DS by STARTUP and the handlers.
DATA_SEGMENT	dw	1D7h	; the selector of TLINK's tables, loaded into DS	;=00010
else
CORE_START	db	'$*$*$*'	;@00000
ifdef	TC101
ifdef	TC100
	db	0, 0Ch, 0, 3, 'TLINK', 0
else
	db	0, 0Eh, 0, 3, 'TLINK', 0
endif
else
; CORE_SIGNATURE: public in the IDE
CORE_SIGNATURE	db	0, 2Eh, 5, 3, 'TLINK', 0
endif
endif
ifndef	IDE
ifndef	TLINKX
; DATA_SEGMENT: the paragraph of TLINK's tables (TLBSS), loaded into DS by STARTUP and the handlers.
DATA_SEGMENT	dw	seg TABLES_START	; TLINK's tables (TLBSS), loaded into DS
endif
endif
; SET_DEFAULTS: the option flags' defaults: exit code 0, map file on, debug off, module
; cache on, overlays and 32-bit off, EMS on, extended memory off, DOSSEG order on; clears
; FILE_COUNT, EXTERN_LIST_TAIL, LAST_SEGMENT_ENTRY and CURRENT_MODULE_NUMBER.
SET_DEFAULTS:	mov	byte ptr ds:[EXIT_CODE], 0	;@00012
	mov	byte ptr ds:[MAP_FILE_WANTED], 1	;@00017
	mov	byte ptr ds:[DEBUG_INFO_WANTED], 0	;@0001C
	mov	byte ptr ds:[KEEP_DEBUG_RECORDS], 0	;@00021
ifdef	TL3
	mov	byte ptr ds:[OUTPUT_FILE_KIND], 0	;~00026
endif
ifndef	IDE
ifndef	TLINKX
	mov	word ptr ds:[MODULE_CACHE_ENABLED], 1	;@00026
endif
	mov	byte ptr ds:[OVERLAYS_ENABLED], 0	;@0002C
	mov	byte ptr ds:[USE32_PROCESSING], 0	;@00031
	mov	byte ptr ds:[EXT_MEMORY_ENABLED], 0	;@00036
	mov	byte ptr ds:[EMS_ENABLED], 1	;@0003B
ifdef	TC101
ifndef	TC100
	mov	word ptr ds:[FILE_COUNT], 0	;~00045
endif
endif
endif
ifdef	IDE3
	mov	byte ptr ds:[PACK_CODE_SEGMENTS], 1
	mov	word ptr ds:[FILE_COUNT], 0
endif
ifndef	TC101
	xor	ax, ax	;@00040
	mov	word ptr ds:[FILE_COUNT], ax	;@00042
	mov	word ptr ds:[EXTERN_LIST_TAIL], ax	;@00045
	mov	word ptr ds:[LAST_SEGMENT_ENTRY], ax	;@00048
	mov	word ptr ds:[CURRENT_MODULE_NUMBER], ax	;@0004B
	mov	byte ptr ds:[HONOR_DOSSEG], 1	;@0004E
endif
	ret	;@00053
; RUN: the banner, the options (GET_OPTIONS), the memory set-up, then the link itself
; (PERFORM_LINK).
RUN:	call	SET_DEFAULTS	;@00054
	mov	word ptr ds:[OUTPUT_POINTER], OUTPUT_BUFFER	;@00057
ifdef	IDE
	call	GET_OPTIONS	;+0041
else
	call	BEGIN_CONSOLE_COPY	;@0005D
endif
ifdef	IDE
	or	ax, ax	;+0044
ifdef	IDE3
	je	@@1
	xor	cx, cx
	jmp	FATAL_INLINE
else
	je	@@7	;+0046
	xor	cx, cx	;+0048
	push	cx	;+004A
	push	ax	;+004B
endif
else
	call	PUT_INLINE	;@00060
	db	14h, 'Turbo Link  Version '	;@00063
	call	PUT_INLINE	;@00078
ifdef	TC101
ifdef	TC100
	db	3, '3.0'
else
	db	4, '3.01'	;~00073
endif
else
	db	3, '4.0'	;@0007B
endif
	call	PUT_INLINE	;@0007F
ifdef	TC101
	db	47, ' Copyright (c) 1987, 1990 Borland International'	;~0007B
else
	db	') Copyright (c) 1991 Borland International'	;@00082
endif
	call	END_LINE	;@000AC
	call	END_CONSOLE	;@000AF
endif
ifdef	IDE4
	call	FATAL	;+004C
else
ifndef	TC101
	call	GET_OPTIONS	;@000B2
endif
endif
ifdef	TL3
	call	GET_OPTIONS	;~000B1
endif
ifndef	TC101
@@7:	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 1	;@000B5
	jne	@@1	;@000BA
	cmp	byte ptr ds:[FULL_DEBUG_OPTION], 0	;@000BC
	je	@@1	;@000C1
	mov	byte ptr ds:[FULL_DEBUG_OPTION], 0	;@000C3
	xor	ax, ax	;@000C8
	push	ax	;@000CA
	mov	ax, M_COM_DEBUG_IGNORED	;@000CB
	push	ax	;@000CE
	call	WARNING	;@000CF
endif
@@1:	mov	al, byte ptr ds:[FULL_DEBUG_OPTION]	;@000D2
	mov	byte ptr ds:[DEBUG_INFO_WANTED], al	;@000D5
	mov	byte ptr ds:[KEEP_DEBUG_RECORDS], al	;@000D8
ifndef	IDE
	mov	al, byte ptr ds:[USE32_PROCESSING]	;@000DB
	cbw	;@000DE
	shl	ax, 1	;@000DF
	mov	word ptr ds:[USE32_OFFSET_EXTRA], ax	;@000E1
	shl	ax, 1	;@000E4
	mov	word ptr ds:[USE32_DWORD_EXTRA], ax	;@000E6
endif
ifdef	TC101
ifndef	TC100	; 3.00 leaves it as it is
	mov	byte ptr ds:[NEW_EXE_OUTPUT], 0	;~000CB
endif
else
	cmp	byte ptr ds:[OUTPUT_PLATFORM], 0	;@000E9
	jne	@@2	;@000EE
	mov	byte ptr ds:[OUTPUT_PLATFORM], 1	;@000F0
@@2:	xor	ax, ax	;@000F5
	cmp	byte ptr ds:[OUTPUT_PLATFORM], 1	;@000F7
	je	@@3	;@000FC
	inc	ax	;@000FE
@@3:	mov	byte ptr ds:[NEW_EXE_OUTPUT], al	;@000FF
endif
	call	MAKE_FILE_TABLE	;@00102
ifdef	IDE
	inc	ss:OUTPUT_STARTED	;+0091
else
	call	INIT_MEMORY	;@00105
endif
ifndef	TC101
	call	TAKE_DEFINITION_FILE	;@00108
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 0	;@0010B
	jne	@@4	;@00110
	mov	byte ptr ds:[OUTPUT_FILE_KIND], 2	;@00112
@@4:	xor	ax, ax	;@00117
	cmp	byte ptr ds:[OUTPUT_PLATFORM], 2	;@00119
	jb	@@5	;@0011E
	inc	ax	;@00120
@@5:	mov	byte ptr ds:[NEW_EXE_OUTPUT], al	;@00121
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1	;@00124
	je	@@6	;@00129
	mov	byte ptr ds:[PACK_CODE_SEGMENTS], 0	;@0012B
endif
@@6:	call PERFORM_LINK	;@00130
	ret	;@00133
; SHUTDOWN: give back the EMS and extended memory the heap took.
ifdef	IDE
LIB_EXTENSION	db	'.lib'	;+00C2
else
SHUTDOWN:	cmp	word ptr ds:[HEAP_BANKS_STARTED], 1	;@00134
	jne	@@1	;@00139
	call	far ptr SHUTDOWN_HEAP_BANKS	;@0013B
@@1:	ret	;@00140
; MSG_NO_MEMORY: printed with int 21h/09h when DOS cannot give TLINK its 31K of tables.
MSG_NO_MEMORY	db	'Not enough memory', 0Dh, 0Ah, 24h	;@00141
; CTRL_BREAK_HANDLER (int 23h): only when the output file is being written
; (OUTPUT_IN_PROGRESS = FFh): close and delete it and give back EMS and extended memory
; (SHUTDOWN). In every case it returns with carry set, so DOS ends the program.
CTRL_BREAK_HANDLER:	push	ax	;@00155
	push	bx	;@00156
	push	dx	;@00157
	push	ds	;@00158
	mov	ds, word ptr cs:DATA_SEGMENT	;@00159
	cmp	byte ptr ds:[OUTPUT_IN_PROGRESS], 0FFh	;@0015E
	jne	@@1	;@00163
	mov	bx, word ptr ds:[OUTPUT_FILE_HANDLE]	;@00165
	call	CLOSE_FILE	;@00169
	mov	word ptr ds:[OUTPUT_FILE_HANDLE], 0FFFFh	;@0016C
	call	DELETE_OUTPUT	;@00172
	call	SHUTDOWN	;@00175
@@1:	pop	ds	;@00178
	pop	dx	;@00179
	pop	bx	;@0017A
	pop	ax	;@0017B
	stc	;@0017C
	retf	;@0017D
; INIT_MEMORY: start the far-memory heap (INIT_HEAP, with FAIL_OUT_OF_MEMORY as its hook) on
; all memory above TLINK's tables (FAIL_OUT_OF_MEMORY if that fails), then extended memory
; (INIT_EXT_BANK) when EXT_MEMORY_ENABLED (/yx) and EMS (INIT_EMS_BANK) when EMS_ENABLED (/ye,
; on by default); sets HEAP_BANKS_STARTED for SHUTDOWN.
; In TLINKX the heap gets a block of all memory that the extender gives (DOS_ALLOC_FAR with FFFFFFFFh).
INIT_MEMORY:	mov	ax, word ptr ds:[TABLE_ALLOC_PTR]	;@0017E
	add	ax, 0Fh	;@00181
	mov	cl, 4	;@00184
	shr	ax, cl	;@00186
	sub	word ptr ds:[HEAP_PARAGRAPHS], ax	;@00188
ifdef	TLINKX
	push	ss	;=00186
	pop	ds	;=00187
	mov	ax, 0FFFFh	;=00188
	push	ax	;=0018B
	mov	ax, 0FFFFh	;=0018C
	push	ax	;=0018F
	call	far ptr DOS_ALLOC_FAR	;=00190
	mov	ds, word ptr cs:DATA_SEGMENT	;=00195
	mov	ax, dx	;=0019A
	or	ax, ax	;=0019C
	je	UNUSED_FATAL_19	;=0019E
else
	mov	bx, ds	;@0018C
	add	ax, bx	;@0018E
endif
	push	ax	;@00190
	mov	ax, word ptr ds:[MEMORY_TOP_SEGMENT]	;@00191
	dec	ax	;@00194
	push	ax	;@00195
	mov	ax, 80h	;@00196
	push	ax	;@00199
	push	cs	;@0019A
	mov	ax, offset FAIL_OUT_OF_MEMORY	;@0019B
	push	ax	;@0019E
	xor	ax, ax	;@0019F
	push	ax	;@001A1
	push	ax	;@001A2
	call	far ptr INIT_HEAP	;@001A3
	and	ax, ax	;@001A8
	je	@@1	;@001AA
	jmp FAIL_OUT_OF_MEMORY	;@001AC
@@1:	cmp	byte ptr ds:[EXT_MEMORY_ENABLED], 1	;@001AF
	jne	@@2	;@001B4
	push	ax	;@001B6
	push	ax	;@001B7
	push	ax	;@001B8
	push	ax	;@001B9
	call	far ptr INIT_EXT_BANK	;@001BA
@@2:	cmp	byte ptr ds:[EMS_ENABLED], 1	;@001BF
	jne	@@3	;@001C4
	push	ax	;@001C6
	push	ax	;@001C7
	push	ax	;@001C8
	call	far ptr INIT_EMS_BANK	;@001C9
@@3:	mov	word ptr ds:[HEAP_BANKS_STARTED], 1	;@001CE
	ret	;@001D4
ifndef	TC101
; UNUSED_FATAL_19: nothing calls this (fatal message 19h).
; In TLINKX, INIT_MEMORY jumps to it when the extender gives no memory.
UNUSED_FATAL_19:	xor	ax, ax	;@001D5
	push	ax	;@001D7
	mov	ax, M_NOT_ENOUGH_MEMORY	;@001D8
	push	ax	;@001DB
	call	FATAL	;@001DC
endif
; STARTUP: keep the environment segment (DGROUP:0) and the PSP, set DS to TLINK's
; tables, install CTRL_BREAK_HANDLER.
ifdef	TLINKX
STARTUP:	mov	ax, 1A7h	;=001EF
else
ifndef	TC101
STARTUP:	mov	ax, DGROUP	;@001DF
endif
endif
ifndef	TC101
	mov	ds, ax	;@001E2
	mov	ax, word ptr es:[PSP_ENVIRONMENT]	;@001E4
	mov	word ptr ds:[DGROUP_ENV_SEGMENT], ax	;@001E8
endif
ifdef	TLINKX
	mov	ax, 1D7h	;=001FB
else
ifdef	TC101
STARTUP:	mov	ax, seg TABLES_START	;~0017B
else
	mov	ax, seg TABLES_START	;@001EB
endif
endif
	mov	ds, ax	;@001EE
	xor	ax, ax	;@001F0
	mov	byte ptr ds:[OUTPUT_IN_PROGRESS], al	;@001F2
	mov	word ptr ds:[HEAP_BANKS_STARTED], ax	;@001F5
	dec	ax	;@001F8
	mov	word ptr ds:[DATA_SEGMENT_PTR], ax	;@001F9
	mov	word ptr ds:[DATA_SEGMENT_PTR+2], ax	;@001FC
	push	ds	;@001FF
	push	cs	;@00200
	pop	ds	;@00201
	mov	dx, offset CTRL_BREAK_HANDLER	;@00202
	mov	ax, 2523h	;@00205
	int	21h	;@00208
	pop	ds	;@0020A
	mov	word ptr ds:[PSP_SEGMENT], es	;@0020B
	mov	word ptr ds:[CMDLINE_TAIL_OFFSET], 80h	;@0020F
	mov	bx, word ptr es:[PSP_MEMORY_TOP]	;@00215
	ret	;@0021A
ifndef	TC101
; CHECK_MEMORY: room for the 7AC0h bytes of tables above DS, else MSG_NO_MEMORY and exit 2;
; the rest of DOS's block is the heap's.
; TLINKX's tables are a fixed segment: the allocator starts after the 0B8C0h bytes of variables and may use 4418h more.
CHECK_MEMORY:	mov	word ptr ds:[TABLE_ALLOC_PTR], TLBSS_SIZE	;@0021B
endif
ifdef	TLINKX
	mov	ax, word ptr ds:[TABLE_ALLOC_PTR]	;=00231
	add	ax, TABLES_SIZE-TLBSS_SIZE	;=00234
	mov	word ptr ds:[TABLE_ALLOC_LIMIT], ax	;=00237
else
ifdef	TC101
CHECK_MEMORY:
endif
	mov	ax, ds	;@00221
	mov	dx, TLBSS_SIZE	;@00223
	add	dx, 0Fh	;@00226
	mov	cl, 4	;@00229
	shr	dx, cl	;@0022B
	add	ax, dx	;@0022D
	cmp	bx, ax	;@0022F
	ja	@@1	;@00231
	push	cs	;@00233
	pop	ds	;@00234
	mov	dx, offset MSG_NO_MEMORY	;@00235
	mov	ah, 9	;@00238
	int	21h	;@0023A
	mov	ax, 4C02h	;@0023C
	int	21h	;@0023F
@@1:	mov	word ptr ds:[MEMORY_TOP_SEGMENT], bx	;@00241
	sub	bx, ax	;@00245
	mov	word ptr ds:[HEAP_PARAGRAPHS], bx	;@00247
	cmp	bx, 1000h	;@0024B
	jb	@@2	;@0024F
	mov	bx, 0FFF0h	;@00251
@@2:	shl	bx, cl	;@00254
	mov	word ptr ds:[TABLE_ALLOC_LIMIT], bx	;@00256
ifdef	TC101
	mov	word ptr ds:[TABLE_ALLOC_PTR], TLBSS_SIZE	;~001E4
endif
endif
	ret	;@0025A
; CLEAR_TABLES: fill the tables with FFFFh ("none") and a few with 0.
CLEAR_TABLES:	push	ds	;@0025B
	pop	es	;@0025C
	mov	ax, 0FFFFh	;@0025D
ifdef	TLINKX
	mov	di, 1Eh	;=00240
	mov	cx, 148h	;=00243
else
	mov	di, 1Ch	;@00260
ifdef	TC101
	mov	cx, 50h	;~001F3
	sub	cx, di	;~001F6
	shr	cx, 1	;~001F8
	rep stosw	;~001FA
	mov	di, 50h	;~001FC
	mov	cx, FAR_CALL_CARRY_BYTES	;~001FF
else
	mov	cx, 146h	;@00263
endif
endif
	sub	cx, di	;@00266
	shr	cx, 1	;@00268
ifndef	TC101
	rep stosw	;@0026A
endif
ifdef	TLINKX
	mov	di, 148h	;=0024C
	mov	cx, 0A4Eh	;=0024F
else
ifndef	TC101
	mov	di, 146h	;@0026C
	mov	cx, 0C4Ch	;@0026F
endif
endif
ifndef	TC101
	sub	cx, di	;@00272
	shr	cx, 1	;@00274
endif
	rep stosw	;@00276
ifdef	TLINKX
	mov	di, 5250h	;=00258
else
ifdef	TC101
	mov	di, INPUT_BUFFER+INPUT_BUFFER_SIZE	;~00208
else
	mov	di, 344Eh	;@00278
endif
endif
	mov	cx, TLBSS_SIZE	;@0027B
	sub	cx, di	;@0027E
	shr	cx, 1	;@00280
	rep stosw	;@00282
	xor	ax, ax	;@00284
ifdef	TC101
	mov	di, 190h	;~00216
	mov	cx, 2A8h	;~00219
else
	mov	di, 290h	;@00286
	mov	cx, 3A8h	;@00289
endif
	sub	cx, di	;@0028C
	shr	cx, 1	;@0028E
	rep stosw	;@00290
	ret	;@00292
; CLOSE_FILES: close the map file and the output file.
CLOSE_FILES:	mov	bx, word ptr ds:[MAP_FILE_HANDLE]	;@00293
	call	CLOSE_FILE	;@00297
	mov	bx, word ptr ds:[OUTPUT_FILE_HANDLE]	;@0029A
	call	CLOSE_FILE	;@0029E
	ret	;@002A1
; start: the entry point (LINKER.INC has the flow).
start:	cld	;@002A2
	call	STARTUP	;@002A3
	call	CHECK_MEMORY	;@002A6
	call	CLEAR_TABLES	;@002A9
	call	RUN	;@002AC
	call	CLOSE_FILES	;@002AF
	call	SHUTDOWN	;@002B2
	mov	al, byte ptr ds:[EXIT_CODE]	;@002B5
	mov	ah, 4Ch	;@002B8
	int	21h	;@002BA
; LIB_EXTENSION: the default extension of a library.
LIB_EXTENSION	db	'.lib'	;@002BC
; FAIL_OUT_OF_MEMORY: the heap's hook: report what TLINK holds (DATA_REPORT) and stop with
; fatal message 3.
ifdef	TC101
FAIL_OUT_OF_MEMORY:	call	FATAL_INLINE	;~00250
	db	17, 'Not enough memory'	;~00253
else
FAIL_OUT_OF_MEMORY:	mov	ds, word ptr cs:DATA_SEGMENT	;@002C0
	call	DATA_REPORT	;@002C5
	xor	ax, ax	;@002C8
	push	ax	;@002CA
	mov	ax, M_OUT_OF_MEMORY	;@002CB
	push	ax	;@002CE
	call	FATAL	;@002CF
endif
; DOS_CALL: int 21h; on an error, fatal message 4 (DOS error) with the code.
DOS_CALL:	push	bx	;@002D2
	int	21h	;@002D3
	pop	bx	;@002D5
	cld	;@002D6
ifdef	TC101
	jb	@@2	;~0026A
else
	jb	@@1	;@002D7
endif
	ret	;@002D9
ifdef	TC101
@@2:	mov	ds, word ptr TABLES_SEGMENT	;~0026D
	call	BEGIN_CONSOLE_COPY	;~00272
	call	PUT_INLINE	;~00275
	db	15, 'DOS error, ax= '	;~00278
	call	PRINT_DECIMAL	;~00288
	call	CLOSE_LINE	;~0028B
	call	FATAL_INLINE	;~0028E
	db	1, 0	;~00291
else
@@1:	push	ax	;@002DA
	mov	cx, 2	;@002DB
	push	cx	;@002DE
	mov	ax, M_DOS_ERROR	;@002DF
	push	ax	;@002E2
	call	FATAL	;@002E3
endif
; CLOSE_FILE: close handle BX unless it is 0 or FFFFh.
CLOSE_FILE:	or	bx, bx	;@002E6
	je	@@1	;@002E8
	cmp	bx, -1	;@002EA
	je	@@1	;@002ED
	mov	ah, 3Eh	;@002EF
	call	DOS_CALL	;@002F1
@@1:	ret	;@002F4
; DOS_CALL_FULL: as DOS_CALL; a write (AH=40h) must write all CX bytes (else fatal 2,
; disk full).
DOS_CALL_FULL:	cmp	ah, 40h	;@002F5
	jne	DOS_CALL	;@002F8
	call	DOS_CALL	;@002FA
	cmp	ax, cx	;@002FD
	je	@@1	;@002FF
ifdef	TC101
	call	FATAL_INLINE	;~002AE
	db	24, 'Write failed, disk full?'	;~002B1
else
	xor	cx, cx	;@00301
	push	cx	;@00303
	mov	ax, M_WRITE_FAILED	;@00304
	push	ax	;@00307
	call	FATAL	;@00308
endif
@@1:	ret	;@0030B
; OPEN_INPUT: int 21h open/create; when DOS is out of handles (error 4), close a cached
; input file (CLOSE_CACHED_FILES) and try again; other errors are fatal 1 (can't open).
OPEN_INPUT:	push	ax	;@0030C
	push	cx	;@0030D
	push	dx	;@0030E
	int	21h	;@0030F
	pop	dx	;@00311
	pop	cx	;@00312
	pop	bx	;@00313
	cld	;@00314
	jb	@@1	;@00315
	ret	;@00317
@@1:	cmp	ax, 4	;@00318
	jne	@@2	;@0031B
	push	bx	;@0031D
	push	cx	;@0031E
	push	ds	;@0031F
	mov	ds, word ptr cs:DATA_SEGMENT	;@00320
	call	CLOSE_CACHED_FILES	;@00325
	pop	ds	;@00328
	pop	cx	;@00329
	pop	ax	;@0032A
	jae	OPEN_INPUT	;@0032B
@@2:	push	ds	;@0032D
ifdef	TC101
	call	BEGIN_CONSOLE_COPY	;~002ED
	call	PUT_INLINE	;~002F0
	db	20, 'Unable to open file '	;~002F3
	pop	ds	;~00308
	mov	si, dx	;~00309
	call	PUT_ZERO_STRING	;~0030B
	mov	ax, word ptr TABLES_SEGMENT	;~0030E
	mov	ds, ax	;~00312
	call	CLOSE_LINE	;~00314
	call	FATAL_INLINE	;~00317
	db	1, 0	;~0031A
else
	push	dx	;@0032E
	mov	ax, 4	;@0032F
	push	ax	;@00332
	mov	ax, M_CANT_OPEN_FILE	;@00333
	push	ax	;@00336
	call	FATAL	;@00337
endif
; FILE_SIZE: the size of file DS:DX (find first) in DX:AX.
FILE_SIZE:	push	bx	;@0033A
	push	cx	;@0033B
	mov	ah, 4Eh	;@0033C
	xor	cx, cx	;@0033E
	int	21h	;@00340
	jb	@@2	;@00342
	mov	ah, 2Fh	;@00344
	int	21h	;@00346
	mov	ax, word ptr es:[bx+DTA_FILE_SIZE]	;@00348
	mov	dx, word ptr es:[bx+DTA_FILE_SIZE+2]	;@0034C
@@1:	pop	cx	;@00350
	pop	bx	;@00351
	ret	;@00352
@@2:	xor	ax, ax	;@00353
	cwd	;@00355
	jmp	@@1	;@00356
endif
CODE_END
ifdef	IDE
ENTRY_POINT	equ	<>
else
ENTRY_POINT	equ	<start>
endif
	end	ENTRY_POINT
