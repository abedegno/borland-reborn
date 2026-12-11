	.286
	locals
	include	DGROUP.INC
; The DGROUP names this module uses (link-time addresses from M7; see DGROUP.INC).
	extrn	DATA_OFFSET:abs, DATA_RUN_END:abs, DATA_RUN_START:abs, DATA_SEGMENT_INDEX:abs, DEBUG_STREAM_BLOCK:abs, DEBUG_STREAM_HANDLERS:abs
	extrn	ERRORS_TO_REPORT:abs, ERROR_PRINT_ROUTINE:abs, KIND_ITEM_WRITTEN:abs, LIDATA_BLOCK_HEADER:abs, LIDATA_LEAF_HEADER:abs, LIDATA_RECORD_OPEN:abs
	extrn	LINES_RECORD_OPEN:abs, LINE_GROUP:abs, LINE_NUMBER:abs, LINE_OFFSET:abs, LINE_SEGMENT:abs, LINE_SOURCE_FILE:abs
	extrn	MAX_RECORDED_ERRORS:abs, MAX_RECORDED_MESSAGES:abs, NEXT_TYPE_INDEX:abs, OBJ_DATA_BLOCK:abs, OBJ_ITEM_HEAD:abs, OBJ_ITEM_TAIL:abs
	extrn	OBJ_POOL_LEFT:abs, OBJ_POOL_SEG:abs, OPTION_FLAGS:abs, PASS_FLAGS:abs, QDEBUG_MODULE_SET:abs, RECORDED_ERROR_COUNT:abs
	extrn	RECORDED_MESSAGE_COUNT:abs, SORTED_SEGMENT_HEAD:abs, SORTED_SEGMENT_TAIL:abs, THEADR_TEXT_PTR:abs
	extrn	WRITE_DOSSEG:near
	extrn	WRITE_TYPEDEF:near
	extrn	WRITE_TYPEDEF_2:near
	extrn	WRITE_TYPEDEF_3:near
	extrn	WRITE_TYPEDEF_5:near
	extrn	WRITE_TYPEDEF_6:near
	extrn	WRITE_TYPEDEF_7:near
CODE0	segment byte public 'CODE'
CODE0	ends
DATA	segment byte public 'DATA'
DATA	ends
BSS	segment byte public 'BSS'
BSS	ends
DGROUP	group	DATA,BSS
	public	ERROR_REPORT
	public	STRUCTURE_SIZE
	public	STRUCTURE_TYPE
	public	APPEND_SOURCE_PLACE
	public	APPEND_HEX_WORD
	public	APPEND_ES_STRING
	public	APPEND_STRING_BX
	public	APPEND_TRIMMED
	public	COUNT_ERROR
	public	PRINT_ERROR
	public	OBJ_INIT
	public	NEW_OBJ_RECORD_FIELD
	public	NEW_OBJ_STRUC_MEMBER
	public	NEW_OBJ_STRUC_TYPE
	public	NEW_OBJ_UNION_TYPE
	public	STREAM_NOTE_LINE
	public	DEBUG_ENTRY_COMMENT
	public	DEBUG_ENTRY_LOCALS
	public	DEBUG_ENTRY_LOCALS_2
	public	DEBUG_ENTRY_LOCALS_3
	public	DEBUG_ENTRY_BEGIN_SCOPE
	public	DEBUG_ENTRY_END_SCOPE
	public	DEBUG_ENTRY_COMMENT_END
	public	STREAM_NOTE_QDEBUG_LINE
	public	NEW_OBJ_DOSSEG
	public	NEW_OBJ_INCLUDELIB
	public	NEW_OBJ_DEPENDENCY
	public	NEW_OBJ_MODULE
	public	NEW_OBJ_GROUP
	public	NEW_OBJ_SEGMENT
	public	NEW_OBJ_EXTERN
	public	NEW_OBJ_COMM
	public	NEW_OBJ_PUBLIC
	public	NEW_OBJ_PUBLIC_REF
	public	NEW_OBJ_PUBLICDLL
	public	NEW_OBJ_LOCALS
	public	NEW_OBJ_LOCALS_2
	public	NEW_OBJ_LOCALS_3
	public	NEW_OBJ_MODEND
	public	FLUSH_ALL_SEGMENTS
	public	FLUSH_ALL_SEGMENTS_2
	public	SEGMENT_MOVE_TO
	public	SEGMENT_ORG_ENTRY
	public	NEW_DUP_ENTRY
	public	NEW_DATA_ENTRY
	public	NEW_OBJ_ARRAY_TYPE
	public	NEW_OBJ_NEAR_PTR_TYPE
	public	NEW_OBJ_FAR_PTR_TYPE
	public	NEW_OBJ_NEAR32_PTR_TYPE
	public	NEW_OBJ_FAR32_PTR_TYPE
	public	NEW_TYPE_INDEXES
	public	RESERVE_ENTRY
	public	STORE_DATA_BYTES
	public	TRIM_PENDING_DATA
	public	NOTE_DATA_FIXUP
	public	GROUP_ADD_SEGMENT
	public	OBJ_FREE_ALL
	public	FAR_FREE_OBJ_CHILDREN
	public	OBJ_NEXT_PASS
	public	OBJ_FREE_POOL
	public	WRITE_OBJECT_MODULE
	public	FAR_OBJ_FILE_DONE
	public	STREAM_BEGIN_SCOPE
	public	STREAM_COMMENT
	public	STREAM_COMMENT_END
	public	STREAM_END_SCOPE
	public	STREAM_LINE
	public	STREAM_LINE_STEP
	public	STREAM_LOCALS
	public	STREAM_LOCALS_2
	public	STREAM_LOCALS_3
	extrn	MUL_32_RESULT:near
	extrn	FREE_BLOCK:near
	extrn	ALLOC_BLOCK:near
	extrn	HANDLE_ADDRESS:near
	extrn	SOURCE_FILE_LINE:near
	extrn	ERROR_REPORT_FAR:far
	extrn	ERROR_SOURCE_LINE:near
	extrn	FORMAT_ERROR:near
	extrn	OBJ_FILE_INIT:near
	extrn	OBJ_FILE_DONE:near
	extrn	OBJ_FILE_CLOSE:near
	extrn	WRITE_THEADR:near
	extrn	WRITE_EMPTY_LNAMES:near
	extrn	WRITE_THEADR_TEXT:near
	extrn	WRITE_DEBUG_VERSION:near
	extrn	WRITE_PASS_SEPARATOR:near
	extrn	WRITE_INCLUDELIB:near
	extrn	WRITE_DEPENDENCY:near
	extrn	WRITE_SOURCE_FILE:near
	extrn	WRITE_EXTERNAL_TYPE:near
	extrn	WRITE_PUBLIC_TYPE:near
	extrn	CLEAR_PENDING_RECORD:near
	extrn	WRITE_LINNUM_ENTRY:near
	extrn	FLUSH_PENDING_RECORD:near
	extrn	WRITE_HEX_BYTES:near
	extrn	WRITE_BEGIN_SCOPE:near
	extrn	WRITE_END_SCOPE_3:near
	extrn	WRITE_LOCALS:near
	extrn	WRITE_LOCALS_2:near
	extrn	WRITE_LOCALS_3:near
	extrn	WRITE_COMPILE_PARAMS:near
	extrn	WRITE_TYPEDEF_8:near
	extrn	WRITE_RECORD_FIELD:near
	extrn	WRITE_STRUC_MEMBER:near
	extrn	END_STRUC_MEMBERS:near
	extrn	WRITE_GRPDEF:near
	extrn	WRITE_GROUP_MEMBER:near
	extrn	END_GROUP_RECORD:near
	extrn	WRITE_LNAMES_SEGDEF:near
	extrn	END_EXTDEF:near
	extrn	WRITE_EXTDEF:near
	extrn	CLEAR_BEFORE_COMDEF:near
	extrn	WRITE_COMDEF:near
	extrn	WRITE_EXPDEF:near
	extrn	WRITE_PUBDEF:near
	extrn	WRITE_LPUBDEF:near
	extrn	WRITE_LIDATA_BEGIN:near
	extrn	WRITE_LIDATA_REPEAT:near
	extrn	WRITE_LIDATA_BYTES:near
	extrn	WRITE_LIDATA_ZEROS:near
	extrn	END_LIDATA_RECORD:near
	extrn	WRITE_LEDATA_BEGIN:near
	extrn	LEDATA_PUT_BYTES:near
	extrn	WRITE_LEDATA_END:near
	extrn	LIDATA_HEADER_SIZES:near
	extrn	WRITE_FIXUP:near
	extrn	WRITE_MODEND:near

CODE0	segment byte public 'CODE'
	assume	cs:CODE0
; ERROR_REPORT: report the error CX at the current line through ERROR_REPORT_FAR, with DI and DX
; as its operands for the message. CX holds the message number in its low bits. 4000h marks a
; fatal error, which is always recorded. 8000h marks a warning: it is not counted as an error, and
; it does not stop later errors on the same line from being recorded.
ERROR_REPORT:	call	far ptr ERROR_REPORT_FAR	;@03208
	ret	;@0320D
; FAR_MUL_32_RESULT: a far entry (call and RETF) to MUL_32_RESULT.
FAR_MUL_32_RESULT:	call	MUL_32_RESULT	;@0320E
	retf	;@03211
; STRUCTURE_SIZE: DX:AX = the size of a structure, read from its object data list AX (+10h, +12h).
; AX is the STRUCD_ITEM that STRUC_DATA_ITEM returns, not the structure symbol.
STRUCTURE_SIZE:	mov	es, ax	;@03212
	mov	ax, word ptr es:[STRUC_SIZE]	;@03214
	mov	dx, word ptr es:[STRUC_SIZE_HIGH]	;@03218
	ret	;@0321D
; STRUCTURE_TYPE: BX = the debug type index of a structure, read from its object data list AX
; (+14h, given by NEW_DATA_ENTRY). AX is the STRUCD_ITEM that STRUC_DATA_ITEM returns, not the
; structure symbol.
STRUCTURE_TYPE:	mov	es, ax	;@0321E
	mov	bx, word ptr es:[STRUC_TYPE]	;@03220
	ret	;@03225
CODE0	ends

C0F9B	segment byte public 'CODE'
	assume	cs:C0F9B
; APPEND_SOURCE_PLACE: append to the message line at [BX] the zero-ended name at ES:DI, then "(n)
; " where n is AX+1 (AX is a zero-based line), or ": " when ES is DGROUP (the "Command line" text
; from SOURCE_CONTEXT_NAME). BX is left past the text.
APPEND_SOURCE_PLACE:	mov	cx, ax	;@121FD
	mov	si, di	;@121FF
	call	APPEND_ES_STRING	;@12201
	mov	ax, es	;@12204
	mov	si, ds	;@12206
	cmp	ax, si	;@12208
	mov	al, 3Ah	;@1220A
	je	@@1	;@1220C
	mov	byte ptr [bx], 28h	;@1220E
	inc	bx	;@12211
	mov	ax, cx	;@12212
	inc	ax	;@12214
	call	APPEND_DECIMAL	;@12215
	mov	al, 29h	;@12218
@@1:	mov	byte ptr [bx], al	;@1221A
	inc	bx	;@1221C
	mov	byte ptr [bx], 20h	;@1221D
	inc	bx	;@12220
	ret	;@12221
; APPEND_HEX_WORD, APPEND_DECIMAL: AX in hex, or in decimal, at [BX] on.
APPEND_HEX_WORD:	xchg	al, ah	;@12222
	call	@@1	;@12224
	mov	al, ah	;@12227
@@1:	mov	ch, al	;@12229
	mov	cl, 4	;@1222B
	shr	al, cl	;@1222D
	call	@@2	;@1222F
	mov	al, ch	;@12232
	and	al, 0Fh	;@12234
@@2:	add	al, 30h	;@12236
	cmp	al, 39h	;@12238
	jbe	@@3	;@1223A
	add	al, 7	;@1223C
@@3:	mov	byte ptr [bx], al	;@1223E
	inc	bx	;@12240
	ret	;@12241
APPEND_DECIMAL:	mov	ch, 30h	;@12242
	mov	si, 2710h	;@12244
	call	@@1	;@12247
	mov	si, 3E8h	;@1224A
	call	@@1	;@1224D
	mov	si, 64h	;@12250
	call	@@1	;@12253
	mov	si, 0Ah	;@12256
	call	@@1	;@12259
	mov	si, 1	;@1225C
	mov	ch, 0FFh	;@1225F
@@1:	mov	cl, 2Fh	;@12261
@@2:	inc	cl	;@12263
	sub	ax, si	;@12265
	jae	@@2	;@12267
	add	ax, si	;@12269
	cmp	cl, ch	;@1226B
	je	@@3	;@1226D
	mov	ch, 0FFh	;@1226F
	mov	byte ptr [bx], cl	;@12271
	inc	bx	;@12273
@@3:	ret	;@12274
; APPEND_ES_STRING, APPEND_STRING_BX: copy the zero-ended string at ES:SI (or DS:SI) to [BX] on,
; BX left at its end (for building a message line).
APPEND_ES_STRING:	mov	al, byte ptr es:[si]	;@12275
	and	al, al	;@12278
	je	APPEND_STRING_BX_RET	;@1227A
	mov	byte ptr [bx], al	;@1227C
	inc	bx	;@1227E
	inc	si	;@1227F
	jmp	APPEND_ES_STRING	;@12280
APPEND_STRING_BX:	mov	al, byte ptr [si]	;@12282
	and	al, al	;@12284
	je	APPEND_STRING_BX_RET	;@12286
	mov	byte ptr [bx], al	;@12288
	inc	bx	;@1228A
	inc	si	;@1228B
	jmp	APPEND_STRING_BX	;@1228C
; APPEND_STRING_BX_RET: return: a jump island placed after APPEND_STRING_BX.
APPEND_STRING_BX_RET:	ret	;@1228E
; APPEND_TRIMMED: the CX characters at ES:DI to [BX] on, without leading blanks, controls as
; blanks.
APPEND_TRIMMED:	jcxz	@@4	;@1228F
@@1:	mov	al, byte ptr es:[di]	;@12291
	cmp	al, 21h	;@12294
	jae	@@3	;@12296
	inc	di	;@12298
	loop	@@1	;@12299
	ret	;@1229B
@@2:	mov	al, byte ptr es:[di]	;@1229C
	cmp	al, 20h	;@1229F
	jae	@@3	;@122A1
	mov	al, 20h	;@122A3
@@3:	mov	byte ptr [bx], al	;@122A5
	inc	bx	;@122A7
	inc	di	;@122A8
	loop	@@2	;@122A9
@@4:	ret	;@122AB
; COUNT_ERROR: count the error record ES. RECORDED_MESSAGE_COUNT goes up by one, and so does
; RECORDED_ERROR_COUNT unless ERR_CODE has 8000h (a warning). Each count is kept no higher than
; its most allowed (MAX_RECORDED_MESSAGES, MAX_RECORDED_ERRORS).
COUNT_ERROR:	inc	word ptr ds:[RECORDED_MESSAGE_COUNT]	;@122AC
	mov	ax, word ptr ds:[MAX_RECORDED_MESSAGES]	;@122B0
	cmp	ax, word ptr ds:[RECORDED_MESSAGE_COUNT]	;@122B3
	jae	@@1	;@122B7
	mov	word ptr ds:[RECORDED_MESSAGE_COUNT], ax	;@122B9
@@1:	test	word ptr es:[ERR_CODE], 8000h	;@122BC
	jne	@@2	;@122C3
	inc	word ptr ds:[RECORDED_ERROR_COUNT]	;@122C5
	mov	ax, word ptr ds:[MAX_RECORDED_ERRORS]	;@122C9
	cmp	ax, word ptr ds:[RECORDED_ERROR_COUNT]	;@122CC
	jae	@@2	;@122D0
	mov	word ptr ds:[RECORDED_ERROR_COUNT], ax	;@122D2
@@2:	ret	;@122D5
; PRINT_ERROR: one recorded error: its source line under /z, then the message line, through
; the routine at [4EE2h].
PRINT_ERROR:	test	word ptr ds:[OPTION_FLAGS], 2000h	;@122D6
	je	@@1	;@122DC
	call	ERROR_SOURCE_LINE	;@122DE
	mov	bx, ERRORS_TO_REPORT+2	;@122E1
	mov	cx, 0FFFFh	;@122E4
	sub	di, bx	;@122E7
	push	es	;@122E9
	call	word ptr ds:[ERROR_PRINT_ROUTINE]	;@122EA
	pop	es	;@122EE
@@1:	call	FORMAT_ERROR	;@122EF
	push	di	;@122F2
	push	word ptr es:[ERR_CODE]	;@122F3
	mov	ax, word ptr es:[ERR_LINE]	;@122F8
	mov	dx, word ptr es:[ERR_SOURCE]	;@122FC
	push	cs	;@12301
	call	SOURCE_FILE_LINE	;@12302
	pop	cx	;@12305
	pop	di	;@12306
	mov	bx, ERRORS_TO_REPORT+2	;@12307
	sub	di, bx	;@1230A
	jmp	word ptr ds:[ERROR_PRINT_ROUTINE]	;@1230C
; OBJ_INIT: an empty object module.
OBJ_INIT:	xor	ax, ax	;@12310
	mov	word ptr ds:[OBJ_POOL_LEFT], ax	;@12312
	mov	word ptr ds:[OBJ_ITEM_HEAD], ax	;@12315
	mov	word ptr ds:[OBJ_ITEM_TAIL], ax	;@12318
	mov	word ptr ds:[OBJ_DATA_BLOCK], ax	;@1231B
	mov	word ptr ds:[DEBUG_STREAM_BLOCK], ax	;@1231E
	mov	word ptr ds:[LINE_SEGMENT], ax	;@12321
	mov	word ptr ds:[NEXT_TYPE_INDEX], 1Fh	;@12324
	retf	;@1232A
; NEW_OBJ_RECORD_FIELD, NEW_OBJ_STRUC_MEMBER, NEW_OBJ_STRUC_TYPE, NEW_OBJ_UNION_TYPE: object items
; for Turbo Debugger's type information: a record's field (kind 18h), a structure's member (17h), a
; structure or record type (19h), a union type (1Ah).
NEW_OBJ_RECORD_FIELD:	call	NEW_OBJ_ITEM	;@1232B
	mov	byte ptr es:[OBJ_KIND], 18h	;@1232E
	mov	byte ptr es:[OFLD_WIDTH], bl	;@12334
	mov	word ptr es:[OBJ_INDEX], bp	;@12339
	retf	;@1233E
NEW_OBJ_STRUC_MEMBER:	call	NEW_OBJ_ITEM	;@1233F
	mov	byte ptr es:[OBJ_KIND], 17h	;@12342
	mov	word ptr es:[OMEM_OFFSET], si	;@12348
	mov	word ptr es:[OMEM_OFFSET_HIGH], di	;@1234D
	mov	word ptr es:[OBJ_INDEX], bp	;@12352
	retf	;@12357
NEW_OBJ_STRUC_TYPE:	call	NEW_OBJ_ITEM	;@12358
	mov	byte ptr es:[OBJ_KIND], 19h	;@1235B
	mov	word ptr es:[OSTR_SIZE], si	;@12361
	mov	word ptr es:[OSTR_SIZE_HIGH], di	;@12366
	mov	word ptr es:[OBJ_INDEX], bp	;@1236B
	retf	;@12370
NEW_OBJ_UNION_TYPE:	call	NEW_OBJ_ITEM	;@12371
	mov	byte ptr es:[OBJ_KIND], 1Ah	;@12374
	mov	word ptr es:[OSTR_SIZE], si	;@1237A
	mov	word ptr es:[OSTR_SIZE_HIGH], di	;@1237F
	mov	word ptr es:[OBJ_INDEX], bp	;@12384
	retf	;@12389
; STREAM_NOTE_LINE, STREAM_NOTE_QDEBUG_LINE: a line number noted: STREAM_NOTE_LINE in the line
; stream (DEBUG_STREAM_BLOCK, items of kind 4): a full entry (a 0 byte, file, segment, group,
; offset as two words, line) or, when the file, segment and group are the same and the line is
; 1-0Fh and the offset 0-0Fh past the last, one byte (line step << 4 | offset step), nothing when
; the line is unchanged; STREAM_NOTE_QDEBUG_LINE (below) in the debug entry stream.
STREAM_NOTE_LINE:	cmp	word ptr ds:[DEBUG_STREAM_BLOCK], 0	;@1238A
	je	@@5	;@1238F
