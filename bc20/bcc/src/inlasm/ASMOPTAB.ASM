; /* target: CODE_8_R8OPTAB */
; /* opts: /ml */
;
; The mnemonics and directives of BCC's built-in assembler (INLINASM.ASM), as a hash
; table, and the routine that gives its address.

DGROUP		group	_DATA,_BSS
_DATA		segment word public 'DATA'
_DATA		ends
_BSS		segment word public 'BSS'
_BSS		ends

CODE8		segment word public 'CODE'
		assume	cs:CODE8,ds:DGROUP

		public	ASM_OPCODE_TABLE_ADDRESS

ASM_OPCODE_TABLE_ADDRESS	proc	near
		mov	di,offset ASM_MNEMONIC_HASH_TABLE
		ret
ASM_OPCODE_TABLE_ADDRESS	endp

; Instruction mnemonics and directives: a hash mask, 16 bucket heads, then the entries.
; Each entry: the next entry in its bucket (0 ends the chain), the name
; as a length byte and its characters, then the payload.
		public	ASM_MNEMONIC_HASH_TABLE
ASM_MNEMONIC_HASH_TABLE	label	word
		dw	001Eh			; hash mask
		dw	op_FSTENV
		dw	op_FCOM
		dw	op_FSTSW
		dw	op_FLDL2E
		dw	op_FPTAN
		dw	op_FINIT
		dw	op_FWAIT
		dw	op_FNDISI
		dw	op_FXAM
		dw	op_FSETPM
		dw	op_FDISI
		dw	op_FNENI
		dw	op_FLDZ
		dw	op_FNSTENV
		dw	op_FENI
		dw	op_FNSTSW
op_DB:	dw	0
		db	2,'DB'
		db	0EAh,001h
op_DW:	dw	0
		db	2,'DW'
		db	0EAh,002h
op_DD:	dw	0
		db	2,'DD'
		db	0EAh,004h
op_LOCK:	dw	0
		db	4,'LOCK'
		db	0AEh,000h,0F0h
op_REP:	dw	op_DB
		db	3,'REP'
		db	0AEh,000h,0F3h
op_REPE:	dw	0
		db	4,'REPE'
		db	0AEh,000h,0F3h
op_REPZ:	dw	0
		db	4,'REPZ'
		db	0AEh,000h,0F3h
op_REPNE:	dw	op_LOCK
		db	5,'REPNE'
		db	0AEh,000h,0F2h
op_REPNZ:	dw	0
		db	5,'REPNZ'
		db	0AEh,000h,0F2h
op_SEGES:	dw	0
		db	5,'SEGES'
		db	0AEh,000h,026h
op_SEGCS:	dw	0
		db	5,'SEGCS'
		db	0AEh,000h,02Eh
op_SEGSS:	dw	op_SEGCS
		db	5,'SEGSS'
		db	0AEh,000h,036h
op_SEGDS:	dw	0
		db	5,'SEGDS'
		db	0AEh,000h,03Eh
op_ADC:	dw	op_REPNE
		db	3,'ADC'
		db	098h,080h,014h,0C2h,080h,010h,048h,090h,080h
op_ADD:	dw	op_DD
		db	3,'ADD'
		db	098h,080h,004h,0C2h,080h,000h,048h,080h,080h
op_AND:	dw	op_SEGSS
		db	3,'AND'
		db	098h,080h,024h,0C2h,080h,020h,04Ah,0A0h,080h
op_AAA:	dw	op_AND
		db	3,'AAA'
		db	000h,000h,037h
op_AAS:	dw	op_SEGES
		db	3,'AAS'
		db	000h,000h,03Fh
op_AAD:	dw	0
		db	3,'AAD'
		db	080h,001h,0D5h,00Ah,004h,040h,0D5h
op_AAM:	dw	0
		db	3,'AAM'
		db	080h,001h,0D4h,00Ah,004h,040h,0D4h
op_BOUND:	dw	op_AAD
		db	5,'BOUND'
		db	04Eh,084h,062h
op_CALL:	dw	op_REPE
		db	4,'CALL'
		db	0A4h,040h,0E8h,09Eh,040h,09Ah,09Ch,050h,0FFh,020h,058h,0FFh
op_CMP:	dw	op_REPZ
		db	3,'CMP'
		db	098h,080h,03Ch,0C2h,080h,038h,048h,0B8h,080h
