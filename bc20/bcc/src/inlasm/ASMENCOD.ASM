; /* target: CODE_8_R8ENCOD */
; /* opts: /ml */
;
; The encoder of BCC's built-in assembler, whose parser is INLINASM.ASM.
; ASM_ENCODE_INSTRUCTION is called for each instruction with the mnemonic's entry of
; ASMOPTAB.ASM and the parsed operands; a form's routine comes from ASM_FORM_HANDLER_TABLE.
; The routines queue bytes and fixups (ASM_QUEUE_EMIT_RECORD), which INLINASM.ASM writes at
; the end of the statement.  All of them use the parser's frame through BP; an error jumps
; to one of its ASM_FAIL_ labels.

DGROUP		group	_DATA,_BSS
_DATA		segment word public 'DATA'
_DATA		ends
_BSS		segment word public 'BSS'
_BSS		ends

CODE8		segment word public 'CODE'
		assume	cs:CODE8,ds:DGROUP

		extrn	ASM_FAIL_BAD_COMBINATION:near
		extrn	ASM_FAIL_INVALID_REGISTER:near
		extrn	ASM_FAIL_NEEDS_286_287:near
		extrn	ASM_FAIL_NUMBER_OVERFLOW:near
		extrn	ASM_FAIL_SIZE_COMBINATION:near
		extrn	ASM_FAIL_SYNTAX:near

		public	ASM_ENCODE_INSTRUCTION

ASM_ENCODE_INSTRUCTION	proc	near
		xor	ax,ax
		mov	word ptr [bp+0FEF0h],ax
		mov	byte ptr [bp-25h],al
		mov	byte ptr [bp-2Dh],al
		mov	byte ptr [bp-2Eh],al
		mov	bx,word ptr [bp-1Eh]
		mov	bx,word ptr cs:[bx]
		mov	cl,6
		shr	bh,cl
		cmp	bh,byte ptr [bp-1Ch]
		jne	short ASM_ENCODE_NEXT_FORM
		lea	si,[bp+0FE6Ah]
		lea	di,[bp+0FE56h]
		mov	ah,byte ptr [si+12h]
		mov	al,byte ptr [di+12h]
		and	bx,7Eh
		call	word ptr cs:ASM_FORM_HANDLER_TABLE[bx]
		je	short ASM_ENCODE_FORM_MATCHED
ASM_ENCODE_NEXT_FORM:
		call	ASM_OPCODE_BYTE_COUNT
		test	byte ptr cs:[bx],80h
		je	short ASM_ENCODE_NO_FORM
		add	ax,2
		add	word ptr [bp-1Eh],ax
		jmp	short ASM_ENCODE_INSTRUCTION
ASM_ENCODE_FORM_MATCHED:
		mov	bx,word ptr [bp-1Eh]
		test	byte ptr cs:[bx+1],4
		je	short ASM_ENCODE_FINISH
		test	byte ptr [bp+6],3
		jne	short ASM_ENCODE_FINISH
		mov	ax,word ptr [bp-16h]
		mov	word ptr [bp-14h],ax
		jmp	ASM_FAIL_NEEDS_286_287
ASM_ENCODE_FINISH:
		call	ASM_FLUSH_PENDING_OPCODE
		ret
ASM_ENCODE_NO_FORM:
		mov	ax,word ptr [bp-16h]
		cmp	byte ptr [bp-1Ch],1
		jle	short ASM_ENCODE_SET_ERROR_POS
		mov	ax,word ptr [bp-18h]
ASM_ENCODE_SET_ERROR_POS:
		mov	word ptr [bp-14h],ax
		jle	short ASM_ENCODE_BAD_COMBINATION
		mov	ax,word ptr [bp+0FE76h]
		cmp	ax,word ptr [bp+0FE62h]
		je	short ASM_ENCODE_BAD_COMBINATION
		jmp	ASM_FAIL_SIZE_COMBINATION
ASM_ENCODE_BAD_COMBINATION:
		jmp	ASM_FAIL_BAD_COMBINATION
ASM_ENCODE_INSTRUCTION	endp

		public	ASM_ENCODE_NO_OPERANDS

ASM_ENCODE_NO_OPERANDS	proc	near
		call	ASM_BEGIN_OPCODE
		xor	ax,ax
		ret
ASM_ENCODE_NO_OPERANDS	endp

		public	ASM_REJECT_OPERAND_FORM

ASM_REJECT_OPERAND_FORM	proc	near
		jmp	ASM_FAIL_SYNTAX
ASM_REJECT_OPERAND_FORM	endp

		public	ASM_ENCODE_NEAR_INDIRECT

ASM_ENCODE_NEAR_INDIRECT	proc	near
		call	ASM_IS_WORD_RM
		jne	short ASM_NEARIND_DONE
		call	ASM_BEGIN_OPCODE
		call	ASM_EMIT_MODRM
ASM_NEARIND_DONE:
		ret
ASM_ENCODE_NEAR_INDIRECT	endp

		public	ASM_ENCODE_FAR_INDIRECT

ASM_ENCODE_FAR_INDIRECT	proc	near
		call	ASM_DECODE_RM_OPERAND
		jne	short ASM_FARIND_DONE
		cmp	al,0FFh
		jne	short ASM_FARIND_DONE
		call	ASM_BEGIN_OPCODE
		call	ASM_EMIT_MODRM
ASM_FARIND_DONE:
		ret
ASM_ENCODE_FAR_INDIRECT	endp

		public	ASM_ENCODE_SHORT_JUMP

ASM_ENCODE_SHORT_JUMP	proc	near
		cmp	ah,67h
		jne	short ASM_SHORTJMP_DONE
		cmp	word ptr [si+0Ch],-3
		jne	short ASM_SHORTJMP_DONE
		mov	ax,word ptr [si]
		or	ax,word ptr [si+2]
		jne	short ASM_SHORTJMP_DONE
		call	ASM_EMIT_PREFIX_LIST
		call	ASM_OPCODE_BYTE_COUNT
		mov	cl,byte ptr cs:[bx+2]
		mov	bx,2
		mov	ax,word ptr [si+8]
		mov	word ptr [bp+0FE7Eh],ax
		mov	ax,word ptr [si+0Ah]
		mov	word ptr [bp+0FE80h],ax
		call	ASM_QUEUE_EMIT_RECORD
ASM_SHORTJMP_DONE:
		ret
ASM_ENCODE_SHORT_JUMP	endp

		public	ASM_ENCODE_DIRECT_JUMP

ASM_ENCODE_DIRECT_JUMP	proc	near
		mov	bh,0
		mov	cx,0FFFDh
		cmp	word ptr [si+0Ch],cx
		je	short ASM_DIRJMP_CHECK_SIZE
		mov	cl,0FFh
		jmp	short ASM_DIRJMP_CHECK_SIZE