@@1:	cmp	cx, word ptr ds:[LINE_SEGMENT]	;@12391
	jne	@@8	;@12395
	cmp	bp, word ptr ds:[LINE_GROUP]	;@12397
	jne	@@8	;@1239B
	cmp	ax, word ptr ds:[LINE_SOURCE_FILE]	;@1239D
	jne	@@8	;@123A1
	sub	di, word ptr ds:[LINE_NUMBER]	;@123A3
	je	@@4	;@123A7
	cmp	di, 0Fh	;@123A9
	ja	@@7	;@123AC
	sub	bx, word ptr ds:[LINE_OFFSET]	;@123AE
	sbb	dx, word ptr ds:[LINE_OFFSET+2]	;@123B2
	jne	@@6	;@123B6
	cmp	bx, 0Fh	;@123B8
	ja	@@6	;@123BB
	add	word ptr ds:[LINE_NUMBER], di	;@123BD
	add	word ptr ds:[LINE_OFFSET], bx	;@123C1
	adc	word ptr ds:[LINE_OFFSET+2], dx	;@123C5
	mov	ax, di	;@123C9
	mov	cl, 4	;@123CB
	shl	al, cl	;@123CD
	or	al, bl	;@123CF
@@2:	mov	es, word ptr ds:[DEBUG_STREAM_BLOCK]	;@123D1
	mov	di, word ptr es:[SENT_USED]	;@123D5
	cmp	di, 3FFh	;@123DA
	ja	@@10	;@123DE
	stosb	;@123E0
@@3:	mov	word ptr es:[SENT_USED], di	;@123E1
@@4:	retf	;@123E6
@@5:	push	ax	;@123E7
	call	@@12	;@123E8
	pop	ax	;@123EB
	jmp	@@1	;@123EC
@@6:	add	bx, word ptr ds:[LINE_OFFSET]	;@123EE
	adc	dx, word ptr ds:[LINE_OFFSET+2]	;@123F2
@@7:	add	di, word ptr ds:[LINE_NUMBER]	;@123F6
@@8:	mov	word ptr ds:[LINE_SOURCE_FILE], ax	;@123FA
	mov	word ptr ds:[LINE_SEGMENT], cx	;@123FD
	mov	word ptr ds:[LINE_GROUP], bp	;@12401
	mov	word ptr ds:[LINE_OFFSET], bx	;@12405
	mov	word ptr ds:[LINE_OFFSET+2], dx	;@12409
	mov	word ptr ds:[LINE_NUMBER], di	;@1240D
@@9:	push	di	;@12411
	push	ax	;@12412
	mov	es, word ptr ds:[DEBUG_STREAM_BLOCK]	;@12413
	mov	di, word ptr es:[SENT_USED]	;@12417
	cmp	di, 3F3h	;@1241C
	ja	@@11	;@12420
	xor	al, al	;@12422
	stosb	;@12424
	pop	ax	;@12425
	stosw	;@12426
	mov	ax, cx	;@12427
	stosw	;@12429
	mov	ax, bp	;@1242A
	stosw	;@1242C
	mov	ax, bx	;@1242D
	stosw	;@1242F
	mov	ax, dx	;@12430
	stosw	;@12432
	pop	ax	;@12433
	stosw	;@12434
	jmp	@@3	;@12435
@@10:	push	ax	;@12437
	call	OBJ_DATA_CLOSE_2	;@12438
	call	@@12	;@1243B
	pop	ax	;@1243E
	jmp	@@2	;@1243F
@@11:	push	cx	;@12441
	push	dx	;@12442
	call	OBJ_DATA_CLOSE_2	;@12443
	pop	dx	;@12446
	pop	cx	;@12447
	call	@@12	;@12448
	pop	ax	;@1244B
	pop	di	;@1244C
	jmp	@@9	;@1244D
@@12:	push	cx	;@1244F
	push	dx	;@12450
	mov	dx, 40h	;@12451
	call	OBJ_ALLOC	;@12454
	pop	dx	;@12457
	pop	cx	;@12458
	mov	word ptr ds:[DEBUG_STREAM_BLOCK], ax	;@12459
	push	es	;@1245C
	mov	es, ax	;@1245D
	mov	byte ptr es:[OBJ_KIND], 4	;@1245F
	mov	byte ptr es:[SENT_PARAS], 40h	;@12465
	mov	word ptr es:[SENT_USED], 8	;@1246B
	pop	es	;@12472
	ret	;@12473
; DEBUG_ENTRY_COMMENT, DEBUG_ENTRY_LOCALS, DEBUG_ENTRY_LOCALS_2, DEBUG_ENTRY_LOCALS_3,
; DEBUG_ENTRY_BEGIN_SCOPE, DEBUG_ENTRY_END_SCOPE, DEBUG_ENTRY_COMMENT_END: entries of the debug
; entry stream (object items of kind 5, written by WRITE_DEBUG_STREAMS through
; DEBUG_STREAM_HANDLERS), by kind (the entry's first byte): 0 a ?DEBUG C record's text (handle AX,
; length CL), 1 its end, 4 a scope begins, 5 a scope ends, 6-8 local symbols.
DEBUG_ENTRY_COMMENT:	push	ax	;@12474
	push	cx	;@12475
	mov	cx, 4	;@12476
	call	OBJ_DATA_ROOM	;@12479
	pop	cx	;@1247C
	pop	bx	;@1247D
	mov	al, 0	;@1247E
	stosb	;@12480
	mov	ax, bx	;@12481
	stosw	;@12483
	mov	al, cl	;@12484
	stosb	;@12486
	retf	;@12487
DEBUG_ENTRY_LOCALS:	push	di	;@12488
	push	cx	;@12489
	push	ax	;@1248A
	mov	cx, 0Fh	;@1248B
	call	OBJ_DATA_ROOM	;@1248E
	mov	al, 6	;@12491
	stosb	;@12493
	pop	ax	;@12494
	stosw	;@12495
	pop	ax	;@12496
	stosw	;@12497
	mov	ax, bp	;@12498
	stosw	;@1249A
	mov	ax, dx	;@1249B
	stosw	;@1249D
	mov	ax, bx	;@1249E
	stosw	;@124A0
	mov	ax, si	;@124A1
	stosw	;@124A3
	pop	ax	;@124A4
	stosw	;@124A5
	retf	;@124A6
DEBUG_ENTRY_LOCALS_2:	push	di	;@124A7
	push	cx	;@124A8
	push	ax	;@124A9
	mov	cx, 0Ah	;@124AA
	call	OBJ_DATA_ROOM	;@124AD
	mov	al, 7	;@124B0
	stosb	;@124B2
	pop	ax	;@124B3
	stosw	;@124B4
	pop	ax	;@124B5
	stosb	;@124B6
	mov	ax, bp	;@124B7
	stosw	;@124B9
	mov	ax, si	;@124BA
	stosw	;@124BC
	pop	ax	;@124BD
	stosw	;@124BE
	retf	;@124BF
DEBUG_ENTRY_LOCALS_3:	push	cx	;@124C0
	push	ax	;@124C1
	mov	cx, 6	;@124C2
	call	OBJ_DATA_ROOM	;@124C5
	mov	al, 8	;@124C8
	stosb	;@124CA
	pop	ax	;@124CB
	stosw	;@124CC
	pop	ax	;@124CD
	stosb	;@124CE
	mov	ax, bp	;@124CF
	stosw	;@124D1
	retf	;@124D2
; DEBUG_ENTRY_BEGIN_SCOPE: an entry of kind 4, a scope begins (?DEBUG B, or a PROC with /zi:
; SET_LOCAL_SCOPE_PROC): the data list AX (CURRENT_DATA_LIST) and the location BX:DX; far.
DEBUG_ENTRY_BEGIN_SCOPE:	push	ax	;@124D3
	mov	cx, 7	;@124D4
	call	OBJ_DATA_ROOM	;@124D7
	pop	cx	;@124DA
	mov	al, 4	;@124DB
	stosb	;@124DD
	mov	ax, cx	;@124DE
	stosw	;@124E0
	mov	ax, bx	;@124E1
	stosw	;@124E3
	mov	ax, dx	;@124E4
	stosw	;@124E6
	retf	;@124E7
; DEBUG_ENTRY_END_SCOPE: an entry of kind 5, a scope ends (?DEBUG E, or ENDP: CLOSE_PROCEDURE):
; the location BX:DX; far.
DEBUG_ENTRY_END_SCOPE:	mov	cx, 5	;@124E8
	call	OBJ_DATA_ROOM	;@124EB
	mov	al, 5	;@124EE
	stosb	;@124F0
	mov	ax, bx	;@124F1
	stosw	;@124F3
	mov	ax, dx	;@124F4
	stosw	;@124F6
	retf	;@124F7
; DEBUG_ENTRY_COMMENT_END: a one-byte entry of kind 1 in the debug entry stream (OBJ_DATA_ROOM).
; It marks the end of a ?DEBUG C record (QDEBUG_DATA_ENTRY), where STREAM_COMMENT_END finishes the
; record; far.
DEBUG_ENTRY_COMMENT_END:	mov	cx, 1	;@124F8
	call	OBJ_DATA_ROOM	;@124FB
	mov	al, 1	;@124FE
	stosb	;@12500
	retf	;@12501
; STREAM_NOTE_QDEBUG_LINE: a ?DEBUG line DI at BX:DX in segment CX, group BP: a step of kind 3 when
; close to the
; last line ([LINE_NUMBER], [LINE_OFFSET]), else a full entry of kind 2; far.
STREAM_NOTE_QDEBUG_LINE:	cmp	cx, word ptr ds:[LINE_SEGMENT]	;@12502
	jne	@@2	;@12506
	cmp	bp, word ptr ds:[LINE_GROUP]	;@12508
	jne	@@2	;@1250C
	mov	ax, di	;@1250E
	sub	ax, word ptr ds:[LINE_NUMBER]	;@12510
	cmp	ax, 100h	;@12514
	jae	@@2	;@12517
	sub	bx, word ptr ds:[LINE_OFFSET]	;@12519
	sbb	dx, word ptr ds:[LINE_OFFSET+2]	;@1251D
	jne	@@1	;@12521
	cmp	bx, 100h	;@12523
	jae	@@1	;@12527
	add	word ptr ds:[LINE_NUMBER], ax	;@12529
	add	word ptr ds:[LINE_OFFSET], bx	;@1252D
	adc	word ptr ds:[LINE_OFFSET+2], dx	;@12531
	mov	ah, bl	;@12535
	mov	bx, ax	;@12537
	mov	cx, 3	;@12539
	call	OBJ_DATA_ROOM	;@1253C
	mov	al, 3	;@1253F
	stosb	;@12541
	mov	al, bl	;@12542
	stosb	;@12544
	mov	al, bh	;@12545
	stosb	;@12547
	retf	;@12548
@@1:	add	bx, word ptr ds:[LINE_OFFSET]	;@12549
	adc	dx, word ptr ds:[LINE_OFFSET+2]	;@1254D
@@2:	mov	word ptr ds:[LINE_NUMBER], di	;@12551
	mov	word ptr ds:[LINE_OFFSET], bx	;@12555
	mov	word ptr ds:[LINE_OFFSET+2], dx	;@12559
	mov	word ptr ds:[LINE_SEGMENT], cx	;@1255D
	mov	word ptr ds:[LINE_GROUP], bp	;@12561
	mov	cx, 0Bh	;@12565
	call	OBJ_DATA_ROOM	;@12568
	mov	al, 2	;@1256B
	stosb	;@1256D
	mov	ax, bp	;@1256E
	stosw	;@12570
	mov	ax, word ptr ds:[LINE_SEGMENT]	;@12571
	stosw	;@12574
	mov	ax, word ptr ds:[LINE_NUMBER]	;@12575
	stosw	;@12578
	mov	ax, bx	;@12579
	stosw	;@1257B
	mov	ax, dx	;@1257C
	stosw	;@1257E
	retf	;@1257F
; OBJ_DATA_ROOM: room for CX bytes in the open debug entry block (OBJ_DATA_BLOCK, an object item
; of kind 5; a new one past 400h): ES:DI where they go.
OBJ_DATA_ROOM:	mov	ax, word ptr ds:[OBJ_DATA_BLOCK]	;@12580
	and	ax, ax	;@12583
	je	@@2	;@12585
	mov	es, ax	;@12587
	mov	ax, word ptr es:[SENT_USED]	;@12589
	mov	di, ax	;@1258D
	add	ax, cx	;@1258F
	cmp	ax, 400h	;@12591
	ja	@@1	;@12594
	mov	word ptr es:[SENT_USED], ax	;@12596
	ret	;@1259A
@@1:	push	cx	;@1259B
	push	dx	;@1259C
	call	OBJ_DATA_CLOSE	;@1259D
	pop	dx	;@125A0
	pop	cx	;@125A1
@@2:	push	cx	;@125A2
	push	dx	;@125A3
	mov	dx, 40h	;@125A4
	call	OBJ_ALLOC	;@125A7
	pop	dx	;@125AA
	pop	cx	;@125AB
	mov	word ptr ds:[OBJ_DATA_BLOCK], ax	;@125AC
	mov	es, ax	;@125AF
	mov	byte ptr es:[OBJ_KIND], 5	;@125B1
	mov	byte ptr es:[SENT_PARAS], 40h	;@125B7
	mov	word ptr es:[SENT_USED], 8	;@125BD
	jmp	OBJ_DATA_ROOM	;@125C4
; OBJ_DATA_CLOSE_2: the open debug stream block ([DEBUG_STREAM_BLOCK]) closed and linked into the
; item list.
OBJ_DATA_CLOSE_2:	mov	cx, word ptr ds:[DEBUG_STREAM_BLOCK]	;@125C6
	jcxz	OBJ_DATA_CLOSE_RET	;@125CA
	mov	word ptr ds:[DEBUG_STREAM_BLOCK], 0	;@125CC
	jmp	short OBJ_DATA_LINK	;@125D2
; OBJ_DATA_CLOSE, OBJ_DATA_CLOSE_2, OBJ_DATA_LINK: the open debug entry block ([4FF6h], or the line
; stream block [4FF8h]) closed
; and linked into the item list.
OBJ_DATA_CLOSE:	mov	cx, word ptr ds:[OBJ_DATA_BLOCK]	;@125D4
	jcxz	OBJ_DATA_CLOSE_RET	;@125D8
	mov	word ptr ds:[OBJ_DATA_BLOCK], 0	;@125DA
OBJ_DATA_LINK:	mov	es, cx	;@125E0
	mov	cx, word ptr ds:[OBJ_ITEM_TAIL]	;@125E2
	mov	dx, es	;@125E6
	mov	word ptr ds:[OBJ_ITEM_TAIL], dx	;@125E8
	mov	word ptr es:[OBJ_PREV], cx	;@125EC
	mov	word ptr es:[OBJ_NEXT], 0	;@125F1
	jcxz	@@1	;@125F8
	push	ds	;@125FA
	mov	ds, cx	;@125FB
	mov	word ptr ds:[OBJ_NEXT], dx	;@125FD
	pop	ds	;@12601
	jmp	short OBJ_DATA_CLOSE_RET	;@12602
@@1:	mov	word ptr ds:[OBJ_ITEM_HEAD], dx	;@12604
; OBJ_DATA_CLOSE_RET: return: the end of OBJ_DATA_LINK. OBJ_DATA_CLOSE and OBJ_DATA_CLOSE_2 also
; jump here when no block is open (formerly OBJ_DATA_ROOM_RET).
OBJ_DATA_CLOSE_RET:	ret	;@12608
; NEW_OBJ_DOSSEG, NEW_OBJ_INCLUDELIB, NEW_OBJ_DEPENDENCY, NEW_OBJ_MODULE, NEW_OBJ_GROUP,
; NEW_OBJ_SEGMENT, NEW_OBJ_EXTERN: object items of kinds 10h, 11h, 8, 9, 0Ah, 0 and 0Ch. As for
; NEW_OBJ_ITEM, AX is the handle of the name and CL its length; ES is the item, and AX is too
; except for DOSSEG and INCLUDELIB. A dependency gets the file time BX and date DX. A group gets
; an empty segment list. A segment gets its attributes DL, frame BX and class name SI (length CH),
; with an empty data stream and size 0. An external gets its debug type index BP. Far.
NEW_OBJ_DOSSEG:	call	NEW_OBJ_ITEM	;@12609
	mov	byte ptr es:[OBJ_KIND], 10h	;@1260C
	retf	;@12612
NEW_OBJ_INCLUDELIB:	call	NEW_OBJ_ITEM	;@12613
	mov	byte ptr es:[OBJ_KIND], 11h	;@12616
	retf	;@1261C
NEW_OBJ_DEPENDENCY:	call	NEW_OBJ_ITEM	;@1261D
	mov	byte ptr es:[OBJ_KIND], 8	;@12620
	mov	word ptr es:[ODEP_TIME], bx	;@12626
	mov	word ptr es:[ODEP_DATE], dx	;@1262B
	mov	ax, es	;@12630
	retf	;@12632
NEW_OBJ_MODULE:	call	NEW_OBJ_ITEM	;@12633
	mov	byte ptr es:[OBJ_KIND], 9	;@12636
	mov	ax, es	;@1263C
	retf	;@1263E
NEW_OBJ_GROUP:	call	NEW_OBJ_ITEM	;@1263F
	mov	byte ptr es:[OBJ_KIND], 0Ah	;@12642
	mov	word ptr es:[OGRP_SEGMENTS], 0	;@12648
	mov	ax, es	;@1264F
	retf	;@12651
NEW_OBJ_SEGMENT:	call	NEW_OBJ_ITEM	;@12652
	mov	byte ptr es:[OBJ_KIND], 0	;@12655
	mov	byte ptr es:[OSEG_ATTR], dl	;@1265B
	mov	word ptr es:[OSEG_FRAME], bx	;@12660
	mov	word ptr es:[OSEG_CLASS], si	;@12665
	mov	byte ptr es:[OSEG_CLASS_LENGTH], ch	;@1266A
	xor	ax, ax	;@1266F
	mov	word ptr es:[OSEG_GROUP_NEXT], ax	;@12671
	mov	word ptr es:[OSEG_FIRST], ax	;@12675
	mov	word ptr es:[OSEG_LAST], ax	;@12679
	mov	word ptr es:[OSEG_SIZE], ax	;@1267D
	mov	word ptr es:[OSEG_SIZE_HIGH], ax	;@12681
	mov	word ptr es:[OSEG_FIXUPS], ax	;@12685
	mov	word ptr es:[OSEG_PENDING], ax	;@12689
	mov	word ptr es:[OSEG_SEARCH], ax	;@1268D
	mov	ax, es	;@12691
	retf	;@12693
NEW_OBJ_EXTERN:	call	NEW_OBJ_ITEM	;@12694
	mov	byte ptr es:[OBJ_KIND], 0Ch	;@12697
	mov	word ptr es:[OEXT_TYPE], bp	;@1269D
	mov	ax, es	;@126A2
	retf	;@126A4
; NEW_OBJ_COMM, OBJ_WRITE_COMM: a communal variable's object item (kind 0Dh) and its record.
NEW_OBJ_COMM:	call	NEW_OBJ_ITEM	;@126A5
	mov	byte ptr es:[OBJ_KIND], 0Dh	;@126A8
	mov	word ptr es:[OCOMM_TYPE], bp	;@126AE
	mov	word ptr es:[OCOMM_COUNT], bx	;@126B3
	mov	word ptr es:[OCOMM_COUNT_HIGH], dx	;@126B8
	mov	word ptr es:[OCOMM_SIZE], si	;@126BD
	mov	word ptr es:[OCOMM_SIZE_HIGH], di	;@126C2
	mov	byte ptr es:[OCOMM_FAR], ch	;@126C7
	mov	ax, es	;@126CC
	retf	;@126CE
; NEW_OBJ_PUBLIC, NEW_OBJ_PUBLICDLL, NEW_OBJ_PUBLIC_REF: an object item (kind 0Bh, 12h or 13h) for a
; public symbol, a PUBLICDLL one, or one only a fixup refers to: its name, segment, group and
; offset.
NEW_OBJ_PUBLIC:	call	NEW_OBJ_ITEM	;@126CF
	mov	byte ptr es:[OBJ_KIND], 0Bh	;@126D2
; NEW_OBJ_PUBLIC_FIELDS: a public item's fields.
NEW_OBJ_PUBLIC_FIELDS:	mov	word ptr es:[OPUB_GROUP], dx	;@126D8
	mov	word ptr es:[OPUB_SEGMENT], bx	;@126DD
	mov	word ptr es:[OPUB_OFFSET], si	;@126E2
	mov	word ptr es:[OPUB_OFFSET_HIGH], di	;@126E7
	mov	word ptr es:[OPUB_NUMBER], bp	;@126EC
	retf	;@126F1
NEW_OBJ_PUBLIC_REF:	call	NEW_OBJ_ITEM	;@126F2
	mov	byte ptr es:[OBJ_KIND], 13h	;@126F5
	jmp	NEW_OBJ_PUBLIC_FIELDS	;@126FB
NEW_OBJ_PUBLICDLL:	call	NEW_OBJ_ITEM	;@126FD
	mov	byte ptr es:[OBJ_KIND], 12h	;@12700
	jmp	NEW_OBJ_PUBLIC_FIELDS	;@12706
; NEW_OBJ_LOCALS, NEW_OBJ_LOCALS_2, NEW_OBJ_LOCALS_3, OBJ_WRITE_LOCALS_SEG: object items for Turbo
; Debugger's local symbols (kinds 14h, 15h, 16h), and the writer of kind 14h's.
NEW_OBJ_LOCALS:	call	NEW_OBJ_ITEM	;@12708
	mov	byte ptr es:[OBJ_KIND], 14h	;@1270B
	mov	word ptr es:[OLOC_SEGMENT], bx	;@12711
	mov	word ptr es:[OLOC_GROUP], dx	;@12716
	mov	word ptr es:[OLOC_OFFSET], si	;@1271B
	mov	word ptr es:[OLOC_OFFSET_HIGH], di	;@12720
	mov	word ptr es:[OBJ_INDEX], bp	;@12725
	retf	;@1272A
NEW_OBJ_LOCALS_2:	call	NEW_OBJ_ITEM	;@1272B
	mov	byte ptr es:[OBJ_KIND], 15h	;@1272E
	mov	word ptr es:[OLOC_OFFSET], si	;@12734
	mov	word ptr es:[OLOC_OFFSET_HIGH], di	;@12739
	mov	word ptr es:[OBJ_INDEX], bp	;@1273E
	retf	;@12743
NEW_OBJ_LOCALS_3:	call	NEW_OBJ_ITEM	;@12744
	mov	byte ptr es:[OBJ_KIND], 16h	;@12747
	mov	word ptr es:[OBJ_INDEX], bp	;@1274D
	retf	;@12752
; NEW_OBJ_MODEND: the object item (kind 0Eh) for END and its start address. AL is the MODEND type,
; kept at +5: 0 for no start address, 0C1h with one (NOTE_START_ADDRESS). The start address BX:DX
; goes to +6 and +8, and its frame and target object items SI and DI (from SYMBOL_OBJ_ITEM) to +0Ah
; and +0Ch, over the name fields; far.
NEW_OBJ_MODEND:	mov	cx, ax	;@12753
	call	NEW_OBJ_ITEM	;@12755
	mov	byte ptr es:[OBJ_KIND], 0Eh	;@12758
	mov	word ptr es:[OMOD_OFFSET], bx	;@1275E
	mov	word ptr es:[OMOD_OFFSET_HIGH], dx	;@12763
	mov	word ptr es:[OMOD_FRAME], si	;@12768
	mov	word ptr es:[OMOD_TARGET], di	;@1276D
	mov	byte ptr es:[OMOD_TYPE], cl	;@12772
	retf	;@12777
; FLUSH_ALL_SEGMENTS, FLUSH_ALL_SEGMENTS_2: every segment's pending data entries (after the open data
; blocks are closed), or its pending fixups, moved into its stream.
FLUSH_ALL_SEGMENTS:	call	OBJ_DATA_CLOSE	;@12778
	call	OBJ_DATA_CLOSE_2	;@1277B
	mov	al, 0	;@1277E
	mov	bx, offset SEGMENT_FLUSH_PENDING	;@12780
	call	FOR_EACH_OF_KIND_2	;@12783
	retf	;@12786