op_CBW:	dw	op_DW
		db	3,'CBW'
		db	000h,000h,098h
op_CWD:	dw	0
		db	3,'CWD'
		db	000h,000h,099h
op_CLC:	dw	0
		db	3,'CLC'
		db	000h,000h,0F8h
op_CLD:	dw	op_AAA
		db	3,'CLD'
		db	000h,000h,0FCh
op_CLI:	dw	op_ADC
		db	3,'CLI'
		db	000h,000h,0FAh
op_CMC:	dw	op_CLD
		db	3,'CMC'
		db	000h,000h,0F5h
op_CMPSB:	dw	op_CMC
		db	5,'CMPSB'
		db	000h,000h,0A6h
op_CMPSW:	dw	op_CLI
		db	5,'CMPSW'
		db	000h,000h,0A7h
op_DAA:	dw	op_BOUND
		db	3,'DAA'
		db	000h,000h,027h
op_DAS:	dw	op_CMPSW
		db	3,'DAS'
		db	000h,000h,02Fh
op_DEC:	dw	op_CBW
		db	3,'DEC'
		db	0B4h,040h,048h,04Ch,048h,0FEh
op_DIV:	dw	op_CMPSB
		db	3,'DIV'
		db	04Ch,070h,0F6h
op_ENTER:	dw	op_DEC
		db	5,'ENTER'
		db	016h,084h,0C8h
op_HLT:	dw	op_DAS
		db	3,'HLT'
		db	000h,000h,0F4h
op_IDIV:	dw	op_CALL
		db	4,'IDIV'
		db	04Ch,078h,0F6h
op_IMUL:	dw	op_DAA
		db	4,'IMUL'
		db	0CCh,068h,0F6h,03Ch,0C4h,069h
op_IN:	dw	op_HLT
		db	2,'IN'
		db	08Ch,080h,0ECh,00Eh,080h,0E4h
op_INC:	dw	0
		db	3,'INC'
		db	0B4h,040h,040h,04Ch,040h,0FEh
op_INSB:	dw	op_IDIV
		db	4,'INSB'
		db	000h,004h,06Ch
op_INSW:	dw	op_CMP
		db	4,'INSW'
		db	000h,004h,06Dh
op_INT:	dw	op_INSB
		db	3,'INT'
		db	014h,040h,0CCh
op_INTO:	dw	op_ADD
		db	4,'INTO'
		db	000h,000h,0CEh
op_IRET:	dw	op_DIV
		db	4,'IRET'
		db	000h,000h,0CFh
op_JMP:	dw	op_REP
		db	3,'JMP'
		db	0A2h,040h,0EBh,0A4h,040h,0E9h,09Eh,040h,0EAh,09Ch,060h,0FFh,020h,068h,0FFh
op_JO:	dw	op_INC
		db	2,'JO'
		db	022h,040h,070h
op_JNO:	dw	op_JMP
		db	3,'JNO'
		db	022h,040h,071h
op_JC:	dw	op_CWD
		db	2,'JC'
		db	022h,040h,072h
op_JB:	dw	op_REPNZ
		db	2,'JB'
		db	022h,040h,072h
op_JNAE:	dw	op_JB
		db	4,'JNAE'
		db	022h,040h,072h
op_JNC:	dw	op_INT
		db	3,'JNC'
		db	022h,040h,073h
op_JAE:	dw	op_INSW
		db	3,'JAE'
		db	022h,040h,073h
op_JNB:	dw	op_JO
		db	3,'JNB'
		db	022h,040h,073h
op_JE:	dw	op_JAE
		db	2,'JE'
		db	022h,040h,074h
op_JZ:	dw	op_AAS
		db	2,'JZ'
		db	022h,040h,074h
op_JNE:	dw	op_JNAE
		db	3,'JNE'
		db	022h,040h,075h
op_JNZ:	dw	op_CLC
		db	3,'JNZ'
		db	022h,040h,075h
op_JBE:	dw	0
		db	3,'JBE'
		db	022h,040h,076h
op_JNA:	dw	op_INTO
		db	3,'JNA'
		db	022h,040h,076h
op_JA:	dw	op_ENTER
		db	2,'JA'
		db	022h,040h,077h
op_JNBE:	dw	op_JC
		db	4,'JNBE'
		db	022h,040h,077h
