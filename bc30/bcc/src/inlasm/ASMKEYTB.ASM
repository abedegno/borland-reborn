; in BCC: 19 at 1E6A
; in the IDE: 146 at 22B4
; opts: /ml /m2
; ASMKEYTB.ASM: the words that can stand in an operand, for the built-in assembler (INLINASM.ASM): operators, sizes and registers.
; Behind each word are its token and, for a size or a register, a word of more.

CODE8		segment word public 'LATE_CODE'
		assume	cs:CODE8, ds:nothing, ss:nothing
		include	ASMDEFS.INC
		include	HASH.INC

keyword		macro	word, token, value
		word_entry	<word>
		db	token
	ifnb <value>
		dw	value
	endif
		endm
register	macro	word, kind, number
		keyword	<word>, T_REGISTER, <kind + number*100h>
		endm

		public	KEYWORD_TABLE

; DI: the address of the table
KEYWORD_TABLE	proc	near
		mov	di, offset keywords
		ret
KEYWORD_TABLE	endp

		hash_table	keywords, 8

; operators: the word is its token
		keyword	<OFFSET>, T_OFFSET
		keyword	<SEG>, T_SEG
		keyword	<TYPE>, T_TYPE
		keyword	<PTR>, T_PTR
		keyword	<NOT>, T_NOT
		keyword	<OR>, T_OR
		keyword	<XOR>, T_XOR
		keyword	<AND>, T_AND
		keyword	<MOD>, T_MOD
		keyword	<SHR>, T_SHR
		keyword	<SHL>, T_SHL
		keyword	<HIGH>, T_HIGH
		keyword	<LOW>, T_LOW

; sizes
		keyword	<BYTE>, T_SIZE, 1
		keyword	<WORD>, T_SIZE, 2
		keyword	<DWORD>, T_SIZE, 4
		keyword	<QWORD>, T_SIZE, 8
		keyword	<TBYTE>, T_SIZE, 10
		keyword	<NEAR>, T_SIZE, SIZE_NEAR
		keyword	<FAR>, T_SIZE, SIZE_FAR

; registers: the kind and the number
		register	<AX>, KIND_WORD, 0
		register	<CX>, KIND_WORD, 1
		register	<DX>, KIND_WORD, 2
		register	<BX>, KIND_WORD, 3
		register	<SP>, KIND_WORD, 4
		register	<BP>, KIND_WORD, 5
		register	<SI>, KIND_WORD, 6
		register	<DI>, KIND_WORD, 7
		register	<AL>, KIND_BYTE, 0
		register	<CL>, KIND_BYTE, 1
		register	<DL>, KIND_BYTE, 2
		register	<BL>, KIND_BYTE, 3
		register	<AH>, KIND_BYTE, 4
		register	<CH>, KIND_BYTE, 5
		register	<DH>, KIND_BYTE, 6
		register	<BH>, KIND_BYTE, 7
		register	<ES>, KIND_SEGMENT, 0
		register	<CS>, KIND_SEGMENT, 1
		register	<SS>, KIND_SEGMENT, 2
		register	<DS>, KIND_SEGMENT, 3
		register	<ST>, KIND_8087, 0

		end_hash_table

CODE8		ends
		end