ASM_DIRJMP_FAR_FORM:
		mov	bh,3
		mov	cx,0FFFEh
ASM_DIRJMP_CHECK_SIZE:
		cmp	word ptr [si+0Ch],cx
		jne	short ASM_DIRJMP_DONE
		cmp	ah,67h
		jne	short ASM_DIRJMP_DONE
		cmp	byte ptr [si+0Eh],40h
		jne	short ASM_DIRJMP_DONE
		push	bx
		call	ASM_EMIT_PREFIX_LIST
		call	ASM_OPCODE_BYTE_COUNT
		mov	cl,byte ptr cs:[bx+2]
		mov	bl,0
		call	ASM_QUEUE_EMIT_RECORD
		pop	bx
		mov	bl,1
		mov	cx,word ptr [si]
		mov	dx,word ptr [si+2]
		mov	ax,word ptr [si+8]
		mov	word ptr [bp+0FE7Eh],ax
		mov	ax,word ptr [si+0Ah]
		mov	word ptr [bp+0FE80h],ax
		call	ASM_QUEUE_EMIT_RECORD
ASM_DIRJMP_DONE:
		ret
ASM_ENCODE_DIRECT_JUMP	endp

		public	ASM_ENCODE_SHIFT_ROTATE

ASM_ENCODE_SHIFT_ROTATE	proc	near
		call	ASM_IS_BYTE_OR_WORD_RM
		jne	ASM_SHIFT_DONE
		call	ASM_BEGIN_OPCODE
		call	ASM_IMM_FITS_BYTE
		jne	short ASM_SHIFT_BY_CL
		cmp	al,1
		je	short ASM_SHIFT_EMIT_MODRM
		test	byte ptr [bp+6],3
		jne	short ASM_SHIFT_BY_IMM8
		jmp	ASM_FAIL_NEEDS_286_287
ASM_SHIFT_BY_IMM8:
		sub	byte ptr [bp-24h],10h
		push	ax
		call	ASM_EMIT_MODRM_FORM_REG
		pop	ax
		call	ASM_QUEUE_BYTE
		ret
ASM_SHIFT_BY_CL:
		cmp	byte ptr [di+12h],65h
		jne	ASM_SHIFT_DONE
		cmp	word ptr [di+10h],100h
		jne	ASM_SHIFT_DONE
		add	byte ptr [bp-24h],2
ASM_SHIFT_EMIT_MODRM:
		call	ASM_EMIT_MODRM_FORM_REG
ASM_SHIFT_DONE:
		ret
ASM_ENCODE_SHIFT_ROTATE	endp

		public	ASM_ENCODE_XCHG_REG16_AX

ASM_ENCODE_XCHG_REG16_AX	proc	near
		xchg	al,ah
		xchg	si,di
ASM_XCHGAX_NO_SWAP:
		cmp	ax,6565h
		jne	short ASM_XCHGAX_DONE
		cmp	word ptr [si+10h],1
		jne	short ASM_XCHGAX_DONE
		cmp	byte ptr [di+10h],1
		jne	short ASM_XCHGAX_DONE
		call	ASM_BEGIN_OPCODE
		mov	al,byte ptr [di+11h]
		or	byte ptr [bp-24h],al
		xor	ax,ax
ASM_XCHGAX_DONE:
		ret
ASM_ENCODE_XCHG_REG16_AX	endp

		public	ASM_ENCODE_ENTER

ASM_ENCODE_ENTER	proc	near
		xchg	si,di
		call	ASM_BEGIN_OPCODE
		call	ASM_EMIT_IMM16
		jne	short ASM_ENTER_DONE
		xchg	si,di
		call	ASM_EMIT_IMM8
ASM_ENTER_DONE:
		ret
ASM_ENCODE_ENTER	endp

		public	ASM_ENCODE_RETURN

ASM_ENCODE_RETURN	proc	near
		call	ASM_BEGIN_OPCODE
ifdef IDE
		test	word ptr [bp+6],100h
else
		test	byte ptr [bp+7],1
endif
		je	short ASM_RET_CHECK_OPERAND
		or	byte ptr [bp-24h],8
ASM_RET_CHECK_OPERAND:
		cmp	byte ptr [bp-1Ch],0
		jne	short ASM_RET_CHECK_POP_COUNT
		ret
ASM_RET_WITH_IMM_FORM:
		call	ASM_BEGIN_OPCODE
ASM_RET_CHECK_POP_COUNT:
		mov	di,si
		or	byte ptr [bp-24h],1
		call	ASM_IS_IMM_ZERO
		jne	short ASM_RET_EMIT_POP_COUNT
		ret
ASM_RET_EMIT_POP_COUNT:
		and	byte ptr [bp-24h],0FEh
		jmp	ASM_EMIT_IMM16
ASM_ENCODE_RETURN	endp

		public	ASM_ENCODE_IMM16_OPERAND

ASM_ENCODE_IMM16_OPERAND	proc	near
		call	ASM_BEGIN_OPCODE
		xchg	si,di
		jmp	ASM_EMIT_IMM16
ASM_ENCODE_IMM16_OPERAND	endp

		public	ASM_ENCODE_IMM8_OPERAND

ASM_ENCODE_IMM8_OPERAND	proc	near
		xchg	si,di
		call	ASM_BEGIN_OPCODE
		call	ASM_IMM_FITS_SIGNED_BYTE
		jne	short ASM_IMM8OP_DONE
		call	ASM_QUEUE_BYTE
ASM_IMM8OP_DONE:
		ret
ASM_ENCODE_IMM8_OPERAND	endp

		public	ASM_ENCODE_IMUL_IMMEDIATE

ASM_ENCODE_IMUL_IMMEDIATE	proc	near
		cmp	ah,65h
		jne	short ASM_IMUL_DONE
		cmp	byte ptr [si+10h],1
		jne	short ASM_IMUL_DONE
		xchg	si,di
		call	ASM_IS_WORD_RM
		jne	short ASM_IMUL_DONE
		call	ASM_BEGIN_OPCODE
		call	ASM_SET_MODRM_REG_FROM_DI
		lea	di,[bp+0FE42h]
		call	ASM_CHECK_IMM_FITS_WORD
		jne	short ASM_IMUL_DONE
		call	ASM_IMM_FITS_SIGNED_BYTE
		pushf
		jne	short ASM_IMUL_EMIT_MODRM
		or	byte ptr [bp-24h],2
ASM_IMUL_EMIT_MODRM:
		push	ax
		call	ASM_EMIT_MODRM_NO_SIZE
		pop	ax
		popf
		jne	short ASM_IMUL_IMM16
		jmp	ASM_QUEUE_BYTE
ASM_IMUL_IMM16:
		call	ASM_QUEUE_WORD
ASM_IMUL_DONE:
		ret
ASM_ENCODE_IMUL_IMMEDIATE	endp

		public	ASM_ENCODE_LEA