op_JS:	dw	op_JNBE
		db	2,'JS'
		db	022h,040h,078h
op_JNS:	dw	op_JNC
		db	3,'JNS'
		db	022h,040h,079h
op_JP:	dw	op_JNS
		db	2,'JP'
		db	022h,040h,07Ah
op_JPE:	dw	op_AAM
		db	3,'JPE'
		db	022h,040h,07Ah
op_JNP:	dw	op_IN
		db	3,'JNP'
		db	022h,040h,07Bh
op_JPO:	dw	op_JNA
		db	3,'JPO'
		db	022h,040h,07Bh
op_JL:	dw	op_JNO
		db	2,'JL'
		db	022h,040h,07Ch
op_JNGE:	dw	op_IRET
		db	4,'JNGE'
		db	022h,040h,07Ch
op_JGE:	dw	op_IMUL
		db	3,'JGE'
		db	022h,040h,07Dh
op_JNL:	dw	op_SEGDS
		db	3,'JNL'
		db	022h,040h,07Dh
op_JLE:	dw	op_JP
		db	3,'JLE'
		db	022h,040h,07Eh
op_JNG:	dw	op_JPE
		db	3,'JNG'
		db	022h,040h,07Eh
op_JG:	dw	op_JNZ
		db	2,'JG'
		db	022h,040h,07Fh
op_JNLE:	dw	op_JNP
		db	4,'JNLE'
		db	022h,040h,07Fh
op_JCXZ:	dw	op_JS
		db	4,'JCXZ'
		db	022h,040h,0E3h
op_LAHF:	dw	op_JNB
		db	4,'LAHF'
		db	000h,000h,09Fh
op_LDS:	dw	op_JNGE
		db	3,'LDS'
		db	04Eh,080h,0C5h
op_LEA:	dw	op_JG
		db	3,'LEA'
		db	006h,080h,08Dh
op_LEAVE:	dw	op_JLE
		db	5,'LEAVE'
		db	000h,004h,0C9h
op_LES:	dw	op_JNL
		db	3,'LES'
		db	04Eh,080h,0C4h
op_LODSB:	dw	op_LEA
		db	5,'LODSB'
		db	000h,000h,0ACh
op_LODSW:	dw	op_JL
		db	5,'LODSW'
		db	000h,000h,0ADh
op_LOOP:	dw	op_JPO
		db	4,'LOOP'
		db	022h,040h,0E2h
op_LOOPE:	dw	op_JNE
		db	5,'LOOPE'
		db	022h,040h,0E1h
op_LOOPZ:	dw	op_LODSB
		db	5,'LOOPZ'
		db	022h,040h,0E1h
op_LOOPNE:	dw	op_LAHF
		db	6,'LOOPNE'
		db	022h,040h,0E0h
op_LOOPNZ:	dw	op_JNG
		db	6,'LOOPNZ'
		db	022h,040h,0E0h
op_MOV:	dw	op_LOOPZ
		db	3,'MOV'
		db	0A8h,080h,0A0h,0A6h,080h,0A2h,09Ah,080h,0B0h,0CAh,080h,0C6h,0C2h,080h,088h,0C0h,080h,08Ch,03Eh,080h,08Eh
op_MOVSB:	dw	op_JZ
		db	5,'MOVSB'
		db	000h,000h,0A4h
op_MOVSW:	dw	op_LOOPNE
		db	5,'MOVSW'
		db	000h,000h,0A5h
op_MUL:	dw	op_JCXZ
		db	3,'MUL'
		db	04Ch,060h,0F6h
op_NEG:	dw	op_MOVSW
		db	3,'NEG'
		db	04Ch,058h,0F6h
op_NOP:	dw	op_LOOPE
		db	3,'NOP'
		db	000h,000h,090h
op_NOT:	dw	op_JBE
		db	3,'NOT'
		db	04Ch,050h,0F6h
op_OR:	dw	op_MOV
		db	2,'OR'
		db	098h,080h,00Ch,0C2h,080h,008h,04Ah,088h,080h
op_OUT:	dw	op_JNLE
		db	3,'OUT'
		db	088h,080h,0EEh,00Ah,080h,0E6h
op_OUTSB:	dw	op_LEAVE
		db	5,'OUTSB'
		db	000h,004h,06Eh
op_OUTSW:	dw	op_JE
		db	5,'OUTSW'
		db	000h,004h,06Fh
