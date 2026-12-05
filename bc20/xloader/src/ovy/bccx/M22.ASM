	.286p
	locals
S0000	segment at 0
	org	3A9h
PM_003A9	label	far
	org	402h
PM_BCC_RUNTIME_COPY	label	far
S0000	ends
S0008	segment at 8
	org	9Fh
PM_0009F	label	far
S0008	ends
S0010	segment at 10h
	org	1D7Bh
PM_01E7B	label	far
	org	1E8Ah
PM_01F8A	label	far
	org	2F99h
PM_03099	label	far
S0010	ends
S0020	segment at 20h
	org	10Dh
PM_0061D	label	far
S0020	ends
S0028	segment at 28h
	org	10Fh
PM_0061F	label	far
S0028	ends
S0088	segment at 88h
	org	1
PM_06281	label	far
S0088	ends
S0098	segment at 98h
	org	3Bh
PM_07A9B	label	far
	org	204h
PM_07C64	label	far
S0098	ends
S00B0	segment at 0B0h
	org	6
PM_0A0B6	label	far
S00B0	ends
S00D0	segment at 0D0h
	org	4
PM_0A2F4	label	far
S00D0	ends
S00F0	segment at 0F0h
	org	0
PM_0A530	label	far
S00F0	ends
S00F8	segment at 0F8h
	org	3
PM_0A533	label	far
S00F8	ends
S0100	segment at 100h
	org	2
PM_0A652	label	far
S0100	ends
S0110	segment at 110h
	org	9
PM_0A709	label	far
S0110	ends
S0120	segment at 120h
	org	4
PM_0A764	label	far
S0120	ends
S0128	segment at 128h
	org	33h
PM_0A793	label	far
S0128	ends
S0160	segment at 160h
	org	4
PM_0AAA4	label	far
S0160	ends
S0210	segment at 210h
	org	2Fh
PM_0AD1F	label	far
S0210	ends
S0230	segment at 230h
	org	2Ah
PM_0ADBA_230	label	far
S0230	ends
S0328	segment at 328h
	org	48h
PM_0B6E8	label	far
	org	57h
PM_0B6F7	label	far
	org	66h
PM_0B706	label	far
	org	6Bh
PM_0B70B	label	far
	org	89h
PM_0B729	label	far
S0328	ends
S0338	segment at 338h
	org	39h
PM_0B6F9	label	far
	org	3Eh
PM_0B6FE	label	far
	org	4Dh
PM_0B70D	label	far
S0338	ends
S03D0	segment at 3D0h
	org	34h
PM_0BF24	label	far
	org	39h
PM_0BF29	label	far
	org	43h
PM_0BF33	label	far
S03D0	ends
S03E0	segment at 3E0h
	org	2Fh
PM_0BF8F	label	far
S03E0	ends
S0480	segment at 480h
	org	25h
PM_PARSE_POINTER_DECLARATOR_480	label	far
	org	2Fh
PM_NEW_RECORD_TYPE	label	far
	org	34h
PM_PARSE_DECL_SPECIFIERS	label	far
	org	3Eh
PM_PARSE_DECLARATOR	label	far
	org	4Dh
PM_0C20D	label	far
	org	52h
PM_0C212	label	far
	org	66h
PM_0C226_480	label	far
S0480	ends
S0488	segment at 488h
	org	61h
PM_0C221	label	far
S0488	ends
S04C8	segment at 4C8h
	org	43h
PM_0C3E3	label	far
	org	52h
PM_0C3F2	label	far
S04C8	ends
S0598	segment at 598h
	org	39h
PM_0C729	label	far
	org	3Eh
PM_0C72E	label	far
S0598	ends
S05A0	segment at 5A0h
	org	25h
PM_0C755	label	far
	org	34h
PM_0C764	label	far
S05A0	ends

O111	segment para public 'CODE'
	assume	cs:O111
O111	ends
	end