; /* target: CODE_8_R8UNIT */
; /* opts: /ml */
;
; CODE_8: BCC's built-in inline assembler (resident).  Hand-written
; assembly with a single far entry,
;
;     int far pascal ASM_ASSEMBLE_STATEMENT(char far * far *text, unsigned length,
;                                 int mode);
;
; called from BLKLAYOT for each asm statement.  It returns 0 or a positive
; value on success and a negative code that the caller maps to an error
; message.  Its 0x1C0-byte frame holds the parser state, shared by the
; near routines through BP.
;
; The assembler is four modules, each beginning on a word:
;   INLINASM.ASM  this one: the statement driver, the operand parser, an expression
;                 evaluator (one routine per precedence level; most have a table of
;                 operator token, handler offset pairs walked by ASM_MATCH_OPERATOR_TABLE,
;                 where a handler is the table's address plus its word), and number
;                 scanning with B/O/D/H radix suffixes and one digit accumulator per
;                 radix (acc_*)
;   ASMENCOD.ASM  the encoder of instructions
;   ASMOPTAB.ASM  the table of mnemonics
;   ASMKEYTB.ASM  the table of registers and operator words
; The stub of BC.EXE's overlay shows them: its last seven entries are the seven names that
; this module uses from the other three.
;
; ASMKEYTB.ASM's last 11 bytes lie at or after 1970:0000, where CODE_9's paragraph begins,
; so CODE_9's code starts at 1970:000B.
;
; The segment starts 4 bytes into paragraph 1775h (CODE_7 ends there), so
; code offsets the module loads as numbers are written as `offset label`;
; the linker adds the 4.
;
; BC.EXE, the IDE, holds the same modules in an overlay (12E0:0000).  They differ in two
; flag tests, on a word where BCC.EXE has a byte.  The source is the same otherwise;
; probably one of the two was assembled from a slightly later version.

DGROUP		group	_DATA,_BSS
_DATA		segment word public 'DATA'
_DATA		ends
_BSS		segment word public 'BSS'
_BSS		ends

		extrn	DECODE_ASM_SYMBOL:far
		extrn	EMIT_ASM_BYTE:far
		extrn	EMIT_ASM_FIXUP_OPERAND:far
		extrn	EMIT_SEGMENT_PREFIX:far
		extrn	ASM_FLUSH_KIND2_STUB:far
		extrn	ASM_COLON_LABEL_STUB:far

; Operator keyword tokens (the payload byte of each entry in the register
; table ASM_KEYWORD_HASH_TABLE); the dispatch tables are keyed by them.
TOK_NOT		equ	43h
TOK_OFFSET		equ	44h
TOK_SEG		equ	45h
TOK_TYPE		equ	46h
TOK_OR		equ	48h
TOK_XOR		equ	49h
TOK_AND		equ	4Ah
TOK_MOD		equ	4Bh
TOK_SHR		equ	4Ch
TOK_SHL		equ	4Dh
TOK_HIGH		equ	4Eh
TOK_LOW		equ	4Fh
TOK_PTR		equ	50h

CODE8		segment word public 'CODE'
		assume	cs:CODE8,ds:DGROUP

; in the other modules of the assembler
		extrn	ASM_KEYWORD_TABLE_ADDRESS:near
		extrn	ASM_OPCODE_TABLE_ADDRESS:near
		extrn	ASM_ENCODE_INSTRUCTION:near
		extrn	ASM_CHECK_IMM_FITS_WORD:near
		extrn	ASM_IMM_FITS_BYTE:near
		extrn	ASM_QUEUE_EMIT_RECORD:near
		extrn	ASM_EMIT_PREFIX_LIST:near

		public	ASM_ASSEMBLE_STATEMENT

ASM_ASSEMBLE_STATEMENT	proc	far
		push	bp
		mov	bp,sp
		sub	sp,1C0h
		call	ASM_INIT_STATE
		mov	byte ptr [bp-1Bh],1
		call	ASM_NEXT_TOKEN
		mov	ax,word ptr [bp-12h]
		mov	word ptr [bp-14h],ax
		call	ASM_PARSE_LABEL_PREFIX
		call	ASM_PARSE_PREFIXES
		dec	byte ptr [bp-1Bh]
		call	ASM_PARSE_DATA_DIRECTIVE
		je	short ASM_STMT_FLUSH
		mov	al,3Bh
		call	ASM_ACCEPT_TOKEN
		je	short ASM_STMT_PARSE_INSTRUCTION
		call	ASM_EMIT_PREFIX_LIST
		jmp	short ASM_STMT_FLUSH
ASM_STMT_PARSE_INSTRUCTION:
		mov	al,41h
		call	ASM_EXPECT_TOKEN
		call	ASM_PARSE_OPERANDS
		call	ASM_ENCODE_INSTRUCTION
ASM_STMT_FLUSH:
		call	ASM_FLUSH_EMIT_RECORDS
		xor	ax,ax
ASM_STATEMENT_EXIT:
		mov	cx,word ptr [bp-12h]
		lds	bx,[bp+0Ah]
		mov	word ptr [bx],cx
		mov	si,word ptr [bp-4]
		mov	di,word ptr [bp-6]
		mov	sp,bp
		pop	bp
		retf	8
ASM_ASSEMBLE_STATEMENT	endp
		public	ASM_STATEMENT_EXIT

		public	ASM_INIT_STATE

ASM_INIT_STATE	proc	near
		mov	word ptr [bp-4],si
		mov	word ptr [bp-6],di
		lea	ax,[bp+0FA58h]
		mov	word ptr [bp-8],ax
		les	bx,[bp+0Ah]
		les	bx,es:[bx]
		mov	word ptr [bp-12h],bx
		mov	word ptr [bp-10h],es
		xor	ax,ax
		mov	word ptr [bp-14h],ax
		mov	word ptr [bp-3Ah],ax
		mov	word ptr [bp-38h],ax
		mov	word ptr [bp-0Eh],ax
		mov	word ptr [bp+0FEF0h],ax
		mov	byte ptr [bp-25h],al
		ret
ASM_INIT_STATE	endp

		public	ASM_FLUSH_EMIT_RECORDS

ASM_FLUSH_EMIT_RECORDS	proc	near
		lea	si,[bp+0FE82h]
ASM_FLUSH_RECORD_LOOP:
		sub	word ptr [bp+0FEF0h],0Ah
		jc	short ASM_FLUSH_DONE
		cld
		push	si
		xor	ax,ax
		lodsb
		mov	bx,ax
		lodsb
		mov	cx,ax
		lodsw
		xchg	ax,dx
		lodsw
		xchg	ax,dx
		dec	bx
		js	short ASM_FLUSH_KIND0_BYTE
		je	short ASM_FLUSH_KIND1_FIXUP
		dec	bx
		je	short ASM_FLUSH_KIND2_RECORD
		push	ax
		mov	ax,cx
		and	cl,0FEh
		push	cx
		and	al,1
		push	ax
		call	far ptr EMIT_SEGMENT_PREFIX
		jmp	short ASM_FLUSH_CHECK_RESULT
ASM_FLUSH_KIND0_BYTE:
		push	ax
		call	far ptr EMIT_ASM_BYTE
		jmp	short ASM_FLUSH_CHECK_RESULT
ASM_FLUSH_KIND1_FIXUP:
		push	cx
		push	word ptr [si+2]
		push	word ptr [si]
		push	dx
		push	ax
		call	far ptr EMIT_ASM_FIXUP_OPERAND
		jmp	short ASM_FLUSH_CHECK_RESULT
ASM_FLUSH_KIND2_RECORD:
		push	ax
		push	word ptr [si+2]
		push	word ptr [si]
		call	far ptr ASM_FLUSH_KIND2_STUB
ASM_FLUSH_CHECK_RESULT:
		or	ax,ax
		je	short ASM_FLUSH_NEXT_RECORD
		jmp	ASM_REWIND_AND_EXIT
ASM_FLUSH_NEXT_RECORD:
		pop	si
		add	si,0Ah
		jmp	short ASM_FLUSH_RECORD_LOOP
ASM_FLUSH_DONE:
		mov	word ptr [bp+0FEF0h],0
		ret
ASM_FLUSH_EMIT_RECORDS	endp

		public	ASM_PARSE_PREFIXES

ASM_PARSE_PREFIXES	proc	near
		cmp	dh,41h
		jne	short ASM_PFX_DONE
		mov	bx,word ptr [bp-1Eh]
		cmp	byte ptr cs:[bx],0AEh
		jne	short ASM_PFX_DONE
		mov	al,byte ptr cs:[bx+2]
		mov	cx,5
		lea	bx,[bp-0Fh]
ASM_PFX_FIND_FREE_SLOT:
		inc	bx
		cmp	byte ptr [bx],0
		loopnz	short ASM_PFX_FIND_FREE_SLOT
		mov	ah,0
		mov	word ptr [bx],ax
		call	ASM_NEXT_TOKEN
		jmp	short ASM_PARSE_PREFIXES
ASM_PFX_DONE:
		ret
ASM_PARSE_PREFIXES	endp

		public	ASM_PARSE_DATA_DIRECTIVE

ASM_PARSE_DATA_DIRECTIVE	proc	near
		cmp	dh,41h
		jne	short ASM_DATADIR_DONE
		mov	bx,word ptr [bp-1Eh]
		mov	ax,word ptr cs:[bx]
		cmp	al,0EAh
		jne	short ASM_DATADIR_DONE
		mov	byte ptr [bp-1Ah],ah
		cmp	word ptr [bp-0Eh],0
		je	short ASM_DATADIR_START
		jmp	ASM_FAIL_SYNTAX
ASM_DATADIR_START:
		call	ASM_NEXT_TOKEN
ASM_DATADIR_VALUE_LOOP:
		lea	si,[bp+0FE6Ah]
		call	ASM_PARSE_OPERAND_EXPR
		push	dx
		call	ASM_EMIT_DATA_VALUE
		call	ASM_FLUSH_EMIT_RECORDS
		pop	dx
		mov	al,2Ch
		call	ASM_ACCEPT_TOKEN
		jne	short ASM_DATADIR_VALUE_LOOP
		mov	al,3Bh
		call	ASM_EXPECT_TOKEN
		xor	ax,ax
ASM_DATADIR_DONE:
		ret
ASM_PARSE_DATA_DIRECTIVE	endp

		public	ASM_EMIT_DATA_VALUE

ASM_EMIT_DATA_VALUE	proc	near
		mov	di,si
		mov	ax,word ptr [si]
		mov	dx,word ptr [si+2]
		mov	cx,word ptr [si+8]
		or	cx,word ptr [si+0Ah]
		cmp	byte ptr [bp-1Ah],2
		je	short ASM_DATAVAL_DW
		ja	short ASM_DATAVAL_DD
		or	cx,cx
		je	short ASM_DATAVAL_DB
		jmp	ASM_FAIL_SIZE_COMBINATION
ASM_DATAVAL_DB:
		lea	si,[bp+0FEF2h]
		cmp	byte ptr [si],0
		jne	short ASM_DATAVAL_DB_STRING
		call	ASM_IMM_FITS_BYTE
		jne	short ASM_DATAVAL_OVERFLOW
		jmp	short ASM_DATAVAL_QUEUE_BYTE
ASM_DATAVAL_DB_STRING:
		xor	ax,ax
		cld
		lodsb
		xchg	ax,cx
		jcxz	short ASM_DATAVAL_STRING_DONE
ASM_DATAVAL_STRING_LOOP:
		cld
		lodsb
		push	si
		push	cx
		call	ASM_DATAVAL_QUEUE_BYTE
		call	ASM_FLUSH_EMIT_RECORDS
		pop	cx
		pop	si
		loop	short ASM_DATAVAL_STRING_LOOP
ASM_DATAVAL_STRING_DONE:
		ret
ASM_DATAVAL_DW:
		cmp	byte ptr [bp+0FEF2h],2
		ja	short ASM_DATAVAL_TOO_LONG
		call	ASM_CHECK_IMM_FITS_WORD
		jcxz	short ASM_DATAVAL_QUEUE_WORD
		mov	bx,101h
		cmp	byte ptr [si+13h],bh
		jc	short ASM_DATAVAL_DW_FIXUP
		mov	bh,byte ptr [si+13h]
ASM_DATAVAL_DW_FIXUP:
		xchg	ax,cx
		mov	ax,word ptr [bp+0FE72h]
		mov	word ptr [bp+0FE7Eh],ax
		mov	ax,word ptr [bp+0FE74h]
		mov	word ptr [bp+0FE80h],ax
		jmp	ASM_QUEUE_EMIT_RECORD
ASM_DATAVAL_DD:
		cmp	byte ptr [bp+0FEF2h],4
		ja	short ASM_DATAVAL_TOO_LONG
		jcxz	short ASM_DATAVAL_DD_CONSTANT
		xchg	ax,cx
		mov	bx,301h
		cmp	byte ptr [si+13h],0
		je	short ASM_DATAVAL_QUEUE_RECORD
		mov	bh,byte ptr [si+13h]
		mov	ax,word ptr [bp+0FE72h]
		mov	word ptr [bp+0FE7Eh],ax
		mov	ax,word ptr [bp+0FE74h]
		mov	word ptr [bp+0FE80h],ax
		call	ASM_QUEUE_EMIT_RECORD
		jmp	short ASM_DATAVAL_HIGH_WORD
ASM_DATAVAL_DD_CONSTANT:
		call	ASM_DATAVAL_QUEUE_WORD
ASM_DATAVAL_HIGH_WORD:
		xchg	ax,dx
ASM_DATAVAL_QUEUE_WORD:
		call	ASM_DATAVAL_QUEUE_BYTE
		xchg	al,ah
ASM_DATAVAL_QUEUE_BYTE:
		mov	bl,0
		mov	cx,ax
ASM_DATAVAL_QUEUE_RECORD:
		call	ASM_QUEUE_EMIT_RECORD
		ret
ASM_DATAVAL_OVERFLOW:
		jmp	ASM_FAIL_NUMBER_OVERFLOW
ASM_DATAVAL_TOO_LONG:
		jmp	ASM_FAIL_STRING_TOO_LONG
ASM_EMIT_DATA_VALUE	endp

		public	ASM_PARSE_LABEL_PREFIX

ASM_PARSE_LABEL_PREFIX	proc	near
		call	ASM_PEEK_NONBLANK_CHAR
		cmp	al,3Ah
		jne	short ASM_LABELPFX_DONE
		lea	bx,[bp-6Ch]
		push	ss
		push	bx
		call	far ptr ASM_COLON_LABEL_STUB
		jne	ASM_REWIND_AND_EXIT
		call	ASM_NEXT_TOKEN
		mov	al,3Ah
		call	ASM_EXPECT_TOKEN
ASM_LABELPFX_DONE:
		ret
ASM_PARSE_LABEL_PREFIX	endp

		public	ASM_PARSE_OPERANDS

ASM_PARSE_OPERANDS	proc	near
		mov	byte ptr [bp-1Ch],0
		mov	ax,word ptr [bp-14h]
		mov	word ptr [bp-16h],ax
		mov	al,3Bh
		call	ASM_ACCEPT_TOKEN
		jne	short ASM_OPERANDS_DONE
		lea	si,[bp+0FE6Ah]
		call	ASM_PARSE_OPERAND_EXPR
		inc	byte ptr [bp-1Ch]
		mov	al,3Bh
		call	ASM_ACCEPT_TOKEN
		jne	short ASM_OPERANDS_DONE
		mov	al,2Ch
		call	ASM_EXPECT_TOKEN
		mov	ax,word ptr [bp-14h]
		mov	word ptr [bp-18h],ax
		lea	si,[bp+0FE56h]
		call	ASM_PARSE_OPERAND_EXPR
		inc	byte ptr [bp-1Ch]
		lea	si,[bp+0FE6Ah]
		lea	di,[bp+0FE56h]
		mov	ax,word ptr [si+0Ch]
		mov	cx,word ptr [di+0Ch]
		mov	word ptr [bp-22h],cx
		jcxz	short ASM_OPERANDS_SIZE_TO_SECOND
		or	ax,ax
		jne	short ASM_OPERANDS_THIRD
		xchg	word ptr [si+0Ch],cx
		jmp	short ASM_OPERANDS_THIRD
ASM_OPERANDS_SIZE_TO_SECOND:
		xchg	word ptr [di+0Ch],ax
ASM_OPERANDS_THIRD:
		mov	al,3Bh
		call	ASM_ACCEPT_TOKEN
		jne	short ASM_OPERANDS_DONE
		mov	al,2Ch
		call	ASM_EXPECT_TOKEN
		lea	si,[bp+0FE42h]
		call	ASM_PARSE_OPERAND_EXPR
		inc	byte ptr [bp-1Ch]
		mov	al,3Bh
		call	ASM_EXPECT_TOKEN
ASM_OPERANDS_DONE:
		ret
ASM_PARSE_OPERANDS	endp

		public	ASM_RETURN_ERROR

ASM_RETURN_ERROR	proc	near
		cbw
ASM_REWIND_AND_EXIT:
		push	word ptr [bp-14h]
		pop	word ptr [bp-12h]
		jmp	ASM_STATEMENT_EXIT
ASM_FAIL_FIELD_IDENT:
		mov	al,0F1h
		jmp	short ASM_RETURN_ERROR
ASM_FAIL_DIVIDE_BY_ZERO:
		mov	al,0F2h
		jmp	short ASM_RETURN_ERROR
ASM_FAIL_NEEDS_286_287:
		mov	al,0F3h
		jmp	short ASM_RETURN_ERROR
ASM_FAIL_BAD_COMBINATION:
		mov	al,0F4h
		jmp	short ASM_RETURN_ERROR
ASM_FAIL_BAD_DIGIT:
		mov	al,0F5h
		jmp	short ASM_RETURN_ERROR
ASM_FAIL_STRING_TOO_LONG:
		mov	al,0F6h
		jmp	short ASM_RETURN_ERROR
ASM_FAIL_NUMBER_OVERFLOW:
		mov	al,0F7h
		jmp	short ASM_RETURN_ERROR
ASM_FAIL_INVALID_REGISTER:
		mov	al,0F8h
		jmp	short ASM_RETURN_ERROR
ASM_FAIL_ADD_RELOCATABLES:
		mov	al,0F9h
		jmp	short ASM_RETURN_ERROR
		mov	al,0FAh			; error -6: unreferenced in this module
		jmp	short ASM_RETURN_ERROR
ASM_FAIL_NOT_CONSTANT:
		mov	al,0FBh
		jmp	short ASM_RETURN_ERROR
ASM_FAIL_MEMORY_REFERENCE:
		mov	al,0FCh
		jmp	short ASM_RETURN_ERROR
ASM_FAIL_SIZE_COMBINATION:
		mov	al,0FDh
		jmp	short ASM_RETURN_ERROR
ASM_FAIL_STACK_OVERFLOW:
		mov	al,0FEh
		jmp	short ASM_RETURN_ERROR
ASM_FAIL_SYNTAX:
		mov	al,0FFh
		jmp	short ASM_RETURN_ERROR
ASM_CHECK_STACK_DEPTH:
		cmp	sp,word ptr [bp-8]
		jbe	short ASM_FAIL_STACK_OVERFLOW
		ret
ASM_RETURN_ERROR	endp
		public	ASM_REWIND_AND_EXIT
		public	ASM_FAIL_FIELD_IDENT
		public	ASM_FAIL_DIVIDE_BY_ZERO
		public	ASM_FAIL_NEEDS_286_287
		public	ASM_FAIL_BAD_COMBINATION
		public	ASM_FAIL_BAD_DIGIT
		public	ASM_FAIL_STRING_TOO_LONG
		public	ASM_FAIL_NUMBER_OVERFLOW
		public	ASM_FAIL_INVALID_REGISTER
		public	ASM_FAIL_ADD_RELOCATABLES
		public	ASM_FAIL_NOT_CONSTANT
		public	ASM_FAIL_SIZE_COMBINATION
		public	ASM_FAIL_SYNTAX
		public	ASM_CHECK_STACK_DEPTH

		public	ASM_PARSE_OPERAND_EXPR

ASM_PARSE_OPERAND_EXPR	proc	near
		call	ASM_CHECK_STACK_DEPTH
		call	ASM_CLEAR_OPERAND
		call	ASM_EXPR_OR_XOR
		cmp	byte ptr [si+12h],67h
		jne	short ASM_OPEXPR_DONE
		test	byte ptr [si+0Eh],40h
		je	ASM_FAIL_MEMORY_REFERENCE
ASM_OPEXPR_DONE:
		ret
ASM_PARSE_OPERAND_EXPR	endp

		public	ASM_EXPR_OR_XOR

ASM_EXPR_OR_XOR	proc	near
		call	ASM_EXPR_AND
ASM_ORXOR_LOOP:
		mov	bx,offset ASM_OR_XOR_OPS_TABLE
		call	ASM_MATCH_OPERATOR_TABLE
		je	short ASM_ORXOR_DONE
		call	ASM_REQUIRE_IMMEDIATE
		call	ASM_PUSH_TEMP_OPERAND
		call	ASM_EXPR_AND
		call	ASM_REQUIRE_IMMEDIATE
		call	ASM_POP_TEMP_OPERAND
		mov	ax,word ptr [di]
		mov	cx,word ptr [di+2]
		call	bx
		add	sp,14h
		jmp	short ASM_ORXOR_LOOP
ASM_ORXOR_DONE:
		ret
ASM_EXPR_OR_XOR	endp

		public	ASM_OP_OR

ASM_OP_OR	proc	near
		or	word ptr [si],ax
		or	word ptr [si+2],cx
		ret
ASM_OP_OR	endp

		public	ASM_OP_XOR

ASM_OP_XOR	proc	near
		xor	word ptr [si],ax
		xor	word ptr [si+2],cx
		ret
ASM_OP_XOR	endp

		public	ASM_OR_XOR_OPS_TABLE
ASM_OR_XOR_OPS_TABLE	label	byte
		db	TOK_OR
		dw	ASM_OP_OR-ASM_OR_XOR_OPS_TABLE
		db	TOK_XOR
		dw	ASM_OP_XOR-ASM_OR_XOR_OPS_TABLE
		db	0			; end of table

		public	ASM_EXPR_AND

ASM_EXPR_AND	proc	near
		call	ASM_EXPR_NOT
ASM_EXPRAND_LOOP:
		mov	al,TOK_AND
		call	ASM_ACCEPT_TOKEN
		je	short ASM_EXPRAND_DONE
		call	ASM_REQUIRE_IMMEDIATE
		call	ASM_PUSH_TEMP_OPERAND
		call	ASM_EXPR_NOT
		call	ASM_REQUIRE_IMMEDIATE
		call	ASM_POP_TEMP_OPERAND
		mov	ax,word ptr [di]
		and	word ptr [si],ax
		mov	ax,word ptr [di+2]
		and	word ptr [si+2],ax
		add	sp,14h
		jmp	short ASM_EXPRAND_LOOP
ASM_EXPRAND_DONE:
		ret
ASM_EXPR_AND	endp

		public	ASM_EXPR_NOT

ASM_EXPR_NOT	proc	near
		call	ASM_CHECK_STACK_DEPTH
		mov	bx,offset ASM_NOT_OPS_TABLE
		call	ASM_MATCH_OPERATOR_TABLE
		je	ASM_EXPR_ADD_SUB
		call	ASM_EXPR_NOT
		call	ASM_REQUIRE_IMMEDIATE
		not	word ptr [si]
		not	word ptr [si+2]
		mov	byte ptr [bp+0FEF2h],0
		ret
ASM_EXPR_NOT	endp

		public	ASM_NOT_OPS_TABLE
ASM_NOT_OPS_TABLE	label	byte
		db	TOK_NOT
		dw	0			; no handler: NOT only tests for the token
		db	0			; end of table

		public	ASM_EXPR_ADD_SUB

ASM_EXPR_ADD_SUB	proc	near
		call	ASM_EXPR_MUL_DIV_SHIFT
ASM_ADDSUB_LOOP:
		mov	bx,offset ASM_ADD_SUB_OPS_TABLE
		call	ASM_MATCH_OPERATOR_TABLE
		je	short ASM_ADDSUB_DONE
		call	ASM_PUSH_TEMP_OPERAND
		call	ASM_EXPR_MUL_DIV_SHIFT
		call	ASM_POP_TEMP_OPERAND
		call	bx
		add	sp,14h
		jmp	short ASM_ADDSUB_LOOP
ASM_ADDSUB_OP_SUB:
		xchg	si,di
		call	ASM_REQUIRE_CONSTANT
		xchg	si,di
		neg	word ptr [di]
		adc	word ptr [di+2],0
		neg	word ptr [di+2]
ASM_ADDSUB_OP_ADD:
		call	ASM_ADD_OPERANDS
		mov	byte ptr [bp+0FEF2h],0
ASM_ADDSUB_DONE:
		ret
ASM_EXPR_ADD_SUB	endp

		public	ASM_ADD_SUB_OPS_TABLE
ASM_ADD_SUB_OPS_TABLE	label	byte
		db	'+'
		dw	ASM_ADDSUB_OP_ADD-ASM_ADD_SUB_OPS_TABLE
		db	'-'
		dw	ASM_ADDSUB_OP_SUB-ASM_ADD_SUB_OPS_TABLE
		db	0			; end of table

		public	ASM_EXPR_MUL_DIV_SHIFT

ASM_EXPR_MUL_DIV_SHIFT	proc	near
		call	ASM_EXPR_PTR_SEG_OVERRIDE
ASM_MULDIV_LOOP:
		mov	bx,offset ASM_MUL_DIV_SHIFT_OPS_TABLE
		call	ASM_MATCH_OPERATOR_TABLE
		je	short ASM_MULDIV_DONE
		call	ASM_REQUIRE_IMMEDIATE
		call	ASM_PUSH_TEMP_OPERAND
		call	ASM_EXPR_PTR_SEG_OVERRIDE
		call	ASM_REQUIRE_IMMEDIATE
		call	ASM_POP_TEMP_OPERAND
		push	dx
		mov	ax,word ptr [si]
		mov	dx,word ptr [si+2]
		mov	cx,word ptr [di]
		call	bx
		mov	word ptr [si],ax
		mov	word ptr [si+2],dx
		pop	dx
		add	sp,14h
		jmp	short ASM_MULDIV_LOOP
ASM_MULDIV_SHL_AS_SHR:
		neg	cx
ASM_MULDIV_OP_SHR:
		and	cx,803Fh
		js	short ASM_MULDIV_SHR_AS_SHL
		je	short ASM_MULDIV_DONE
ASM_MULDIV_SHR_BIT_LOOP:
		shr	dx,1
		rcr	ax,1
		loop	short ASM_MULDIV_SHR_BIT_LOOP
		ret
ASM_MULDIV_SHR_AS_SHL:
		neg	cx
		jo	short ASM_MULDIV_DONE
ASM_MULDIV_OP_SHL:
		and	cx,803Fh
		js	short ASM_MULDIV_SHL_AS_SHR
		je	short ASM_MULDIV_DONE
ASM_MULDIV_SHL_BIT_LOOP:
		shl	ax,1
		rcl	dx,1
		loop	short ASM_MULDIV_SHL_BIT_LOOP
ASM_MULDIV_DONE:
		ret
ASM_MULDIV_OP_MUL:
		mov	bx,word ptr [di+2]
		jmp	ASM_MUL32
ASM_MULDIV_OP_DIV:
		mov	bx,word ptr [di+2]
		jmp	ASM_DIV32
ASM_MULDIV_OP_MOD:
		call	ASM_MULDIV_OP_DIV
		xchg	ax,cx
		xchg	dx,bx
		ret
ASM_EXPR_MUL_DIV_SHIFT	endp

		public	ASM_MUL_DIV_SHIFT_OPS_TABLE
ASM_MUL_DIV_SHIFT_OPS_TABLE	label	byte
		db	'*'
		dw	ASM_MULDIV_OP_MUL-ASM_MUL_DIV_SHIFT_OPS_TABLE
		db	'/'
		dw	ASM_MULDIV_OP_DIV-ASM_MUL_DIV_SHIFT_OPS_TABLE
		db	TOK_MOD
		dw	ASM_MULDIV_OP_MOD-ASM_MUL_DIV_SHIFT_OPS_TABLE
		db	TOK_SHR
		dw	ASM_MULDIV_OP_SHR-ASM_MUL_DIV_SHIFT_OPS_TABLE
		db	TOK_SHL
		dw	ASM_MULDIV_OP_SHL-ASM_MUL_DIV_SHIFT_OPS_TABLE
		db	0			; end of table

		public	ASM_EXPR_PTR_SEG_OVERRIDE

ASM_EXPR_PTR_SEG_OVERRIDE	proc	near
		call	ASM_CHECK_STACK_DEPTH
		mov	bx,offset ASM_OFFSET_SEG_TYPE_TABLE
		call	ASM_MATCH_OPERATOR_TABLE
		je	short ASM_PTRSEG_NO_OPERATOR
		push	bx
		call	ASM_CLEAR_OPERAND
		jmp	short ASM_EXPR_PTR_SEG_OVERRIDE
ASM_PTRSEG_NO_OPERATOR:
		call	ASM_EXPR_UNARY_SIGN
		mov	al,50h
		call	ASM_ACCEPT_TOKEN
		jne	short ASM_PTRSEG_TYPE_PTR
		cmp	byte ptr [si+10h],2
		jne	short ASM_PTRSEG_DONE
		cmp	byte ptr [si+12h],65h
		jne	short ASM_PTRSEG_DONE
		mov	al,3Ah
		call	ASM_ACCEPT_TOKEN
		je	short ASM_PTRSEG_DONE
		push	word ptr [si+11h]
		call	ASM_CLEAR_OPERAND
		call	ASM_EXPR_PTR_SEG_OVERRIDE
		pop	ax
		mov	cl,3
		shl	al,cl
		or	al,26h
		mov	byte ptr [si+0Fh],al
		or	byte ptr [si+0Eh],40h
		call	ASM_MAKE_MEMORY_OPERAND
		jmp	short ASM_PTRSEG_DONE
ASM_PTRSEG_TYPE_PTR:
		call	ASM_PUSH_TEMP_OPERAND
		call	ASM_EXPR_PTR_SEG_OVERRIDE
		call	ASM_POP_TEMP_OPERAND
		push	word ptr [si+0Ch]
		push	word ptr [si+4]
		push	word ptr [si+6]
		call	ASM_COPY_OPERAND_FROM_DI
		pop	word ptr [si+6]
		pop	word ptr [si+4]
		pop	word ptr [si+0Ch]
		mov	byte ptr [si+12h],67h
		or	byte ptr [si+0Eh],40h
		add	sp,14h
ASM_PTRSEG_DONE:
		ret
ASM_EXPR_PTR_SEG_OVERRIDE	endp

		public	ASM_APPLY_OFFSET_SEG_TYPE

ASM_APPLY_OFFSET_SEG_TYPE	proc	near
		mov	byte ptr [si+13h],1
		jmp	short ASM_OFSSEG_MAKE_CONSTANT
ASM_OFSSEG_OP_SEG:
		mov	byte ptr [si+13h],2
		mov	ax,word ptr [si+2]
		mov	word ptr [si],ax
		jmp	short ASM_OFSSEG_MAKE_CONSTANT
ASM_OFSSEG_OP_TYPE:
		mov	ax,word ptr [si+0Ch]
		mov	word ptr [si],ax
		xor	ax,ax
		mov	word ptr [si+8],ax
		mov	word ptr [si+0Ah],ax
ASM_OFSSEG_MAKE_CONSTANT:
		mov	byte ptr [si+12h],64h
		xor	bx,bx
		mov	byte ptr [si+0Eh],bl
		mov	byte ptr [si+0Fh],bl
		mov	word ptr [si+2],bx
		mov	word ptr [si+0Ch],bx
		mov	ax,word ptr [si+8]
		or	ax,word ptr [si+0Ah]
		jne	ASM_PTRSEG_DONE
		mov	byte ptr [si+13h],bl
		ret
ASM_APPLY_OFFSET_SEG_TYPE	endp

		public	ASM_OFFSET_SEG_TYPE_TABLE
ASM_OFFSET_SEG_TYPE_TABLE	label	byte
		db	TOK_OFFSET
		dw	ASM_APPLY_OFFSET_SEG_TYPE-ASM_OFFSET_SEG_TYPE_TABLE
		db	TOK_SEG
		dw	ASM_OFSSEG_OP_SEG-ASM_OFFSET_SEG_TYPE_TABLE
		db	TOK_TYPE
		dw	ASM_OFSSEG_OP_TYPE-ASM_OFFSET_SEG_TYPE_TABLE
		db	0			; end of table

		public	ASM_EXPR_UNARY_SIGN

ASM_EXPR_UNARY_SIGN	proc	near
		mov	bx,offset ASM_UNARY_SIGN_OPS_TABLE
		call	ASM_MATCH_OPERATOR_TABLE
		je	ASM_EXPR_HIGH_LOW
		call	ASM_CHECK_STACK_DEPTH
		push	bx
		jmp	short ASM_EXPR_UNARY_SIGN
ASM_USIGN_OP_NEG:
		call	ASM_REQUIRE_CONSTANT
		neg	word ptr [si]
		adc	word ptr [si+2],0
		neg	word ptr [si+2]
ASM_USIGN_OP_PLUS:
		mov	byte ptr [bp+0FEF2h],0
		ret
ASM_EXPR_UNARY_SIGN	endp

		public	ASM_UNARY_SIGN_OPS_TABLE
ASM_UNARY_SIGN_OPS_TABLE	label	byte
		db	'+'
		dw	ASM_USIGN_OP_PLUS-ASM_UNARY_SIGN_OPS_TABLE
		db	'-'
		dw	ASM_USIGN_OP_NEG-ASM_UNARY_SIGN_OPS_TABLE
		db	0			; end of table

		public	ASM_EXPR_HIGH_LOW

ASM_EXPR_HIGH_LOW	proc	near
		mov	bx,offset ASM_HIGH_LOW_OPS_TABLE
		call	ASM_MATCH_OPERATOR_TABLE
		je	ASM_EXPR_POSTFIX
		call	ASM_CHECK_STACK_DEPTH
		push	bx
		jmp	short ASM_EXPR_HIGH_LOW
ASM_HILO_OP_HIGH:
		mov	cl,8
		ror	word ptr [si],cl
ASM_HILO_OP_LOW:
		mov	byte ptr [si+1],0
		mov	word ptr [si+2],0
		ret
ASM_EXPR_HIGH_LOW	endp

		public	ASM_HIGH_LOW_OPS_TABLE
ASM_HIGH_LOW_OPS_TABLE	label	byte
		db	TOK_HIGH
		dw	ASM_HILO_OP_HIGH-ASM_HIGH_LOW_OPS_TABLE
		db	TOK_LOW
		dw	ASM_HILO_OP_LOW-ASM_HIGH_LOW_OPS_TABLE
		db	0			; end of table

		public	ASM_EXPR_POSTFIX

ASM_EXPR_POSTFIX	proc	near
		call	ASM_CHECK_STACK_DEPTH
		call	ASM_EXPR_BRACKETED
ASM_POSTFIX_LOOP:
		cmp	dh,2Eh
		je	ASM_INDEX_MEMBER_DOT
		cmp	dh,5Bh
		je	ASM_EXPR_INDEX_OR_MEMBER
		cmp	dh,28h
		je	ASM_EXPR_INDEX_OR_MEMBER
		ret
ASM_EXPR_POSTFIX	endp

		public	ASM_EXPR_INDEX_OR_MEMBER

ASM_EXPR_INDEX_OR_MEMBER	proc	near
		call	ASM_PUSH_TEMP_OPERAND
		call	ASM_EXPR_BRACKETED
		call	ASM_POP_TEMP_OPERAND
		mov	cx,word ptr [si+0Ch]
		jcxz	short ASM_INDEX_ADD
		mov	word ptr [di+0Ch],0
ASM_INDEX_ADD:
		call	ASM_ADD_OPERANDS
		add	sp,14h
		jmp short	ASM_POSTFIX_LOOP
ASM_INDEX_MEMBER_DOT:
		mov	ax,word ptr [si+4]
		mov	word ptr [bp-3Ah],ax
		mov	ax,word ptr [si+6]
		mov	word ptr [bp-38h],ax
		xor	ax,ax
		mov	word ptr [si+4],ax
		mov	word ptr [si+6],ax
		call	ASM_NEXT_TOKEN
		call	ASM_PUSH_TEMP_OPERAND
		call	ASM_EXPR_PTR_SEG_OVERRIDE
		call	ASM_POP_TEMP_OPERAND
		cmp	byte ptr [di+12h],65h
		jne	short ASM_INDEX_MEMBER_FIELD_OK
		jmp	ASM_FAIL_FIELD_IDENT
ASM_INDEX_MEMBER_FIELD_OK:
		mov	cx,word ptr [di+0Ch]
		jcxz	short ASM_INDEX_MEMBER_ADD
		mov	word ptr [si+0Ch],0
ASM_INDEX_MEMBER_ADD:
		call	ASM_ADD_OPERANDS
		add	sp,14h
		jmp short	ASM_POSTFIX_LOOP
ASM_EXPR_BRACKETED:
		mov	bx,offset ASM_BRACKET_OPS_TABLE
		call	ASM_MATCH_OPERATOR_TABLE
		je	ASM_EXPR_PRIMARY
		push	bx
		call	ASM_EXPR_OR_XOR
		ret
ASM_EXPR_INDEX_OR_MEMBER	endp
		public	ASM_EXPR_BRACKETED

		public	ASM_EXPECT_CLOSE_BRACKET

ASM_EXPECT_CLOSE_BRACKET	proc	near
		mov	al,29h
		jmp	short ASM_CLOSE_EXPECT
ASM_CLOSE_SQUARE:
		call	ASM_MAKE_MEMORY_OPERAND
		or	byte ptr [si+0Eh],40h
		mov	al,5Dh
ASM_CLOSE_EXPECT:
		jmp	ASM_EXPECT_TOKEN
ASM_EXPECT_CLOSE_BRACKET	endp

		public	ASM_BRACKET_OPS_TABLE
ASM_BRACKET_OPS_TABLE	label	byte
		db	'('
		dw	ASM_EXPECT_CLOSE_BRACKET-ASM_BRACKET_OPS_TABLE
		db	'['
		dw	ASM_CLOSE_SQUARE-ASM_BRACKET_OPS_TABLE
		db	0			; end of table

		public	ASM_EXPR_PRIMARY

ASM_EXPR_PRIMARY	proc	near
		call	ASM_PRIMARY_TERM
		jmp	ASM_NEXT_TOKEN
ASM_PRIMARY_TERM:
		mov	byte ptr [si+12h],dh
		cmp	dh,65h
		je	short ASM_PRIMARY_REGISTER
		cmp	dh,64h
		je	ASM_TERM_NUMBER
		cmp	dh,6Bh
		je	ASM_TERM_SYMBOL
		cmp	dh,66h
		je	ASM_TERM_SIZE_KEYWORD
		jmp	ASM_FAIL_SYNTAX
ASM_PRIMARY_REGISTER:
		mov	ax,word ptr [bp-20h]
		mov	word ptr [si+10h],ax
		dec	al
		js	short ASM_PRIMARY_SIZE_PLUS_ONE
		jne	short ASM_PRIMARY_DONE
		inc	word ptr [si+0Ch]
ASM_PRIMARY_SIZE_PLUS_ONE:
		inc	word ptr [si+0Ch]
ASM_PRIMARY_DONE:
		ret
ASM_EXPR_PRIMARY	endp

		public	ASM_TERM_SIZE_KEYWORD

ASM_TERM_SIZE_KEYWORD	proc	near
		mov	byte ptr [si+12h],64h
		mov	ax,word ptr [bp-36h]
		mov	word ptr [si+0Ch],ax
		ret
ASM_TERM_SIZE_KEYWORD	endp

		public	ASM_TERM_NUMBER

ASM_TERM_NUMBER	proc	near
		mov	ax,word ptr [bp-36h]
		mov	word ptr [si],ax
		mov	ax,word ptr [bp-34h]
		mov	word ptr [si+2],ax
		ret
ASM_TERM_NUMBER	endp

		public	ASM_TERM_SYMBOL

ASM_TERM_SYMBOL	proc	near
		mov	byte ptr [si+12h],67h
		mov	ax,word ptr [bp-3Eh]
		mov	word ptr [si+0Ch],ax
		mov	ax,word ptr [bp-42h]
		mov	word ptr [si],ax
		mov	ax,word ptr [bp-40h]
		mov	word ptr [si+2],ax
		mov	ax,word ptr [bp-3Ah]
		mov	word ptr [si+4],ax
		mov	ax,word ptr [bp-38h]
		mov	word ptr [si+6],ax
		xor	ax,ax
		mov	word ptr [bp-3Ah],ax
		mov	word ptr [bp-38h],ax
		mov	ax,word ptr [bp-46h]
		mov	cx,word ptr [bp-44h]
		inc	cx
		je	ASM_TERM_SYMBOL_NO_FIXUP
		dec	cx
		mov	word ptr [si+8],ax
		mov	word ptr [si+0Ah],cx
ifdef IDE
		test	word ptr [bp-3Ch],1
else
		test	byte ptr [bp-3Ch],1
endif
		je	short ASM_SYMBOL_MARK_MEMORY
		mov	byte ptr [si+0Fh],2Eh
ASM_SYMBOL_MARK_MEMORY:
		or	byte ptr [si+0Eh],40h
		ret
ASM_TERM_SYMBOL	endp

		public	ASM_TERM_SYMBOL_NO_FIXUP

ASM_TERM_SYMBOL_NO_FIXUP	proc	near
		cmp	ax,0FFFEh
		jc	ASM_TERM_BP_RELATIVE
		je	ASM_BPREL_MARK_MEMORY
		mov	byte ptr [si+12h],64h
		ret
ASM_TERM_SYMBOL_NO_FIXUP	endp

		public	ASM_TERM_BP_RELATIVE

ASM_TERM_BP_RELATIVE	proc	near
		mov	byte ptr [si+0Eh],4
ASM_BPREL_MARK_MEMORY:
		jmp short	ASM_SYMBOL_MARK_MEMORY
ASM_COPY_OPERAND_FROM_DI:
		push	ds
		pop	es
		xchg	si,di
		mov	cx,0Ah
		cld
		rep	movsw
		sub	si,14h
		sub	di,14h
		xchg	si,di
		ret
ASM_TERM_BP_RELATIVE	endp
		public	ASM_COPY_OPERAND_FROM_DI

		public	ASM_ADD_OPERANDS

ASM_ADD_OPERANDS	proc	near
		push	dx
		cmp	byte ptr [di+12h],64h
		jne	short ASM_ADDOPS_TO_MEMORY
		cmp	byte ptr [si+12h],64h
		je	short ASM_ADDOPS_SUM
		cmp	byte ptr [si+12h],65h
		jne	short ASM_ADDOPS_TO_MEMORY
		cmp	byte ptr [si+10h],4
		jne	short ASM_ADDOPS_TO_MEMORY
		mov	ax,word ptr [di]
		add	byte ptr [si+11h],al
		and	byte ptr [si+11h],7
		jmp	short ASM_ADDOPS_DONE
ASM_ADDOPS_TO_MEMORY:
		call	ASM_MAKE_MEMORY_OPERAND
		xchg	si,di
		call	ASM_MAKE_MEMORY_OPERAND
		xchg	si,di
ASM_ADDOPS_SUM:
		mov	ax,word ptr [di]
		mov	bx,word ptr [di+2]
		add	word ptr [si],ax
		adc	word ptr [si+2],bx
		mov	ax,word ptr [di+4]
		mov	dx,word ptr [di+6]
		or	ax,dx
		je	short ASM_ADDOPS_FIXUP
		mov	ax,word ptr [di+4]
		mov	word ptr [si+4],ax
		mov	ax,word ptr [di+6]
		mov	word ptr [si+6],ax
ASM_ADDOPS_FIXUP:
		mov	cl,byte ptr [di+13h]
		mov	bx,word ptr [di+8]
		mov	dx,word ptr [di+0Ah]
		mov	ax,dx
		or	ax,bx
		je	short ASM_ADDOPS_SIZE
		mov	byte ptr [si+13h],cl
		xchg	word ptr [si+8],bx
		xchg	word ptr [si+0Ah],dx
		or	bx,dx
		je	short ASM_ADDOPS_SIZE
		jmp	ASM_FAIL_ADD_RELOCATABLES
ASM_ADDOPS_SIZE:
		mov	cx,word ptr [di+0Ch]
		jcxz	short ASM_ADDOPS_BASE_INDEX
		xchg	word ptr [si+0Ch],cx
ASM_ADDOPS_BASE_INDEX:
		mov	al,byte ptr [di+0Eh]
		mov	ah,al
		and	ah,byte ptr [si+0Eh]
		or	byte ptr [si+0Eh],al
		and	ah,0Fh
		je	short ASM_ADDOPS_SEG_OVERRIDE
		jmp	ASM_FAIL_INVALID_REGISTER
ASM_ADDOPS_SEG_OVERRIDE:
		mov	al,byte ptr [di+0Fh]
		or	al,al
		je	short ASM_ADDOPS_DONE
		cmp	byte ptr [si+0Fh],0
		jns	short ASM_ADDOPS_SET_SEG_OVERRIDE
		jmp	ASM_FAIL_SYNTAX
ASM_ADDOPS_SET_SEG_OVERRIDE:
		mov	byte ptr [si+0Fh],al
ASM_ADDOPS_DONE:
		pop	dx
		ret
ASM_ADD_OPERANDS	endp

		public	ASM_MAKE_MEMORY_OPERAND

ASM_MAKE_MEMORY_OPERAND	proc	near
		cmp	byte ptr [si+12h],64h
		je	short ASM_MKMEM_SET_MEMORY
		cmp	byte ptr [si+12h],65h
		jne	short ASM_MKMEM_CHECK_MEMORY
		cmp	byte ptr [si+10h],1
		jne	ASM_ERROR_INVALID_REGISTER
		xor	bx,bx
		add	bl,byte ptr [si+11h]
		add	bh,byte ptr cs:ASM_REG_ADDRESS_BITS[bx]
		js	ASM_ERROR_INVALID_REGISTER
		mov	byte ptr [si+0Eh],bh
		mov	word ptr [si+0Ch],0
		jmp	short ASM_MKMEM_SET_MEMORY
ASM_MKMEM_CHECK_MEMORY:
		cmp	byte ptr [si+12h],67h
		je	short ASM_MKMEM_SET_MEMORY
		jmp	ASM_FAIL_MEMORY_REFERENCE
ASM_MKMEM_SET_MEMORY:
		mov	byte ptr [si+12h],67h
		ret
ASM_MAKE_MEMORY_OPERAND	endp

; Addressing bits by 16-bit register number (AX CX DX BX SP BP SI DI):
; BX=8, BP=4, SI=2, DI=1; 0FFh means the register cannot address memory.
		public	ASM_REG_ADDRESS_BITS
ASM_REG_ADDRESS_BITS	label	byte
		db	0FFh,0FFh,0FFh,008h,0FFh,004h,002h,001h

		public	ASM_ERROR_INVALID_REGISTER

ASM_ERROR_INVALID_REGISTER	proc	near
		jmp	ASM_FAIL_INVALID_REGISTER
ASM_ERROR_INVALID_REGISTER	endp

		public	ASM_MATCH_OPERATOR_TABLE

ASM_MATCH_OPERATOR_TABLE	proc	near
		mov	cx,bx
ASM_MATCHOP_LOOP:
		mov	al,byte ptr cs:[bx]
		add	bx,3
		or	al,al
		je	short ASM_MATCHOP_DONE
		cmp	al,dh
		jne	short ASM_MATCHOP_LOOP
		mov	bx,word ptr cs:[bx-2]
		add	bx,cx
		call	ASM_NEXT_TOKEN
		or	bx,bx
ASM_MATCHOP_DONE:
		ret
ASM_MATCH_OPERATOR_TABLE	endp

		public	ASM_PUSH_TEMP_OPERAND

ASM_PUSH_TEMP_OPERAND	proc	near
		pop	cx
		sub	sp,14h
		mov	ax,sp
		push	si
		push	bx
		xchg	ax,si
		push	cx
ASM_CLEAR_OPERAND:
		push	ds
		pop	es
		xor	ax,ax
		mov	cx,0Ah
		push	di
		lea	di,[si]
		cld
		rep	stosw
		pop	di
		ret
ASM_PUSH_TEMP_OPERAND	endp
		public	ASM_CLEAR_OPERAND

		public	ASM_POP_TEMP_OPERAND

ASM_POP_TEMP_OPERAND	proc	near
		pop	ax
		pop	bx
		pop	si
		mov	di,sp
		push	ax
		ret
ASM_POP_TEMP_OPERAND	endp

		public	ASM_REQUIRE_CONSTANT

ASM_REQUIRE_CONSTANT	proc	near
		cmp	byte ptr [si+12h],67h
		je	short ASM_REQCONST_NO_FIXUP
ASM_REQUIRE_IMMEDIATE:
		cmp	byte ptr [si+12h],64h
		jne	ASM_ERROR_NOT_CONSTANT
ASM_REQCONST_NO_FIXUP:
		mov	ax,word ptr [si+8]
		or	ax,word ptr [si+0Ah]
		jne	ASM_ERROR_NOT_CONSTANT
		ret
ASM_REQUIRE_CONSTANT	endp
		public	ASM_REQUIRE_IMMEDIATE

		public	ASM_ERROR_NOT_CONSTANT

ASM_ERROR_NOT_CONSTANT	proc	near
		jmp	ASM_FAIL_NOT_CONSTANT
ASM_ERROR_NOT_CONSTANT	endp

		public	ASM_EXPECT_TOKEN

ASM_EXPECT_TOKEN	proc	near
		cmp	al,dh
		je	ASM_NEXT_TOKEN
		jmp	ASM_FAIL_SYNTAX
ASM_ACCEPT_TOKEN:
		cmp	al,dh
		je	ASM_NEXT_TOKEN
		xor	ax,ax
		ret
ASM_EXPECT_TOKEN	endp
		public	ASM_ACCEPT_TOKEN

		public	ASM_NEXT_TOKEN

ASM_NEXT_TOKEN	proc	near
		mov	dh,3Bh
		cmp	word ptr [bp+8],0
		jbe	short ASM_NEXTTOK_SET_FLAGS
		push	si
		push	di
		push	bx
		call	ASM_SCAN_WORD
		cmp	byte ptr [bp-1Bh],1
		jne	short ASM_NEXTTOK_TRY_PUNCT
		call	ASM_LOOKUP_MNEMONIC
		jne	short ASM_NEXTTOK_FOUND
ASM_NEXTTOK_TRY_PUNCT:
		call	ASM_GET_PUNCT_TOKEN
		jne	short ASM_NEXTTOK_FOUND
		call	ASM_LOOKUP_KEYWORD
		jne	short ASM_NEXTTOK_FOUND
		call	ASM_SCAN_NUMBER_TOKEN
		jne	short ASM_NEXTTOK_FOUND
		cmp	byte ptr [bp-1Bh],1
		je	short ASM_NEXTTOK_FOUND
		call	ASM_LOOKUP_C_SYMBOL
ASM_NEXTTOK_FOUND:
		pop	bx
		pop	di
		pop	si
ASM_NEXTTOK_SET_FLAGS:
		sub	dh,1
		adc	dh,1
		ret
ASM_NEXT_TOKEN	endp

		public	ASM_ADVANCE_CHAR

ASM_ADVANCE_CHAR	proc	near
		inc	word ptr [bp-12h]
		dec	word ptr [bp+8]
ASM_PEEK_CHAR:
		xor	ax,ax
		cmp	word ptr [bp+8],ax
		jbe	ASM_SET_TEXT_END
		les	bx,[bp-12h]
		add	al,byte ptr es:[bx]
		je	ASM_SET_TEXT_END
		ret
ASM_ADVANCE_CHAR	endp
		public	ASM_PEEK_CHAR

		public	ASM_SET_TEXT_END

ASM_SET_TEXT_END	proc	near
		mov	word ptr [bp+8],ax
		ret
ASM_SET_TEXT_END	endp

		public	ASM_SKIP_WHITESPACE

ASM_SKIP_WHITESPACE	proc	near
		inc	word ptr [bp-12h]
		dec	word ptr [bp+8]
ASM_PEEK_NONBLANK_CHAR:
		call	ASM_PEEK_CHAR
		je	short ASM_SKIPWS_DONE
		cmp	al,20h
		jbe	short ASM_SKIP_WHITESPACE
		cmp	al,7Fh
		jnc	short ASM_SKIP_WHITESPACE
ASM_SKIPWS_DONE:
		ret
ASM_SKIP_WHITESPACE	endp
		public	ASM_PEEK_NONBLANK_CHAR

		public	ASM_SCAN_WORD

ASM_SCAN_WORD	proc	near
		xor	ax,ax
		mov	word ptr [bp-6Ch],ax
		mov	word ptr [bp+0FF72h],ax
		mov	byte ptr [bp-23h],al
		call	ASM_PEEK_NONBLANK_CHAR
		mov	word ptr [bp-14h],bx
		je	short ASM_SCANWORD_END_STATEMENT
		call	ASM_IS_WORD_CHAR
		jnc	short ASM_SCANWORD_NOT_WORD
ASM_SCANWORD_CHAR_LOOP:
		mov	si,word ptr [bp-6Ch]
		and	si,0FFh
		cmp	si,20h
		je	short ASM_SCANWORD_NEXT_CHAR
		inc	byte ptr [bp-6Ch]
		inc	byte ptr [bp+0FF72h]
		mov	word ptr [bp+si-6Bh],ax
		cmp	al,61h
		jc	short ASM_SCANWORD_STORE_UPPER
		and	al,5Fh
ASM_SCANWORD_STORE_UPPER:
		mov	word ptr [bp+si+0FF73h],ax
		dec	ax
		add	byte ptr [bp-23h],al
ASM_SCANWORD_NEXT_CHAR:
		call	ASM_ADVANCE_CHAR
		je	short ASM_SCANWORD_END_OF_WORD
		call	ASM_IS_WORD_CHAR
		jc	short ASM_SCANWORD_CHAR_LOOP
ASM_SCANWORD_END_OF_WORD:
		mov	byte ptr [bp-19h],1
		cmp	word ptr [bp+0FF72h],4503h
		jne	short ASM_SCANWORD_DONE
		cmp	word ptr [bp+0FF74h],444Eh
		je	short ASM_SCANWORD_END_STATEMENT
		jmp	short ASM_SCANWORD_DONE
ASM_SCANWORD_NOT_WORD:
		mov	byte ptr [bp-19h],2
		call	ASM_SCAN_QUOTED_STRING
		je	short ASM_SCANWORD_DONE
		mov	byte ptr [bp-19h],0
		inc	byte ptr [bp-6Ch]
		mov	word ptr [bp-6Bh],ax
		cmp	al,3Bh
		je	short ASM_SCANWORD_END_STATEMENT
		cmp	al,7Bh
		je	short ASM_SCANWORD_END_STATEMENT
		xchg	ax,dx
		call	ASM_ADVANCE_CHAR
		mov	ah,dl
		cmp	ax,282Ah
		jne	short ASM_SCANWORD_DONE
ASM_SCANWORD_END_STATEMENT:
		mov	byte ptr [bp-19h],0
		mov	word ptr [bp-6Ch],3B01h
		mov	word ptr [bp+8],0
		mov	ax,word ptr [bp-14h]
		mov	word ptr [bp-12h],ax
ASM_SCANWORD_DONE:
		ret
ASM_SCAN_WORD	endp

		public	ASM_SCAN_QUOTED_STRING

ASM_SCAN_QUOTED_STRING	proc	near
		mov	cl,al
		cmp	al,27h
		je	ASM_SCAN_STRING_BODY
		cmp	al,22h
		je	ASM_SCAN_STRING_BODY
		ret
ASM_SCAN_QUOTED_STRING	endp

		public	ASM_SCAN_STRING_BODY

ASM_SCAN_STRING_BODY	proc	near
		mov	byte ptr [bp+0FEF2h],0
		jmp	short ASM_STRBODY_NEXT_CHAR
ASM_STRBODY_STORE_CHAR:
		mov	si,word ptr [bp+0FEF2h]
		and	si,0FFh
		cmp	si,7Fh
		jne	short ASM_STRBODY_APPEND
		jmp	ASM_FAIL_STRING_TOO_LONG
ASM_STRBODY_APPEND:
		inc	byte ptr [bp+0FEF2h]
		mov	byte ptr [bp+si+0FEF3h],al
ASM_STRBODY_NEXT_CHAR:
		call	ASM_ADVANCE_CHAR
		jne	short ASM_STRBODY_CHECK_QUOTE
		jmp	ASM_FAIL_STRING_TOO_LONG
ASM_STRBODY_CHECK_QUOTE:
		cmp	al,cl
		jne	short ASM_STRBODY_STORE_CHAR
		call	ASM_ADVANCE_CHAR
		cmp	al,cl
		je	short ASM_STRBODY_STORE_CHAR
		xor	ax,ax
		ret
ASM_SCAN_STRING_BODY	endp

		public	ASM_IS_WORD_CHAR

ASM_IS_WORD_CHAR	proc	near
		call	ASM_IS_IDENT_CHAR
		jnc	ASM_IS_DIGIT
		ret
ASM_IS_WORD_CHAR	endp

		public	ASM_IS_DIGIT

ASM_IS_DIGIT	proc	near
		push	ax
		sub	al,3Ah
		add	al,0Ah
		pop	ax
		ret
ASM_IS_DIGIT	endp

		public	ASM_IS_IDENT_CHAR

ASM_IS_IDENT_CHAR	proc	near
		call	ASM_IS_LETTER
		jc	short ASM_IDCHAR_YES
		cmp	al,5Fh
		je	short ASM_IDCHAR_YES
		cmp	al,24h
		je	short ASM_IDCHAR_YES
		cmp	al,40h
		je	short ASM_IDCHAR_YES
		cmp	al,26h
		je	short ASM_IDCHAR_YES
		cmp	al,3Fh
		je	short ASM_IDCHAR_YES
		clc
		ret
ASM_IDCHAR_YES:
		stc
		ret
ASM_IS_IDENT_CHAR	endp

		public	ASM_IS_LETTER

ASM_IS_LETTER	proc	near
		push	ax
		sub	al,5Bh
		add	al,1Ah
		jc	short ASM_LETTER_DONE
		sub	al,3Ah
		add	al,1Ah
ASM_LETTER_DONE:
		pop	ax
		ret
ASM_IS_LETTER	endp

		public	ASM_LOOKUP_C_SYMBOL

ASM_LOOKUP_C_SYMBOL	proc	near
		lea	bx,[bp-6Ch]
		mov	ax,word ptr [bx]
		cmp	ah,26h
		jne	short ASM_CSYM_DECODE
		inc	bx
		dec	al
		jne	short ASM_CSYM_DROP_AMPERSAND
		jmp	ASM_FAIL_SYNTAX
ASM_CSYM_DROP_AMPERSAND:
		mov	byte ptr [bx],al
ASM_CSYM_DECODE:
		push	ss
		push	bx
		lea	bx,[bp-4Ah]
		push	ss
		push	bx
		mov	ax,word ptr [bp-3Ah]
		mov	word ptr [bp-4Ah],ax
		mov	ax,word ptr [bp-38h]
		mov	word ptr [bp-48h],ax
		call	far ptr DECODE_ASM_SYMBOL
		or	ax,ax
		je	short ASM_CSYM_FOUND
		jmp	ASM_REWIND_AND_EXIT
ASM_CSYM_FOUND:
		mov	ax,word ptr [bp-4Ah]
		mov	word ptr [bp-3Ah],ax
		mov	ax,word ptr [bp-48h]
		mov	word ptr [bp-38h],ax
		mov	dh,6Bh
		ret
ASM_LOOKUP_C_SYMBOL	endp

		public	ASM_GET_PUNCT_TOKEN

ASM_GET_PUNCT_TOKEN	proc	near
		cmp	byte ptr [bp-19h],0
		jne	short ASM_PUNCT_NONE
		mov	dx,word ptr [bp-6Ch]
		cmp	dl,1
		je	short ASM_PUNCT_DONE
ASM_PUNCT_NONE:
		xor	dx,dx
ASM_PUNCT_DONE:
		or	dh,dh
		ret
ASM_GET_PUNCT_TOKEN	endp

		public	ASM_SCAN_NUMBER_TOKEN

ASM_SCAN_NUMBER_TOKEN	proc	near
		cmp	byte ptr [bp-19h],1
		je	ASM_LITERAL_WORD
		ja	ASM_CONVERT_LITERAL
ASM_NUMTOK_NONE:
		xor	ax,ax
		ret
ASM_SCAN_NUMBER_TOKEN	endp

		public	ASM_CONVERT_LITERAL

ASM_CONVERT_LITERAL	proc	near
		lea	si,[bp+0FEF2h]
		xor	ax,ax
		xor	di,di
		cwd
		cld
		lodsb
		xchg	ax,cx
		jcxz	short ASM_LITERAL_STORE
ASM_LITERAL_CHAR_LOOP:
		and	di,0FFh
		call	ASM_MUL32_BY_16
		call	ASM_MUL32_BY_16
		lodsb
		mov	dl,al
		loop	short ASM_LITERAL_CHAR_LOOP
		jmp	short ASM_LITERAL_STORE
ASM_LITERAL_WORD:
		mov	byte ptr [bp+0FEF2h],0
		xor	cx,cx
		mov	cl,byte ptr [bp+0FF72h]
		mov	ax,word ptr [bp+0FF73h]
		mov	si,1
		cmp	al,24h
		je	short ASM_LITERAL_HEX
		dec	si
		call	ASM_IS_DIGIT
		jnc	ASM_NUMTOK_NONE
		mov	di,cx
		mov	al,byte ptr [bp+di+0FF72h]
		call	ASM_IS_DIGIT
		mov	bx,offset acc_decimal	; no suffix letter
		jc	short ASM_LITERAL_ACCUMULATE
		dec	cx
		cmp	al,'D'
		je	short ASM_LITERAL_ACCUMULATE
		mov	bx,offset acc_binary
		cmp	al,'B'
		je	short ASM_LITERAL_ACCUMULATE
		mov	bx,offset acc_octal
		cmp	al,'O'
		je	short ASM_LITERAL_ACCUMULATE
		cmp	al,'H'
		jne	ASM_ERROR_BAD_DIGIT
ASM_LITERAL_HEX:
		sub	cx,si
		mov	bx,offset acc_hex
ASM_LITERAL_ACCUMULATE:
		xor	di,di
		xor	dx,dx
ASM_LITERAL_DIGIT_LOOP:
		jcxz	short ASM_LITERAL_STORE
		dec	cx
		inc	si
		xor	ax,ax
		mov	al,byte ptr [bp+si+0FF72h]
		call	bx
		jmp	short ASM_LITERAL_DIGIT_LOOP
ASM_LITERAL_STORE:
		mov	word ptr [bp-36h],dx
		mov	word ptr [bp-34h],di
		mov	dh,64h
		or	dh,dh
		ret
ASM_CONVERT_LITERAL	endp

		public	ASM_ACCUMULATE_DIGIT

; Digit accumulators, one per radix, reached through BX (set from the
; number's suffix above).  Each multiplies DI:DX by the radix, checks the
; digit in AL and adds it; an invalid digit goes to ASM_ERROR_BAD_DIGIT.
ASM_ACCUMULATE_DIGIT	proc	near
acc_binary:
		call	ASM_MUL32_BY_2
		sub	al,'2'
		add	al,2
		jmp	short ASM_ACCDIGIT_ADD
acc_octal:
		call	ASM_MUL32_BY_8
		sub	al,'8'
		add	al,8
		jmp	short ASM_ACCDIGIT_ADD
acc_decimal:
		call	ASM_MUL32_BY_10
		sub	al,':'
		add	al,10
		jmp	short ASM_ACCDIGIT_ADD
acc_hex:
		call	ASM_MUL32_BY_16
		cmp	al,':'
		jc	short ASM_ACCDIGIT_HEX_LETTER
		sub	al,7
ASM_ACCDIGIT_HEX_LETTER:
		sub	al,40h
		add	al,10h
ASM_ACCDIGIT_ADD:
		jnc	ASM_ERROR_BAD_DIGIT
		add	dx,ax
		adc	di,0
		jc	ASM_ERRDIGIT_NUMBER_OVERFLOW
		ret
ASM_ACCUMULATE_DIGIT	endp

		public	ASM_MUL32_BY_10

ASM_MUL32_BY_10	proc	near
		push	ax
		call	ASM_MUL32_BY_2
		push	di
		push	dx
		call	ASM_MUL32_BY_4
		pop	ax
		add	dx,ax
		pop	ax
		add	di,ax
		jc	ASM_ERRDIGIT_NUMBER_OVERFLOW
		pop	ax
		ret
ASM_MUL32_BY_10	endp

		public	ASM_MUL32_BY_16

ASM_MUL32_BY_16	proc	near
		call	ASM_MUL32_BY_2
ASM_MUL32_BY_8:
		call	ASM_MUL32_BY_2
ASM_MUL32_BY_4:
		call	ASM_MUL32_BY_2
ASM_MUL32_BY_2:
		add	dx,dx
		adc	di,di
		jc	ASM_ERRDIGIT_NUMBER_OVERFLOW
		ret
ASM_MUL32_BY_16	endp
		public	ASM_MUL32_BY_8
		public	ASM_MUL32_BY_4
		public	ASM_MUL32_BY_2

		public	ASM_ERROR_BAD_DIGIT

ASM_ERROR_BAD_DIGIT	proc	near
		jmp	ASM_FAIL_BAD_DIGIT
ASM_ERRDIGIT_NUMBER_OVERFLOW:
		jmp	ASM_FAIL_NUMBER_OVERFLOW
ASM_LOOKUP_MNEMONIC:
		call	ASM_OPCODE_TABLE_ADDRESS
		call	ASM_HASH_TABLE_LOOKUP
		je	short ASM_MNEMONIC_DONE
		mov	word ptr [bp-1Eh],di
		mov	dh,41h
ASM_MNEMONIC_DONE:
		ret
ASM_ERROR_BAD_DIGIT	endp
		public	ASM_LOOKUP_MNEMONIC

		public	ASM_LOOKUP_KEYWORD

ASM_LOOKUP_KEYWORD	proc	near
		call	ASM_KEYWORD_TABLE_ADDRESS
		call	ASM_HASH_TABLE_LOOKUP
		je	short ASM_KEYWORD_DONE
		mov	dh,byte ptr cs:[di]
		inc	di
		mov	ax,word ptr cs:[di]
		mov	word ptr [bp-20h],ax
		mov	word ptr [bp-36h],ax
		add	ax,ax
		sbb	ax,ax
		mov	word ptr [bp-34h],ax
		dec	ax
ASM_KEYWORD_DONE:
		ret
ASM_LOOKUP_KEYWORD	endp

		public	ASM_HASH_TABLE_LOOKUP

ASM_HASH_TABLE_LOOKUP	proc	near
		cmp	byte ptr [bp-19h],1
		jne	short ASM_HASH_NOT_FOUND
		cld
		push	cs
		pop	es
		mov	bl,byte ptr [bp-23h]
		add	bl,bl
		and	bx,word ptr es:[di]
		mov	bx,word ptr es:[bx+di+2]
		or	bx,bx
		je	short ASM_HASH_NOT_FOUND
		lea	ax,[bp+0FF72h]
		mov	dl,byte ptr [bp+0FF72h]
		mov	dh,0
		inc	dx
ASM_HASH_CHAIN_LOOP:
		lea	di,[bx+2]
		mov	si,ax
		mov	cx,dx
		repe cmpsb
		je	short ASM_HASH_DONE
		mov	bx,word ptr es:[bx]
		or	bx,bx
		jne	short ASM_HASH_CHAIN_LOOP
ASM_HASH_NOT_FOUND:
		xor	di,di
ASM_HASH_DONE:
		or	di,di
		ret
ASM_HASH_TABLE_LOOKUP	endp

		public	ASM_MUL32

ASM_MUL32	proc	near
		push	si
		push	di
		mov	si,ax
		mov	di,dx
		mul	cx
		push	ax
		push	dx
		mov	ax,si
		mul	bx
		xchg	ax,bx
		xchg	ax,di
		mul	cx
		pop	dx
		add	dx,bx
		add	dx,ax
		pop	ax
		pop	di
		pop	si
		ret
ASM_MUL32	endp

		public	ASM_DIV32

ASM_DIV32	proc	near
		push	si
		push	di
		push	bp
		mov	si,cx
		or	si,bx
		jne	short ASM_DIV32_NONZERO
		jmp	ASM_FAIL_DIVIDE_BY_ZERO
ASM_DIV32_NONZERO:
		or	bx,bx
		pushf
		jns	short ASM_DIV32_DIVISOR_POSITIVE
		neg	cx
		adc	bx,0
		neg	bx
ASM_DIV32_DIVISOR_POSITIVE:
		or	dx,dx
		pushf
		jns	short ASM_DIV32_DIVIDEND_POSITIVE
		neg	ax
		adc	dx,0
		neg	dx
ASM_DIV32_DIVIDEND_POSITIVE:
		mov	si,cx
		mov	di,bx
		xor	cx,cx
		xor	bx,bx
		mov	bp,21h
ASM_DIV32_BIT_LOOP:
		rcl	cx,1
		rcl	bx,1
		sub	cx,si
		sbb	bx,di
		jnc	short ASM_DIV32_SHIFT_QUOTIENT
		add	cx,si
		adc	bx,di
ASM_DIV32_SHIFT_QUOTIENT:
		cmc
		rcl	ax,1
		rcl	dx,1
		dec	bp
		jne	short ASM_DIV32_BIT_LOOP
		popf
		jns	short ASM_DIV32_DIVIDEND_WAS_POS
		neg	cx
		adc	bx,0
		neg	bx
		popf
		jns	short ASM_DIV32_NEGATE_QUOTIENT
		jmp	short ASM_DIV32_DONE
ASM_DIV32_DIVIDEND_WAS_POS:
		popf
		jns	short ASM_DIV32_DONE
ASM_DIV32_NEGATE_QUOTIENT:
		neg	ax
		adc	dx,0
		neg	dx
ASM_DIV32_DONE:
		pop	bp
		pop	di
		pop	si
		ret
ASM_DIV32	endp

CODE8		ends
		end