FLUSH_ALL_SEGMENTS_2:	mov	al, 0	;@12787
	mov	bx, offset SEGMENT_FLUSH_FIXUPS	;@12789
	call	FOR_EACH_OF_KIND_2	;@1278C
	retf	;@1278F
; SEGMENT_MOVE_TO, SEGMENT_ORG_ENTRY: the location in the data list AX (CURRENT_DATA_LIST) moves.
; SEGMENT_MOVE_TO (ORG; closing a segment or structure) raises the list's size (+10h, +12h) to
; DI:SI, the location being left, if that is larger. Outside the end-of-pass replay (PASS_FLAGS
; bit 1), it first flushes the list's pending entries when the new location BX:DX differs from
; DI:SI. SEGMENT_ORG_ENTRY (ORG, from SET_LOCATION) flushes the pending entries and adds a stream
; entry of kind 0Fh for the new location BX:DX (+6, +8). In the replay, it finds the kind 0Fh
; entry already at BX:DX and makes it the pending entry (+1Ch) and search position (+1Ah). Far.
SEGMENT_MOVE_TO:	mov	es, ax	;@12790
	test	byte ptr ds:[PASS_FLAGS], 2	;@12792
	jne	@@2	;@12797
	cmp	dx, di	;@12799
	jne	@@1	;@1279B
	cmp	bx, si	;@1279D
	je	@@2	;@1279F
@@1:	push	di	;@127A1
	call	SEGMENT_FLUSH_PENDING	;@127A2
	pop	di	;@127A5
@@2:	mov	ax, word ptr es:[DLIST_SIZE]	;@127A6
	sub	ax, si	;@127AA
	mov	ax, word ptr es:[DLIST_SIZE_HIGH]	;@127AC
	sbb	ax, di	;@127B0
	jae	@@3	;@127B2
	mov	word ptr es:[DLIST_SIZE], si	;@127B4
	mov	word ptr es:[DLIST_SIZE_HIGH], di	;@127B9
@@3:	retf	;@127BE
SEGMENT_ORG_ENTRY:	mov	es, ax	;@127BF
	test	byte ptr ds:[PASS_FLAGS], 2	;@127C1
	jne	@@1	;@127C6
	call	SEGMENT_FLUSH_PENDING	;@127C8
	call	SEGMENT_NEW_ENTRY	;@127CB
	mov	byte ptr es:[OBJ_KIND], 0Fh	;@127CE
	mov	word ptr es:[ORG_LOC], bx	;@127D4
	mov	word ptr es:[ORG_LOC_HIGH], dx	;@127D9
	retf	;@127DE
@@1:	push	es	;@127DF
	call	SEGMENT_FLUSH_FIXUPS	;@127E0
	mov	ax, word ptr es:[DLIST_PENDING]	;@127E3
	or	ax, ax	;@127E7
	jne	@@2	;@127E9
	mov	ax, word ptr es:[DLIST_FIRST]	;@127EB
	jmp	short @@4	;@127EF
@@2:	mov	es, ax	;@127F1
@@3:	mov	ax, word ptr es:[OBJ_NEXT]	;@127F3
@@4:	or	ax, ax	;@127F7
	je	@@5	;@127F9
	mov	es, ax	;@127FB
	cmp	byte ptr es:[OBJ_KIND], 0Fh	;@127FD
	jne	@@3	;@12803
	cmp	dx, word ptr es:[ORG_LOC_HIGH]	;@12805
	jne	@@3	;@1280A
	cmp	bx, word ptr es:[ORG_LOC]	;@1280C
	jne	@@3	;@12811
	mov	ax, es	;@12813
	pop	es	;@12815
	mov	word ptr es:[DLIST_PENDING], ax	;@12816
	mov	word ptr es:[DLIST_SEARCH], ax	;@1281A
@@5:	retf	;@1281E
; NEW_DUP_ENTRY: a DUP block's entry (kind 2) in the stream of the data list AX, added after the
; list's pending entries are flushed. It holds the location BX:DX (+6, +8), the count DI:SI (+14h,
; +16h), and an empty item list (+0Ch, which WRITE_DUP_BLOCK walks) with size 0 of its own. AX =
; the entry. In the end-of-pass replay (PASS_FLAGS bit 1), the pending fixups are placed first,
; then the kind 2 entry already at BX:DX is found (the search starts at +1Ch, or at the first
; entry) and made the pending entry and search position (+1Ch, +1Ah). AX = that entry, or 0 when
; there is none. Far.
NEW_DUP_ENTRY:	mov	es, ax	;@1281F
	test	byte ptr ds:[PASS_FLAGS], 2	;@12821
	jne	@@1	;@12826
	push	di	;@12828
	call	SEGMENT_FLUSH_PENDING	;@12829
	pop	di	;@1282C
	call	SEGMENT_NEW_ENTRY	;@1282D
	mov	byte ptr es:[OBJ_KIND], 2	;@12830
	mov	word ptr es:[DUP_COUNT], si	;@12836
	mov	word ptr es:[DUP_COUNT_HIGH], di	;@1283B
	mov	word ptr es:[DUP_LOC], bx	;@12840
	mov	word ptr es:[DUP_LOC_HIGH], dx	;@12845
	xor	ax, ax	;@1284A
	mov	word ptr es:[DLIST_FIRST], ax	;@1284C
	mov	word ptr es:[DLIST_LAST], ax	;@12850
	mov	word ptr es:[DLIST_SIZE], ax	;@12854
	mov	word ptr es:[DLIST_SIZE_HIGH], ax	;@12858
	mov	word ptr es:[DLIST_PENDING], ax	;@1285C
	mov	word ptr es:[DLIST_FIXUPS], ax	;@12860
	mov	word ptr es:[DLIST_SEARCH], ax	;@12864
	mov	ax, es	;@12868
	retf	;@1286A
@@1:	push	es	;@1286B
	call	SEGMENT_FLUSH_FIXUPS	;@1286C
	mov	ax, word ptr es:[DLIST_PENDING]	;@1286F
	or	ax, ax	;@12873
	jne	@@4	;@12875
	mov	ax, word ptr es:[DLIST_FIRST]	;@12877
	jmp	short @@3	;@1287B
@@2:	mov	ax, word ptr es:[OBJ_NEXT]	;@1287D
@@3:	or	ax, ax	;@12881
	je	@@5	;@12883
@@4:	mov	es, ax	;@12885
	cmp	byte ptr es:[OBJ_KIND], 2	;@12887
	jne	@@2	;@1288D
	cmp	dx, word ptr es:[DUP_LOC_HIGH]	;@1288F
	jne	@@2	;@12894
	cmp	bx, word ptr es:[DUP_LOC]	;@12896
	jne	@@2	;@1289B
	mov	ax, es	;@1289D
	pop	es	;@1289F
	mov	word ptr es:[DLIST_PENDING], ax	;@128A0
	mov	word ptr es:[DLIST_SEARCH], ax	;@128A4
	retf	;@128A8
@@5:	pop	es	;@128A9
	retf	;@128AA