ASM_ENCODE_LEA	proc	near
		cmp	ax,6567h
		jne	short ASM_LEA_DONE
		cmp	byte ptr [si+10h],1
		jne	short ASM_LEA_DONE
		xchg	si,di
		call	ASM_DECODE_RM_OPERAND
		xchg	si,di
		jne	short ASM_LEA_DONE
		mov	byte ptr [bp-2Eh],0
		call	ASM_BEGIN_OPCODE
		call	ASM_SET_MODRM_REG_FIELD
		call	ASM_EMIT_MODRM_NO_SIZE
ASM_LEA_DONE:
		ret
ASM_ENCODE_LEA	endp

		public	ASM_ENCODE_OUT_IMM8_ACC

ASM_ENCODE_OUT_IMM8_ACC	proc	near
		xchg	si,di
		xchg	al,ah
ASM_OUTIMM_NO_SWAP:
		call	ASM_EMIT_OPCODE_IF_ACC
		jne	short ASM_OUTIMM_DONE
		call	ASM_EMIT_IMM8
ASM_OUTIMM_DONE:
		ret
ASM_ENCODE_OUT_IMM8_ACC	endp

		public	ASM_ENCODE_OUT_DX_ACC

ASM_ENCODE_OUT_DX_ACC	proc	near
		xchg	si,di
		xchg	al,ah
ASM_OUTDX_NO_SWAP:
		cmp	al,65h
		jne	short ASM_OUTDX_DONE
		cmp	word ptr [di+10h],201h
		jne	short ASM_OUTDX_DONE
		call	ASM_EMIT_OPCODE_IF_ACC
ASM_OUTDX_DONE:
		ret
ASM_ENCODE_OUT_DX_ACC	endp

		public	ASM_EMIT_OPCODE_IF_ACC

ASM_EMIT_OPCODE_IF_ACC	proc	near
		cmp	ah,65h
		jne	short ASM_IFACC_DONE
		cmp	byte ptr [si+11h],0
		jne	short ASM_IFACC_DONE
		call	ASM_BEGIN_OPCODE
		mov	al,byte ptr [si+10h]
		cmp	al,1
		ja	short ASM_IFACC_DONE
		or	byte ptr [bp-24h],al
		xor	ax,ax
ASM_IFACC_DONE:
		ret
ASM_EMIT_OPCODE_IF_ACC	endp

		public	ASM_ENCODE_INT

ASM_ENCODE_INT	proc	near
		call	ASM_BEGIN_OPCODE
		mov	di,si
		call	ASM_IMM_FITS_BYTE
		jne	short ASM_INT_DONE
		cmp	al,3
		je	short ASM_INT_DONE
		inc	byte ptr [bp-24h]
		call	ASM_QUEUE_BYTE
ASM_INT_DONE:
		ret
ASM_ENCODE_INT	endp

		public	ASM_ENCODE_MOV_SREG_RM

ASM_ENCODE_MOV_SREG_RM	proc	near
		xchg	al,ah
		xchg	si,di
		mov	bl,byte ptr [di+11h]
		sub	bl,1
		jne	short ASM_MOVSREG_NO_SWAP
		dec	bx
		ret
ASM_MOVSREG_NO_SWAP:
		cmp	al,65h
		jne	short ASM_MOVSREG_DONE
		cmp	byte ptr [di+10h],2
		jne	short ASM_MOVSREG_DONE
		call	ASM_DECODE_RM_OPERAND
		jne	short ASM_MOVSREG_DONE
		cmp	al,1
		je	short ASM_MOVSREG_EMIT
		cmp	word ptr [si+0Ch],0
		jne	short ASM_MOVSREG_DONE
ASM_MOVSREG_EMIT:
		call	ASM_BEGIN_OPCODE
		call	ASM_SET_MODRM_REG_FROM_DI
		call	ASM_EMIT_MODRM_NO_SIZE
ASM_MOVSREG_DONE:
		ret
ASM_ENCODE_MOV_SREG_RM	endp

		public	ASM_ENCODE_MOV_REG_IMM

ASM_ENCODE_MOV_REG_IMM	proc	near
		cmp	ax,6564h
		jne	short ASM_MOVIMM_DONE
		cmp	byte ptr [si+10h],1
		ja	short ASM_MOVIMM_DONE
		call	ASM_BEGIN_OPCODE
		mov	al,byte ptr [si+11h]
		or	byte ptr [bp-24h],al
		cmp	byte ptr [si+10h],0
		je	short ASM_MOVIMM_BYTE
		or	byte ptr [bp-24h],8
		jmp	ASM_EMIT_IMM16
ASM_MOVIMM_BYTE:
		call	ASM_EMIT_IMM8
ASM_MOVIMM_DONE:
		ret
ASM_ENCODE_MOV_REG_IMM	endp

		public	ASM_ENCODE_UNARY_RM

ASM_ENCODE_UNARY_RM	proc	near
		call	ASM_IS_BYTE_OR_WORD_RM
		jne	short ASM_UNARYRM_DONE
		call	ASM_BEGIN_OPCODE
		call	ASM_EMIT_MODRM_FORM_REG
ASM_UNARYRM_DONE:
		ret
ASM_ENCODE_UNARY_RM	endp

		public	ASM_ENCODE_MOV_ACC_MOFFS

ASM_ENCODE_MOV_ACC_MOFFS	proc	near
		xchg	al,ah
		xchg	si,di
ASM_MOVMOFFS_NO_SWAP:
		cmp	ax,6765h
		jne	short ASM_MOVMOFFS_DONE
		cmp	byte ptr [di+11h],0
		jne	short ASM_MOVMOFFS_DONE
		call	ASM_IS_DIRECT_ADDRESS
		jne	short ASM_MOVMOFFS_DONE
		call	ASM_BEGIN_OPCODE
		mov	al,byte ptr [di+10h]
		cmp	al,1
		ja	short ASM_MOVMOFFS_DONE
		cmp	al,byte ptr [bp-2Ch]
		jne	short ASM_MOVMOFFS_DONE
		or	byte ptr [bp-24h],al
		call	ASM_EMIT_DISPLACEMENT
ASM_MOVMOFFS_DONE:
		ret
ASM_ENCODE_MOV_ACC_MOFFS	endp

		public	ASM_ENCODE_TEST_XCHG_RM

ASM_ENCODE_TEST_XCHG_RM	proc	near
		push	ax
		call	ASM_TESTXCHG_TRY_ORDER
		pop	ax
		je	short ASM_TESTXCHG_DONE
		xchg	si,di
		xchg	al,ah
