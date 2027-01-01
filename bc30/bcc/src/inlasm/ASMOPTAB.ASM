; in BCC: 19 at 13D4
; in the IDE: 146 at 181E
; opts: /ml /m2
; ASMOPTAB.ASM: the instructions that the built-in assembler (INLINASM.ASM) knows, and their code.
;	instruction <CLC>, NONE, 0F8h		an instruction with one form
;	word_entry <INC>			one with several: each that is written as form_or has another one behind it. The
;	form_or REG16, 40h			first one that is right for the operands is taken, so a short code stands before
;	form RM, 0FEh, 0			a long one.
; After the name of the form (all_forms in ASMDEFS.INC) come the code, the middle bits of the byte that tells the operands (/0 in the books
; about the 8086), and I186, if the 8086 doesn't have it. Bits for a size or a register are put into the last byte of the code.

CODE8		segment word public 'LATE_CODE'
		assume	cs:CODE8, ds:nothing, ss:nothing
		include	ASMDEFS.INC
		include	HASH.INC

FORM_RET_N	equ	FORM_RET + 1*4000h	; the same form, with an operand
I186		equ	FLAG_186

form		macro	name, code, reg, cpu
		put_form	0, name, <code>, reg, cpu
		endm
form_or		macro	name, code, reg, cpu
		put_form	FLAG_MORE, name, <code>, reg, cpu
		endm
put_form	macro	more, name, code, reg, cpu
flags		=	more
	ifnb <reg>
flags		=	flags + reg*800h		;; MASK_REG
	endif
	ifnb <cpu>
flags		=	flags + cpu
	endif
code_bytes	=	0
		irp	one_byte, <code>
code_bytes	=	code_bytes + 1
		endm
		dw	FORM_&name + flags + (code_bytes - 1)*100h
		db	code
		endm

instruction	macro	word, name, code, reg, cpu
		word_entry	<word>
		form	name, <code>, reg, cpu
		endm
prefix		macro	word, code
		word_entry	<word>
		dw	FORM_PREFIX + FLAG_MORE
		db	code
		endm
data		macro	word, bytes
		word_entry	<word>
		dw	FORM_DATA + FLAG_MORE + bytes*100h
		endm

		public	INSTRUCTION_TABLE

; DI: the address of the table
INSTRUCTION_TABLE	proc	near
		mov	di, offset instructions
		ret
INSTRUCTION_TABLE	endp

		hash_table	instructions, 16

; data: the size. The first word is a form, too, so that there is an error when one of these stands behind a prefix.
		data	<DB>, 1
		data	<DW>, 2
		data	<DD>, 4

; prefixes. SEGES and so on are for instructions that have no operand.
		prefix	<LOCK>, 0F0h
		prefix	<REP>, 0F3h
		prefix	<REPE>, 0F3h
		prefix	<REPZ>, 0F3h
		prefix	<REPNE>, 0F2h
		prefix	<REPNZ>, 0F2h
		prefix	<SEGES>, 26h
		prefix	<SEGCS>, 02Eh
		prefix	<SEGSS>, 36h
		prefix	<SEGDS>, 03Eh