; NEW_DATA_ENTRY, RESERVE_ENTRY, NEW_FIXUP_ENTRY: segment stream entries: a data list (kind 1,
; location BX:DX, given the next debug type index, two reserved; with AX 0 a stand-alone item, as
; STRUC_TYPE_ITEM makes, else a new entry in the data list AX's stream), room reserved (7), a
; fixup (6).
NEW_DATA_ENTRY:	or	ax, ax	;@128AB
	je	@@1	;@128AD
	mov	es, ax	;@128AF
	call	SEGMENT_NEW_ENTRY	;@128B1
	jmp	short @@2	;@128B4
@@1:	mov	dx, 2	;@128B6
	call	OBJ_ALLOC	;@128B9
	mov	es, ax	;@128BC
@@2:	mov	byte ptr es:[OBJ_KIND], 1	;@128BE
	mov	word ptr es:[STRUC_LOC], bx	;@128C4
	mov	word ptr es:[STRUC_LOC_HIGH], dx	;@128C9
	xor	ax, ax	;@128CE
	mov	word ptr es:[DLIST_FIRST], ax	;@128D0
	mov	word ptr es:[DLIST_LAST], ax	;@128D4
	mov	word ptr es:[DLIST_SIZE], ax	;@128D8
	mov	word ptr es:[DLIST_SIZE_HIGH], ax	;@128DC
	mov	word ptr es:[DLIST_PENDING], ax	;@128E0
	mov	word ptr es:[DLIST_FIXUPS], ax	;@128E4
	mov	word ptr es:[STRUC_NEAR_PTR_TYPE], ax	;@128E8
	mov	word ptr es:[STRUC_FAR_PTR_TYPE], ax	;@128EC
	mov	word ptr es:[STRUC_NEAR32_PTR_TYPE], ax	;@128F0
	mov	word ptr es:[STRUC_FAR32_PTR_TYPE], ax	;@128F4
	mov	ax, word ptr ds:[NEXT_TYPE_INDEX]	;@128F8
	add	word ptr ds:[NEXT_TYPE_INDEX], 2	;@128FB
	mov	word ptr es:[STRUC_TYPE], ax	;@12900
	mov	ax, es	;@12904
	retf	;@12906
; NEW_OBJ_ARRAY_TYPE: an object item (kind 1Fh) for an array type (DUP): its count DX:AX and
; element type BX.
NEW_OBJ_ARRAY_TYPE:	call	NEW_OBJ_ITEM	;@12907
	mov	byte ptr es:[OBJ_KIND], 1Fh	;@1290A
	mov	word ptr es:[OTYPE_COUNT], ax	;@12910
	mov	word ptr es:[OTYPE_COUNT_HIGH], dx	;@12914
	and	dx, dx	;@12919
	je	SET_TYPE_INDEX	;@1291B
	mov	word ptr es:[OTYPE_BASE], bx	;@1291D
	mov	bx, word ptr ds:[NEXT_TYPE_INDEX]	;@12922
	mov	word ptr es:[OTYPE_INDEX], bx	;@12926
	add	word ptr ds:[NEXT_TYPE_INDEX], 2	;@1292B
	retf	;@12930
; NEW_OBJ_NEAR_PTR_TYPE, NEW_OBJ_FAR_PTR_TYPE, NEW_OBJ_NEAR32_PTR_TYPE, NEW_OBJ_FAR32_PTR_TYPE:
; object items (kinds 1Bh-1Eh) for a pointer type to the type BX (TD's types 15h, 16h, 18h, 19h),
; each given the next type index.
NEW_OBJ_NEAR_PTR_TYPE:	call	NEW_OBJ_ITEM	;@12931
	mov	byte ptr es:[OBJ_KIND], 1Bh	;@12934
; SET_TYPE_INDEX: the item ES gets the next type index ([4FF0h]); BX its element type.
SET_TYPE_INDEX:	mov	word ptr es:[OTYPE_BASE], bx	;@1293A
	mov	bx, word ptr ds:[NEXT_TYPE_INDEX]	;@1293F
	mov	word ptr es:[OTYPE_INDEX], bx	;@12943
	inc	word ptr ds:[NEXT_TYPE_INDEX]	;@12948
	retf	;@1294C
NEW_OBJ_FAR_PTR_TYPE:	call	NEW_OBJ_ITEM	;@1294D
	mov	byte ptr es:[OBJ_KIND], 1Ch	;@12950
	jmp	SET_TYPE_INDEX	;@12956
	retf	;@12958
NEW_OBJ_NEAR32_PTR_TYPE:	call	NEW_OBJ_ITEM	;@12959
	mov	byte ptr es:[OBJ_KIND], 1Dh	;@1295C
	jmp	SET_TYPE_INDEX	;@12962
NEW_OBJ_FAR32_PTR_TYPE:	call	NEW_OBJ_ITEM	;@12964
	mov	byte ptr es:[OBJ_KIND], 1Eh	;@12967
	jmp	SET_TYPE_INDEX	;@1296D
; NEW_TYPE_INDEXES: BX = two new type indexes (the second for its pointer).
NEW_TYPE_INDEXES:	mov	bx, word ptr ds:[NEXT_TYPE_INDEX]	;@1296F
	add	word ptr ds:[NEXT_TYPE_INDEX], 2	;@12973
	retf	;@12978
; RESERVE_ENTRY: unless PASS_FLAGS bit 1 (2) is set (the end-of-pass replay), an entry of kind 7
; (room reserved: BX, DX, CX) added to the segment AX's data stream at its +1Ch, pending data
; flushed around it; far.
RESERVE_ENTRY:	test	byte ptr ds:[PASS_FLAGS], 2	;@12979
	jne	@@1	;@1297E
	mov	es, ax	;@12980
	push	es	;@12982
	call	SEGMENT_FLUSH_PENDING	;@12983
	push	dx	;@12986
	mov	dx, 1	;@12987
	push	cx	;@1298A
	call	OBJ_ALLOC	;@1298B
	pop	cx	;@1298E
	mov	es, ax	;@1298F
	mov	byte ptr es:[OBJ_KIND], 7	;@12991
	mov	byte ptr es:[SENT_PARAS], dl	;@12997
	mov	di, 8	;@1299C
	mov	ax, bx	;@1299F
	stosw	;@129A1
	pop	ax	;@129A2
	stosw	;@129A3
	mov	ax, cx	;@129A4
	stosw	;@129A6
	mov	word ptr es:[SENT_USED], di	;@129A7
	mov	ax, es	;@129AC
	pop	es	;@129AE
	mov	word ptr es:[DLIST_PENDING], ax	;@129AF
	call	SEGMENT_FLUSH_PENDING	;@129B3
@@1:	retf	;@129B6
; STORE_IN_PLACE: STORE_DATA_BYTES in the end-of-pass replay (PASS_FLAGS bit 1): the CX bytes
; DS:SI written over the data entry (kind 3) already in the data list's stream that holds all of
; them at BX:DX (nothing written otherwise), the search starting at +1Ch (left at the entry
; reached) or the first entry (+0Ch).
STORE_IN_PLACE:	mov	ax, word ptr es:[DLIST_PENDING]	;@129B7
	and	ax, ax	;@129BB
	jne	@@1	;@129BD
	mov	ax, word ptr es:[DLIST_FIRST]	;@129BF
	jmp	short @@6	;@129C3
@@1:	push	es	;@129C5
	mov	es, ax	;@129C6
	cmp	byte ptr es:[OBJ_KIND], 3	;@129C8
	jne	@@5	;@129CE
	sub	bx, word ptr es:[DENT_LOC]	;@129D0
	sbb	dx, word ptr es:[DENT_LOC_HIGH]	;@129D5
	jb	@@2	;@129DA
	jne	@@4	;@129DC
	cmp	bx, word ptr es:[DENT_COUNT]	;@129DE
	jae	@@4	;@129E3
	mov	di, bx	;@129E5
	add	di, 0Eh	;@129E7
	add	bx, cx	;@129EA
	cmp	word ptr es:[DENT_COUNT], bx	;@129EC
	jb	@@2	;@129F1
	shr	cx, 1	;@129F3
	rep movsw	;@129F5
	rcl	cx, 1	;@129F7
	rep movsb	;@129F9
@@2:	pop	es	;@129FB
@@3:	retf	;@129FC
@@4:	add	bx, word ptr es:[DENT_LOC]	;@129FD
	adc	dx, word ptr es:[DENT_LOC_HIGH]	;@12A02
@@5:	mov	ax, word ptr es:[OBJ_NEXT]	;@12A07
	pop	es	;@12A0B
@@6:	and	ax, ax	;@12A0C
	je	@@3	;@12A0E
	mov	word ptr es:[DLIST_PENDING], ax	;@12A10
	jmp	@@1	;@12A14
; STORE_DATA_BYTES: CX emitted bytes (DS:SI) at BX:DX stored in the data list AX: for a segment,
; added to its pending data entry (+1Ch) up to 1F2h bytes, else in a new data entry (kind 3); for
; another list, a data entry of their own; in the end-of-pass replay, written in place
; (STORE_IN_PLACE); far.
STORE_DATA_BYTES:	mov	es, ax	;@12A16
	test	byte ptr ds:[PASS_FLAGS], 2	;@12A18
	jne	STORE_IN_PLACE	;@12A1D
	cmp	byte ptr es:[OBJ_KIND], 0	;@12A1F
	jne	@@1	;@12A25
	mov	ax, word ptr es:[OSEG_PENDING]	;@12A27
	or	ax, ax	;@12A2B
	je	@@3	;@12A2D
	push	es	;@12A2F
	mov	es, ax	;@12A30
	sub	bx, word ptr es:[DENT_LOC]	;@12A32
	mov	di, bx	;@12A37
	add	bx, cx	;@12A39
	cmp	bx, 1F2h	;@12A3B
	ja	@@2	;@12A3F
	add	di, 0Eh	;@12A41
	shr	cx, 1	;@12A44
	rep movsw	;@12A46
	rcl	cx, 1	;@12A48
	rep movsb	;@12A4A
	mov	word ptr es:[DENT_COUNT], bx	;@12A4C
	mov	word ptr es:[SENT_USED], di	;@12A51
	pop	es	;@12A56
	retf	;@12A57
@@1:	mov	di, dx	;@12A58
	mov	dx, cx	;@12A5A
	add	dx, 1Dh	;@12A5C
	shr	dx, 1	;@12A5F
	shr	dx, 1	;@12A61
	shr	dx, 1	;@12A63
	shr	dx, 1	;@12A65
	call	@@4	;@12A67
	call	SEGMENT_FLUSH_PENDING	;@12A6A
	retf	;@12A6D
@@2:	add	bx, word ptr es:[DENT_LOC]	;@12A6E
	sub	bx, cx	;@12A73
	pop	es	;@12A75
	call	SEGMENT_FLUSH_PENDING	;@12A76
@@3:	mov	di, dx	;@12A79
	mov	dx, 20h	;@12A7B
	call	@@4	;@12A7E
	retf	;@12A81
@@4:	push	es	;@12A82
	push	cx	;@12A83
	call	OBJ_ALLOC	;@12A84
	pop	cx	;@12A87
	mov	es, ax	;@12A88
	mov	byte ptr es:[OBJ_KIND], 3	;@12A8A
	mov	byte ptr es:[SENT_PARAS], dl	;@12A90
	push	di	;@12A95
	mov	di, 8	;@12A96
	mov	ax, bx	;@12A99
	stosw	;@12A9B
	pop	ax	;@12A9C
	stosw	;@12A9D
	mov	ax, cx	;@12A9E
	stosw	;@12AA0
	shr	cx, 1	;@12AA1
	rep movsw	;@12AA3
	rcl	cx, 1	;@12AA5
	rep movsb	;@12AA7
	mov	word ptr es:[SENT_USED], di	;@12AA9
	mov	ax, es	;@12AAE
	pop	es	;@12AB0
	mov	word ptr es:[DLIST_PENDING], ax	;@12AB1
	ret	;@12AB5
; TRIM_PENDING_DATA: when the data list AX is a segment item (kind 0) with a pending data entry
; (+1Ch), cut that entry to end at the location BX: its byte count (+0Ch) becomes BX less its
; start (+8), and its used size (+6) follows. Otherwise it does nothing. Far. Its only caller is
; TRIM_DATA_AT_LOCATION, which PASS_RUN calls after each line with the location counter (formerly
; SET_STRUC_DATA_END).
TRIM_PENDING_DATA:	mov	es, ax	;@12AB6
	cmp	byte ptr es:[OBJ_KIND], 0	;@12AB8
	jne	@@1	;@12ABE
	mov	ax, word ptr es:[OSEG_PENDING]	;@12AC0
	or	ax, ax	;@12AC4
	je	@@1	;@12AC6
	mov	es, ax	;@12AC8
	sub	bx, word ptr es:[DENT_LOC]	;@12ACA
	mov	di, bx	;@12ACF
	add	di, 0Eh	;@12AD1
	mov	word ptr es:[DENT_COUNT], bx	;@12AD4
	mov	word ptr es:[SENT_USED], di	;@12AD9
@@1:	retf	;@12ADE
; FIXUP_NOT_FOUND: reached from FIXUP_FIND_BLOCK in the end-of-pass replay when the fixup at BX:DX
; lies before the fixup at DI of the fixup block ES, so it is not in that block. DI is kept as the
; block's search position (+8), and the fixup is then added as a new one to the list's pending
; fixup block (FIXUP_ADD_SMALL) (formerly STORE_DATA_PLACE).
FIXUP_NOT_FOUND:	mov	word ptr es:[FIXB_SEARCH], di	;@12ADF
	pop	di	;@12AE4
; FIXUP_ADD_SMALL, FIXUP_FIND_BLOCK, FIXUP_FIND_DONE, FIXUP_IN_PLACE, FIXUP_NEXT_ITEM,
; FIXUP_ITEM_DONE, FIXUP_LINK_NEXT, FIXUP_IN_DATA, NOTE_DATA_FIXUP, FIXUP_NEW_ENTRY, FIXUP_FLUSH,
; FIXUP_NEW_ENTRY_2: a fixup's place in the segment's data stream: found among the data entries
; and their fixup blocks (a small one added in place, else a new fixup entry).
FIXUP_ADD_SMALL:	pop	es	;@12AE5
	cmp	byte ptr es:[OBJ_KIND], 0	;@12AE6
	jne	@@1	;@12AEC
	mov	ax, word ptr es:[OSEG_FIXUPS]	;@12AEE
	and	ax, ax	;@12AF2
	je	@@3	;@12AF4
	push	es	;@12AF6
	mov	es, ax	;@12AF7
	push	di	;@12AF9
	mov	ax, word ptr es:[SENT_USED]	;@12AFA
	mov	di, ax	;@12AFE
	add	ax, 9	;@12B00
	cmp	ax, 0D0h	;@12B03
	ja	@@2	;@12B06
	jmp	FIXUP_APPEND	;@12B08
@@1:	mov	ax, dx	;@12B0B
	mov	dx, 2	;@12B0D
	call	NEW_FIXUP_ENTRY	;@12B10
	call	SEGMENT_FLUSH_FIXUPS	;@12B13
	retf	;@12B16
@@2:	pop	di	;@12B17
	pop	es	;@12B18
	call	SEGMENT_FLUSH_FIXUPS	;@12B19
@@3:	jmp	FIXUP_NEW_ENTRY_2	;@12B1C
FIXUP_FIND_BLOCK:	push	di	;@12B1F
	mov	di, word ptr es:[SENT_USED]	;@12B20
	sub	di, 9	;@12B25
	mov	ax, word ptr es:[di+FIX_LOC]	;@12B28
	sub	ax, bx	;@12B2C
	mov	ax, word ptr es:[di+FIX_LOC_HIGH]	;@12B2E
	sbb	ax, dx	;@12B32
	jb	@@3	;@12B34
	mov	di, word ptr es:[FIXB_SEARCH]	;@12B36
@@1:	cmp	bx, word ptr es:[di+FIX_LOC]	;@12B3B
	mov	ax, dx	;@12B3F
	sbb	ax, word ptr es:[di+FIX_LOC_HIGH]	;@12B41
	jb	FIXUP_NOT_FOUND	;@12B45
	jne	@@2	;@12B47
	cmp	bx, word ptr es:[di+FIX_LOC]	;@12B49
	je	@@4	;@12B4D
@@2:	add	di, 9	;@12B4F
	jmp	@@1	;@12B52
@@3:	pop	di	;@12B54
	jmp	short FIXUP_ITEM_DONE	;@12B55
@@4:	mov	word ptr es:[FIXB_SEARCH], di	;@12B57
	mov	al, cl	;@12B5C
	stosb	;@12B5E
	mov	ax, bx	;@12B5F
	stosw	;@12B61
	mov	ax, dx	;@12B62
	stosw	;@12B64
	mov	ax, si	;@12B65
	stosw	;@12B67
	pop	ax	;@12B68
	stosw	;@12B69
FIXUP_FIND_DONE:	pop	es	;@12B6A
; FIXUP_SEARCH_RETF: return (far): the end of FIXUP_FIND_DONE. FIXUP_LINK_NEXT also jumps here
; when FIXUP_IN_PLACE's search reaches the end of the stream (formerly NEW_OBJ_EXTERN_RETF).
FIXUP_SEARCH_RETF:	retf	;@12B6B
; FIXUP_IN_PLACE: in the end-of-pass replay (PASS_FLAGS bit 1), the fixup at BX:DX looked for
; among the segment's data entries (kind 3) and fixup blocks (kind 6), the search starting at the
; last place (+1Ah) or the first entry (+0Ch): one already at BX:DX is rewritten, else it is added
; as a new fixup (FIXUP_ADD_SMALL).
FIXUP_IN_PLACE:	mov	ax, word ptr es:[DLIST_SEARCH]	;@12B6C
	and	ax, ax	;@12B70
	jne	FIXUP_NEXT_ITEM	;@12B72
	mov	ax, word ptr es:[DLIST_FIRST]	;@12B74
	jmp	short FIXUP_LINK_NEXT	;@12B78
; FIXUP_NEXT_ITEM: the item AX examined: a fixup block (kind 6) or a data entry (kind 3) searched,
; any other
; item passed over.
FIXUP_NEXT_ITEM:	push	es	;@12B7A
	mov	es, ax	;@12B7B
	cmp	byte ptr es:[OBJ_KIND], 6	;@12B7D
	je	FIXUP_FIND_BLOCK	;@12B83
	cmp	byte ptr es:[OBJ_KIND], 3	;@12B85
	je	FIXUP_IN_DATA	;@12B8B
; FIXUP_ITEM_DONE: go on to the item after ES (its +2) in FIXUP_IN_PLACE's search.
FIXUP_ITEM_DONE:	mov	ax, word ptr es:[OBJ_NEXT]	;@12B8D
	pop	es	;@12B91
; FIXUP_LINK_NEXT: the next item AX noted as the search position (+1Ah) and examined; return at the
; list's end.
FIXUP_LINK_NEXT:	and	ax, ax	;@12B92
	je	FIXUP_SEARCH_RETF	;@12B94
	mov	word ptr es:[DLIST_SEARCH], ax	;@12B96
	jmp	FIXUP_NEXT_ITEM	;@12B9A
; FIXUP_IN_DATA: a fixup at BX:DX inside the data entry ES added in place (FIXUP_ADD_SMALL); when it
; is
; past the entry, the fixups flushed and the search goes on.
FIXUP_IN_DATA:	sub	bx, word ptr es:[DENT_LOC]	;@12B9C
	sbb	dx, word ptr es:[DENT_LOC_HIGH]	;@12BA1
	jb	FIXUP_FIND_DONE	;@12BA6
	jne	@@1	;@12BA8
	cmp	bx, word ptr es:[DENT_COUNT]	;@12BAA
	jae	@@1	;@12BAF
	add	bx, word ptr es:[DENT_LOC]	;@12BB1
	adc	dx, word ptr es:[DENT_LOC_HIGH]	;@12BB6
	jmp	FIXUP_ADD_SMALL	;@12BBB
@@1:	add	bx, word ptr es:[DENT_LOC]	;@12BBE
	adc	dx, word ptr es:[DENT_LOC_HIGH]	;@12BC3
	mov	ax, es	;@12BC8
	pop	es	;@12BCA
	push	ax	;@12BCB
	call	SEGMENT_FLUSH_FIXUPS	;@12BCC
	pop	ax	;@12BCF
	push	es	;@12BD0
	mov	es, ax	;@12BD1
	jmp	FIXUP_ITEM_DONE	;@12BD3
	db	90h	; a NOP to an even address, as EVEN gives elsewhere (here EVEN gives none: this piece of C0F9B starts at an odd address)	;@12BD5
; NOTE_DATA_FIXUP: note a fixup (9 bytes: CL its kind, BX:DX its location, SI and DI the object
; items it refers to) in the stream of the data list AX. For a segment item, the pending data
; entry is flushed first when more than 1F0h bytes of it are used. The fixup then goes at the end
; of the pending fixup block (+1Eh) while the block has room (at most 0D0h bytes). Otherwise the
; full block is flushed and a new one begun (FIXUP_FLUSH, FIXUP_NEW_ENTRY_2), and a new block is
; also begun when there is none. Another data list gets a fixup entry of its own
; (FIXUP_NEW_ENTRY). In the end-of-pass replay (PASS_FLAGS bit 1), the fixup is looked for in
; place (FIXUP_IN_PLACE). Far.
NOTE_DATA_FIXUP:	mov	es, ax	;@12BD6
	test	byte ptr ds:[PASS_FLAGS], 2	;@12BD8
	jne	FIXUP_IN_PLACE	;@12BDD
	cmp	byte ptr es:[OBJ_KIND], 0	;@12BDF
	jne	FIXUP_NEW_ENTRY	;@12BE5
	mov	ax, word ptr es:[OSEG_PENDING]	;@12BE7
	or	ax, ax	;@12BEB
	je	@@1	;@12BED
	push	es	;@12BEF
	mov	es, ax	;@12BF0
	cmp	word ptr es:[SENT_USED], 1F0h	;@12BF2
	pop	es	;@12BF9
	jbe	@@1	;@12BFA
	push	di	;@12BFC
	call	SEGMENT_FLUSH_PENDING	;@12BFD
	pop	di	;@12C00
@@1:	mov	ax, word ptr es:[OSEG_FIXUPS]	;@12C01
	or	ax, ax	;@12C05
	je	FIXUP_NEW_ENTRY_2	;@12C07
	push	es	;@12C09
	mov	es, ax	;@12C0A
	mov	ax, word ptr es:[SENT_USED]	;@12C0C
	push	di	;@12C10
	mov	di, ax	;@12C11
	add	ax, 9	;@12C13
	cmp	ax, 0D0h	;@12C16
	ja	FIXUP_FLUSH	;@12C19
; FIXUP_APPEND: add a fixup as 9 bytes at DI, the end of the fixup block ES, whose used size (+6)
; becomes AX. The bytes are CL, BX:DX, SI, and the caller's DI, which the caller pushed above the
; saved list ES. ES is popped back to the list; far return (formerly STORE_DATA_RECORD).
FIXUP_APPEND:	mov	word ptr es:[SENT_USED], ax	;@12C1B
	mov	al, cl	;@12C1F
	stosb	;@12C21
	mov	ax, bx	;@12C22
	stosw	;@12C24
	mov	ax, dx	;@12C25
	stosw	;@12C27
	mov	ax, si	;@12C28
	stosw	;@12C2A
	pop	ax	;@12C2B
	stosw	;@12C2C
	pop	es	;@12C2D
	retf	;@12C2E
; FIXUP_NEW_ENTRY: for a data list ES that is not a segment item (from NOTE_DATA_FIXUP), the fixup
; gets a fixup entry of its own (NEW_FIXUP_ENTRY, 2 paragraphs), which is moved at once to the end
; of the list's stream (SEGMENT_FLUSH_LIST with DI 1Eh); far.
FIXUP_NEW_ENTRY:	mov	ax, dx	;@12C2F
	mov	dx, 2	;@12C31
	call	NEW_FIXUP_ENTRY	;@12C34
	mov	di, 1Eh	;@12C37
	call	SEGMENT_FLUSH_LIST	;@12C3A
	retf	;@12C3D
; FIXUP_FLUSH: the segment's full fixup block flushed (SEGMENT_FLUSH_LIST), then a new fixup block
; begun (FIXUP_NEW_ENTRY_2).
FIXUP_FLUSH:	pop	ax	;@12C3E
	pop	es	;@12C3F
	push	ax	;@12C40
	mov	di, 1Eh	;@12C41
	call	SEGMENT_FLUSH_LIST	;@12C44
	pop	di	;@12C47
; FIXUP_NEW_ENTRY_2: a new fixup block (NEW_FIXUP_ENTRY, size 0Dh) begun with this fixup; far.
FIXUP_NEW_ENTRY_2:	mov	ax, dx	;@12C48
	mov	dx, 0Dh	;@12C4A
	call	NEW_FIXUP_ENTRY	;@12C4D
	retf	;@12C50
; NEW_FIXUP_ENTRY: a new object item of kind 6 (DL its size) holding one fixup (CL, BX, AX, SI, DI),
; linked as the segment ES's fixup block (+1Eh).
NEW_FIXUP_ENTRY:	push	es	;@12C51
	push	ax	;@12C52
	push	cx	;@12C53
	call	OBJ_ALLOC	;@12C54
	pop	cx	;@12C57
	mov	es, ax	;@12C58
	mov	byte ptr es:[OBJ_KIND], 6	;@12C5A
	mov	byte ptr es:[SENT_PARAS], dl	;@12C60
	mov	dx, di	;@12C65
	mov	di, 8	;@12C67
	mov	ax, 0Ah	;@12C6A
	stosw	;@12C6D
	mov	al, cl	;@12C6E
	stosb	;@12C70
	mov	ax, bx	;@12C71
	stosw	;@12C73
	pop	ax	;@12C74
	stosw	;@12C75
	mov	ax, si	;@12C76
	stosw	;@12C78
	mov	ax, dx	;@12C79
	stosw	;@12C7B
	mov	word ptr es:[SENT_USED], di	;@12C7C
	mov	ax, es	;@12C81
	pop	es	;@12C83
	mov	word ptr es:[DLIST_FIXUPS], ax	;@12C84
	ret	;@12C88
; GROUP_ADD_SEGMENT: the segment item CX linked in at the head of the group item AX's list of
; segments (OGRP_SEGMENTS).
GROUP_ADD_SEGMENT:	mov	es, ax	;@12C89
	mov	ax, word ptr es:[OGRP_SEGMENTS]	;@12C8B
	mov	word ptr es:[OGRP_SEGMENTS], cx	;@12C8F
	mov	es, cx	;@12C94
	mov	word ptr es:[OSEG_GROUP_NEXT], ax	;@12C96
	retf	;@12C9A
; OBJ_FREE_ALL: every object item freed (FREE_OBJ_ITEM), then the rest of the object pool
; ([OBJ_POOL_SEG]); far.
OBJ_FREE_ALL:	mov	cx, word ptr ds:[OBJ_ITEM_HEAD]	;@12C9B
@@1:	jcxz	@@2	;@12C9F
	mov	es, cx	;@12CA1
	push	word ptr es:[OBJ_NEXT]	;@12CA3
	call	FREE_OBJ_ITEM	;@12CA8
	pop	cx	;@12CAB
	jmp	@@1	;@12CAC
@@2:	mov	ax, word ptr ds:[OBJ_POOL_SEG]	;@12CAE
	mov	dx, word ptr ds:[OBJ_POOL_LEFT]	;@12CB1
	and	dx, dx	;@12CB5
	je	@@3	;@12CB7
	mov	word ptr ds:[OBJ_POOL_LEFT], 0	;@12CB9
	push	cs	;@12CBF
	call	FREE_BLOCK	;@12CC0
@@3:	retf	;@12CC3
; FAR_FREE_OBJ_CHILDREN, FAR_OBJ_FILE_DONE: far entries.
FAR_FREE_OBJ_CHILDREN:	mov	es, ax	;@12CC4
	call	FREE_OBJ_CHILDREN	;@12CC6
	retf	;@12CC9
; OBJ_NEXT_PASS: before another pass, forget the open debug blocks (OBJ_DATA_BLOCK,
; DEBUG_STREAM_BLOCK and LINE_SEGMENT cleared). Keep only the object items for segments, groups,
; externals, communals, dependencies, and pointer and array types (kinds 0, 0Ah, 0Ch, 0Dh, 8,
; 1Bh-1Fh); the segments have their data streams freed (FREE_OBJ_CHILDREN) and their search
; position (OSEG_SEARCH) cleared. Every other item is unlinked and freed. Far.
OBJ_NEXT_PASS:	xor	ax, ax	;@12CCA
	mov	word ptr ds:[OBJ_DATA_BLOCK], ax	;@12CCC
	mov	word ptr ds:[DEBUG_STREAM_BLOCK], ax	;@12CCF
	mov	word ptr ds:[LINE_SEGMENT], ax	;@12CD2
	mov	cx, word ptr ds:[OBJ_ITEM_HEAD]	;@12CD5
@@1:	jcxz	@@6	;@12CD9
	mov	es, cx	;@12CDB
	mov	al, byte ptr es:[OBJ_KIND]	;@12CDD
	cmp	al, 0	;@12CE1
	je	@@8	;@12CE3
	cmp	al, 0Ah	;@12CE5
	je	@@7	;@12CE7
	cmp	al, 0Ch	;@12CE9
	je	@@7	;@12CEB
	cmp	al, 0Dh	;@12CED
	je	@@7	;@12CEF
	cmp	al, 8	;@12CF1
	je	@@7	;@12CF3
	cmp	al, 1Bh	;@12CF5
	je	@@7	;@12CF7
	cmp	al, 1Ch	;@12CF9
	je	@@7	;@12CFB
	cmp	al, 1Dh	;@12CFD
	je	@@7	;@12CFF
	cmp	al, 1Eh	;@12D01
	je	@@7	;@12D03
	cmp	al, 1Fh	;@12D05
	je	@@7	;@12D07
	push	word ptr es:[OBJ_NEXT]	;@12D09
	mov	dx, word ptr es:[OBJ_PREV]	;@12D0E
	mov	cx, word ptr es:[OBJ_NEXT]	;@12D13
	jcxz	@@2	;@12D18
	push	ds	;@12D1A
	mov	ds, cx	;@12D1B
	mov	word ptr ds:[OBJ_PREV], dx	;@12D1D
	pop	ds	;@12D21
	jmp	short @@3	;@12D22
@@2:	mov	word ptr ds:[OBJ_ITEM_TAIL], dx	;@12D24
@@3:	and	dx, dx	;@12D28
	je	@@4	;@12D2A
	push	ds	;@12D2C
	mov	ds, dx	;@12D2D
	mov	word ptr ds:[OBJ_NEXT], cx	;@12D2F
	pop	ds	;@12D33
	jmp	short @@5	;@12D34
@@4:	mov	word ptr ds:[OBJ_ITEM_HEAD], cx	;@12D36
@@5:	call	FREE_OBJ_ITEM	;@12D3A
	pop	cx	;@12D3D
	jmp	@@1	;@12D3E
@@6:	retf	;@12D40
@@7:	mov	cx, word ptr es:[OBJ_NEXT]	;@12D41
	jmp	@@1	;@12D46
@@8:	call	FREE_OBJ_CHILDREN	;@12D48
	mov	word ptr es:[OSEG_SEARCH], ax	;@12D4B
	jmp	@@7	;@12D4F
; OBJ_FREE_POOL: give the item pool's unused paragraphs ([OBJ_POOL_SEG], [OBJ_POOL_LEFT]) back to
; the heap. CF is clear when some were freed and set when there were none. Far.
OBJ_FREE_POOL:	mov	dx, word ptr ds:[OBJ_POOL_LEFT]	;@12D51
	and	dx, dx	;@12D55
	je	@@1	;@12D57
	mov	word ptr ds:[OBJ_POOL_LEFT], 0	;@12D59
	mov	ax, word ptr ds:[OBJ_POOL_SEG]	;@12D5F
	push	cs	;@12D62
	call	FREE_BLOCK	;@12D63
	clc	;@12D66
	retf	;@12D67
@@1:	stc	;@12D68
	retf	;@12D69
; WRITE_OBJECT_MODULE: write the object file from the item list: each kind's records in OMF's
; order, through FOR_EACH_OF_KIND and the OBJ_WRITE_... routines.
WRITE_OBJECT_MODULE:	xor	ax, ax	;@12D6A
	mov	word ptr ds:[SORTED_SEGMENT_HEAD], ax	;@12D6C
	mov	word ptr ds:[SORTED_SEGMENT_TAIL], ax	;@12D6F
	mov	word ptr ds:[THEADR_TEXT_PTR], si	;@12D72
	call	OBJ_FILE_INIT	;@12D76
	test	word ptr ds:[OPTION_FLAGS], 10h	;@12D79
	je	@@1	;@12D7F
	call	ORDER_SEGMENTS	;@12D81
@@1:	mov	byte ptr ds:[KIND_ITEM_WRITTEN], 0	;@12D84
	mov	al, 9	;@12D89
	mov	bx, offset OBJ_WRITE_MODULE	;@12D8B
	call	FOR_EACH_OF_KIND	;@12D8E
	cmp	byte ptr ds:[KIND_ITEM_WRITTEN], 0	;@12D91
	jne	@@2	;@12D96
	mov	si, word ptr ds:[THEADR_TEXT_PTR]	;@12D98
	call	WRITE_THEADR_TEXT	;@12D9C
@@2:	cmp	byte ptr ds:[QDEBUG_MODULE_SET], 0	;@12D9F
	jne	@@3	;@12DA4
	mov	al, 8	;@12DA6
	mov	bx, offset OBJ_WRITE_DEPENDENCY	;@12DA8
	call	FOR_EACH_OF_KIND	;@12DAB
@@3:	xor	ax, ax	;@12DAE
	xor	cl, cl	;@12DB0
	call	WRITE_DEPENDENCY	;@12DB2
	call	WRITE_EMPTY_LNAMES	;@12DB5
	call	WRITE_DEBUG_VERSION	;@12DB8
	mov	al, 10h	;@12DBB
	mov	bx, offset WRITE_DOSSEG	;@12DBD
	call	FOR_EACH_OF_KIND	;@12DC0
	mov	al, 11h	;@12DC3
	mov	bx, offset OBJ_WRITE_INCLUDELIB	;@12DC5
	call	FOR_EACH_OF_KIND	;@12DC8
	mov	al, 0	;@12DCB
	mov	bx, offset OBJ_WRITE_SEGMENT	;@12DCD
	call	FOR_EACH_OF_KIND	;@12DD0
	mov	al, 0Ah	;@12DD3
	mov	bx, offset OBJ_WRITE_GROUP	;@12DD5
	call	FOR_EACH_OF_KIND	;@12DD8
	call	END_EXTDEF	;@12DDB
	mov	al, 0Ch	;@12DDE
	mov	bx, offset OBJ_WRITE_EXTERN	;@12DE0
	call	FOR_EACH_OF_KIND	;@12DE3
	call	FLUSH_PENDING_RECORD	;@12DE6
	call	CLEAR_BEFORE_COMDEF	;@12DE9
	mov	al, 0	;@12DEC
	mov	bx, offset OBJ_WRITE_SEGMENT_2	;@12DEE
	call	FOR_EACH_OF_KIND	;@12DF1
	mov	al, 0Dh	;@12DF4
	mov	bx, offset OBJ_WRITE_COMM	;@12DF6
	call	FOR_EACH_OF_KIND	;@12DF9
	call	FLUSH_PENDING_RECORD	;@12DFC
	mov	al, 0Bh	;@12DFF
	mov	bx, offset OBJ_WRITE_PUBLIC	;@12E01
	call	FOR_EACH_OF_KIND	;@12E04
	mov	al, 13h	;@12E07
	mov	bx, offset OBJ_WRITE_LPUBDEF	;@12E09
	call	FOR_EACH_OF_KIND	;@12E0C
	mov	al, 12h	;@12E0F
	mov	bx, offset OBJ_WRITE_PUBLICDLL	;@12E11
	call	FOR_EACH_OF_KIND	;@12E14
	cmp	byte ptr ds:[QDEBUG_MODULE_SET], 0	;@12E17
	jne	@@4	;@12E1C
	call	WRITE_PASS_SEPARATOR	;@12E1E
@@4:	call	OBJ_WRITE_DEBUG	;@12E21
	call	WRITE_DEBUG_STREAMS	;@12E24
	call	OBJ_WRITE_LINE_NUMBERS	;@12E27
	mov	al, 15h	;@12E2A
	mov	bx, offset OBJ_WRITE_LOCALS	;@12E2C
	call	FOR_EACH_OF_KIND	;@12E2F
	mov	al, 16h	;@12E32
	mov	bx, offset OBJ_WRITE_LOCALS_2	;@12E34
	call	FOR_EACH_OF_KIND	;@12E37
	mov	al, 14h	;@12E3A
	mov	bx, offset OBJ_WRITE_LOCALS_SEG	;@12E3C
	call	FOR_EACH_OF_KIND	;@12E3F
	mov	al, 0	;@12E42
	mov	bx, offset OBJ_WRITE_SEGMENT_DATA	;@12E44
	call	FOR_EACH_OF_KIND	;@12E47
	mov	al, 0Eh	;@12E4A
	mov	bx, offset OBJ_WRITE_MODEND	;@12E4C
	call	FOR_EACH_OF_KIND	;@12E4F
	call	OBJ_FILE_CLOSE	;@12E52
	retf	;@12E55
; FAR_OBJ_FILE_DONE: a far entry (call and RETF) to OBJ_FILE_DONE.
FAR_OBJ_FILE_DONE:	call	OBJ_FILE_DONE	;@12E56
	retf	;@12E59
; SEGMENT_NEW_ENTRY: a new entry at the end of the segment ES's data stream (+0Ch, +0Eh).
SEGMENT_NEW_ENTRY:	push	cx	;@12E5A
	push	dx	;@12E5B
	mov	dx, 2	;@12E5C
	call	OBJ_ALLOC	;@12E5F
	pop	dx	;@12E62
	mov	cx, es	;@12E63
	mov	ds, cx	;@12E65
	mov	cx, word ptr ds:[DLIST_LAST]	;@12E67
	jcxz	@@1	;@12E6B
	mov	es, cx	;@12E6D
	mov	word ptr es:[OBJ_NEXT], ax	;@12E6F
	jmp	short @@2	;@12E73
@@1:	mov	word ptr ds:[DLIST_FIRST], ax	;@12E75
@@2:	mov	word ptr ds:[DLIST_LAST], ax	;@12E78
	mov	es, ax	;@12E7B
	mov	word ptr es:[OBJ_PREV], cx	;@12E7D
	xor	cx, cx	;@12E82
	mov	word ptr es:[OBJ_NEXT], cx	;@12E84
	mov	word ptr es:[DLIST_PENDING], cx	;@12E89
	mov	word ptr es:[DLIST_FIXUPS], cx	;@12E8E
	mov	cx, ss	;@12E93
	mov	ds, cx	;@12E95
	pop	cx	;@12E97
	ret	;@12E98
; NEW_OBJ_ITEM: a new item (2 paragraphs from OBJ_ALLOC) at the end of the object module's list
; ([4FE8h]). AX is the handle of its name (+6) and CL its length (+5); +1Ch and +1Eh are cleared.
; ES = the item; the caller sets its kind (+4). The kinds, and the records OBJ_WRITE writes for
; them: 0 a segment (SEGDEF), 8 a dependency (COMENT E9h), 9 the module (THEADR), 0Ah a group
; (GRPDEF), 0Ch an external (EXTDEF), 10h DOSSEG (COMENT 9Eh), 11h INCLUDELIB (COMENT 9Fh).
NEW_OBJ_ITEM:	push	ax	;@12E99
	push	cx	;@12E9A
	push	dx	;@12E9B
	mov	dx, 2	;@12E9C
	call	OBJ_ALLOC	;@12E9F
	mov	es, ax	;@12EA2
	mov	cx, word ptr ds:[OBJ_ITEM_TAIL]	;@12EA4
	mov	dx, es	;@12EA8
	mov	word ptr ds:[OBJ_ITEM_TAIL], dx	;@12EAA
	mov	word ptr es:[OBJ_PREV], cx	;@12EAE
	mov	word ptr es:[OBJ_NEXT], 0	;@12EB3
	jcxz	@@1	;@12EBA
	push	ds	;@12EBC
	mov	ds, cx	;@12EBD
	mov	word ptr ds:[OBJ_NEXT], dx	;@12EBF
	pop	ds	;@12EC3
	jmp	short @@2	;@12EC4
@@1:	mov	word ptr ds:[OBJ_ITEM_HEAD], dx	;@12EC6
@@2:	pop	dx	;@12ECA
	xor	ax, ax	;@12ECB
	mov	word ptr es:[1Ch], ax	;@12ECD
	mov	word ptr es:[1Eh], ax	;@12ED1
	pop	cx	;@12ED5
	pop	ax	;@12ED6
	mov	word ptr es:[OBJ_NAME], ax	;@12ED7
	mov	byte ptr es:[OBJ_NAME_LENGTH], cl	;@12EDB
	ret	;@12EE0
; FREE_OBJ_CHILDREN: free the object item ES's sub-items (the stream at +0Ch, each with
; FREE_OBJ_ITEM), and clear its stream ends (+0Ch, +0Eh), its size (+10h, +12h) and its pending
; entries (+1Ch, +1Eh). Returns AX = 0, which OBJ_NEXT_PASS stores as OSEG_SEARCH.
FREE_OBJ_CHILDREN:	mov	cx, word ptr es:[DLIST_FIRST]	;@12EE1
	push	es	;@12EE6
@@1:	jcxz	@@2	;@12EE7
	mov	es, cx	;@12EE9
	push	word ptr es:[OBJ_NEXT]	;@12EEB
	call	FREE_OBJ_ITEM	;@12EF0
	pop	cx	;@12EF3
	jmp	@@1	;@12EF4
@@2:	pop	es	;@12EF6
	xor	ax, ax	;@12EF7
	mov	word ptr es:[DLIST_FIRST], ax	;@12EF9
	mov	word ptr es:[DLIST_LAST], ax	;@12EFD
	mov	word ptr es:[DLIST_SIZE], ax	;@12F01
	mov	word ptr es:[DLIST_SIZE_HIGH], ax	;@12F05
	mov	word ptr es:[DLIST_FIXUPS], ax	;@12F09
	mov	word ptr es:[DLIST_PENDING], ax	;@12F0D
	ret	;@12F11
; FREE_OBJ_ITEM, FREE_OBJ_CHILDREN, OBJ_FREE_ALL: free an object item (with its data), an item's
; sub-items (+0Ch), or the whole list.
FREE_OBJ_ITEM:	mov	al, byte ptr es:[OBJ_KIND]	;@12F12
	cmp	al, 3	;@12F16
	jb	@@3	;@12F18
	cmp	al, 8	;@12F1A
	jb	@@2	;@12F1C
@@1:	mov	ax, es	;@12F1E
	mov	dx, 2	;@12F20
	push	cs	;@12F23
	call	FREE_BLOCK	;@12F24
	ret	;@12F27
@@2:	mov	ax, es	;@12F28
	mov	dl, byte ptr es:[SENT_PARAS]	;@12F2A
	xor	dh, dh	;@12F2F
	push	cs	;@12F31
	call	FREE_BLOCK	;@12F32
	ret	;@12F35
@@3:	mov	cx, word ptr es:[DLIST_FIRST]	;@12F36
@@4:	jcxz	@@1	;@12F3B
	push	es	;@12F3D
	mov	es, cx	;@12F3E
	push	word ptr es:[OBJ_NEXT]	;@12F40
	call	FREE_OBJ_ITEM	;@12F45
	pop	cx	;@12F48
	pop	es	;@12F49
	jmp	@@4	;@12F4A
; OBJ_ALLOC: DX paragraphs for an object item, from the item pool ([4FF2h], [4FF4h] left).
OBJ_ALLOC:	cmp	word ptr ds:[OBJ_POOL_LEFT], dx	;@12F4C
	jae	@@2	;@12F50
	push	dx	;@12F52
	mov	dx, word ptr ds:[OBJ_POOL_LEFT]	;@12F53
	and	dx, dx	;@12F57
	je	@@1	;@12F59
	mov	ax, word ptr ds:[OBJ_POOL_SEG]	;@12F5B
	push	cs	;@12F5E
	call	FREE_BLOCK	;@12F5F
	mov	word ptr ds:[OBJ_POOL_LEFT], 0	;@12F62
@@1:	pop	dx	;@12F68
	mov	ax, dx	;@12F69
	mov	cx, 100h	;@12F6B
	push	cs	;@12F6E
	call	ALLOC_BLOCK	;@12F6F
	mov	word ptr ds:[OBJ_POOL_LEFT], cx	;@12F72
	mov	word ptr ds:[OBJ_POOL_SEG], ax	;@12F76
@@2:	mov	ax, word ptr ds:[OBJ_POOL_SEG]	;@12F79
	add	word ptr ds:[OBJ_POOL_SEG], dx	;@12F7C
	sub	word ptr ds:[OBJ_POOL_LEFT], dx	;@12F80
	ret	;@12F84
; SEGMENT_FLUSH_FIXUPS: put the data list ES's pending fixup block (+1Eh) into its stream just
; before the entry at the end-of-pass replay's search position (+1Ah); the block becomes the list
; head (+0Ch) when that entry is first. The block is then shrunk to its contents (OBJ_SHRINK).
; Nothing is done when no block is pending.
SEGMENT_FLUSH_FIXUPS:	xor	ax, ax	;@12F85
	xchg	word ptr es:[DLIST_FIXUPS], ax	;@12F87
	or	ax, ax	;@12F8C
	je	@@3	;@12F8E
	push	cx	;@12F90
	mov	cx, es	;@12F91
	mov	ds, cx	;@12F93
	mov	es, ax	;@12F95
	mov	cx, word ptr ds:[DLIST_SEARCH]	;@12F97
	mov	word ptr es:[OBJ_NEXT], cx	;@12F9B
	mov	es, cx	;@12FA0
	mov	cx, word ptr es:[OBJ_PREV]	;@12FA2
	mov	word ptr es:[OBJ_PREV], ax	;@12FA7
	jcxz	@@1	;@12FAB
	mov	es, cx	;@12FAD
	mov	word ptr es:[OBJ_NEXT], ax	;@12FAF
	jmp	short @@2	;@12FB3
@@1:	mov	word ptr ds:[DLIST_FIRST], ax	;@12FB5
@@2:	mov	es, ax	;@12FB8
	mov	word ptr es:[OBJ_PREV], cx	;@12FBA
	jmp	short OBJ_SHRINK	;@12FBF
@@3:	ret	;@12FC1
; SEGMENT_FLUSH_PENDING, SEGMENT_FLUSH_LIST: the segment ES's pending entries (+1Eh, then +1Ch; or
; the list at DI) moved to the end of its data stream.
SEGMENT_FLUSH_PENDING:	mov	di, 1Eh	;@12FC2
	call	SEGMENT_FLUSH_LIST	;@12FC5
	mov	di, 1Ch	;@12FC8