ASM_TESTXCHG_TRY_ORDER:
		cmp	al,65h
		jne	short ASM_TESTXCHG_DONE
		cmp	byte ptr [di+10h],1
		ja	short ASM_TESTXCHG_DONE
		call	ASM_IS_BYTE_OR_WORD_RM
		jne	short ASM_TESTXCHG_DONE
		call	ASM_BEGIN_OPCODE
		call	ASM_SET_MODRM_REG_FROM_DI
		mov	al,byte ptr [di+10h]
		cmp	al,byte ptr [bp-2Ch]
		jne	short ASM_TESTXCHG_DONE
		call	ASM_EMIT_MODRM_BYTES
ASM_TESTXCHG_DONE:
		ret
ASM_ENCODE_TEST_XCHG_RM	endp

		public	ASM_ENCODE_LDS_LES

ASM_ENCODE_LDS_LES	proc	near
		cmp	ax,6567h
		jne	short ASM_LDSLES_DONE
		cmp	byte ptr [si+10h],1
		jne	short ASM_LDSLES_DONE
		xchg	si,di
		call	ASM_DECODE_RM_OPERAND
		cmp	word ptr [bp-22h],0
		je	short ASM_LDSLES_EMIT
		cmp	al,0FFh
		jne	short ASM_LDSLES_DONE
ASM_LDSLES_EMIT:
		call	ASM_BEGIN_OPCODE
		call	ASM_SET_MODRM_REG_FROM_DI
		call	ASM_EMIT_MODRM_NO_SIZE
ASM_LDSLES_DONE:
		ret
ASM_ENCODE_LDS_LES	endp

		public	ASM_ENCODE_LAR_LSL

ASM_ENCODE_LAR_LSL	proc	near
		xchg	si,di
		xchg	al,ah
ASM_LARLSL_NO_SWAP:
		cmp	al,65h
		jne	short ASM_LARLSL_DONE
		cmp	byte ptr [di+10h],1
		jne	short ASM_LARLSL_DONE
		call	ASM_IS_WORD_RM
		jne	short ASM_LARLSL_DONE
		call	ASM_BEGIN_OPCODE
		call	ASM_SET_MODRM_REG_FROM_DI
		call	ASM_EMIT_MODRM_NO_SIZE
ASM_LARLSL_DONE:
		ret
ASM_ENCODE_LAR_LSL	endp

		public	ASM_ENCODE_DESCRIPTOR_MEM

ASM_ENCODE_DESCRIPTOR_MEM	proc	near
		call	ASM_DECODE_RM_OPERAND
		jne	short ASM_DESCMEM_DONE
		cmp	word ptr [si+0Ch],6
		je	short ASM_DESCMEM_EMIT
		cmp	word ptr [si+0Ch],0
		jne	short ASM_DESCMEM_DONE
ASM_DESCMEM_EMIT:
		call	ASM_BEGIN_OPCODE
		call	ASM_EMIT_MODRM
ASM_DESCMEM_DONE:
		ret
ASM_ENCODE_DESCRIPTOR_MEM	endp

		public	ASM_ENCODE_RM_REG

ASM_ENCODE_RM_REG	proc	near
		cmp	al,65h
		je	short ASM_RMREG_REG_IN_DI
		cmp	ah,65h
		jne	short ASM_RMREG_DONE
		mov	byte ptr [bp-2Dh],2
		xchg	si,di
ASM_RMREG_REG_IN_DI:
		cmp	byte ptr [di+10h],1
		ja	short ASM_RMREG_DONE
		call	ASM_IS_BYTE_OR_WORD_RM
		jne	short ASM_RMREG_DONE
		call	ASM_BEGIN_OPCODE
		call	ASM_SET_MODRM_REG_FROM_DI
		mov	al,byte ptr [di+10h]
		cmp	al,byte ptr [bp-2Ch]
		jne	short ASM_RMREG_DONE
		call	ASM_EMIT_MODRM_BYTES
ASM_RMREG_DONE:
		ret
ASM_ENCODE_RM_REG	endp

		public	ASM_ENCODE_RM16

ASM_ENCODE_RM16	proc	near
		call	ASM_IS_WORD_RM
		jne	short ASM_RM16_DONE
		call	ASM_BEGIN_OPCODE
		call	ASM_EMIT_MODRM
ASM_RM16_DONE:
		ret
ASM_ENCODE_RM16	endp

		public	ASM_ENCODE_ALU_RM_IMM

ASM_ENCODE_ALU_RM_IMM	proc	near
		call	ASM_CHECK_IMM_FITS_WORD
		jne	short ASM_ALUIMM_DONE
		call	ASM_IS_BYTE_OR_WORD_RM
		jne	short ASM_ALUIMM_DONE
		call	ASM_BEGIN_OPCODE
		cmp	byte ptr [bp-2Ch],0
		je	short ASM_ALUIMM_BYTE_IMM
		call	ASM_IMM_FITS_SIGNED_BYTE
		jne	short ASM_ALUIMM_WORD_IMM
		or	byte ptr [bp-24h],2
ASM_ALUIMM_BYTE_IMM:
		call	ASM_IMM_FITS_BYTE
		jne	short ASM_ALUIMM_DONE
		call	ASM_EMIT_MODRM_FORM_REG
		jne	short ASM_ALUIMM_DONE
		call	ASM_EMIT_IMM8
		jmp	short ASM_ALUIMM_DONE
ASM_ALUIMM_WORD_IMM:
		call	ASM_EMIT_MODRM_FORM_REG
		jne	short ASM_ALUIMM_DONE
		call	ASM_EMIT_IMM16
ASM_ALUIMM_DONE:
		ret
ASM_ENCODE_ALU_RM_IMM	endp

		public	ASM_ENCODE_RM_IMM

ASM_ENCODE_RM_IMM	proc	near
		cmp	al,64h
		jne	short ASM_RMIMM_DONE
		call	ASM_IS_BYTE_OR_WORD_RM
		jne	short ASM_RMIMM_DONE
		call	ASM_BEGIN_OPCODE
		call	ASM_EMIT_MODRM_FORM_REG
		cmp	byte ptr [bp-2Ch],1
		je	short ASM_RMIMM_WORD
		jmp	ASM_EMIT_IMM8
ASM_RMIMM_WORD:
		jmp	ASM_EMIT_IMM16
ASM_RMIMM_DONE:
		ret
ASM_ENCODE_RM_IMM	endp

		public	ASM_ENCODE_ACC_IMM

ASM_ENCODE_ACC_IMM	proc	near
		cmp	ax,6564h
		jne	short ASM_ACCIMM_DONE
		call	ASM_CHECK_IMM_FITS_WORD
		jne	short ASM_ACCIMM_DONE
		cmp	byte ptr [si+11h],0
		jne	short ASM_ACCIMM_DONE
		cmp	byte ptr [si+10h],1
		ja	short ASM_ACCIMM_DONE
		jne	short ASM_ACCIMM_BYTE
		call	ASM_BEGIN_OPCODE
		inc	byte ptr [bp-24h]
		call	ASM_EMIT_IMM16
		jmp	short ASM_ACCIMM_DONE