op_POP:	dw	op_LOOPNZ
		db	3,'POP'
		db	0B4h,040h,058h,0B2h,040h,007h,046h,040h,08Fh
op_POPA:	dw	op_POP
		db	4,'POPA'
		db	000h,004h,061h
op_POPF:	dw	op_LES
		db	4,'POPF'
		db	000h,000h,09Dh
op_PUSH:	dw	op_POPA
		db	4,'PUSH'
		db	0B4h,040h,050h,0B0h,040h,006h,0C6h,070h,0FFh,084h,044h,06Ah,002h,044h,068h
op_PUSHA:	dw	op_PUSH
		db	5,'PUSHA'
		db	000h,004h,060h
op_PUSHF:	dw	op_POPF
		db	5,'PUSHF'
		db	000h,000h,09Ch
op_RET:	dw	op_OUTSB
		db	3,'RET'
		db	0AAh,000h,0C3h,02Ah,040h,0C2h
op_RETN:	dw	op_OUT
		db	4,'RETN'
		db	080h,000h,0C3h,02Ch,040h,0C2h
op_RETF:	dw	op_OUTSW
		db	4,'RETF'
		db	080h,000h,0CBh,02Ch,040h,0CAh
op_SUB:	dw	op_NEG
		db	3,'SUB'
		db	098h,080h,02Ch,0C2h,080h,028h,048h,0A8h,080h
op_SBB:	dw	op_LODSW
		db	3,'SBB'
		db	098h,080h,01Ch,0C2h,080h,018h,048h,098h,080h
op_RCL:	dw	op_NOT
		db	3,'RCL'
		db	050h,090h,0D0h
op_RCR:	dw	op_SBB
		db	3,'RCR'
		db	050h,098h,0D0h
op_ROL:	dw	op_NOP
		db	3,'ROL'
		db	050h,080h,0D0h
op_ROR:	dw	op_LDS
		db	3,'ROR'
		db	050h,088h,0D0h
op_SAL:	dw	op_RETF
		db	3,'SAL'
		db	050h,0A0h,0D0h
op_SHL:	dw	op_RCR
		db	3,'SHL'
		db	050h,0A0h,0D0h
op_SAR:	dw	op_JGE
		db	3,'SAR'
		db	050h,0B8h,0D0h
op_SHR:	dw	op_ROL
		db	3,'SHR'
		db	050h,0A8h,0D0h
op_SAHF:	dw	op_RCL
		db	4,'SAHF'
		db	000h,000h,09Eh
op_SCASB:	dw	op_SUB
		db	5,'SCASB'
		db	000h,000h,0AEh
op_SCASW:	dw	op_PUSHA
		db	5,'SCASW'
		db	000h,000h,0AFh
op_STC:	dw	op_SCASB
		db	3,'STC'
		db	000h,000h,0F9h
op_STD:	dw	op_RET
		db	3,'STD'
		db	000h,000h,0FDh
op_STI:	dw	op_SAL
		db	3,'STI'
		db	000h,000h,0FBh
op_STOSB:	dw	op_LOOP
		db	5,'STOSB'
		db	000h,000h,0AAh
op_STOSW:	dw	op_MUL
		db	5,'STOSW'
		db	000h,000h,0ABh
op_TEST:	dw	op_SCASW
		db	4,'TEST'
		db	098h,080h,0A8h,0CAh,080h,0F6h,044h,080h,084h
op_WAIT:	dw	op_PUSHF
		db	4,'WAIT'
		db	000h,000h,09Bh
op_XCHG:	dw	op_STOSB
		db	4,'XCHG'
		db	090h,080h,090h,092h,080h,090h,044h,080h,086h
op_XLAT:	dw	op_RETN
		db	4,'XLAT'
		db	000h,000h,0D7h
op_XOR:	dw	op_XCHG
		db	3,'XOR'
		db	098h,080h,034h,0C2h,080h,030h,04Ah,0B0h,080h
op_ARPL:	dw	op_STOSW
		db	4,'ARPL'
		db	03Ah,084h,063h
op_LAR:	dw	op_TEST
		db	3,'LAR'
		db	038h,085h,00Fh,002h
op_CLTS:	dw	op_MOVSB
		db	4,'CLTS'
		db	000h,005h,00Fh,006h
op_LGDT:	dw	op_STC
		db	4,'LGDT'
		db	036h,055h,00Fh,001h
