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
	org	3E3h
PM_003E3	label	far
	org	402h
PM_BCC_RUNTIME_COPY	label	far
S0000	ends
S0010	segment at 10h
	org	1D7Bh
PM_01E7B	label	far
	org	2100h
PM_02200	label	far
	org	225Dh
PM_0235D	label	far
	org	2A85h
PM_02B85	label	far
	org	2DEEh
PM_02EEE	label	far
	org	2E02h
PM_02F02	label	far
	org	2E11h
PM_02F11	label	far
	org	5102h
PM_05202	label	far
	org	5129h
PM_05229	label	far
S0010	ends
S0020	segment at 20h
	org	0C6h
PM_005D6	label	far
	org	16Fh
PM_0067F	label	far
S0020	ends
S0028	segment at 28h
	org	0F3h
PM_00603	label	far
	org	0FEh
PM_0060E	label	far
	org	10Fh
PM_0061F	label	far
S0028	ends
S0050	segment at 50h
	org	6
PM_05D96	label	far
S0050	ends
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
S0078	segment at 78h
	org	0Bh
PM_0613B	label	far
S0078	ends
S0098	segment at 98h
	org	3Bh
PM_07A9B	label	far
S0098	ends
S0110	segment at 110h
	org	9
PM_0A709	label	far
S0110	ends
S0118	segment at 118h
	org	0Ah
PM_0A70A	label	far
S0118	ends
S0120	segment at 120h
	org	4
PM_0A764	label	far
S0120	ends
S0128	segment at 128h
	org	0Fh
PM_0A76F	label	far
S0128	ends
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
S0170	segment at 170h
	org	8
PM_0AAD8	label	far
S0170	ends
S01F8	segment at 1F8h
	org	20h
PM_0ACD0	label	far
	org	2Ah
PM_0ACDA_1F8	label	far
	org	3Eh
PM_0ACEE	label	far
S01F8	ends
S0210	segment at 210h
	org	25h
PM_0AD15	label	far
	org	2Fh
PM_0AD1F	label	far
S0210	ends
S0238	segment at 238h
	org	0F2h
PM_0AE82	label	far
S0238	ends
S0288	segment at 288h
	org	2Ah
PM_0AECA	label	far
	org	2Fh
PM_0AECF	label	far
	org	3Eh
PM_0AEDE	label	far
	org	4Dh
PM_0AEED	label	far
	org	52h
PM_0AEF2	label	far
S0288	ends
S02A0	segment at 2A0h
	org	20h
PM_0B170_2A0	label	far
	org	25h
PM_0B175_2A0	label	far
	org	48h
PM_0B198	label	far
	org	4Dh
PM_0B19D	label	far
S02A0	ends
S02B8	segment at 2B8h
	org	20h
PM_0B250_2B8	label	far
S02B8	ends
S02D8	segment at 2D8h
	org	20h
PM_0B3A0	label	far
	org	43h
PM_0B3C3	label	far
	org	48h
PM_0B3C8	label	far
	org	6Bh
PM_0B3EB	label	far
	org	98h
PM_0B418	label	far
	org	0A2h
PM_0B422	label	far
	org	0ACh
PM_0B42C	label	far
	org	0B1h
PM_0B431	label	far
	org	0BBh
PM_0B43B	label	far
	org	0C5h
PM_0B445	label	far
	org	0CFh
PM_0B44F	label	far
S02D8	ends
S0340	segment at 340h
	org	20h
PM_0B6F0	label	far
S0340	ends
S0350	segment at 350h
	org	43h
PM_0B723_350	label	far
	org	66h
PM_0B746	label	far
S0350	ends
S0358	segment at 358h
	org	34h
PM_0B714	label	far
	org	43h
PM_0B723	label	far
S0358	ends
S0360	segment at 360h
	org	2Ah
PM_0B70A	label	far
S0360	ends
S0368	segment at 368h
	org	25h
PM_0B705_368	label	far
S0368	ends
S0370	segment at 370h
	org	2Ah
PM_0B75A	label	far
S0370	ends
S03E0	segment at 3E0h
	org	25h
PM_0BF85	label	far
	org	2Fh
PM_0BF8F	label	far
	org	34h
PM_0BF94	label	far
S03E0	ends
S03F0	segment at 3F0h
	org	20h
PM_0BFB0	label	far
S03F0	ends
S0528	segment at 528h
	org	2Ah
PM_0C52A	label	far
S0528	ends

O099	segment para public 'CODE'
	assume	cs:O099
O099	ends
	end