ASM_ACCIMM_BYTE:
		call	ASM_IMM_FITS_BYTE
		jne	short ASM_ACCIMM_DONE
		call	ASM_BEGIN_OPCODE
		call	ASM_EMIT_IMM8
ASM_ACCIMM_DONE:
		ret
ASM_ENCODE_ACC_IMM	endp

		public	ASM_ENCODE_REG16_IN_OPCODE

ASM_ENCODE_REG16_IN_OPCODE	proc	near
		cmp	ah,65h
		jne	short ASM_REG16OP_DONE
		cmp	byte ptr [si+10h],1
		jne	short ASM_REG16OP_DONE
		call	ASM_BEGIN_OPCODE
		mov	al,byte ptr [si+11h]
		or	byte ptr [bp-24h],al
		xor	ax,ax
ASM_REG16OP_DONE:
		ret
ASM_ENCODE_REG16_IN_OPCODE	endp

		public	ASM_ENCODE_PUSH_POP_SREG

ASM_ENCODE_PUSH_POP_SREG	proc	near
		mov	cl,1
		jmp	short ASM_PPSREG_CHECK
ASM_PPSREG_ANY_SREG_FORM:
		mov	cl,0FFh
ASM_PPSREG_CHECK:
		cmp	ah,65h
		jne	short ASM_PPSREG_DONE
		cmp	byte ptr [si+10h],2
		jne	short ASM_PPSREG_DONE
		cmp	byte ptr [si+11h],cl
		je	short ASM_PPSREG_REJECT
		call	ASM_BEGIN_OPCODE
		mov	al,byte ptr [si+11h]
		mov	cl,3
		shl	al,cl
		or	byte ptr [bp-24h],al
		xor	ax,ax
ASM_PPSREG_DONE:
		ret
ASM_PPSREG_REJECT:
		inc	ax
		ret
ASM_ENCODE_PUSH_POP_SREG	endp

		public	ASM_ENCODE_FSTSW_AX

ASM_ENCODE_FSTSW_AX	proc	near
		cmp	ah,65h
		jne	short ASM_FSTSW_DONE
		cmp	word ptr [si+10h],1
		jne	short ASM_FSTSW_DONE
ASM_EMIT_FPU_OPCODE:
		mov	al,0
ASM_EMIT_FPU_OPCODE_BITS:
		xchg	ax,dx
		call	ASM_EMIT_PREFIX_LIST
		call	ASM_OPCODE_BYTE_COUNT
		mov	dh,0
		test	byte ptr [bp+6],3
		jne	short ASM_FPUOP_SCAN_BYTES
		mov	dh,1
ASM_FPUOP_SCAN_BYTES:
		mov	cx,word ptr cs:[bx+2]
		cmp	cl,1
		ja	short ASM_FPUOP_CHECK_WAIT
		mov	dh,cl
		inc	bx
		dec	ax
		jmp	short ASM_FPUOP_SCAN_BYTES
ASM_FPUOP_CHECK_WAIT:
		cmp	cl,9Bh
		jne	short ASM_FPUOP_QUEUE
		xor	dh,dh
ASM_FPUOP_QUEUE:
		or	cl,dl
		mov	ah,ch
		mov	bl,3
		mov	bh,byte ptr [bp-2Eh]
		mov	byte ptr [bp-2Eh],0
		or	bh,dh
		call	ASM_QUEUE_EMIT_RECORD
		dec	ax
		mov	byte ptr [bp-25h],al
		mov	byte ptr [bp-24h],ah
		xor	ax,ax
ASM_FSTSW_DONE:
		ret
ASM_ENCODE_FSTSW_AX	endp
		public	ASM_EMIT_FPU_OPCODE
		public	ASM_EMIT_FPU_OPCODE_BITS

		public	ASM_ENCODE_FPU_MEM_SIZED

ASM_ENCODE_FPU_MEM_SIZED	proc	near
		mov	cx,0FDFDh
		jmp	short ASM_FPUMEM_CHECK_OPERAND
ASM_FPUMEM_QWORD_ONLY:
		mov	cx,0FEFEh
		jmp	short ASM_FPUMEM_CHECK_OPERAND
ASM_FPUMEM_WORD_OR_DWORD:
		mov	cx,0FF01h
		jmp	short ASM_FPUMEM_CHECK_OPERAND
ASM_FPUMEM_WORD_ONLY:
		cmp	word ptr [si+0Ch],0
		jne	short ASM_FPUMEM_SET_WORD_SIZES
		mov	word ptr [si+0Ch],2
ASM_FPUMEM_SET_WORD_SIZES:
		mov	cx,101h
		jmp	short ASM_FPUMEM_CHECK_OPERAND
ASM_FPUMEM_DWORD_OR_QWORD:
		mov	cx,0FFFEh
ASM_FPUMEM_CHECK_OPERAND:
		cmp	ah,67h
		jne	short ASM_FPUMEM_DONE
		push	cx
		call	ASM_DECODE_RM_OPERAND
		pop	cx
		jne	short ASM_FPUMEM_DONE
		mov	al,0
		cmp	byte ptr [bp-2Ch],ch
		je	short ASM_FPUMEM_EMIT
		cmp	byte ptr [bp-2Ch],cl
		jne	short ASM_FPUMEM_DONE
		or	al,4
ASM_FPUMEM_EMIT:
		call	ASM_EMIT_FPU_OPCODE_BITS
		call	ASM_EMIT_MODRM
ASM_FPUMEM_DONE:
		ret
ASM_ENCODE_FPU_MEM_SIZED	endp

		public	ASM_ENCODE_FPU_ENV_MEM

ASM_ENCODE_FPU_ENV_MEM	proc	near
		mov	cx,0Eh
		jmp	short ASM_FPUENV_CHECK_SIZE
ASM_FPUENV_SAVE_FORM:
		mov	cx,5Eh
ASM_FPUENV_CHECK_SIZE:
		cmp	word ptr [si+0Ch],cx
		je	short ASM_FPUENV_CHECK_MEMORY
		cmp	word ptr [si+0Ch],0
		jne	short ASM_FPUENV_DONE
ASM_FPUENV_CHECK_MEMORY:
		cmp	ah,67h
		jne	short ASM_FPUENV_DONE
		call	ASM_DECODE_RM_OPERAND
		jne	short ASM_FPUENV_DONE
		call	ASM_EMIT_FPU_OPCODE
		call	ASM_EMIT_MODRM
ASM_FPUENV_DONE:
		ret
ASM_ENCODE_FPU_ENV_MEM	endp

		public	ASM_ENCODE_FPU_STI

ASM_ENCODE_FPU_STI	proc	near
		mov	al,65h
		jmp	short ASM_FPUSTI_CHECK_REG
