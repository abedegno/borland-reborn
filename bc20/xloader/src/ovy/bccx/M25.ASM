	.286p
	locals
S0000	segment at 0
	org	2C9h
PM_002C9	label	far
	org	2CDh
PM_002CD	label	far
	org	2D2h
PM_002D2	label	far
	org	2D7h
PM_002D7	label	far
	org	36Ch
PM_0036C	label	far
	org	38Bh
PM_0038B	label	far
	org	3A9h
PM_003A9	label	far
	org	3C2h
PM_BCC_RUNTIME_BUILD	label	far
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
	org	16Fh
PM_0067F	label	far
S0020	ends
S0048	segment at 48h
	org	231h
PM_05EE1	label	far
	org	24Bh
PM_05EFB	label	far
	org	265h
PM_05F15	label	far
	org	450h
PM_06100	label	far
S0048	ends
S0050	segment at 50h
	org	6
PM_05D96	label	far
S0050	ends
S0058	segment at 58h
	org	8
PM_05D98	label	far
	org	0D7h
PM_05E67	label	far
S0058	ends
S0060	segment at 60h
	org	10Fh
PM_0606F	label	far
	org	143h
PM_060A3	label	far
	org	171h
PM_060D1	label	far
	org	19Fh
PM_060FF	label	far
S0060	ends
S0110	segment at 110h
	org	9
PM_0A709	label	far
S0110	ends
S0150	segment at 150h
	org	5
PM_0AA35	label	far
S0150	ends
S0168	segment at 168h
	org	3
PM_0AAA3	label	far
S0168	ends
S0288	segment at 288h
	org	2Ah
PM_0AECA	label	far
S0288	ends
S0340	segment at 340h
	org	20h
PM_0B6F0	label	far
S0340	ends
S0350	segment at 350h
	org	25h
PM_0B705	label	far
	org	3Eh
PM_0B71E_350	label	far
	org	66h
PM_0B746	label	far
S0350	ends
S0368	segment at 368h
	org	20h
PM_0B700_368	label	far
S0368	ends
S03A8	segment at 3A8h
	org	2Fh
PM_0BDAF	label	far
S03A8	ends
S03E0	segment at 3E0h
	org	25h
PM_0BF85	label	far
	org	2Fh
PM_0BF8F	label	far
	org	34h
PM_0BF94	label	far
S03E0	ends
S03F8	segment at 3F8h
	org	20h
PM_0BFB0_3F8	label	far
	org	25h
PM_0BFB5	label	far
	org	2Ah
PM_0BFBA	label	far
	org	34h
PM_0BFC4	label	far
	org	48h
PM_0BFD8	label	far
	org	4Dh
PM_0BFDD	label	far
S03F8	ends
S0400	segment at 400h
	org	25h
PM_0BFF5	label	far
	org	2Ah
PM_0BFFA	label	far
	org	2Fh
PM_0BFFF	label	far
	org	4Dh
PM_0C01D	label	far
	org	52h
PM_0C022	label	far
	org	5Ch
PM_0C02C	label	far
S0400	ends
S0410	segment at 410h
	org	2Fh
PM_0C06F	label	far
	org	34h
PM_0C074_410	label	far
S0410	ends
S0418	segment at 418h
	org	2Ah
PM_0C06A	label	far
	org	3Eh
PM_0C07E	label	far
	org	7Ah
PM_0C0BA	label	far
	org	84h
PM_0C0C4	label	far
	org	89h
PM_0C0C9	label	far
S0418	ends
S0428	segment at 428h
	org	34h
PM_MANGLE_PLAIN_NAME	label	far
	org	3Eh
PM_0C0BE	label	far
	org	61h
PM_0C0E1	label	far
S0428	ends
S0438	segment at 438h
	org	20h
PM_0C0D0_438	label	far
S0438	ends
S0440	segment at 440h
	org	20h
PM_0C110	label	far
	org	2Ah
PM_0C11A	label	far
	org	3Eh
PM_0C12E	label	far
	org	66h
PM_0C156	label	far
S0440	ends
S0490	segment at 490h
	org	25h
PM_0C2E5	label	far
	org	34h
PM_0C2F4	label	far
	org	39h
PM_0C2F9	label	far
	org	43h
PM_0C303	label	far
	org	48h
PM_0C308	label	far
	org	52h
PM_0C312	label	far
	org	5Ch
PM_0C31C	label	far
	org	66h
PM_0C326	label	far
	org	6Bh
PM_0C32B	label	far
	org	70h
PM_0C330	label	far
	org	75h
PM_0C335	label	far
	org	7Ah
PM_0C33A	label	far
S0490	ends

O130	segment para public 'CODE'
	assume	cs:O130
O130	ends
	end