; the 8086, and with I186 the 80186
		word_entry	<ADC>
		form_or	ACC_IMM, 14h
		form_or	RM_REG, 10h
		form	RM_IMM_SIGNED, 80h, 2
		word_entry	<ADD>
		form_or	ACC_IMM, 4
		form_or	RM_REG, 0
		form	RM_IMM_SIGNED, 80h, 0
		word_entry	<AND>
		form_or	ACC_IMM, 24h
		form_or	RM_REG, 20h
		form	RM_IMM, 80h, 4
		instruction	<AAA>, NONE, 37h
		instruction	<AAS>, NONE, 3Fh
		word_entry	<AAD>
		form_or	NONE, <0D5h, 0Ah>
		form	IMM8, 0D5h
		word_entry	<AAM>
		form_or	NONE, <0D4h, 0Ah>
		form	IMM8, 0D4h
		instruction	<BOUND>, REG16_MEM32, 62h, , I186
		word_entry	<CALL>
		form_or	NEAR_SYMBOL, 0E8h
		form_or	FAR_SYMBOL, 9Ah
		form_or	NEAR_RM, 0FFh, 2
		form	FAR_MEM, 0FFh, 3
		word_entry	<CMP>
		form_or	ACC_IMM, 3Ch
		form_or	RM_REG, 38h
		form	RM_IMM_SIGNED, 80h, 7
		instruction	<CBW>, NONE, 98h
		instruction	<CWD>, NONE, 99h
		instruction	<CLC>, NONE, 0F8h
		instruction	<CLD>, NONE, 0FCh
		instruction	<CLI>, NONE, 0FAh
		instruction	<CMC>, NONE, 0F5h
		instruction	<CMPSB>, NONE, 0A6h
		instruction	<CMPSW>, NONE, 0A7h
		instruction	<DAA>, NONE, 27h
		instruction	<DAS>, NONE, 2Fh
		word_entry	<DEC>
		form_or	REG16, 48h
		form	RM, 0FEh, 1
		instruction	<DIV>, RM, 0F6h, 6
		instruction	<ENTER>, ENTER, 0C8h, , I186
		instruction	<HLT>, NONE, 0F4h
		instruction	<IDIV>, RM, 0F6h, 7
		word_entry	<IMUL>
		form_or	RM, 0F6h, 5
		form	REG16_RM16_IMM, 69h, , I186
		word_entry	<IN>
		form_or	ACC_DX, 0ECh
		form	ACC_IMM8, 0E4h
		word_entry	<INC>
		form_or	REG16, 40h
		form	RM, 0FEh, 0
		instruction	<INSB>, NONE, 6Ch, , I186
		instruction	<INSW>, NONE, 6Dh, , I186
		instruction	<INT>, INT, 0CCh
		instruction	<INTO>, NONE, 0CEh
		instruction	<IRET>, NONE, 0CFh
		word_entry	<JMP>
		form_or	SHORT_SYMBOL, 0EBh
		form_or	NEAR_SYMBOL, 0E9h
		form_or	FAR_SYMBOL, 0EAh
		form_or	NEAR_RM, 0FFh, 4
		form	FAR_MEM, 0FFh, 5
		instruction	<JO>, SHORT_SYMBOL, 70h
		instruction	<JNO>, SHORT_SYMBOL, 71h
		instruction	<JC>, SHORT_SYMBOL, 72h
		instruction	<JB>, SHORT_SYMBOL, 72h
		instruction	<JNAE>, SHORT_SYMBOL, 72h
		instruction	<JNC>, SHORT_SYMBOL, 73h
		instruction	<JAE>, SHORT_SYMBOL, 73h
		instruction	<JNB>, SHORT_SYMBOL, 73h
		instruction	<JE>, SHORT_SYMBOL, 74h
		instruction	<JZ>, SHORT_SYMBOL, 74h
		instruction	<JNE>, SHORT_SYMBOL, 75h
		instruction	<JNZ>, SHORT_SYMBOL, 75h
		instruction	<JBE>, SHORT_SYMBOL, 76h
		instruction	<JNA>, SHORT_SYMBOL, 76h
		instruction	<JA>, SHORT_SYMBOL, 77h
		instruction	<JNBE>, SHORT_SYMBOL, 77h
		instruction	<JS>, SHORT_SYMBOL, 78h
		instruction	<JNS>, SHORT_SYMBOL, 79h
		instruction	<JP>, SHORT_SYMBOL, 7Ah
		instruction	<JPE>, SHORT_SYMBOL, 7Ah
		instruction	<JNP>, SHORT_SYMBOL, 7Bh
		instruction	<JPO>, SHORT_SYMBOL, 7Bh
		instruction	<JL>, SHORT_SYMBOL, 7Ch
		instruction	<JNGE>, SHORT_SYMBOL, 7Ch
		instruction	<JGE>, SHORT_SYMBOL, 7Dh
		instruction	<JNL>, SHORT_SYMBOL, 7Dh
		instruction	<JLE>, SHORT_SYMBOL, 7Eh
		instruction	<JNG>, SHORT_SYMBOL, 7Eh
		instruction	<JG>, SHORT_SYMBOL, 7Fh
		instruction	<JNLE>, SHORT_SYMBOL, 7Fh
		instruction	<JCXZ>, SHORT_SYMBOL, 0E3h
		instruction	<LAHF>, NONE, 9Fh
		instruction	<LDS>, REG16_MEM32, 0C5h
		instruction	<LEA>, LEA, 8Dh
		instruction	<LEAVE>, NONE, 0C9h, , I186
		instruction	<LES>, REG16_MEM32, 0C4h
		instruction	<LODSB>, NONE, 0ACh
		instruction	<LODSW>, NONE, 0ADh
		instruction	<LOOP>, SHORT_SYMBOL, 0E2h
		instruction	<LOOPE>, SHORT_SYMBOL, 0E1h
		instruction	<LOOPZ>, SHORT_SYMBOL, 0E1h
		instruction	<LOOPNE>, SHORT_SYMBOL, 0E0h
		instruction	<LOOPNZ>, SHORT_SYMBOL, 0E0h
		word_entry	<MOV>
		form_or	ACC_MEM, 0A0h
		form_or	MEM_ACC, 0A2h
		form_or	REG_IMM, 0B0h
		form_or	RM_IMM, 0C6h, 0
		form_or	RM_REG, 88h
		form_or	RM16_SREG, 8Ch
		form	SREG_RM16, 8Eh
		instruction	<MOVSB>, NONE, 0A4h
		instruction	<MOVSW>, NONE, 0A5h
		instruction	<MUL>, RM, 0F6h, 4
		instruction	<NEG>, RM, 0F6h, 3
		instruction	<NOP>, NONE, 90h
		instruction	<NOT>, RM, 0F6h, 2
		word_entry	<OR>
		form_or	ACC_IMM, 0Ch
		form_or	RM_REG, 8
		form	RM_IMM, 80h, 1
		word_entry	<OUT>
		form_or	DX_ACC, 0EEh
		form	IMM8_ACC, 0E6h
		instruction	<OUTSB>, NONE, 6Eh, , I186
		instruction	<OUTSW>, NONE, 6Fh, , I186
		word_entry	<POP>
		form_or	REG16, 58h
		form_or	SREG_NOT_CS, 7
		form	RM16, 8Fh, 0
		instruction	<POPA>, NONE, 61h, , I186
		instruction	<POPF>, NONE, 9Dh
		word_entry	<PUSH>
		form_or	REG16, 50h
		form_or	SREG, 6
		form_or	RM16, 0FFh, 6
		form_or	IMM8, 6Ah, , I186
		form	IMM16, 68h, , I186
		instruction	<PUSHA>, NONE, 60h, , I186
		instruction	<PUSHF>, NONE, 9Ch
		word_entry	<RET>
		form_or	RET, 0C3h
		form	RET_N, 0C2h
		word_entry	<RETN>
		form_or	NONE, 0C3h
		form	RET_IMM, 0C2h
		word_entry	<RETF>
		form_or	NONE, 0CBh
		form	RET_IMM, 0CAh
		word_entry	<SUB>
		form_or	ACC_IMM, 2Ch
		form_or	RM_REG, 28h
		form	RM_IMM_SIGNED, 80h, 5
		word_entry	<SBB>
		form_or	ACC_IMM, 1Ch
		form_or	RM_REG, 18h
		form	RM_IMM_SIGNED, 80h, 3
		instruction	<RCL>, RM_COUNT, 0D0h, 2
		instruction	<RCR>, RM_COUNT, 0D0h, 3
		instruction	<ROL>, RM_COUNT, 0D0h, 0
		instruction	<ROR>, RM_COUNT, 0D0h, 1
		instruction	<SAL>, RM_COUNT, 0D0h, 4
		instruction	<SHL>, RM_COUNT, 0D0h, 4
		instruction	<SAR>, RM_COUNT, 0D0h, 7
		instruction	<SHR>, RM_COUNT, 0D0h, 5
		instruction	<SAHF>, NONE, 9Eh
		instruction	<SCASB>, NONE, 0AEh
		instruction	<SCASW>, NONE, 0AFh
		instruction	<STC>, NONE, 0F9h
		instruction	<STD>, NONE, 0FDh
		instruction	<STI>, NONE, 0FBh
		instruction	<STOSB>, NONE, 0AAh
		instruction	<STOSW>, NONE, 0ABh
		word_entry	<TEST>
		form_or	ACC_IMM, 0A8h
		form_or	RM_IMM, 0F6h, 0
		form	RM_REG_ALIKE, 84h
		instruction	<WAIT>, NONE, 9Bh
		word_entry	<XCHG>
		form_or	REG16_AX, 90h
		form_or	AX_REG16, 90h
		form	RM_REG_ALIKE, 86h
		instruction	<XLAT>, NONE, 0D7h
		word_entry	<XOR>
		form_or	ACC_IMM, 34h
		form_or	RM_REG, 30h
		form	RM_IMM, 80h, 6