ASM_FPUSTI_ST_FIRST:
		xchg	si,di
		xchg	al,ah
ASM_FPUSTI_ST_SECOND:
		cmp	word ptr [di+10h],4
		jne	short ASM_FPUSTI_DONE
ASM_FPUSTI_CHECK_REG:
		cmp	ax,6565h
		jne	short ASM_FPUSTI_DONE
		cmp	byte ptr [si+10h],4
		jne	short ASM_FPUSTI_DONE
		call	ASM_EMIT_FPU_OPCODE
		mov	al,byte ptr [si+11h]
		or	byte ptr [bp-24h],al
		xor	ax,ax
ASM_FPUSTI_DONE:
		ret
ASM_ENCODE_FPU_STI	endp

		public	ASM_IS_DIRECT_ADDRESS

ASM_IS_DIRECT_ADDRESS	proc	near
		call	ASM_DECODE_RM_OPERAND
		jne	short ASM_DIRADDR_DONE
		cmp	byte ptr [bp-2Bh],1
ASM_DIRADDR_DONE:
		ret
ASM_IS_DIRECT_ADDRESS	endp

		public	ASM_IS_BYTE_OR_WORD_RM

ASM_IS_BYTE_OR_WORD_RM	proc	near
		call	ASM_DECODE_RM_OPERAND
		jne	short ASM_BWRM_DONE
		test	al,0FEh
ASM_BWRM_DONE:
		ret
ASM_IS_BYTE_OR_WORD_RM	endp

		public	ASM_IS_WORD_RM

ASM_IS_WORD_RM	proc	near
		call	ASM_DECODE_RM_OPERAND
		jne	short ASM_WORDRM_DONE
		cmp	al,1
ASM_WORDRM_DONE:
		ret
ASM_IS_WORD_RM	endp

		public	ASM_DECODE_RM_OPERAND

ASM_DECODE_RM_OPERAND	proc	near
		mov	ax,word ptr [si+8]
		mov	word ptr [bp-2Ah],ax
		mov	ax,word ptr [si+0Ah]
		mov	word ptr [bp-28h],ax
		mov	word ptr [bp-30h],0
		mov	byte ptr [bp-2Eh],0
		cmp	byte ptr [si+12h],65h
		je	short ASM_DECRM_REGISTER
		cmp	byte ptr [si+12h],67h
		jne	short ASM_DECRM_DONE
		mov	al,byte ptr [si+13h]
		or	al,al
		jne	short ASM_DECRM_SET_FIXUP_KIND
		inc	ax
ASM_DECRM_SET_FIXUP_KIND:
		mov	byte ptr [bp-31h],al
		mov	ax,601h
		mov	bl,byte ptr [si+0Eh]
		and	bx,0Fh
		je	short ASM_DECRM_STORE_MODE
		mov	ah,byte ptr cs:[bx+ASM_MODRM_RM_SIZE_TABLE-1]
		or	ah,ah
		jns	short ASM_DECRM_BASED
		jmp	ASM_FAIL_INVALID_REGISTER
ASM_DECRM_BASED:
		dec	ax
ASM_DECRM_STORE_MODE:
		mov	byte ptr [bp-2Bh],al
		mov	cx,word ptr [si]
		mov	word ptr [bp-30h],cx
		mov	cl,0FCh
		mov	bx,word ptr [si+0Ch]
		cmp	bx,0Ah
		ja	short ASM_DECRM_STORE_SIZE
		mov	cl,byte ptr cs:[bx+ASM_MODRM_RM_SIZE_TABLE+0Fh]
ASM_DECRM_STORE_SIZE:
		mov	byte ptr [bp-2Ch],cl
		mov	byte ptr [bp-26h],ah
		mov	ah,byte ptr [si+0Fh]
		or	ah,ah
		je	short ASM_DECRM_OK
		mov	al,3Eh
		cmp	byte ptr [bp-2Bh],1
		je	short ASM_DECRM_CHECK_DEFAULT_SEG
		test	byte ptr [si+0Eh],4
		je	short ASM_DECRM_CHECK_DEFAULT_SEG
		mov	al,36h
ASM_DECRM_CHECK_DEFAULT_SEG:
		cmp	al,ah
		je	short ASM_DECRM_OK
		mov	byte ptr [bp-2Eh],ah
		jmp	short ASM_DECRM_OK
ASM_DECRM_REGISTER:
		mov	byte ptr [bp-2Bh],0
		mov	ax,word ptr [si+10h]
		or	ah,0C0h
		mov	byte ptr [bp-26h],ah
		cmp	al,1
		ja	short ASM_DECRM_DONE
		mov	byte ptr [bp-2Ch],al
ASM_DECRM_OK:
		xor	ax,ax
ASM_DECRM_DONE:
		mov	al,byte ptr [bp-2Ch]
		ret
ASM_DECODE_RM_OPERAND	endp

		public	ASM_MODRM_RM_SIZE_TABLE
ASM_MODRM_RM_SIZE_TABLE	label	word
		dw	00405h
		dw	006FFh
		dw	00203h
		dw	007FFh
		dw	00001h
		dw	0FFFFh
		dw	0FFFFh
		dw	0FCFFh
		dw	00100h
		dw	0FFFCh
		dw	0FCFCh
		dw	0FEFCh
		dw	0FDFCh

		public	ASM_IMM_FITS_SIGNED_BYTE

ASM_IMM_FITS_SIGNED_BYTE	proc	near
		cmp	byte ptr [di+12h],64h
		jne	short ASM_SBYTE_DONE
		cmp	byte ptr [di+13h],0
		jne	short ASM_SBYTE_DONE
		mov	al,byte ptr [di]
		cbw
		cwd
		cmp	ah,byte ptr [di+1]
		jne	short ASM_SBYTE_DONE
		cmp	dx,word ptr [di+2]
ASM_SBYTE_DONE:
		ret
ASM_IMM_FITS_SIGNED_BYTE	endp

		public	ASM_IMM_FITS_BYTE

ASM_IMM_FITS_BYTE	proc	near
		call	ASM_CHECK_IMM_FITS_WORD
		jne	short ASM_FITBYTE_DONE
		cmp	byte ptr [di+13h],0
		jne	short ASM_FITBYTE_DONE
		or	dx,dx
		js	short ASM_FITBYTE_NEGATIVE
		or	ah,ah
		ret
ASM_FITBYTE_NEGATIVE:
		mov	dx,ax
		cbw
		cmp	ax,dx
ASM_FITBYTE_DONE:
		ret
ASM_IMM_FITS_BYTE	endp

		public	ASM_CHECK_IMM_FITS_WORD

ASM_CHECK_IMM_FITS_WORD	proc	near
		cmp	byte ptr [di+12h],64h
		jne	short ASM_FITWORD_DONE
		mov	ax,word ptr [di]
		cwd
		cmp	word ptr [di+2],dx
		je	short ASM_FITWORD_DONE
		xor	dx,dx
		cmp	word ptr [di+2],dx
		je	short ASM_FITWORD_DONE
		jmp	ASM_FAIL_NUMBER_OVERFLOW
