; /* target: CODE_8_R8KEYTB */
; /* opts: /ml */
;
; The registers and operator words of BCC's built-in assembler (INLINASM.ASM), as a hash
; table, and the routine that gives its address.

DGROUP		group	_DATA,_BSS
_DATA		segment word public 'DATA'
_DATA		ends
_BSS		segment word public 'BSS'
_BSS		ends

CODE8		segment word public 'CODE'
		assume	cs:CODE8,ds:DGROUP

		public	ASM_KEYWORD_TABLE_ADDRESS

ASM_KEYWORD_TABLE_ADDRESS	proc	near
		mov	di,offset ASM_KEYWORD_HASH_TABLE
		ret
ASM_KEYWORD_TABLE_ADDRESS	endp

; Registers and operator keywords: a hash mask, 8 bucket heads, then the entries.
; Each entry: the next entry in its bucket (0 ends the chain), the name
; as a length byte and its characters, then the payload.
		public	ASM_KEYWORD_HASH_TABLE
ASM_KEYWORD_HASH_TABLE	label	word
		dw	000Eh			; hash mask
		dw	reg_BH
		dw	reg_CH
		dw	reg_DH
		dw	reg_AL
		dw	reg_SS
		dw	reg_ST
		dw	reg_ES
		dw	reg_AH
reg_OFFSET:	dw	0
		db	6,'OFFSET'
		db	044h
reg_SEG:	dw	0
		db	3,'SEG'
		db	045h
reg_TYPE:	dw	0
		db	4,'TYPE'
		db	046h
reg_PTR:	dw	0
		db	3,'PTR'
		db	050h
reg_NOT:	dw	reg_TYPE
		db	3,'NOT'
		db	043h
reg_OR:	dw	0
		db	2,'OR'
		db	048h
reg_XOR:	dw	reg_NOT
		db	3,'XOR'
		db	049h
reg_AND:	dw	0
		db	3,'AND'
		db	04Ah
reg_MOD:	dw	0
		db	3,'MOD'
		db	04Bh
reg_SHR:	dw	0
		db	3,'SHR'
		db	04Ch
reg_SHL:	dw	reg_SEG
		db	3,'SHL'
		db	04Dh
reg_HIGH:	dw	reg_SHL
		db	4,'HIGH'
		db	04Eh
reg_LOW:	dw	reg_OR
		db	3,'LOW'
		db	04Fh
reg_BYTE:	dw	reg_AND
		db	4,'BYTE'
		db	066h,001h,000h
reg_WORD:	dw	reg_BYTE
		db	4,'WORD'
		db	066h,002h,000h
reg_DWORD:	dw	reg_PTR
		db	5,'DWORD'
		db	066h,004h,000h
reg_QWORD:	dw	reg_WORD
		db	5,'QWORD'
		db	066h,008h,000h
reg_TBYTE:	dw	reg_DWORD
		db	5,'TBYTE'
		db	066h,00Ah,000h
reg_NEAR:	dw	reg_SHR
		db	4,'NEAR'
		db	066h,0FFh,0FFh
reg_FAR:	dw	reg_XOR
		db	3,'FAR'
		db	066h,0FEh,0FFh
reg_AX:	dw	reg_LOW
		db	2,'AX'
		db	065h,001h,000h
reg_CX:	dw	reg_OFFSET
		db	2,'CX'
		db	065h,001h,001h
reg_DX:	dw	reg_NEAR
		db	2,'DX'
		db	065h,001h,002h
reg_BX:	dw	reg_QWORD
		db	2,'BX'
		db	065h,001h,003h
reg_SP:	dw	reg_CX
		db	2,'SP'
		db	065h,001h,004h
reg_BP:	dw	reg_BX
		db	2,'BP'
		db	065h,001h,005h
reg_SI:	dw	reg_DX
		db	2,'SI'
		db	065h,001h,006h
reg_DI:	dw	reg_TBYTE
		db	2,'DI'
		db	065h,001h,007h
reg_AL:	dw	reg_DI
		db	2,'AL'
		db	065h,000h,000h
reg_CL:	dw	reg_MOD
		db	2,'CL'
		db	065h,000h,001h
reg_DL:	dw	reg_FAR
		db	2,'DL'
		db	065h,000h,002h
reg_BL:	dw	reg_HIGH
		db	2,'BL'
		db	065h,000h,003h
reg_AH:	dw	reg_AX
		db	2,'AH'
		db	065h,000h,004h
reg_CH:	dw	reg_SP
		db	2,'CH'
		db	065h,000h,005h
reg_DH:	dw	reg_SI
		db	2,'DH'
		db	065h,000h,006h
reg_BH:	dw	reg_BP
		db	2,'BH'
		db	065h,000h,007h
reg_ES:	dw	reg_DL
		db	2,'ES'
		db	065h,002h,000h
reg_CS:	dw	reg_BL
		db	2,'CS'
		db	065h,002h,001h
reg_SS:	dw	reg_CS
		db	2,'SS'
		db	065h,002h,002h
reg_DS:	dw	reg_CL
		db	2,'DS'
		db	065h,002h,003h
reg_ST:	dw	reg_DS
		db	2,'ST'
		db	065h,004h,000h

CODE8		ends
		end