; the 80286
		instruction	<ARPL>, RM16_REG16, 63h, , I186
		instruction	<LAR>, REG16_RM16, <0Fh, 2>, , I186
		instruction	<CLTS>, NONE, <0Fh, 6>, , I186
		instruction	<LGDT>, DESCRIPTOR, <0Fh, 1>, 2, I186
		instruction	<SGDT>, DESCRIPTOR, <0Fh, 1>, 0, I186
		instruction	<LIDT>, DESCRIPTOR, <0Fh, 1>, 3, I186
		instruction	<SIDT>, DESCRIPTOR, <0Fh, 1>, 1, I186
		instruction	<LLDT>, RM16, <0Fh, 0>, 2, I186
		instruction	<SLDT>, RM16, <0Fh, 0>, 0, I186
		instruction	<LMSW>, RM16, <0Fh, 1>, 6, I186
		instruction	<SMSW>, RM16, <0Fh, 1>, 4, I186
		instruction	<LSL>, REG16_RM16, <0Fh, 3>, , I186
		instruction	<LTR>, RM16, <0Fh, 0>, 3, I186
		instruction	<STR>, RM16, <0Fh, 0>, 1, I186
		instruction	<VERR>, RM16, <0Fh, 0>, 4, I186
		instruction	<VERW>, RM16, <0Fh, 0>, 5, I186