op_SGDT:	dw	op_SAHF
		db	4,'SGDT'
		db	036h,045h,00Fh,001h
op_LIDT:	dw	op_JA
		db	4,'LIDT'
		db	036h,05Dh,00Fh,001h
op_SIDT:	dw	op_ROR
		db	4,'SIDT'
		db	036h,04Dh,00Fh,001h
op_LLDT:	dw	op_LAR
		db	4,'LLDT'
		db	046h,055h,00Fh,000h
op_SLDT:	dw	op_SAR
		db	4,'SLDT'
		db	046h,045h,00Fh,000h
op_LMSW:	dw	op_OR
		db	4,'LMSW'
		db	046h,075h,00Fh,001h
op_SMSW:	dw	op_XOR
		db	4,'SMSW'
		db	046h,065h,00Fh,001h
op_LSL:	dw	op_STD
		db	3,'LSL'
		db	038h,085h,00Fh,003h
op_LTR:	dw	op_LMSW
		db	3,'LTR'
		db	046h,05Dh,00Fh,000h
op_STR:	dw	op_SMSW
		db	3,'STR'
		db	046h,04Dh,00Fh,000h
op_VERR:	dw	op_ARPL
		db	4,'VERR'
		db	046h,065h,00Fh,000h
op_VERW:	dw	op_SIDT
		db	4,'VERW'
		db	046h,06Dh,00Fh,000h
op_FLD:	dw	op_SLDT
		db	3,'FLD'
		db	0D2h,001h,0D9h,0C1h,0D6h,041h,0D9h,0C0h,0DCh,040h,0D9h,05Eh,068h,0DBh
op_FILD:	dw	op_VERR
		db	4,'FILD'
		db	0E2h,040h,0DBh,064h,068h,0DFh
op_FST:	dw	op_SHR
		db	3,'FST'
		db	0D2h,001h,0DDh,0D1h,0D6h,041h,0DDh,0D0h,05Ch,050h,0D9h
op_FSTP:	dw	op_LIDT
		db	4,'FSTP'
		db	0D2h,001h,0DDh,0D9h,0D6h,041h,0DDh,0D8h,0DCh,058h,0D9h,05Eh,078h,0DBh
op_FIST:	dw	op_CLTS
		db	4,'FIST'
		db	062h,050h,0DBh
op_FISTP:	dw	op_WAIT
		db	5,'FISTP'
		db	0E2h,058h,0DBh,064h,078h,0DFh
op_FADD:	dw	op_FILD
		db	4,'FADD'
		db	0D2h,001h,0DEh,0C1h,0DAh,081h,0D8h,0C0h,0D8h,081h,0DCh,0C0h,05Ch,040h,0D8h
op_FADDP:	dw	op_FST
		db	5,'FADDP'
		db	0D2h,001h,0DEh,0C1h,058h,081h,0DEh,0C0h
op_FIADD:	dw	op_FLD
		db	5,'FIADD'
		db	062h,040h,0DAh
op_FSUB:	dw	op_LLDT
		db	4,'FSUB'
		db	0D2h,001h,0DEh,0E9h,0DAh,081h,0D8h,0E0h,0D8h,081h,0DCh,0E8h,05Ch,060h,0D8h
op_FSUBP:	dw	op_FADD
		db	5,'FSUBP'
		db	0D2h,001h,0DEh,0E9h,058h,081h,0DEh,0E8h
op_FSUBR:	dw	op_STI
		db	5,'FSUBR'
		db	0D2h,001h,0DEh,0E1h,0DAh,081h,0D8h,0E8h,0D8h,081h,0DCh,0E0h,05Ch,068h,0D8h
op_FSUBRP:	dw	op_FSUB
		db	6,'FSUBRP'
		db	0D2h,001h,0DEh,0E1h,058h,081h,0DEh,0E0h
op_FISUB:	dw	op_SHL
		db	5,'FISUB'
		db	062h,060h,0DAh
op_FISUBR:	dw	op_XLAT
		db	6,'FISUBR'
		db	062h,068h,0DAh
op_FMUL:	dw	op_VERW
		db	4,'FMUL'
		db	0D2h,001h,0DEh,0C9h,0DAh,081h,0D8h,0C8h,0D8h,081h,0DCh,0C8h,05Ch,048h,0D8h