SEGMENT_FLUSH_LIST:	xor	ax, ax	;@12FCB
	xchg	word ptr es:[di], ax	;@12FCD
	or	ax, ax	;@12FD0
	je	OBJ_SHRINK_RET	;@12FD2
	push	cx	;@12FD4
	mov	cx, es	;@12FD5
	mov	ds, cx	;@12FD7
	mov	cx, word ptr ds:[DLIST_LAST]	;@12FD9
	jcxz	@@1	;@12FDD
	mov	es, cx	;@12FDF
	mov	word ptr es:[OBJ_NEXT], ax	;@12FE1
	jmp	short @@2	;@12FE5
@@1:	mov	word ptr ds:[DLIST_FIRST], ax	;@12FE7
@@2:	mov	word ptr ds:[DLIST_LAST], ax	;@12FEA
	mov	es, ax	;@12FED
	mov	word ptr es:[OBJ_PREV], cx	;@12FEF
	mov	word ptr es:[OBJ_NEXT], 0	;@12FF4
; OBJ_SHRINK: an object item's block made as small as its contents (+6), the rest freed.
OBJ_SHRINK:	mov	ax, word ptr es:[SENT_USED]	;@12FFB
	add	ax, 0Fh	;@12FFF
	mov	cl, 4	;@13002
	shr	ax, cl	;@13004
	push	dx	;@13006
	mov	dx, ax	;@13007
	xchg	byte ptr es:[SENT_PARAS], dl	;@13009
	push	ax	;@1300E
	mov	cx, es	;@1300F
	mov	ax, ds	;@13011
	mov	es, ax	;@13013
	mov	ax, ss	;@13015
	mov	ds, ax	;@13017
	pop	ax	;@13019
	sub	dx, ax	;@1301A
	je	@@1	;@1301C
	add	ax, cx	;@1301E
	push	cs	;@13020
	call	FREE_BLOCK	;@13021
@@1:	pop	dx	;@13024
	pop	cx	;@13025
; OBJ_SHRINK_RET: return: the end of OBJ_SHRINK. SEGMENT_FLUSH_LIST also jumps here when there is
; no entry at ES:DI (the word there is 0) (formerly OBJ_ALLOC_RET).
OBJ_SHRINK_RET:	ret	;@13026
; FOR_EACH_OF_KIND_2: FOR_EACH_OF_KIND again (another copy in this module).
FOR_EACH_OF_KIND_2:	mov	cx, word ptr ds:[OBJ_ITEM_HEAD]	;@13027
@@1:	jcxz	@@3	;@1302B
	mov	es, cx	;@1302D
	push	word ptr es:[OBJ_NEXT]	;@1302F
	cmp	byte ptr es:[OBJ_KIND], al	;@13034
	jne	@@2	;@13039
	push	ax	;@1303B
	push	bx	;@1303C
	call	bx	;@1303D
	pop	bx	;@1303F
	pop	ax	;@13040