; the 8087
		word_entry	<FLD>
		form_or	FPU, <0D9h, 0C1h>
		form_or	FPU_STI, <0D9h, 0C0h>
		form_or	FPU_MEM32_64, 0D9h, 0
		form	FPU_MEM80, 0DBh, 5
		word_entry	<FILD>
		form_or	FPU_MEM16_32, 0DBh, 0
		form	FPU_MEM64, 0DFh, 5
		word_entry	<FST>
		form_or	FPU, <0DDh, 0D1h>
		form_or	FPU_STI, <0DDh, 0D0h>
		form	FPU_MEM32_64, 0D9h, 2
		word_entry	<FSTP>
		form_or	FPU, <0DDh, 0D9h>
		form_or	FPU_STI, <0DDh, 0D8h>
		form_or	FPU_MEM32_64, 0D9h, 3
		form	FPU_MEM80, 0DBh, 7
		instruction	<FIST>, FPU_MEM16_32, 0DBh, 2
		word_entry	<FISTP>
		form_or	FPU_MEM16_32, 0DBh, 3
		form	FPU_MEM64, 0DFh, 7
		word_entry	<FADD>
		form_or	FPU, <0DEh, 0C1h>
		form_or	FPU_ST_STI, <0D8h, 0C0h>
		form_or	FPU_STI_ST, <0DCh, 0C0h>
		form	FPU_MEM32_64, 0D8h, 0
		word_entry	<FADDP>
		form_or	FPU, <0DEh, 0C1h>
		form	FPU_STI_ST, <0DEh, 0C0h>
		instruction	<FIADD>, FPU_MEM16_32, 0DAh, 0
		word_entry	<FSUB>
		form_or	FPU, <0DEh, 0E9h>
		form_or	FPU_ST_STI, <0D8h, 0E0h>
		form_or	FPU_STI_ST, <0DCh, 0E8h>
		form	FPU_MEM32_64, 0D8h, 4
		word_entry	<FSUBP>
		form_or	FPU, <0DEh, 0E9h>
		form	FPU_STI_ST, <0DEh, 0E8h>
		word_entry	<FSUBR>
		form_or	FPU, <0DEh, 0E1h>
		form_or	FPU_ST_STI, <0D8h, 0E8h>
		form_or	FPU_STI_ST, <0DCh, 0E0h>
		form	FPU_MEM32_64, 0D8h, 5
		word_entry	<FSUBRP>
		form_or	FPU, <0DEh, 0E1h>
		form	FPU_STI_ST, <0DEh, 0E0h>
		instruction	<FISUB>, FPU_MEM16_32, 0DAh, 4
		instruction	<FISUBR>, FPU_MEM16_32, 0DAh, 5
		word_entry	<FMUL>
		form_or	FPU, <0DEh, 0C9h>
		form_or	FPU_ST_STI, <0D8h, 0C8h>
		form_or	FPU_STI_ST, <0DCh, 0C8h>
		form	FPU_MEM32_64, 0D8h, 1
		word_entry	<FMULP>
		form_or	FPU, <0DEh, 0C9h>
		form	FPU_STI_ST, <0DEh, 0C8h>
		instruction	<FIMUL>, FPU_MEM16_32, 0DAh, 1
		word_entry	<FDIV>
		form_or	FPU, <0DEh, 0F9h>
		form_or	FPU_ST_STI, <0D8h, 0F0h>
		form_or	FPU_STI_ST, <0DCh, 0F8h>
		form	FPU_MEM32_64, 0D8h, 6
		word_entry	<FDIVP>
		form_or	FPU, <0DEh, 0F9h>
		form	FPU_STI_ST, <0DEh, 0F8h>
		word_entry	<FDIVR>
		form_or	FPU, <0DEh, 0F1h>
		form_or	FPU_ST_STI, <0D8h, 0F8h>
		form_or	FPU_STI_ST, <0DCh, 0F0h>
		form	FPU_MEM32_64, 0D8h, 7
		word_entry	<FDIVRP>
		form_or	FPU, <0DEh, 0F1h>
		form	FPU_STI_ST, <0DEh, 0F0h>
		instruction	<FIDIV>, FPU_MEM16_32, 0DAh, 6
		instruction	<FIDIVR>, FPU_MEM16_32, 0DAh, 7
		word_entry	<FCOM>
		form_or	FPU, <0D8h, 0D1h>
		form_or	FPU_STI, <0D8h, 0D0h>
		form	FPU_MEM32_64, 0D8h, 2
		word_entry	<FCOMP>
		form_or	FPU, <0D8h, 0D9h>
		form_or	FPU_STI, <0D8h, 0D8h>
		form	FPU_MEM32_64, 0D8h, 3
		instruction	<FCOMPP>, FPU, <0DEh, 0D9h>
		instruction	<FICOM>, FPU_MEM16_32, 0DAh, 2
		instruction	<FICOMP>, FPU_MEM16_32, 0DAh, 3
		instruction	<F2XM1>, FPU, <0D9h, 0F0h>
		instruction	<FABS>, FPU, <0D9h, 0E1h>
		instruction	<FBLD>, FPU_MEM80, 0DFh, 4
		instruction	<FBSTP>, FPU_MEM80, 0DFh, 6
		instruction	<FCHS>, FPU, <0D9h, 0E0h>
		instruction	<FDECSTP>, FPU, <0D9h, 0F6h>
		instruction	<FFREE>, FPU_STI, <0DDh, 0C0h>
		instruction	<FINCSTP>, FPU, <0D9h, 0F7h>
		instruction	<FLD1>, FPU, <0D9h, 0E8h>
		instruction	<FLDCW>, FPU_MEM16, 0D9h, 5
		instruction	<FLDENV>, FPU_MEM_ENV, 0D9h, 4
		instruction	<FLDL2E>, FPU, <0D9h, 0EAh>
		instruction	<FLDL2T>, FPU, <0D9h, 0E9h>
		instruction	<FLDLG2>, FPU, <0D9h, 0ECh>
		instruction	<FLDLN2>, FPU, <0D9h, 0EDh>, , I186	; a mistake: every 8087 has it, but without -1 it is an error
		instruction	<FLDPI>, FPU, <0D9h, 0EBh>
		instruction	<FLDZ>, FPU, <0D9h, 0EEh>
		instruction	<FNOP>, FPU, <0D9h, 0D0h>
		instruction	<FPATAN>, FPU, <0D9h, 0F3h>
		instruction	<FPREM>, FPU, <0D9h, 0F8h>
		instruction	<FPTAN>, FPU, <0D9h, 0F2h>
		instruction	<FRNDINT>, FPU, <0D9h, 0FCh>
		instruction	<FRSTOR>, FPU_MEM_STATE, 0DDh, 4
		instruction	<FSCALE>, FPU, <0D9h, 0FDh>
		instruction	<FSETPM>, FPU, <0DBh, 0E4h>, , I186
		instruction	<FSQRT>, FPU, <0D9h, 0FAh>
		instruction	<FTST>, FPU, <0D9h, 0E4h>
		instruction	<FWAIT>, FPU, 9Bh
		instruction	<FXAM>, FPU, <0D9h, 0E5h>
		word_entry	<FXCH>
		form_or	FPU, <0D9h, 0C9h>
		form	FPU_STI, <0D9h, 0C8h>
		instruction	<FXTRACT>, FPU, <0D9h, 0F4h>
		instruction	<FYL2X>, FPU, <0D9h, 0F1h>
		instruction	<FYL2XP1>, FPU, <0D9h, 0F9h>
		instruction	<FCLEX>, FPU, <WITH_FWAIT, 0DBh, 0E2h>
		instruction	<FNCLEX>, FPU, <NO_FWAIT, 0DBh, 0E2h>
		instruction	<FDISI>, FPU, <WITH_FWAIT, 0DBh, 0E1h>
		instruction	<FNDISI>, FPU, <NO_FWAIT, 0DBh, 0E1h>
		instruction	<FENI>, FPU, <WITH_FWAIT, 0DBh, 0E0h>
		instruction	<FNENI>, FPU, <NO_FWAIT, 0DBh, 0E0h>
		instruction	<FINIT>, FPU, <WITH_FWAIT, 0DBh, 0E3h>
		instruction	<FNINIT>, FPU, <NO_FWAIT, 0DBh, 0E3h>
		instruction	<FSAVE>, FPU_MEM_STATE, <WITH_FWAIT, 0DDh>, 6
		instruction	<FNSAVE>, FPU_MEM_STATE, <NO_FWAIT, 0DDh>, 6
		instruction	<FSTCW>, FPU_MEM16, <WITH_FWAIT, 0D9h>, 7
		instruction	<FNSTCW>, FPU_MEM16, <NO_FWAIT, 0D9h>, 7
		instruction	<FSTENV>, FPU_MEM_ENV, <WITH_FWAIT, 0D9h>, 6
		instruction	<FNSTENV>, FPU_MEM_ENV, <NO_FWAIT, 0D9h>, 6
		word_entry	<FSTSW>
		form_or	FPU_MEM16, <WITH_FWAIT, 0DDh>, 7
		form	FPU_AX, <WITH_FWAIT, 0DFh, 0E0h>, , I186
		word_entry	<FNSTSW>
		form_or	FPU_MEM16, <NO_FWAIT, 0DDh>, 7
		form	FPU_AX, <NO_FWAIT, 0DFh, 0E0h>, , I186

		end_hash_table

CODE8		ends
		end