ASM_FITWORD_DONE:
		ret
ASM_CHECK_IMM_FITS_WORD	endp

		public	ASM_SET_MODRM_REG_FIELD

ASM_SET_MODRM_REG_FIELD	proc	near
		mov	al,byte ptr [si+11h]
		jmp	short ASM_MODRMREG_SHIFT_IN
ASM_SET_MODRM_REG_FROM_DI:
		mov	al,byte ptr [di+11h]
ASM_MODRMREG_SHIFT_IN:
		shl	al,1
		shl	al,1
		shl	al,1
		or	byte ptr [bp-26h],al
		ret
ASM_SET_MODRM_REG_FIELD	endp
		public	ASM_SET_MODRM_REG_FROM_DI

		public	ASM_BEGIN_OPCODE

ASM_BEGIN_OPCODE	proc	near
		call	ASM_EMIT_PREFIX_LIST
		mov	al,byte ptr [bp-2Eh]
		or	al,al
		je	short ASM_BEGINOP_OPCODE_BYTES
		call	ASM_QUEUE_BYTE
ASM_BEGINOP_OPCODE_BYTES:
		call	ASM_EMIT_OPCODE_BYTES
		inc	byte ptr [bp-25h]
		mov	byte ptr [bp-24h],al
		ret
ASM_BEGIN_OPCODE	endp

		public	ASM_EMIT_OPCODE_BYTES

ASM_EMIT_OPCODE_BYTES	proc	near
		call	ASM_OPCODE_BYTE_COUNT
		xchg	ax,cx
		dec	cx
		je	short ASM_OPBYTES_FETCH_BYTE
		js	short ASM_OPBYTES_FETCH_BYTE
ASM_OPBYTES_LOOP:
		call	ASM_OPBYTES_FETCH_BYTE
		call	ASM_QUEUE_BYTE
		loop	short ASM_OPBYTES_LOOP
ASM_OPBYTES_FETCH_BYTE:
		mov	al,byte ptr cs:[bx+2]
		inc	bx
		ret
ASM_EMIT_OPCODE_BYTES	endp

		public	ASM_EMIT_PREFIX_LIST

ASM_EMIT_PREFIX_LIST	proc	near
		lea	bx,[bp-0Eh]
ASM_PREFIXES_LOOP:
		xor	ax,ax
		add	al,byte ptr ss:[bx]
		je	short ASM_PREFIXES_DONE
		call	ASM_QUEUE_BYTE
		inc	bx
		jmp	short ASM_PREFIXES_LOOP
ASM_PREFIXES_DONE:
		ret
ASM_EMIT_PREFIX_LIST	endp

		public	ASM_FLUSH_PENDING_OPCODE

ASM_FLUSH_PENDING_OPCODE	proc	near
		push	ax
		xor	ax,ax
		xchg	byte ptr [bp-25h],al
		or	al,al
		je	short ASM_PENDING_DONE
		mov	al,byte ptr [bp-24h]
		call	ASM_QUEUE_BYTE
ASM_PENDING_DONE:
		pop	ax
		ret
ASM_FLUSH_PENDING_OPCODE	endp

		public	ASM_IS_IMM_ZERO

ASM_IS_IMM_ZERO	proc	near
		cmp	byte ptr [di+13h],0
		jne	short ASM_IMMZERO_DONE
		call	ASM_CHECK_IMM_FITS_WORD
		jne	short ASM_IMMZERO_DONE
		or	ax,ax
ASM_IMMZERO_DONE:
		ret
ASM_IS_IMM_ZERO	endp

		public	ASM_EMIT_IMM16

ASM_EMIT_IMM16	proc	near
		mov	bh,byte ptr [di+13h]
		or	bh,bh
		jne	short ASM_IMM16_FIXUP
		call	ASM_CHECK_IMM_FITS_WORD
		je	ASM_QUEUE_WORD
		ret
ASM_IMM16_FIXUP:
		mov	bl,1
		mov	cx,word ptr [di]
		mov	dx,word ptr [di+2]
		mov	ax,word ptr [di+8]
		mov	word ptr [bp+0FE7Eh],ax
		mov	ax,word ptr [di+0Ah]
		mov	word ptr [bp+0FE80h],ax
		call	ASM_QUEUE_EMIT_RECORD
		ret
ASM_EMIT_IMM16	endp

		public	ASM_EMIT_IMM8

ASM_EMIT_IMM8	proc	near
		call	ASM_IMM_FITS_BYTE
		je	short ASM_QUEUE_BYTE
		ret
ASM_QUEUE_WORD:
		call	ASM_QUEUE_BYTE
		xchg	al,ah
ASM_QUEUE_BYTE:
		call	ASM_FLUSH_PENDING_OPCODE
		push	bx
		push	cx
		mov	bl,0
		mov	cx,ax
		call	ASM_QUEUE_EMIT_RECORD
		pop	cx
		pop	bx
		ret
ASM_EMIT_IMM8	endp
		public	ASM_QUEUE_WORD
		public	ASM_QUEUE_BYTE

		public	ASM_QUEUE_EMIT_RECORD

ASM_QUEUE_EMIT_RECORD	proc	near
		call	ASM_FLUSH_PENDING_OPCODE
		push	si
		mov	si,word ptr [bp+0FEF0h]
		cmp	si,6Eh
		jne	short ASM_QUEUE_STORE_RECORD
		jmp	ASM_FAIL_SYNTAX
ASM_QUEUE_STORE_RECORD:
		mov	word ptr [bp+si+0FE82h],bx
		mov	word ptr [bp+si+0FE84h],cx
		mov	word ptr [bp+si+0FE86h],dx
		push	word ptr [bp+0FE7Eh]
		pop	word ptr [bp+si+0FE88h]
		push	word ptr [bp+0FE80h]
		pop	word ptr [bp+si+0FE8Ah]
		add	word ptr [bp+0FEF0h],0Ah
		pop	si
		cmp	ax,ax
		ret
ASM_QUEUE_EMIT_RECORD	endp

		public	ASM_EMIT_DISPLACEMENT

ASM_EMIT_DISPLACEMENT	proc	near
		mov	ax,word ptr [bp-30h]
		mov	cx,word ptr [bp-2Ah]
		or	cx,word ptr [bp-28h]
		je	ASM_QUEUE_WORD
		xchg	ax,cx
		xor	dx,dx
		mov	bl,1
		mov	bh,byte ptr [bp-31h]
		mov	ax,word ptr [bp-2Ah]
		mov	word ptr [bp+0FE7Eh],ax
		mov	ax,word ptr [bp-28h]
		mov	word ptr [bp+0FE80h],ax
		jmp short	ASM_QUEUE_EMIT_RECORD
