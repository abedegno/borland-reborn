	.286p
	locals
S0000	segment at 0
	org	3E3h
PM_003E3	label	far
	org	402h
PM_BCC_RUNTIME_COPY	label	far
S0000	ends
S0020	segment at 20h
	org	0C6h
PM_005D6	label	far
	org	10Dh
PM_0061D	label	far
S0020	ends
S0030	segment at 30h
	org	4
PM_00A44	label	far
S0030	ends
S0120	segment at 120h
	org	4
PM_0A764	label	far
S0120	ends
S0160	segment at 160h
	org	4
PM_0AAA4	label	far
S0160	ends
S0170	segment at 170h
	org	8
PM_0AAD8	label	far
S0170	ends
S0370	segment at 370h
	org	25h
PM_0B755	label	far
S0370	ends
S0380	segment at 380h
	org	20h
PM_FINISH_FUNCTION_STATE	label	far
S0380	ends
S03E0	segment at 3E0h
	org	2Fh
PM_0BF8F	label	far
S03E0	ends
S0470	segment at 470h
	org	20h
PM_0C1A0	label	far
	org	48h
PM_0C1C8	label	far
	org	5Ch
PM_0C1DC	label	far
S0470	ends
S0480	segment at 480h
	org	61h
PM_0C221_480	label	far
S0480	ends
S0488	segment at 488h
	org	34h
PM_PARSE_DECL_SPECIFIERS_488	label	far
	org	39h
PM_ADD_CV_QUALIFIERS_488	label	far
	org	61h
PM_0C221	label	far
S0488	ends
S0498	segment at 498h
	org	20h
PM_0C2E0_498	label	far
	org	2Ah
PM_0C2EA_498	label	far
	org	34h
PM_0C2F4_498	label	far
S0498	ends
S04A0	segment at 4A0h
	org	34h
PM_0C344	label	far
S04A0	ends
S04C8	segment at 4C8h
	org	20h
PM_MAKE_MEMBER_POINTER	label	far
	org	2Ah
PM_0C3CA	label	far
	org	2Fh
PM_0C3CF	label	far
	org	34h
PM_0C3D4	label	far
	org	43h
PM_0C3E3	label	far
	org	4Dh
PM_0C3ED	label	far
	org	52h
PM_0C3F2	label	far
	org	66h
PM_0C406	label	far
S04C8	ends
S04E0	segment at 4E0h
	org	2Ah
PM_0C44A	label	far
S04E0	ends
S04F8	segment at 4F8h
	org	2Ah
PM_0C49A_4F8	label	far
	org	2Fh
PM_0C49F_4F8	label	far
S04F8	ends
S0500	segment at 500h
	org	20h
PM_0C4C0	label	far
S0500	ends
S0598	segment at 598h
	org	43h
PM_0C733	label	far
	org	70h
PM_0C760	label	far
S0598	ends
S05A0	segment at 5A0h
	org	25h
PM_0C755	label	far
	org	34h
PM_0C764	label	far
	org	3Eh
PM_0C76E	label	far
S05A0	ends

O179	segment para public 'CODE'
	assume	cs:O179
O179	ends
	end