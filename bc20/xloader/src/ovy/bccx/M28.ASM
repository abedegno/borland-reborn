	.286p
	locals
S0000	segment at 0
	org	36Ch
PM_0036C	label	far
	org	3E3h
PM_003E3	label	far
S0000	ends
S0020	segment at 20h
	org	0C6h
PM_005D6	label	far
	org	10Dh
PM_0061D	label	far
S0020	ends
S0030	segment at 30h
	org	53h
PM_00A93	label	far
	org	74h
PM_00AB4	label	far
S0030	ends
S0040	segment at 40h
	org	6
PM_05CB6_40	label	far
S0040	ends
S0120	segment at 120h
	org	4
PM_0A764	label	far
S0120	ends
S0150	segment at 150h
	org	5
PM_0AA35	label	far
S0150	ends
S0160	segment at 160h
	org	4
PM_0AAA4	label	far
S0160	ends
S0168	segment at 168h
	org	3
PM_0AAA3	label	far
S0168	ends
S0358	segment at 358h
	org	2Fh
PM_0B70F_358	label	far
	org	39h
PM_0B719_358	label	far
	org	52h
PM_0B732	label	far
S0358	ends
S0370	segment at 370h
	org	25h
PM_0B755	label	far
S0370	ends
S03E0	segment at 3E0h
	org	2Fh
PM_0BF8F	label	far
S03E0	ends
S0480	segment at 480h
	org	2Ah
PM_STRIP_CV_QUALIFIERS	label	far
	org	48h
PM_0C208	label	far
S0480	ends
S0488	segment at 488h
	org	20h
PM_PARSE_FUNCTION_DECLARATOR	label	far
	org	2Fh
PM_NEW_RECORD_TYPE_488	label	far
S0488	ends
S0490	segment at 490h
	org	34h
PM_0C2F4	label	far
	org	4Dh
PM_0C30D	label	far
	org	57h
PM_0C317	label	far
	org	61h
PM_0C321	label	far
S0490	ends
S0498	segment at 498h
	org	20h
PM_0C2E0_498	label	far
	org	25h
PM_0C2E5_498	label	far
	org	2Ah
PM_0C2EA_498	label	far
S0498	ends
S04D8	segment at 4D8h
	org	20h
PM_0C400_4D8	label	far
	org	25h
PM_0C405	label	far
	org	39h
PM_0C419	label	far
	org	3Eh
PM_0C41E	label	far
	org	43h
PM_0C423	label	far
	org	4Dh
PM_0C42D	label	far
	org	52h
PM_0C432	label	far
	org	57h
PM_0C437	label	far
	org	5Ch
PM_0C43C	label	far
S04D8	ends
S04E0	segment at 4E0h
	org	2Ah
PM_0C44A	label	far
S04E0	ends
S04F0	segment at 4F0h
	org	2Ah
PM_0C49A	label	far
	org	34h
PM_0C4A4_4F0	label	far
	org	43h
PM_0C4B3	label	far
	org	61h
PM_0C4D1	label	far
S04F0	ends
S0508	segment at 508h
	org	5Ch
PM_0C4FC	label	far
S0508	ends
S0580	segment at 580h
	org	20h
PM_0C6E0_580	label	far
S0580	ends
S05A0	segment at 5A0h
	org	25h
PM_0C755	label	far
	org	34h
PM_0C764	label	far
S05A0	ends

O152	segment para public 'CODE'
	assume	cs:O152
O152	ends
	end