ASM_EMIT_DISPLACEMENT	endp

		public	ASM_EMIT_MODRM

ASM_EMIT_MODRM	proc	near
		mov	byte ptr [bp-2Ch],0
ASM_EMIT_MODRM_FORM_REG:
		call	ASM_GET_FORM_FLAGS
		and	al,38h
		or	byte ptr [bp-26h],al
		cmp	byte ptr [bp-2Dh],0
		je	short ASM_EMIT_MODRM_BYTES
		ret
ASM_EMIT_MODRM_NO_SIZE:
		mov	byte ptr [bp-2Ch],0
ASM_EMIT_MODRM_BYTES:
		mov	al,byte ptr [bp-2Ch]
		or	al,byte ptr [bp-2Dh]
		or	byte ptr [bp-24h],al
		mov	al,byte ptr [bp-26h]
		mov	ah,al
		and	ax,0C7C0h
		cmp	al,0C0h
		je	short ASM_MODRM_QUEUE_MODRM
		cmp	byte ptr [bp-2Bh],1
		je	short ASM_MODRM_EMIT_DISP16
		mov	cx,word ptr [bp-2Ah]
		or	cx,word ptr [bp-28h]
		jne	short ASM_MODRM_DISP16
		mov	cx,word ptr [bp-30h]
		cmp	ah,6
		je	short ASM_MODRM_CHECK_DISP8
		jcxz	short ASM_MODRM_QUEUE_MODRM
ASM_MODRM_CHECK_DISP8:
		mov	ax,cx
		cbw
		cmp	ax,cx
		je	short ASM_MODRM_DISP8
ASM_MODRM_DISP16:
		or	byte ptr [bp-26h],80h
ASM_MODRM_EMIT_DISP16:
		call	ASM_MODRM_QUEUE_MODRM
		call	ASM_EMIT_DISPLACEMENT
		jmp	short ASM_MODRM_SET_RESULT
ASM_MODRM_DISP8:
		or	byte ptr [bp-26h],40h
		call	ASM_MODRM_QUEUE_MODRM
		mov	ax,word ptr [bp-30h]
		jmp	short ASM_MODRM_QUEUE_AL
ASM_MODRM_QUEUE_MODRM:
		mov	al,byte ptr [bp-26h]
ASM_MODRM_QUEUE_AL:
		call	ASM_QUEUE_BYTE
ASM_MODRM_SET_RESULT:
		cmp	byte ptr [bp-2Ch],0FDh
		ja	short ASM_MODRM_DONE
		xor	ax,ax
ASM_MODRM_DONE:
		ret
ASM_EMIT_MODRM	endp
		public	ASM_EMIT_MODRM_FORM_REG
		public	ASM_EMIT_MODRM_NO_SIZE
		public	ASM_EMIT_MODRM_BYTES

		public	ASM_OPCODE_BYTE_COUNT

ASM_OPCODE_BYTE_COUNT	proc	near
		call	ASM_GET_FORM_FLAGS
		and	ax,3
		inc	ax
		ret
ASM_OPCODE_BYTE_COUNT	endp

		public	ASM_GET_FORM_FLAGS

ASM_GET_FORM_FLAGS	proc	near
		mov	bx,word ptr [bp-1Eh]
		mov	al,byte ptr cs:[bx+1]
		ret
ASM_GET_FORM_FLAGS	endp

ifdef IDE
		even				; one byte: the table starts on a word
endif
		public	ASM_FORM_HANDLER_TABLE
ASM_FORM_HANDLER_TABLE	label	word
		dw	ASM_ENCODE_NO_OPERANDS
		dw	ASM_ENCODE_IMM16_OPERAND
		dw	ASM_ENCODE_IMM8_OPERAND
		dw	ASM_ENCODE_LEA
		dw	ASM_ENCODE_OUT_DX_ACC
		dw	ASM_ENCODE_OUT_IMM8_ACC
		dw	ASM_OUTDX_NO_SWAP
		dw	ASM_OUTIMM_NO_SWAP
		dw	ASM_ENCODE_XCHG_REG16_AX
		dw	ASM_XCHGAX_NO_SWAP
		dw	ASM_ENCODE_INT
		dw	ASM_ENCODE_ENTER
		dw	ASM_ENCODE_ACC_IMM
		dw	ASM_ENCODE_MOV_REG_IMM
		dw	ASM_ENCODE_NEAR_INDIRECT
		dw	ASM_DIRJMP_FAR_FORM
		dw	ASM_ENCODE_FAR_INDIRECT
		dw	ASM_ENCODE_SHORT_JUMP
		dw	ASM_ENCODE_DIRECT_JUMP
		dw	ASM_MOVMOFFS_NO_SWAP
		dw	ASM_ENCODE_MOV_ACC_MOFFS
		dw	ASM_ENCODE_RETURN
		dw	ASM_RET_WITH_IMM_FORM
		dw	ASM_REJECT_OPERAND_FORM
		dw	ASM_PPSREG_ANY_SREG_FORM
		dw	ASM_ENCODE_PUSH_POP_SREG
		dw	ASM_ENCODE_REG16_IN_OPCODE
		dw	ASM_ENCODE_DESCRIPTOR_MEM
		dw	ASM_ENCODE_LAR_LSL
		dw	ASM_LARLSL_NO_SWAP
		dw	ASM_ENCODE_IMUL_IMMEDIATE
		dw	ASM_ENCODE_MOV_SREG_RM
		dw	ASM_MOVSREG_NO_SWAP
		dw	ASM_ENCODE_RM_REG
		dw	ASM_ENCODE_TEST_XCHG_RM
		dw	ASM_ENCODE_RM16
		dw	ASM_ENCODE_ALU_RM_IMM
		dw	ASM_ENCODE_RM_IMM
		dw	ASM_ENCODE_UNARY_RM
		dw	ASM_ENCODE_LDS_LES
		dw	ASM_ENCODE_SHIFT_ROTATE
		dw	ASM_EMIT_FPU_OPCODE
		dw	ASM_ENCODE_FSTSW_AX
		dw	ASM_ENCODE_FPU_STI
		dw	ASM_FPUSTI_ST_SECOND
		dw	ASM_FPUSTI_ST_FIRST
		dw	ASM_FPUMEM_DWORD_OR_QWORD
		dw	ASM_ENCODE_FPU_MEM_SIZED
		dw	ASM_FPUMEM_WORD_ONLY
		dw	ASM_FPUMEM_WORD_OR_DWORD
		dw	ASM_FPUMEM_QWORD_ONLY
		dw	ASM_ENCODE_FPU_ENV_MEM
		dw	ASM_FPUENV_SAVE_FORM
		dw	ASM_REJECT_OPERAND_FORM

CODE8		ends
		end