op_FMULP:	dw	op_LTR
		db	5,'FMULP'
		db	0D2h,001h,0DEh,0C9h,058h,081h,0DEh,0C8h
op_FIMUL:	dw	op_LSL
		db	5,'FIMUL'
		db	062h,048h,0DAh
op_FDIV:	dw	op_FISUBR
		db	4,'FDIV'
		db	0D2h,001h,0DEh,0F9h,0DAh,081h,0D8h,0F0h,0D8h,081h,0DCh,0F8h,05Ch,070h,0D8h
op_FDIVP:	dw	op_FISUB
		db	5,'FDIVP'
		db	0D2h,001h,0DEh,0F9h,058h,081h,0DEh,0F8h
op_FDIVR:	dw	op_STR
		db	5,'FDIVR'
		db	0D2h,001h,0DEh,0F1h,0DAh,081h,0D8h,0F8h,0D8h,081h,0DCh,0F0h,05Ch,078h,0D8h
op_FDIVRP:	dw	op_FDIV
		db	6,'FDIVRP'
		db	0D2h,001h,0DEh,0F1h,058h,081h,0DEh,0F0h
op_FIDIV:	dw	op_FSUBR
		db	5,'FIDIV'
		db	062h,070h,0DAh
op_FIDIVR:	dw	op_SGDT
		db	6,'FIDIVR'
		db	062h,078h,0DAh
op_FCOM:	dw	op_FISTP
		db	4,'FCOM'
		db	0D2h,001h,0D8h,0D1h,0D6h,041h,0D8h,0D0h,05Ch,050h,0D8h
op_FCOMP:	dw	op_FMUL
		db	5,'FCOMP'
		db	0D2h,001h,0D8h,0D9h,0D6h,041h,0D8h,0D8h,05Ch,058h,0D8h
op_FCOMPP:	dw	op_FMULP
		db	6,'FCOMPP'
		db	052h,001h,0DEh,0D9h
op_FICOM:	dw	op_FSTP
		db	5,'FICOM'
		db	062h,050h,0DAh
op_FICOMP:	dw	op_FIMUL
		db	6,'FICOMP'
		db	062h,058h,0DAh
op_F2XM1:	dw	op_FICOM
		db	5,'F2XM1'
		db	052h,001h,0D9h,0F0h
op_FABS:	dw	op_FICOMP
		db	4,'FABS'
		db	052h,001h,0D9h,0E1h
op_FBLD:	dw	op_FDIVP
		db	4,'FBLD'
		db	05Eh,060h,0DFh
op_FBSTP:	dw	op_FADDP
		db	5,'FBSTP'
		db	05Eh,070h,0DFh
op_FCHS:	dw	op_FCOMP
		db	4,'FCHS'
		db	052h,001h,0D9h,0E0h
op_FDECSTP:	dw	op_FIST
		db	7,'FDECSTP'
		db	052h,001h,0D9h,0F6h
op_FFREE:	dw	op_FIADD
		db	5,'FFREE'
		db	056h,041h,0DDh,0C0h
op_FINCSTP:	dw	op_FCHS
		db	7,'FINCSTP'
		db	052h,001h,0D9h,0F7h
op_FLD1:	dw	op_FFREE
		db	4,'FLD1'
		db	052h,001h,0D9h,0E8h
op_FLDCW:	dw	op_FSUBP
		db	5,'FLDCW'
		db	060h,068h,0D9h
op_FLDENV:	dw	op_F2XM1
		db	6,'FLDENV'
		db	066h,060h,0D9h
op_FLDL2E:	dw	op_FLD1
		db	6,'FLDL2E'
		db	052h,001h,0D9h,0EAh
op_FLDL2T:	dw	op_FDECSTP
		db	6,'FLDL2T'
		db	052h,001h,0D9h,0E9h
op_FLDLG2:	dw	op_FDIVRP
		db	6,'FLDLG2'
		db	052h,001h,0D9h,0ECh
op_FLDLN2:	dw	op_FSUBRP
		db	6,'FLDLN2'
		db	052h,005h,0D9h,0EDh
op_FLDPI:	dw	op_FBSTP
		db	5,'FLDPI'
		db	052h,001h,0D9h,0EBh
op_FLDZ:	dw	op_FLDLN2
		db	4,'FLDZ'
		db	052h,001h,0D9h,0EEh