@@2:	pop	cx	;@13041
	jmp	@@1	;@13042
@@3:	ret	;@13044
; OBJ_WRITE_DEPENDENCY: a dependency item's record (COMENT E9h): its name, file time and date,
; through
; WRITE_DEPENDENCY.
OBJ_WRITE_DEPENDENCY:	mov	ax, word ptr es:[OBJ_NAME]	;@13045
	mov	cl, byte ptr es:[OBJ_NAME_LENGTH]	;@13049
	mov	bx, word ptr es:[ODEP_TIME]	;@1304E
	mov	dx, word ptr es:[ODEP_DATE]	;@13053
	mov	word ptr es:[OBJ_INDEX], 0	;@13058
	jmp	WRITE_DEPENDENCY	;@1305F
; OBJ_WRITE_INCLUDELIB: an INCLUDELIB item's record (COMENT 9Fh), through WRITE_INCLUDELIB.
OBJ_WRITE_INCLUDELIB:	mov	ax, word ptr es:[OBJ_NAME]	;@13062
	mov	cl, byte ptr es:[OBJ_NAME_LENGTH]	;@13066
	jmp	WRITE_INCLUDELIB	;@1306B
; OBJ_WRITE_LINE_NUMBERS, OBJ_WRITE_LINE_DELTAS: the line-number records. OBJ_WRITE_LINE_NUMBERS
; walks the line stream blocks (object items of kind 4, made by STREAM_NOTE_LINE) with
; OBJ_WRITE_LINE_DELTAS. When there were none and /zi (OPTION_FLAGS 4000h) is on, it writes
; instead the source file record (WRITE_SOURCE_FILE) of the first dependency item (kind 8),
; keeping its index at +8. OBJ_WRITE_LINE_DELTAS reads one block ES. A nonzero byte is a step: its
; high nibble is added to the line and its low nibble to the offset. A 0 byte starts a full entry
; (source file item, segment, group, offset as two words, line); a change of file first writes
; that file's source file record (WRITE_SOURCE_FILE, its index kept at the item's +8). Each line
; is written by WRITE_LINE_ENTRY (formerly OBJ_WRITE_SOURCE_NAMES).
OBJ_WRITE_LINE_NUMBERS:	mov	word ptr ds:[LINE_SOURCE_FILE], 0	;@1306E
	call	CLEAR_PENDING_RECORD	;@13074
	mov	byte ptr ds:[KIND_ITEM_WRITTEN], 0	;@13077
	mov	bx, offset OBJ_WRITE_LINE_DELTAS	;@1307C
	mov	al, 4	;@1307F
	call	FOR_EACH_OF_KIND	;@13081
	call	FLUSH_PENDING_RECORD	;@13084
	cmp	byte ptr ds:[KIND_ITEM_WRITTEN], 0	;@13087
	je	@@1	;@1308C
	ret	;@1308E
@@1:	test	word ptr ds:[OPTION_FLAGS], 4000h	;@1308F
	je	@@4	;@13095
	mov	cx, word ptr ds:[OBJ_ITEM_HEAD]	;@13097
@@2:	jcxz	@@4	;@1309B
	mov	es, cx	;@1309D
	cmp	byte ptr es:[OBJ_KIND], 8	;@1309F
	je	@@3	;@130A5
	mov	cx, word ptr es:[OBJ_NEXT]	;@130A7
	jmp	@@2	;@130AC
@@3:	push	es	;@130AE
	mov	ax, word ptr es:[OBJ_NAME]	;@130AF
	mov	cl, byte ptr es:[OBJ_NAME_LENGTH]	;@130B3
	mov	bx, word ptr es:[ODEP_TIME]	;@130B8
	mov	dx, word ptr es:[ODEP_DATE]	;@130BD
	mov	bp, word ptr es:[OBJ_INDEX]	;@130C2
	call	WRITE_SOURCE_FILE	;@130C7
	pop	es	;@130CA
	mov	word ptr es:[OBJ_INDEX], ax	;@130CB
@@4:	ret	;@130CF
OBJ_WRITE_LINE_DELTAS:	mov	byte ptr ds:[KIND_ITEM_WRITTEN], 0FFh	;@130D0
	mov	si, 8	;@130D5
	mov	cx, word ptr es:[SENT_USED]	;@130D8
	cmp	cx, si	;@130DD
	je	@@2	;@130DF
@@1:	push	cx	;@130E1
	mov	al, byte ptr es:[si]	;@130E2
	inc	si	;@130E5
	and	al, al	;@130E6
	je	@@3	;@130E8
	mov	bl, al	;@130EA
	and	ax, 0Fh	;@130EC
	add	word ptr ds:[LINE_OFFSET], ax	;@130EF
	adc	word ptr ds:[LINE_OFFSET+2], 0	;@130F3
	mov	cl, 4	;@130F8
	shr	bl, cl	;@130FA
	and	bx, 0Fh	;@130FC
	add	word ptr ds:[LINE_NUMBER], bx	;@130FF
	jmp	short @@5	;@13103
@@2:	ret	;@13105
@@3:	mov	ax, word ptr es:[si]	;@13106
	cmp	ax, word ptr ds:[LINE_SOURCE_FILE]	;@13109
	je	@@4	;@1310D
	mov	word ptr ds:[LINE_SOURCE_FILE], ax	;@1310F
	push	es	;@13112
	push	si	;@13113
	call	FLUSH_PENDING_RECORD	;@13114
	mov	es, word ptr ds:[LINE_SOURCE_FILE]	;@13117
	push	es	;@1311B
	mov	ax, word ptr es:[OBJ_NAME]	;@1311C
	mov	cl, byte ptr es:[OBJ_NAME_LENGTH]	;@13120
	mov	bx, word ptr es:[ODEP_TIME]	;@13125
	mov	dx, word ptr es:[ODEP_DATE]	;@1312A
	mov	bp, word ptr es:[OBJ_INDEX]	;@1312F
	call	WRITE_SOURCE_FILE	;@13134
	pop	es	;@13137
	mov	word ptr es:[OBJ_INDEX], ax	;@13138
	call	CLEAR_PENDING_RECORD	;@1313C
	pop	si	;@1313F
	pop	es	;@13140
@@4:	mov	ax, word ptr es:[si+LNE_SEGMENT]	;@13141
	mov	word ptr ds:[LINE_SEGMENT], ax	;@13145
	mov	ax, word ptr es:[si+LNE_GROUP]	;@13148
	mov	word ptr ds:[LINE_GROUP], ax	;@1314C
	mov	ax, word ptr es:[si+LNE_OFFSET]	;@1314F
	mov	word ptr ds:[LINE_OFFSET], ax	;@13153
	mov	ax, word ptr es:[si+LNE_OFFSET_HIGH]	;@13156
	mov	word ptr ds:[LINE_OFFSET+2], ax	;@1315A
	mov	ax, word ptr es:[si+LNE_LINE]	;@1315D
	mov	word ptr ds:[LINE_NUMBER], ax	;@13161
	add	si, 0Ch	;@13164
@@5:	call	WRITE_LINE_ENTRY	;@13167
	pop	cx	;@1316A
	cmp	si, cx	;@1316B
	je	@@6	;@1316D
	jmp	@@1	;@1316F
@@6:	ret	;@13172
; WRITE_DEBUG_STREAMS: the debug entry stream (object items of kind 5): ?DEBUG C records and
; ?DEBUG L lines, scopes (PROC/ENDP and ?DEBUG B/E), and local symbol records for labels, frame
; items and structure names; each entry written by its handler in the table at DGROUP:1A70h.
WRITE_DEBUG_STREAMS:	call	CLEAR_PENDING_RECORD	;@13173
	mov	byte ptr ds:[LINES_RECORD_OPEN], 0	;@13176
	mov	cx, word ptr ds:[OBJ_ITEM_HEAD]	;@1317B
@@1:	jcxz	@@3	;@1317F
	mov	es, cx	;@13181
	cmp	byte ptr es:[OBJ_KIND], 5	;@13183
	je	@@4	;@13189
@@2:	mov	cx, word ptr es:[OBJ_NEXT]	;@1318B
	jmp	@@1	;@13190
@@3:	jmp	END_LINE_RECORD	;@13192
@@4:	mov	si, 8	;@13195
@@5:	mov	cx, word ptr es:[SENT_USED]	;@13198
	cmp	si, cx	;@1319D
	je	@@2	;@1319F
	mov	bl, byte ptr es:[si]	;@131A1
	xor	bh, bh	;@131A4
	shl	bx, 1	;@131A6
	call	word ptr [bx+DEBUG_STREAM_HANDLERS]	;@131A8
	jmp	@@5	;@131AC
; STREAM_COMMENT, STREAM_COMMENT_END: entries 0 and 1: a ?DEBUG C record's bytes (given in hex
; text) added to the pending record; the record ended.
STREAM_COMMENT:	call	END_LINES	;@131AE
	mov	ax, word ptr es:[si+DQC_TEXT]	;@131B1
	mov	cl, byte ptr es:[si+DQC_LENGTH]	;@131B5
	add	si, 4	;@131B9
	push	si	;@131BC
	push	es	;@131BD
	call	WRITE_HEX_BYTES	;@131BE
	pop	es	;@131C1
	pop	si	;@131C2
	ret	;@131C3
STREAM_COMMENT_END:	push	si	;@131C4
	push	es	;@131C5
	call	FLUSH_PENDING_RECORD	;@131C6
	pop	es	;@131C9
	pop	si	;@131CA
	add	si, 1	;@131CB
	jmp	CLEAR_PENDING_RECORD	;@131CE
; STREAM_BEGIN_SCOPE, STREAM_END_SCOPE: entries 4 and 5 (made by DEBUG_ENTRY_BEGIN_SCOPE and
; DEBUG_ENTRY_END_SCOPE). STREAM_BEGIN_SCOPE first looks ahead, across later kind 5 blocks. When
; nothing but nested begin and end pairs comes before its matching end, the scope is empty and is
; skipped whole, with ES:SI left past its end entry and nothing written. Otherwise it writes the
; scope-begin record (WRITE_BEGIN_SCOPE: AX the index (+8) of the entry's data list, BX:DX the
; offset). STREAM_END_SCOPE writes the scope-end record (WRITE_END_SCOPE_3, offset BX:DX). Each,
; when it writes its record, first ends the pending record (END_LINE_RECORD) and afterwards leaves
; no line record open (LINES_RECORD_OPEN 0).
STREAM_BEGIN_SCOPE:	push	es	;@131D1
	push	si	;@131D2
	xor	cx, cx	;@131D3
@@1:	mov	al, byte ptr es:[si]	;@131D5
	cmp	al, 4	;@131D8
	je	@@3	;@131DA
	cmp	al, 5	;@131DC
	je	@@4	;@131DE
@@2:	pop	si	;@131E0
	pop	es	;@131E1
	call	END_LINE_RECORD	;@131E2
	mov	ax, word ptr es:[si+DSCOPE_LIST]	;@131E5
	mov	bx, word ptr es:[si+DSCOPE_OFFSET]	;@131E9
	mov	dx, word ptr es:[si+DSCOPE_OFFSET_HIGH]	;@131ED
	add	si, 7	;@131F1
	push	es	;@131F4
	push	si	;@131F5
	mov	es, ax	;@131F6
	mov	ax, word ptr es:[OBJ_INDEX]	;@131F8
	call	WRITE_BEGIN_SCOPE	;@131FC
	pop	si	;@131FF
	pop	es	;@13200
	mov	byte ptr ds:[LINES_RECORD_OPEN], 0	;@13201
	jmp	CLEAR_PENDING_RECORD	;@13206
@@3:	add	si, 7	;@13209
	inc	cx	;@1320C
	jmp	short @@5	;@1320D
@@4:	add	si, 5	;@1320F
	dec	cx	;@13212
	jne	@@5	;@13213
	pop	ax	;@13215
	pop	ax	;@13216
	ret	;@13217
@@5:	mov	ax, word ptr es:[SENT_USED]	;@13218
	cmp	si, ax	;@1321C
	jne	@@1	;@1321E
@@6:	mov	ax, word ptr es:[OBJ_NEXT]	;@13220
	and	ax, ax	;@13224
	je	@@2	;@13226
	mov	es, ax	;@13228
	cmp	byte ptr es:[OBJ_KIND], 5	;@1322A
	jne	@@6	;@13230
	mov	si, 8	;@13232
	jmp	@@1	;@13235
STREAM_END_SCOPE:	call	END_LINE_RECORD	;@13237
	mov	bx, word ptr es:[si+DSEND_OFFSET]	;@1323A
	mov	dx, word ptr es:[si+DSEND_OFFSET_HIGH]	;@1323E
	add	si, 5	;@13242
	push	es	;@13245
	push	si	;@13246
	call	WRITE_END_SCOPE_3	;@13247
	pop	si	;@1324A
	pop	es	;@1324B
	mov	byte ptr ds:[LINES_RECORD_OPEN], 0	;@1324C
	jmp	CLEAR_PENDING_RECORD	;@13251
; STREAM_LOCALS, STREAM_LOCALS_2, STREAM_LOCALS_3: entries 6, 7 and 8: local symbols records.
STREAM_LOCALS:	call	END_LINE_RECORD	;@13254
	xor	di, di	;@13257
	mov	cx, word ptr es:[si+DLOC_GROUP]	;@13259
	cmp	cx, word ptr es:[si+DLOC_SEGMENT]	;@1325D
	je	@@1	;@13261
	push	es	;@13263
	mov	es, cx	;@13264
	mov	di, word ptr es:[OBJ_INDEX]	;@13266
	pop	es	;@1326B
@@1:	push	es	;@1326C
	push	si	;@1326D
	mov	bx, word ptr es:[si+DLOC_OFFSET]	;@1326E
	mov	dx, word ptr es:[si+DLOC_OFFSET_HIGH]	;@13272
	mov	bp, word ptr es:[si+DLOC_TYPE]	;@13276
	mov	ax, word ptr es:[si+DLOC_NAME]	;@1327A
	mov	cl, byte ptr es:[si+DLOC_NAME_LENGTH]	;@1327E
	mov	ch, byte ptr es:[si+DLOC_NAME_LENGTH+1]	;@13282
	mov	es, word ptr es:[si+DLOC_SEGMENT]	;@13286
	mov	si, word ptr es:[OBJ_INDEX]	;@1328A
	call	WRITE_LOCALS	;@1328F
	pop	si	;@13292
	pop	es	;@13293
	add	si, 0Fh	;@13294
	mov	byte ptr ds:[LINES_RECORD_OPEN], 0	;@13297
	jmp	CLEAR_PENDING_RECORD	;@1329C
STREAM_LOCALS_2:	call	END_LINE_RECORD	;@1329F
	push	es	;@132A2
	mov	bx, word ptr es:[si+DSYM_OFFSET]	;@132A3
	mov	dx, word ptr es:[si+DSYM_OFFSET_HIGH]	;@132A7
	mov	bp, word ptr es:[si+DSYM_TYPE]	;@132AB
	mov	ax, word ptr es:[si+DSYM_NAME]	;@132AF
	mov	cl, byte ptr es:[si+DSYM_NAME_LENGTH]	;@132B3
	add	si, 0Ah	;@132B7
	push	si	;@132BA
	call	WRITE_LOCALS_2	;@132BB
	pop	si	;@132BE
	pop	es	;@132BF
	mov	byte ptr ds:[LINES_RECORD_OPEN], 0	;@132C0
	jmp	CLEAR_PENDING_RECORD	;@132C5
STREAM_LOCALS_3:	call	END_LINE_RECORD	;@132C8
	push	es	;@132CB
	mov	bp, word ptr es:[si+DSYM_TYPE]	;@132CC
	mov	ax, word ptr es:[si+DSYM_NAME]	;@132D0
	mov	cl, byte ptr es:[si+DSYM_NAME_LENGTH]	;@132D4
	add	si, 6	;@132D8
	push	si	;@132DB
	call	WRITE_LOCALS_3	;@132DC
	pop	si	;@132DF
	pop	es	;@132E0
	mov	byte ptr ds:[LINES_RECORD_OPEN], 0	;@132E1
	jmp	CLEAR_PENDING_RECORD	;@132E6
; STREAM_LINE, STREAM_LINE_STEP: entries 2 and 3: a line number and its offset (with the group and
; segment), or a step to the next (line and offset increments, a byte each), written as a line
; entry.
STREAM_LINE:	call	START_LINES	;@132E9
	mov	ax, word ptr es:[si+DLINE_GROUP]	;@132EC
	mov	word ptr ds:[LINE_GROUP], ax	;@132F0
	mov	ax, word ptr es:[si+DLINE_SEGMENT]	;@132F3
	mov	word ptr ds:[LINE_SEGMENT], ax	;@132F7
	mov	ax, word ptr es:[si+DLINE_LINE]	;@132FA
	mov	word ptr ds:[LINE_NUMBER], ax	;@132FE
	mov	ax, word ptr es:[si+DLINE_OFFSET]	;@13301
	mov	word ptr ds:[LINE_OFFSET], ax	;@13305
	mov	ax, word ptr es:[si+DLINE_OFFSET_HIGH]	;@13308
	mov	word ptr ds:[LINE_OFFSET+2], ax	;@1330C
	add	si, 0Bh	;@1330F
	jmp	short WRITE_LINE_ENTRY	;@13312
STREAM_LINE_STEP:	call	START_LINES	;@13314
	mov	al, byte ptr es:[si+DSTEP_LINE]	;@13317
	xor	ah, ah	;@1331B
	add	word ptr ds:[LINE_NUMBER], ax	;@1331D
	mov	al, byte ptr es:[si+DSTEP_OFFSET]	;@13321
	add	word ptr ds:[LINE_OFFSET], ax	;@13325
	adc	word ptr ds:[LINE_OFFSET+2], 0	;@13329
	add	si, 3	;@1332E
	jmp	short WRITE_LINE_ENTRY	;@13331
; END_LINE_RECORD, END_LINES, START_LINES: the pending record flushed before another kind of
; record; or ended if it holds line numbers ([5006h]); or a line-number record begun.
END_LINE_RECORD:	push	si	;@13333
	push	es	;@13334
	cmp	byte ptr ds:[LINES_RECORD_OPEN], 0	;@13335
	je	@@1	;@1333A
	call	FLUSH_PENDING_RECORD	;@1333C
	jmp	short @@2	;@1333F
@@1:	call	FLUSH_PENDING_RECORD	;@13341
@@2:	pop	es	;@13344
	pop	si	;@13345
	ret	;@13346
END_LINES:	cmp	byte ptr ds:[LINES_RECORD_OPEN], 0	;@13347
	je	@@1	;@1334C
	push	si	;@1334E
	push	es	;@1334F
	call	FLUSH_PENDING_RECORD	;@13350
	pop	es	;@13353
	pop	si	;@13354
	mov	byte ptr ds:[LINES_RECORD_OPEN], 0	;@13355
	jmp	CLEAR_PENDING_RECORD	;@1335A
@@1:	ret	;@1335D
START_LINES:	cmp	byte ptr ds:[LINES_RECORD_OPEN], 0	;@1335E
	jne	@@1	;@13363
	push	si	;@13365
	push	es	;@13366
	call	FLUSH_PENDING_RECORD	;@13367
	pop	es	;@1336A
	pop	si	;@1336B
	mov	byte ptr ds:[LINES_RECORD_OPEN], 0FFh	;@1336C
	jmp	CLEAR_PENDING_RECORD	;@13371
@@1:	ret	;@13374
; WRITE_LINE_ENTRY: the current line ([5000h] offset, [5004h] line) in the line-number record of
; segment [4FFCh] (group [4FFEh]).
WRITE_LINE_ENTRY:	push	es	;@13375
	push	si	;@13376
	mov	bx, word ptr ds:[LINE_OFFSET]	;@13377
	mov	dx, word ptr ds:[LINE_OFFSET+2]	;@1337B
	mov	ax, word ptr ds:[LINE_NUMBER]	;@1337F
	mov	si, word ptr ds:[LINE_SEGMENT]	;@13382
	mov	di, word ptr ds:[LINE_GROUP]	;@13386
	cmp	si, di	;@1338A
	je	@@1	;@1338C
	mov	es, di	;@1338E
	mov	di, word ptr es:[OBJ_INDEX]	;@13390
	jmp	short @@2	;@13395
