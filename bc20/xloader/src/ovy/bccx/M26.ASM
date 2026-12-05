	.286p
	locals
S0000	segment at 0
	org	2D2h
PM_002D2	label	far
	org	3A9h
PM_003A9	label	far
	org	402h
PM_BCC_RUNTIME_COPY	label	far
S0000	ends
S0010	segment at 10h
	org	1D7Bh
PM_01E7B	label	far
	org	1EFEh
PM_01FFE	label	far
	org	2DEEh
PM_02EEE	label	far
	org	2E11h
PM_02F11	label	far
	org	2E59h
PM_02F59	label	far
S0010	ends
S0020	segment at 20h
	org	0C6h
PM_005D6	label	far
	org	10Dh
PM_0061D	label	far
S0020	ends
S0030	segment at 30h
	org	4
PM_00A44	label	far
	org	74h
PM_00AB4	label	far
	org	0C5h
PM_00B05	label	far
	org	129h
PM_00B69	label	far
S0030	ends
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
S0150	segment at 150h
	org	5
PM_0AA35	label	far
S0150	ends
S0160	segment at 160h
	org	4
PM_0AAA4	label	far
S0160	ends
S0170	segment at 170h
	org	8
PM_0AAD8	label	far
S0170	ends
S0288	segment at 288h
	org	2Ah
PM_0AECA	label	far
S0288	ends
S0370	segment at 370h
	org	2Ah
PM_0B75A	label	far
	org	34h
PM_0B764	label	far
S0370	ends
S0380	segment at 380h
	org	20h
PM_FINISH_FUNCTION_STATE	label	far
S0380	ends
S03E0	segment at 3E0h
	org	25h
PM_0BF85	label	far
	org	2Fh
PM_0BF8F	label	far
S03E0	ends
S0410	segment at 410h
	org	20h
PM_0C060	label	far
S0410	ends
S0460	segment at 460h
	org	20h
PM_0C170	label	far
S0460	ends
S0470	segment at 470h
	org	25h
PM_0C1A5	label	far
S0470	ends
S0480	segment at 480h
	org	25h
PM_PARSE_POINTER_DECLARATOR_480	label	far
	org	2Fh
PM_NEW_RECORD_TYPE	label	far
	org	34h
PM_PARSE_DECL_SPECIFIERS	label	far
	org	39h
PM_ADD_CV_QUALIFIERS	label	far
	org	3Eh
PM_PARSE_DECLARATOR	label	far
	org	4Dh
PM_0C20D	label	far
	org	5Ch
PM_0C21C_480	label	far
	org	66h
PM_0C226_480	label	far
S0480	ends
S0488	segment at 488h
	org	20h
PM_PARSE_FUNCTION_DECLARATOR	label	far
	org	2Fh
PM_NEW_RECORD_TYPE_488	label	far
	org	34h
PM_PARSE_DECL_SPECIFIERS_488	label	far
	org	39h
PM_ADD_CV_QUALIFIERS_488	label	far
	org	43h
PM_PARSE_TYPE_MODIFIERS	label	far
	org	4Dh
PM_0C20D_488	label	far
	org	5Ch
PM_0C21C	label	far
	org	61h
PM_0C221	label	far
S0488	ends
S04C8	segment at 4C8h
	org	2Ah
PM_0C3CA	label	far
	org	2Fh
PM_0C3CF	label	far
	org	4Dh
PM_0C3ED	label	far
S04C8	ends
S0508	segment at 508h
	org	2Fh
PM_0C4CF_508	label	far
S0508	ends
S0598	segment at 598h
	org	34h
PM_0C724	label	far
S0598	ends

O136	segment para public 'CODE'
	assume	cs:O136
O136	ends
	end