op_FNOP:	dw	op_FCOMPP
		db	4,'FNOP'
		db	052h,001h,0D9h,0D0h
op_FPATAN:	dw	op_FBLD
		db	6,'FPATAN'
		db	052h,001h,0D9h,0F3h
op_FPREM:	dw	op_FLDLG2
		db	5,'FPREM'
		db	052h,001h,0D9h,0F8h
op_FPTAN:	dw	op_FPATAN
		db	5,'FPTAN'
		db	052h,001h,0D9h,0F2h
op_FRNDINT:	dw	op_FIDIVR
		db	7,'FRNDINT'
		db	052h,001h,0D9h,0FCh
op_FRSTOR:	dw	op_FLDPI
		db	6,'FRSTOR'
		db	068h,060h,0DDh
op_FSCALE:	dw	op_FABS
		db	6,'FSCALE'
		db	052h,001h,0D9h,0FDh
op_FSETPM:	dw	op_FLDENV
		db	6,'FSETPM'
		db	052h,005h,0DBh,0E4h
op_FSQRT:	dw	op_FLDCW
		db	5,'FSQRT'
		db	052h,001h,0D9h,0FAh
op_FTST:	dw	op_FIDIV
		db	4,'FTST'
		db	052h,001h,0D9h,0E4h
op_FWAIT:	dw	op_FDIVR
		db	5,'FWAIT'
		db	052h,000h,09Bh
op_FXAM:	dw	op_FSCALE
		db	4,'FXAM'
		db	052h,001h,0D9h,0E5h
op_FXCH:	dw	op_FPREM
		db	4,'FXCH'
		db	0D2h,001h,0D9h,0C9h,056h,041h,0D9h,0C8h
op_FXTRACT:	dw	op_FXCH
		db	7,'FXTRACT'
		db	052h,001h,0D9h,0F4h
op_FYL2X:	dw	op_FINCSTP
		db	5,'FYL2X'
		db	052h,001h,0D9h,0F1h
op_FYL2XP1:	dw	op_FNOP
		db	7,'FYL2XP1'
		db	052h,001h,0D9h,0F9h
op_FCLEX:	dw	op_FTST
		db	5,'FCLEX'
		db	052h,002h,001h,0DBh,0E2h
op_FNCLEX:	dw	op_FRSTOR
		db	6,'FNCLEX'
		db	052h,002h,000h,0DBh,0E2h
op_FDISI:	dw	op_FNCLEX
		db	5,'FDISI'
		db	052h,002h,001h,0DBh,0E1h
op_FNDISI:	dw	op_LGDT
		db	6,'FNDISI'
		db	052h,002h,000h,0DBh,0E1h
op_FENI:	dw	op_FRNDINT
		db	4,'FENI'
		db	052h,002h,001h,0DBh,0E0h
op_FNENI:	dw	op_FSQRT
		db	5,'FNENI'
		db	052h,002h,000h,0DBh,0E0h
op_FINIT:	dw	op_FXTRACT
		db	5,'FINIT'
		db	052h,002h,001h,0DBh,0E3h
op_FNINIT:	dw	op_FLDL2T
		db	6,'FNINIT'
		db	052h,002h,000h,0DBh,0E3h
op_FSAVE:	dw	op_FYL2X
		db	5,'FSAVE'
		db	068h,071h,001h,0DDh
op_FNSAVE:	dw	op_FCLEX
		db	6,'FNSAVE'
		db	068h,071h,000h,0DDh
op_FSTCW:	dw	op_FNINIT
		db	5,'FSTCW'
		db	060h,079h,001h,0D9h
op_FNSTCW:	dw	op_FYL2XP1
		db	6,'FNSTCW'
		db	060h,079h,000h,0D9h
op_FSTENV:	dw	op_FSAVE
		db	6,'FSTENV'
		db	066h,071h,001h,0D9h
op_FNSTENV:	dw	op_FNSAVE
		db	7,'FNSTENV'
		db	066h,071h,000h,0D9h
op_FSTSW:	dw	op_FSTCW
		db	5,'FSTSW'
		db	0E0h,079h,001h,0DDh,054h,046h,001h,0DFh,0E0h
op_FNSTSW:	dw	op_FNSTCW
		db	6,'FNSTSW'
		db	0E0h,079h,000h,0DDh,054h,046h,000h,0DFh,0E0h

CODE8		ends
		end
