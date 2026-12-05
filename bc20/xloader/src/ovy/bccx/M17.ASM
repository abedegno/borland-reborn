	.286p
	locals
S0000	segment at 0
	org	3C2h
PM_BCC_RUNTIME_BUILD	label	far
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
S0150	segment at 150h
	org	5
PM_0AA35	label	far
S0150	ends
S0168	segment at 168h
	org	3
PM_0AAA3	label	far
S0168	ends
S01C0	segment at 1C0h
	org	25h
PM_0ABE5	label	far
	org	3Eh
PM_0ABFE	label	far
S01C0	ends
S01D0	segment at 1D0h
	org	20h
PM_0AC10_1D0	label	far
	org	34h
PM_0AC24	label	far
	org	39h
PM_0AC29	label	far
	org	43h
PM_0AC33	label	far
	org	48h
PM_0AC38	label	far
S01D0	ends
S01D8	segment at 1D8h
	org	20h
PM_0AC10	label	far
	org	2Ah
PM_0AC1A	label	far
S01D8	ends
S0200	segment at 200h
	org	20h
PM_0ACF0_200	label	far
	org	34h
PM_0AD04	label	far
S0200	ends
S0210	segment at 210h
	org	25h
PM_0AD15	label	far
	org	2Fh
PM_0AD1F	label	far
S0210	ends
S0218	segment at 218h
	org	25h
PM_0AD15_218	label	far
	org	2Ah
PM_0AD1A	label	far
S0218	ends
S0228	segment at 228h
	org	20h
PM_0AD30_228	label	far
S0228	ends
S0238	segment at 238h
	org	20h
PM_0ADB0	label	far
	org	52h
PM_0ADE2	label	far
S0238	ends
S0240	segment at 240h
	org	34h
PM_0ADE4	label	far
	org	3Eh
PM_0ADEE	label	far
S0240	ends
S0288	segment at 288h
	org	20h
PM_0AEC0	label	far
	org	2Ah
PM_0AECA	label	far
	org	2Fh
PM_0AECF	label	far
	org	39h
PM_0AED9	label	far
	org	3Eh
PM_0AEDE	label	far
S0288	ends
S0290	segment at 290h
	org	20h
PM_0AEE0	label	far
	org	25h
PM_0AEE5_290	label	far
S0290	ends
S0298	segment at 298h
	org	34h
PM_0AEF4	label	far
S0298	ends
S02A0	segment at 2A0h
	org	20h
PM_0B170_2A0	label	far
	org	2Fh
PM_0B17F	label	far
	org	39h
PM_0B189	label	far
	org	4Dh
PM_0B19D	label	far
	org	52h
PM_0B1A2	label	far
	org	57h
PM_0B1A7	label	far
S02A0	ends
S02C8	segment at 2C8h
	org	39h
PM_0B299	label	far
S02C8	ends
S02D0	segment at 2D0h
	org	25h
PM_0B3A5_2D0	label	far
S02D0	ends
S02D8	segment at 2D8h
	org	34h
PM_0B3B4	label	far
	org	3Eh
PM_0B3BE	label	far
	org	43h
PM_0B3C3	label	far
	org	6Bh
PM_0B3EB	label	far
	org	93h
PM_0B413	label	far
	org	0A2h
PM_0B422	label	far
	org	0B6h
PM_0B436	label	far
	org	0CFh
PM_0B44F	label	far
S02D8	ends
S0318	segment at 318h
	org	61h
PM_0B551	label	far
S0318	ends
S0320	segment at 320h
	org	2Fh
PM_0B6CF	label	far
S0320	ends
S0328	segment at 328h
	org	4Dh
PM_0B6ED	label	far
	org	52h
PM_0B6F2	label	far
	org	66h
PM_0B706	label	far
	org	75h
PM_0B715	label	far
	org	0CAh
PM_0B76A	label	far
	org	0CFh
PM_0B76F	label	far
	org	0D9h
PM_0B779	label	far
S0328	ends
S0330	segment at 330h
	org	20h
PM_0B6E0	label	far
	org	25h
PM_0B6E5	label	far
	org	2Ah
PM_0B6EA	label	far
S0330	ends
S0340	segment at 340h
	org	20h
PM_0B6F0	label	far
S0340	ends
S0348	segment at 348h
	org	2Fh
PM_0B6FF	label	far
S0348	ends
S0350	segment at 350h
	org	66h
PM_0B746	label	far
S0350	ends
S03A8	segment at 3A8h
	org	2Ah
PM_0BDAA	label	far
S03A8	ends
S03B0	segment at 3B0h
	org	25h
PM_0BE45	label	far
	org	3Eh
PM_0BE5E	label	far
S03B0	ends
S03B8	segment at 3B8h
	org	20h
PM_0BE40_3B8	label	far
	org	39h
PM_0BE59	label	far
S03B8	ends
S03E0	segment at 3E0h
	org	25h
PM_0BF85	label	far
	org	2Fh
PM_0BF8F	label	far
S03E0	ends
S0500	segment at 500h
	org	20h
PM_0C4C0	label	far
S0500	ends
S0530	segment at 530h
	org	2Ah
PM_0C58A	label	far
S0530	ends
S0540	segment at 540h
	org	2Fh
PM_0C5BF	label	far
S0540	ends

O079	segment para public 'CODE'
	assume	cs:O079
O079	ends
	end