@@1:	xor	di, di	;@13397
@@2:	mov	es, si	;@13399
	mov	si, word ptr es:[OBJ_INDEX]	;@1339B
	call	WRITE_LINNUM_ENTRY	;@133A0
	pop	si	;@133A3
	pop	es	;@133A4
	ret	;@133A5
; OBJ_WRITE_DEBUG: with debug information (/zi), first the compile-parameters record
; (WRITE_COMPILE_PARAMS). Then, in list order, the type records of the type items: array types
; (1Fh, WRITE_TYPEDEF_8), pointer types (1Bh-1Eh: WRITE_TYPEDEF_3, _5, _6, _7), structure or
; record types (19h, WRITE_TYPEDEF) and union types (1Ah, WRITE_TYPEDEF_2). A structure, record or
; union type is written after its member records: the record fields (18h, WRITE_RECORD_FIELD) and
; structure members (17h, WRITE_STRUC_MEMBER) that come before it in the list since the previous
; one, ended by END_STRUC_MEMBERS. LINE_NUMBER is borrowed as the cursor of that member walk.
OBJ_WRITE_DEBUG:	test	word ptr ds:[OPTION_FLAGS], 4000h	;@133A6
	je	@@1	;@133AC
	call	WRITE_COMPILE_PARAMS	;@133AE
@@1:	mov	cx, word ptr ds:[OBJ_ITEM_HEAD]	;@133B1
	mov	word ptr ds:[LINE_NUMBER], cx	;@133B5
@@2:	jcxz	@@4	;@133B9
	mov	es, cx	;@133BB
	mov	al, byte ptr es:[OBJ_KIND]	;@133BD
	push	es	;@133C1
	cmp	al, 1Fh	;@133C2
	je	@@5	;@133C4
	cmp	al, 1Bh	;@133C6
	je	@@6	;@133C8
	cmp	al, 1Ch	;@133CA
	je	@@7	;@133CC
	cmp	al, 1Dh	;@133CE
	je	@@8	;@133D0
	cmp	al, 1Eh	;@133D2
	je	@@9	;@133D4
	cmp	al, 19h	;@133D6
	je	@@11	;@133D8
	cmp	al, 1Ah	;@133DA
	je	@@12	;@133DC
@@3:	pop	es	;@133DE
	mov	cx, word ptr es:[OBJ_NEXT]	;@133DF
	jmp	@@2	;@133E4
@@4:	ret	;@133E6
@@5:	mov	bx, word ptr es:[OTYPE_BASE]	;@133E7
	mov	ax, word ptr es:[OTYPE_COUNT]	;@133EC
	mov	dx, word ptr es:[OTYPE_COUNT_HIGH]	;@133F0
	mov	bp, word ptr es:[OTYPE_INDEX]	;@133F5
	call	WRITE_TYPEDEF_8	;@133FA
	jmp	@@3	;@133FD
@@6:	mov	si, offset WRITE_TYPEDEF_3	;@133FF
	jmp	short @@10	;@13402
@@7:	mov	si, offset WRITE_TYPEDEF_5	;@13404
	jmp	short @@10	;@13407
@@8:	mov	si, offset WRITE_TYPEDEF_6	;@13409
	jmp	short @@10	;@1340C
@@9:	mov	si, offset WRITE_TYPEDEF_7	;@1340E
@@10:	mov	bx, word ptr es:[OTYPE_BASE]	;@13411
	mov	bp, word ptr es:[OTYPE_INDEX]	;@13416
	call	si	;@1341B
	jmp	@@3	;@1341D
@@11:	mov	si, offset WRITE_TYPEDEF	;@1341F
	jmp	short @@13	;@13422
@@12:	mov	si, offset WRITE_TYPEDEF_2	;@13424
@@13:	push	si	;@13427
	call	CLEAR_PENDING_RECORD	;@13428
	mov	ax, es	;@1342B
@@14:	mov	cx, word ptr ds:[LINE_NUMBER]	;@1342D
	mov	es, cx	;@13431
	mov	dx, word ptr es:[OBJ_NEXT]	;@13433
	mov	word ptr ds:[LINE_NUMBER], dx	;@13438
	cmp	ax, cx	;@1343C
	je	@@16	;@1343E
	cmp	byte ptr es:[OBJ_KIND], 18h	;@13440
	jne	@@15	;@13446
	push	ax	;@13448
	mov	ax, word ptr es:[OBJ_NAME]	;@13449
	mov	cl, byte ptr es:[OBJ_NAME_LENGTH]	;@1344D
	mov	bl, byte ptr es:[OFLD_WIDTH]	;@13452
	mov	bp, word ptr es:[OBJ_INDEX]	;@13457
	call	WRITE_RECORD_FIELD	;@1345C
	pop	ax	;@1345F
	jmp	@@14	;@13460
@@15:	cmp	byte ptr es:[OBJ_KIND], 17h	;@13462
	jne	@@14	;@13468
	push	ax	;@1346A
	mov	ax, word ptr es:[OBJ_NAME]	;@1346B
	mov	cl, byte ptr es:[OBJ_NAME_LENGTH]	;@1346F
	mov	bx, word ptr es:[OMEM_OFFSET]	;@13474
	mov	dx, word ptr es:[OMEM_OFFSET_HIGH]	;@13479
	mov	bp, word ptr es:[OBJ_INDEX]	;@1347E
	call	WRITE_STRUC_MEMBER	;@13483
	pop	ax	;@13486
	jmp	@@14	;@13487
@@16:	push	ax	;@13489
	call	END_STRUC_MEMBERS	;@1348A
	pop	ax	;@1348D
	mov	es, ax	;@1348E
	mov	ax, word ptr es:[OBJ_NAME]	;@13490
	mov	cl, byte ptr es:[OBJ_NAME_LENGTH]	;@13494
	mov	bx, word ptr es:[OSTR_SIZE]	;@13499
	mov	dx, word ptr es:[OSTR_SIZE_HIGH]	;@1349E
	mov	bp, word ptr es:[OBJ_INDEX]	;@134A3
	pop	si	;@134A8
	call	si	;@134A9
	jmp	@@3	;@134AB
; OBJ_WRITE_LOCALS_SEG: an item of kind 14h written as Turbo Debugger's local symbol record
; (WRITE_LOCALS),
; with the indexes of the items at +0Ah and +10h (segment and group, inferred).
OBJ_WRITE_LOCALS_SEG:	xor	di, di	;@134AE
	mov	cx, word ptr es:[OLOC_GROUP]	;@134B0
	cmp	cx, word ptr es:[OLOC_SEGMENT]	;@134B5
	je	@@1	;@134BA
	push	es	;@134BC
	mov	es, cx	;@134BD
	mov	di, word ptr es:[OBJ_INDEX]	;@134BF
	pop	es	;@134C4
@@1:	mov	bx, word ptr es:[OLOC_OFFSET]	;@134C5
	mov	dx, word ptr es:[OLOC_OFFSET_HIGH]	;@134CA
	push	es	;@134CF
	mov	es, word ptr es:[OLOC_SEGMENT]	;@134D0
	mov	si, word ptr es:[OBJ_INDEX]	;@134D5
	pop	es	;@134DA
	mov	ax, word ptr es:[OBJ_NAME]	;@134DB
	mov	cl, byte ptr es:[OBJ_NAME_LENGTH]	;@134DF
	xor	ch, ch	;@134E4
	mov	bp, word ptr es:[OBJ_INDEX]	;@134E6
	jmp	WRITE_LOCALS	;@134EB
; OBJ_WRITE_LOCALS, OBJ_WRITE_LOCALS_2: object items of kinds 15h and 16h: Turbo Debugger's local
; symbol records.
OBJ_WRITE_LOCALS:	mov	bx, word ptr es:[OLOC_OFFSET]	;@134EE
	mov	dx, word ptr es:[OLOC_OFFSET_HIGH]	;@134F3
	mov	ax, word ptr es:[OBJ_NAME]	;@134F8
	mov	cl, byte ptr es:[OBJ_NAME_LENGTH]	;@134FC
	mov	bp, word ptr es:[OBJ_INDEX]	;@13501
	jmp	WRITE_LOCALS_2	;@13506
OBJ_WRITE_LOCALS_2:	mov	ax, word ptr es:[OBJ_NAME]	;@13509
	mov	cl, byte ptr es:[OBJ_NAME_LENGTH]	;@1350D
	mov	bp, word ptr es:[OBJ_INDEX]	;@13512
	jmp	WRITE_LOCALS_3	;@13517
; ORDER_SEGMENTS: with /a (alphabetic segment order), the segment items sorted by name.
ORDER_SEGMENTS:	mov	cx, word ptr ds:[OBJ_ITEM_HEAD]	;@1351A
	jcxz	@@6	;@1351E
@@1:	mov	es, cx	;@13520
	cmp	byte ptr es:[OBJ_KIND], 0	;@13522
	je	@@4	;@13528
@@2:	mov	cx, word ptr es:[OBJ_NEXT]	;@1352A
@@3:	jcxz	@@5	;@1352F
	jmp	@@1	;@13531
@@4:	test	byte ptr es:[OSEG_ATTR], 2	;@13533
	jne	@@2	;@13539
	call	@@19	;@1353B
	mov	dx, es	;@1353E
	push	cx	;@13540
	call	@@7	;@13541
	pop	cx	;@13544
	jmp	@@3	;@13545
@@5:	mov	ax, word ptr ds:[SORTED_SEGMENT_HEAD]	;@13547
	and	ax, ax	;@1354A
	je	@@6	;@1354C
	xchg	word ptr ds:[OBJ_ITEM_HEAD], ax	;@1354E
	mov	es, word ptr ds:[SORTED_SEGMENT_TAIL]	;@13552
	mov	word ptr es:[OBJ_NEXT], ax	;@13556
	and	ax, ax	;@1355A
	je	@@6	;@1355C
	mov	cx, es	;@1355E
	mov	es, ax	;@13560
	mov	word ptr es:[OBJ_PREV], cx	;@13562
@@6:	ret	;@13567
@@7:	mov	cx, word ptr ds:[SORTED_SEGMENT_HEAD]	;@13568
@@8:	jcxz	@@9	;@1356C
	push	cx	;@1356E
	push	dx	;@1356F
	mov	ax, cx	;@13570
	call	@@14	;@13572
	pop	dx	;@13575
	pop	cx	;@13576
	jae	@@9	;@13577
	mov	es, cx	;@13579
	mov	cx, word ptr es:[OBJ_NEXT]	;@1357B
	jmp	@@8	;@13580
@@9:	mov	es, dx	;@13582
	mov	dx, es	;@13584
	jcxz	@@10	;@13586
	push	ds	;@13588
	mov	ds, cx	;@13589
	mov	ax, word ptr ds:[OBJ_PREV]	;@1358B
	mov	word ptr ds:[OBJ_PREV], dx	;@1358E
	pop	ds	;@13592
	jmp	short @@11	;@13593
@@10:	mov	ax, word ptr ds:[SORTED_SEGMENT_TAIL]	;@13595
	mov	word ptr ds:[SORTED_SEGMENT_TAIL], dx	;@13598
@@11:	and	ax, ax	;@1359C
	je	@@12	;@1359E
	push	ds	;@135A0
	mov	ds, ax	;@135A1
	mov	word ptr ds:[OBJ_NEXT], dx	;@135A3
	pop	ds	;@135A7
	jmp	short @@13	;@135A8
@@12:	mov	word ptr ds:[SORTED_SEGMENT_HEAD], dx	;@135AA
@@13:	mov	word ptr es:[OBJ_PREV], ax	;@135AE
	mov	word ptr es:[OBJ_NEXT], cx	;@135B2
	ret	;@135B7
@@14:	mov	es, ax	;@135B8
	call	@@18	;@135BA
	push	es	;@135BD
	mov	si, di	;@135BE
	mov	bx, cx	;@135C0
	mov	es, dx	;@135C2
	call	@@18	;@135C4
	pop	ds	;@135C7
	cmp	cx, bx	;@135C8
	mov	bh, cl	;@135CA
	jb	@@15	;@135CC
	mov	cl, bl	;@135CE
@@15:	repe cmpsb	;@135D0
	je	@@17	;@135D2
@@16:	mov	ax, ss	;@135D4
	mov	ds, ax	;@135D6
	ret	;@135D8
@@17:	cmp	bl, bh	;@135D9
	jmp	@@16	;@135DB
@@18:	mov	ax, word ptr es:[OBJ_NAME]	;@135DD
	mov	cl, byte ptr es:[OBJ_NAME_LENGTH]	;@135E1
	mov	ch, 0	;@135E6
	push	cs	;@135E8
	call	HANDLE_ADDRESS	;@135E9
	ret	;@135EC
@@19:	mov	dx, word ptr es:[OBJ_PREV]	;@135ED
	mov	cx, word ptr es:[OBJ_NEXT]	;@135F2
	jcxz	@@20	;@135F7
	push	ds	;@135F9
	mov	ds, cx	;@135FA
	mov	word ptr ds:[OBJ_PREV], dx	;@135FC
	pop	ds	;@13600
	jmp	short @@21	;@13601
@@20:	mov	word ptr ds:[OBJ_ITEM_TAIL], dx	;@13603
@@21:	and	dx, dx	;@13607
	je	@@22	;@13609
	push	ds	;@1360B
	mov	ds, dx	;@1360C
	mov	word ptr ds:[OBJ_NEXT], cx	;@1360E
	pop	ds	;@13612
	jmp	short @@23	;@13613
@@22:	mov	word ptr ds:[OBJ_ITEM_HEAD], cx	;@13615
@@23:	ret	;@13619
; OBJ_WRITE_MODULE, OBJ_WRITE_DEPENDENCY, OBJ_WRITE_INCLUDELIB, OBJ_WRITE_GROUP, OBJ_WRITE_EXTERN,
; OBJ_WRITE_SEGMENT, OBJ_WRITE_SEGMENT_2: write an object item's records, called by
; WRITE_OBJECT_MODULE through FOR_EACH_OF_KIND. OBJ_WRITE_MODULE writes the module's THEADR
; (WRITE_THEADR) and sets KIND_ITEM_WRITTEN. OBJ_WRITE_SEGMENT writes, for a segment without
; OSEG_ATTR bit 1, its LNAMES and SEGDEF (WRITE_LNAMES_SEGDEF: name, frame, class, attributes,
; size), keeping its index at +8. OBJ_WRITE_GROUP writes a group's GRPDEF with its segments'
; indexes, keeping its index at +8. OBJ_WRITE_SEGMENT_2 writes a segment with OSEG_ATTR bit 1
; (placed in the segment OSEG_FRAME) as a COMDEF entry (WRITE_COMDEF with CH 2: the outer
; segment's index as the type, its size as the length), keeping its index ORed with 4000h at +8.
OBJ_WRITE_MODULE:	mov	byte ptr ds:[KIND_ITEM_WRITTEN], 0FFh	;@1361A
	mov	dx, word ptr es:[OBJ_NAME]	;@1361F
	mov	cl, byte ptr es:[OBJ_NAME_LENGTH]	;@13624
	jmp	WRITE_THEADR	;@13629
OBJ_WRITE_SEGMENT:	mov	dl, byte ptr es:[OSEG_ATTR]	;@1362C
	test	dl, 2	;@13631
	jne	@@1	;@13634
	push	es	;@13636
	mov	ax, word ptr es:[OBJ_NAME]	;@13637
	mov	cl, byte ptr es:[OBJ_NAME_LENGTH]	;@1363B
	mov	bx, word ptr es:[OSEG_FRAME]	;@13640
	mov	si, word ptr es:[OSEG_CLASS]	;@13645
	mov	dh, byte ptr es:[OSEG_CLASS_LENGTH]	;@1364A
	mov	di, word ptr es:[OSEG_SIZE]	;@1364F
	mov	bp, word ptr es:[OSEG_SIZE_HIGH]	;@13654
	call	WRITE_LNAMES_SEGDEF	;@13659
	pop	es	;@1365C
	mov	word ptr es:[OBJ_INDEX], ax	;@1365D
@@1:	ret	;@13661
OBJ_WRITE_GROUP:	push	es	;@13662
	mov	ax, word ptr es:[OBJ_NAME]	;@13663
	mov	cl, byte ptr es:[OBJ_NAME_LENGTH]	;@13667
	call	WRITE_GRPDEF	;@1366C
	pop	es	;@1366F
	mov	word ptr es:[OBJ_INDEX], ax	;@13670
	mov	cx, word ptr es:[OGRP_SEGMENTS]	;@13674
@@1:	jcxz	@@2	;@13679
	mov	es, cx	;@1367B
	push	es	;@1367D
	mov	ax, word ptr es:[OBJ_INDEX]	;@1367E
	call	WRITE_GROUP_MEMBER	;@13682
	pop	es	;@13685
	mov	cx, word ptr es:[OSEG_GROUP_NEXT]	;@13686
	jmp	@@1	;@1368B
@@2:	jmp	END_GROUP_RECORD	;@1368D
; OBJ_WRITE_COMM: write a communal variable's COMDEF entry (WRITE_COMDEF): its name; CH 1 for FAR
; when OCOMM_FAR (+14h) is set, else 0 for NEAR; the element count DX:BX (+0Ch, +0Eh); and the
; element size DI:SI (+10h, +12h). The external index it gets is kept at +8.
OBJ_WRITE_COMM:	push	es	;@13690
	mov	ax, word ptr es:[OBJ_NAME]	;@13691
	mov	cl, byte ptr es:[OBJ_NAME_LENGTH]	;@13695
	mov	ch, byte ptr es:[OCOMM_FAR]	;@1369A
	and	ch, ch	;@1369F
	je	@@1	;@136A1
	mov	ch, 1	;@136A3
@@1:	mov	bx, word ptr es:[OCOMM_COUNT]	;@136A5
	mov	dx, word ptr es:[OCOMM_COUNT_HIGH]	;@136AA
	mov	si, word ptr es:[OCOMM_SIZE]	;@136AF
	mov	di, word ptr es:[OCOMM_SIZE_HIGH]	;@136B4
	call	WRITE_COMDEF	;@136B9
	pop	es	;@136BC
	mov	word ptr es:[OBJ_INDEX], ax	;@136BD
	ret	;@136C1
OBJ_WRITE_SEGMENT_2:	test	byte ptr es:[OSEG_ATTR], 2	;@136C2
	je	@@1	;@136C8
	push	es	;@136CA
	mov	ax, word ptr es:[OBJ_NAME]	;@136CB
	mov	cl, byte ptr es:[OBJ_NAME_LENGTH]	;@136CF
	mov	ch, 2	;@136D4
	mov	si, word ptr es:[OSEG_SIZE]	;@136D6
	mov	di, word ptr es:[OSEG_SIZE_HIGH]	;@136DB
	mov	es, word ptr es:[OSEG_FRAME]	;@136E0
	mov	bx, word ptr es:[OBJ_INDEX]	;@136E5
	call	WRITE_COMDEF	;@136EA
	pop	es	;@136ED
	or	ax, 4000h	;@136EE
	mov	word ptr es:[OBJ_INDEX], ax	;@136F1
@@1:	ret	;@136F5
; OBJ_WRITE_EXTERN: an external's EXTDEF (index kept at +8); with /zi (OPTION_FLAGS 4000h) also its
; type
; record (WRITE_EXTERNAL_TYPE).
OBJ_WRITE_EXTERN:	push	es	;@136F6
	mov	ax, word ptr es:[OBJ_NAME]	;@136F7
	mov	cl, byte ptr es:[OBJ_NAME_LENGTH]	;@136FB
	call	WRITE_EXTDEF	;@13700
	pop	es	;@13703
	mov	word ptr es:[OBJ_INDEX], ax	;@13704
	test	word ptr ds:[OPTION_FLAGS], 4000h	;@13708
	jne	@@1	;@1370E
	ret	;@13710
@@1:	push	es	;@13711
	call	FLUSH_PENDING_RECORD	;@13712
	pop	es	;@13715
	mov	ax, word ptr es:[OEXT_TYPE]	;@13716
	call	WRITE_EXTERNAL_TYPE	;@1371A
	jmp	END_EXTDEF	;@1371D
; OBJ_WRITE_PUBLICDLL, OBJ_WRITE_LPUBDEF: object items of kind 12h (a PUBLICDLL: PUBDEF and
; EXPDEF) and 13h (a symbol a fixup refers to that is not public: an LPUBDEF, B6h, a local
; public); kind 0Bh, a public, is written by the local @@1 just after.
OBJ_WRITE_PUBLICDLL:	push	es	;@13720
	call	@@1	;@13721
	pop	es	;@13724
	mov	ax, word ptr es:[OBJ_NAME]	;@13725
	mov	cl, byte ptr es:[OBJ_NAME_LENGTH]	;@13729
	jmp	WRITE_EXPDEF	;@1372E
; OBJ_WRITE_PUBLIC: the FOR_EACH_OF_KIND routine for kind 0Bh, a public (the local @@1).
OBJ_WRITE_PUBLIC	equ	$	; equ $, not a label, to keep the @@ scope
@@1:	xor	si, si	;@13731
	xor	di, di	;@13733
	mov	cx, word ptr es:[OPUB_SEGMENT]	;@13735
	jcxz	@@3	;@1373A
	mov	dx, word ptr es:[OPUB_GROUP]	;@1373C
	push	es	;@13741
	mov	es, cx	;@13742
	mov	si, word ptr es:[OBJ_INDEX]	;@13744
	cmp	dx, cx	;@13749
	je	@@2	;@1374B
	mov	es, dx	;@1374D
	mov	di, word ptr es:[OBJ_INDEX]	;@1374F
@@2:	pop	es	;@13754
@@3:	mov	bx, word ptr es:[OPUB_OFFSET]	;@13755
	mov	dx, word ptr es:[OPUB_OFFSET_HIGH]	;@1375A
	mov	ax, word ptr es:[OBJ_NAME]	;@1375F
	mov	cl, byte ptr es:[OBJ_NAME_LENGTH]	;@13763
	push	es	;@13768
	call	WRITE_PUBDEF	;@13769
	pop	es	;@1376C
	test	word ptr ds:[OPTION_FLAGS], 4000h	;@1376D
	jne	@@4	;@13773
	ret	;@13775
@@4:	mov	ax, word ptr es:[OPUB_NUMBER]	;@13776
	jmp	WRITE_PUBLIC_TYPE	;@1377A
OBJ_WRITE_LPUBDEF:	xor	si, si	;@1377D
	xor	di, di	;@1377F
	mov	cx, word ptr es:[OPUB_SEGMENT]	;@13781
	jcxz	@@2	;@13786
	mov	dx, word ptr es:[OPUB_GROUP]	;@13788
	push	es	;@1378D
	mov	es, cx	;@1378E
	mov	si, word ptr es:[OBJ_INDEX]	;@13790
	cmp	dx, cx	;@13795
	je	@@1	;@13797
	mov	es, dx	;@13799
	mov	di, word ptr es:[OBJ_INDEX]	;@1379B
@@1:	pop	es	;@137A0
@@2:	mov	bx, word ptr es:[OPUB_OFFSET]	;@137A1
	mov	dx, word ptr es:[OPUB_OFFSET_HIGH]	;@137A6
	mov	ax, word ptr es:[OBJ_NAME]	;@137AB
	mov	cl, byte ptr es:[OBJ_NAME_LENGTH]	;@137AF
	jmp	WRITE_LPUBDEF	;@137B4
; OBJ_WRITE_MODEND: the object item of kind 0Eh (END and its start address) as the MODEND record.
OBJ_WRITE_MODEND:	cmp	byte ptr es:[OMOD_TYPE], 0	;@137B7
	je	@@1	;@137BD
	mov	bx, DEBUG_STREAM_HANDLERS+12h	;@137BF
	mov	ax, word ptr es:[OMOD_FRAME]	;@137C2
	mov	dx, word ptr es:[OMOD_TARGET]	;@137C6
	push	es	;@137CB
	mov	es, ax	;@137CC
	mov	si, word ptr es:[OBJ_INDEX]	;@137CE
	mov	al, byte ptr es:[OBJ_KIND]	;@137D3
	xlat	;@137D7
	mov	cl, al	;@137D8
	mov	es, dx	;@137DA
	mov	di, word ptr es:[OBJ_INDEX]	;@137DC
	mov	al, byte ptr es:[OBJ_KIND]	;@137E1
	xlat	;@137E5
	mov	ch, al	;@137E6
	pop	es	;@137E8
	mov	bx, word ptr es:[OMOD_OFFSET]	;@137E9
	mov	dx, word ptr es:[OMOD_OFFSET_HIGH]	;@137EE
@@1:	mov	al, byte ptr es:[OMOD_TYPE]	;@137F3
	jmp	WRITE_MODEND	;@137F7
; OBJ_WRITE_SEGMENT_DATA: write a segment's data stream as data records. Each run of data entries
; (kind 3, with the fixup blocks among them, up to 400h bytes) becomes one LEDATA record followed
; by the run's fixups. Each DUP entry (kind 2) becomes an LIDATA record (WRITE_DUP_BLOCK) followed
; by its fixups (DUP_BLOCK_FIXUPS). A DUP entry with an empty item list (+0Ch 0) ends the whole
; walk, so nothing after it is written. Other entries (room reserved, ORG marks) are passed over.
OBJ_WRITE_SEGMENT_DATA:	mov	ax, word ptr es:[OBJ_INDEX]	;@137FA
	mov	word ptr ds:[DATA_SEGMENT_INDEX], ax	;@137FE
	mov	ax, word ptr es:[OSEG_FIRST]	;@13801
	and	ax, ax	;@13805
	je	@@3	;@13807
@@1:	mov	es, ax	;@13809
	mov	al, byte ptr es:[OBJ_KIND]	;@1380B
	cmp	al, 6	;@1380F
	je	@@4	;@13811
	cmp	al, 3	;@13813
	je	@@4	;@13815
	cmp	al, 2	;@13817
	jne	@@2	;@13819
	jmp	@@14	;@1381B
@@2:	mov	ax, word ptr es:[OBJ_NEXT]	;@1381E
	and	ax, ax	;@13822
	jne	@@1	;@13824
@@3:	ret	;@13826
@@4:	mov	word ptr ds:[DATA_RUN_START], es	;@13827
@@5:	cmp	byte ptr es:[OBJ_KIND], 3	;@1382B
	je	@@6	;@13831
	mov	es, word ptr es:[OBJ_NEXT]	;@13833
	jmp	@@5	;@13838
@@6:	mov	bx, word ptr es:[DENT_LOC]	;@1383A
	mov	ax, word ptr es:[DENT_LOC_HIGH]	;@1383F
	mov	word ptr ds:[DATA_OFFSET], bx	;@13843
	mov	word ptr ds:[DATA_OFFSET+2], ax	;@13847
	mov	dx, word ptr ds:[DATA_SEGMENT_INDEX]	;@1384A
	push	es	;@1384E
	call	WRITE_LEDATA_BEGIN	;@1384F
	pop	ds	;@13852
	xor	dx, dx	;@13853
@@7:	mov	si, 0Eh	;@13855
	mov	cx, word ptr ds:[DENT_COUNT]	;@13858
	mov	di, dx	;@1385C
	add	dx, cx	;@1385E
	call	LEDATA_PUT_BYTES	;@13860
	mov	word ptr ss:[DATA_RUN_END], ds	;@13863
@@8:	mov	ax, word ptr ds:[OBJ_NEXT]	;@13868
	and	ax, ax	;@1386B
	je	@@9	;@1386D
	mov	ds, ax	;@1386F
	mov	al, byte ptr ds:[OBJ_KIND]	;@13871
	cmp	al, 6	;@13874
	je	@@8	;@13876
	cmp	al, 3	;@13878
	jne	@@9	;@1387A
	mov	ax, word ptr ds:[DENT_COUNT]	;@1387C
	add	ax, dx	;@1387F
	cmp	ax, 400h	;@13881
	jb	@@7	;@13884
@@9:	mov	di, dx	;@13886
	mov	ax, ss	;@13888
	mov	ds, ax	;@1388A
	call	WRITE_LEDATA_END	;@1388C
	call	CLEAR_PENDING_RECORD	;@1388F
	mov	ax, word ptr ds:[DATA_RUN_START]	;@13892
@@10:	cmp	ax, word ptr ds:[DATA_RUN_END]	;@13895
	je	@@13	;@13899
	mov	es, ax	;@1389B
	cmp	byte ptr es:[OBJ_KIND], 6	;@1389D
	je	@@11	;@138A3
	mov	ax, word ptr es:[OBJ_NEXT]	;@138A5
	jmp	@@10	;@138A9
@@11:	mov	di, 0Ah	;@138AB
@@12:	mov	ax, word ptr es:[di+FIX_LOC]	;@138AE
	sub	ax, word ptr ds:[DATA_OFFSET]	;@138B2
	push	es	;@138B6
	push	di	;@138B7
	call	OBJ_WRITE_FIXUP	;@138B8
	pop	di	;@138BB
	pop	es	;@138BC
	add	di, 9	;@138BD
	cmp	di, word ptr es:[SENT_USED]	;@138C0
	jb	@@12	;@138C5
	mov	ax, word ptr es:[OBJ_NEXT]	;@138C7
	jmp	@@10	;@138CB
@@13:	call	FLUSH_PENDING_RECORD	;@138CD
	mov	es, word ptr ds:[DATA_RUN_END]	;@138D0
	jmp	@@2	;@138D4
@@14:	mov	word ptr ds:[DATA_RUN_END], es	;@138D7
	cmp	word ptr es:[DLIST_FIRST], 0	;@138DB
	je	@@16	;@138E1
	call	@@17	;@138E3
	mov	dx, word ptr ds:[DATA_SEGMENT_INDEX]	;@138E6
	mov	bx, word ptr es:[DUP_LOC]	;@138EA
	mov	ax, word ptr es:[DUP_LOC_HIGH]	;@138EF
	mov	word ptr ds:[DATA_OFFSET], bx	;@138F3
	mov	word ptr ds:[DATA_OFFSET+2], ax	;@138F7
	call	WRITE_LIDATA_BEGIN	;@138FA
	mov	byte ptr ds:[LIDATA_RECORD_OPEN], 0	;@138FD
	call	WRITE_DUP_BLOCK	;@13902
	cmp	byte ptr ds:[LIDATA_RECORD_OPEN], 0	;@13905
	je	@@15	;@1390A
	call	END_LIDATA_RECORD	;@1390C
@@15:	mov	ax, word ptr es:[DLIST_SIZE]	;@1390F
	add	word ptr ds:[DATA_OFFSET], ax	;@13913
	mov	ax, word ptr es:[DLIST_SIZE_HIGH]	;@13917
	adc	word ptr ds:[DATA_OFFSET+2], ax	;@1391B
	call	CLEAR_PENDING_RECORD	;@1391F
	call	LIDATA_HEADER_SIZES	;@13922
	mov	word ptr ds:[LIDATA_BLOCK_HEADER], ax	;@13925
	mov	word ptr ds:[LIDATA_LEAF_HEADER], bx	;@13928
	xor	dx, dx	;@1392C
	call	DUP_BLOCK_FIXUPS	;@1392E
	call	FLUSH_PENDING_RECORD	;@13931
	mov	es, word ptr ds:[DATA_RUN_END]	;@13934
	jmp	@@2	;@13938
@@16:	ret	;@1393B
@@17:	xor	cl, cl	;@1393C
	cmp	word ptr es:[DUP_LOC_HIGH], 0	;@1393E
	jne	@@23	;@13944
	cmp	word ptr es:[DUP_COUNT_HIGH], 0	;@13946
	jne	@@23	;@1394C
@@18:	push	es	;@1394E
	mov	es, word ptr es:[DLIST_FIRST]	;@1394F
@@19:	cmp	byte ptr es:[OBJ_KIND], 2	;@13954
	jne	@@21	;@1395A
	cmp	word ptr es:[DUP_COUNT_HIGH], 0	;@1395C
	je	@@20	;@13962
	mov	cl, 1	;@13964
@@20:	call	@@18	;@13966
@@21:	mov	ax, word ptr es:[OBJ_NEXT]	;@13969
	or	ax, ax	;@1396D
	je	@@22	;@1396F
	mov	es, ax	;@13971
	jmp	@@19	;@13973
@@22:	pop	es	;@13975
	ret	;@13976
@@23:	mov	cl, 1	;@13977
	ret	;@13979
; WRITE_DUP_BLOCK, DUP_BLOCK_NEXT, DUP_BLOCK_ITEM, DUP_BLOCK_DONE, COUNT_DUP_ITEMS: a DUP block of
; a segment's data as a repeat block: its items (data, zeros, nested blocks) counted and written.
WRITE_DUP_BLOCK:	call	COUNT_DUP_ITEMS	;@1397A
	jcxz	@@1	;@1397D
	mov	byte ptr ds:[LIDATA_RECORD_OPEN], 1	;@1397F
@@1:	add	cx, bx	;@13984
	mov	ax, word ptr es:[DUP_COUNT]	;@13986
	mov	dx, word ptr es:[DUP_COUNT_HIGH]	;@1398A
	call	WRITE_LIDATA_REPEAT	;@1398F
	push	es	;@13992
	mov	es, word ptr es:[DLIST_FIRST]	;@13993
	jmp	short DUP_BLOCK_ITEM	;@13998
DUP_BLOCK_NEXT:	mov	ax, word ptr es:[OBJ_NEXT]	;@1399A
	or	ax, ax	;@1399E
	je	DUP_BLOCK_DONE	;@139A0
	mov	es, ax	;@139A2
DUP_BLOCK_ITEM:	mov	al, byte ptr es:[OBJ_KIND]	;@139A4
	cmp	al, 3	;@139A8
	je	@@1	;@139AA
	cmp	al, 7	;@139AC
	je	@@2	;@139AE
	cmp	al, 2	;@139B0
	je	@@3	;@139B2
	jmp	DUP_BLOCK_NEXT	;@139B4
@@1:	mov	cx, word ptr es:[DENT_COUNT]	;@139B6
	mov	si, 0Eh	;@139BB
	call	WRITE_LIDATA_BYTES	;@139BE
	jmp	DUP_BLOCK_NEXT	;@139C1
@@2:	mov	cx, word ptr es:[DENT_COUNT]	;@139C3
	call	WRITE_LIDATA_ZEROS	;@139C8
	jmp	DUP_BLOCK_NEXT	;@139CB
@@3:	call	WRITE_DUP_BLOCK	;@139CD
	jmp	DUP_BLOCK_NEXT	;@139D0
DUP_BLOCK_DONE:	pop	es	;@139D2
	ret	;@139D3
COUNT_DUP_ITEMS:	push	es	;@139D4
	xor	bx, bx	;@139D5
	xor	cx, cx	;@139D7
	mov	ax, word ptr es:[DLIST_FIRST]	;@139D9
	or	ax, ax	;@139DD
	je	@@4	;@139DF
@@1:	mov	es, ax	;@139E1
	mov	al, byte ptr es:[OBJ_KIND]	;@139E3
	cmp	al, 3	;@139E7
	je	@@2	;@139E9
	cmp	al, 2	;@139EB
	je	@@2	;@139ED
	cmp	al, 7	;@139EF
	jne	@@3	;@139F1
	inc	bx	;@139F3
	jmp	short @@3	;@139F4
@@2:	inc	cx	;@139F6
@@3:	mov	ax, word ptr es:[OBJ_NEXT]	;@139F7
	or	ax, ax	;@139FB
	jne	@@1	;@139FD
@@4:	pop	es	;@139FF
	ret	;@13A00
; DUP_BLOCK_FIXUPS: the fixups inside a DUP block written (their places relative to the block).
DUP_BLOCK_FIXUPS:	add	dx, word ptr ds:[LIDATA_BLOCK_HEADER]	;@13A01
	xor	cx, cx	;@13A05
	xor	bx, bx	;@13A07
	push	es	;@13A09
	mov	es, word ptr es:[DLIST_FIRST]	;@13A0A
	jmp	short @@2	;@13A0F
@@1:	mov	ax, word ptr es:[OBJ_NEXT]	;@13A11
	or	ax, ax	;@13A15
	je	@@6	;@13A17
	mov	es, ax	;@13A19
@@2:	mov	al, byte ptr es:[OBJ_KIND]	;@13A1B
	cmp	al, 3	;@13A1F
	je	@@3	;@13A21
	cmp	al, 7	;@13A23
	je	@@3	;@13A25
	cmp	al, 6	;@13A27
	je	@@5	;@13A29
	cmp	al, 2	;@13A2B
	je	@@4	;@13A2D
	jmp	@@1	;@13A2F
@@3:	add	dx, word ptr ds:[LIDATA_LEAF_HEADER]	;@13A31
	mov	ax, word ptr es:[DENT_COUNT]	;@13A35
	add	dx, ax	;@13A39
	add	bx, ax	;@13A3B
	adc	cx, 0	;@13A3D
	jmp	@@1	;@13A40
@@4:	call	DUP_BLOCK_FIXUPS	;@13A42
	push	dx	;@13A45
	mov	si, word ptr es:[DLIST_SIZE]	;@13A46
	mov	di, word ptr es:[DLIST_SIZE_HIGH]	;@13A4B
	mov	bx, word ptr es:[DUP_COUNT]	;@13A50
	mov	cx, word ptr es:[DUP_COUNT_HIGH]	;@13A55
	call	far ptr FAR_MUL_32_RESULT	;@13A5A
	add	bx, word ptr es:[DUP_LOC]	;@13A5F
	adc	cx, word ptr es:[DUP_LOC_HIGH]	;@13A64
	pop	dx	;@13A69
	jmp	@@1	;@13A6A
@@5:	push	bx	;@13A6C
	push	cx	;@13A6D
	push	dx	;@13A6E
	mov	di, 0Ah	;@13A6F
	mov	ax, word ptr es:[di+FIX_LOC]	;@13A72
	sub	ax, bx	;@13A76
	add	ax, dx	;@13A78
	add	ax, word ptr ds:[LIDATA_LEAF_HEADER]	;@13A7A
	push	es	;@13A7E
	call	OBJ_WRITE_FIXUP	;@13A7F
	pop	es	;@13A82
	pop	dx	;@13A83
	pop	cx	;@13A84
	pop	bx	;@13A85
	jmp	@@1	;@13A86
@@6:	pop	es	;@13A88
	ret	;@13A89
; OBJ_WRITE_FIXUP: write one fixup of a fixup block (ES:DI, 9 bytes) as a FIXUPP subrecord
; (WRITE_FIXUP) at the place AX in the data record. Its kind (+0) goes in DL, the object indexes
; (+8) of its two items (+5, +7) in SI and DI, and their methods, looked up by the items' kinds in
; the table at 1A82h, in CL and CH (formerly FIXUP_TARGET_METHODS).
OBJ_WRITE_FIXUP:	push	ax	;@13A8A
	mov	ax, word ptr es:[di+FIX_FRAME]	;@13A8B
	mov	dx, word ptr es:[di+FIX_TARGET]	;@13A8F
	mov	ch, byte ptr es:[di]	;@13A93
	mov	bx, DEBUG_STREAM_HANDLERS+12h	;@13A96
	mov	es, ax	;@13A99
	mov	si, word ptr es:[OBJ_INDEX]	;@13A9B
	mov	al, byte ptr es:[OBJ_KIND]	;@13AA0
	xlat	;@13AA4
	mov	cl, al	;@13AA5
	mov	es, dx	;@13AA7
	mov	di, word ptr es:[OBJ_INDEX]	;@13AA9
	mov	al, byte ptr es:[OBJ_KIND]	;@13AAE
	xlat	;@13AB2
	mov	dl, ch	;@13AB3
	mov	ch, al	;@13AB5
	pop	bx	;@13AB7
	jmp	WRITE_FIXUP	;@13AB8
; FOR_EACH_OF_KIND: call BX for each entry of the list at [4FE8h] whose kind (+4) is AL.
FOR_EACH_OF_KIND:	mov	cx, word ptr ds:[OBJ_ITEM_HEAD]	;@13ABB
@@1:	jcxz	@@3	;@13ABF
	mov	es, cx	;@13AC1
	push	word ptr es:[OBJ_NEXT]	;@13AC3
	cmp	byte ptr es:[OBJ_KIND], al	;@13AC8
	jne	@@2	;@13ACD
	push	ax	;@13ACF
	push	bx	;@13AD0
	call	bx	;@13AD1
	pop	bx	;@13AD3
	pop	ax	;@13AD4
@@2:	pop	cx	;@13AD5
	jmp	@@1	;@13AD6
@@3:	ret	;@13AD8
C0F9B	ends
	end
