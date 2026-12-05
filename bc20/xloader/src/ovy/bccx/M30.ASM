	.286p
	locals
S0000	segment at 0
	org	38Bh
PM_0038B	label	far
	org	3A9h
PM_003A9	label	far
S0000	ends
S0020	segment at 20h
	org	10Dh
PM_0061D	label	far
S0020	ends
S0120	segment at 120h
	org	4
PM_0A764	label	far
S0120	ends
S0128	segment at 128h
	org	33h
PM_0A793	label	far
S0128	ends
S0148	segment at 148h
	org	0CEh
PM_0A84E	label	far
S0148	ends
S0160	segment at 160h
	org	4
PM_0AAA4	label	far
S0160	ends
S0170	segment at 170h
	org	8
PM_0AAD8	label	far
S0170	ends
S01D8	segment at 1D8h
	org	2Ah
PM_0AC1A	label	far
S01D8	ends
S01F8	segment at 1F8h
	org	25h
PM_0ACD5	label	far
	org	2Ah
PM_0ACDA_1F8	label	far
	org	61h
PM_0AD11	label	far
S01F8	ends
S0210	segment at 210h
	org	20h
PM_0AD10	label	far
	org	25h
PM_0AD15	label	far
	org	2Fh
PM_0AD1F	label	far
S0210	ends
S0238	segment at 238h
	org	25h
PM_0ADB5	label	far
	org	2Fh
PM_0ADBF	label	far
	org	34h
PM_0ADC4	label	far
	org	43h
PM_0ADD3	label	far
	org	4Dh
PM_0ADDD	label	far
	org	5Ch
PM_0ADEC	label	far
	org	84h
PM_0AE14	label	far
	org	98h
PM_0AE28	label	far
	org	0A2h
PM_0AE32	label	far
	org	0B6h
PM_0AE46	label	far
	org	0C0h
PM_0AE50_238	label	far
	org	0C5h
PM_0AE55_238	label	far
	org	0CAh
PM_0AE5A_238	label	far
	org	0DEh
PM_0AE6E_238	label	far
	org	0EDh
PM_0AE7D	label	far
S0238	ends
S0288	segment at 288h
	org	2Ah
PM_0AECA	label	far
	org	3Eh
PM_0AEDE	label	far
	org	48h
PM_0AEE8	label	far
S0288	ends
S02C8	segment at 2C8h
	org	20h
PM_0B280	label	far
	org	39h
PM_0B299	label	far
	org	48h
PM_0B2A8	label	far
S02C8	ends
S02D8	segment at 2D8h
	org	25h
PM_0B3A5	label	far
	org	2Fh
PM_0B3AF_2D8	label	far
	org	39h
PM_0B3B9	label	far
	org	3Eh
PM_0B3BE	label	far
	org	43h
PM_0B3C3	label	far
	org	61h
PM_0B3E1	label	far
	org	66h
PM_0B3E6	label	far
	org	6Bh
PM_0B3EB	label	far
	org	7Fh
PM_0B3FF	label	far
	org	84h
PM_0B404	label	far
	org	8Eh
PM_0B40E	label	far
	org	93h
PM_0B413	label	far
	org	0ACh
PM_0B42C	label	far
	org	0B6h
PM_0B436	label	far
	org	0BBh
PM_0B43B	label	far
	org	0C0h
PM_0B440	label	far
	org	0C5h
PM_0B445	label	far
	org	0CAh
PM_0B44A	label	far
	org	0CFh
PM_0B44F	label	far
S02D8	ends
S0328	segment at 328h
	org	7Fh
PM_0B71F	label	far
	org	0C5h
PM_0B765	label	far
S0328	ends
S0340	segment at 340h
	org	20h
PM_0B6F0	label	far
S0340	ends
S0350	segment at 350h
	org	66h
PM_0B746	label	far
S0350	ends
S0368	segment at 368h
	org	20h
PM_0B700_368	label	far
S0368	ends
S03A8	segment at 3A8h
	org	25h
PM_0BDA5	label	far
	org	34h
PM_0BDB4	label	far
S03A8	ends
S03E0	segment at 3E0h
	org	34h
PM_0BF94	label	far
S03E0	ends
S03F8	segment at 3F8h
	org	20h
PM_0BFB0_3F8	label	far
S03F8	ends
S0400	segment at 400h
	org	39h
PM_0C009	label	far
S0400	ends
S0418	segment at 418h
	org	2Ah
PM_0C06A	label	far
	org	34h
PM_0C074	label	far
	org	7Ah
PM_0C0BA	label	far
S0418	ends
S0480	segment at 480h
	org	52h
PM_0C212	label	far
S0480	ends
S0490	segment at 490h
	org	34h
PM_0C2F4	label	far
	org	39h
PM_0C2F9	label	far
	org	43h
PM_0C303	label	far
S0490	ends
S04C8	segment at 4C8h
	org	43h
PM_0C3E3	label	far
	org	52h
PM_0C3F2	label	far
S04C8	ends
S04E0	segment at 4E0h
	org	2Ah
PM_0C44A	label	far
S04E0	ends
S0540	segment at 540h
	org	2Fh
PM_0C5BF	label	far
S0540	ends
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

O166	segment para public 'CODE'
	assume	cs:O166
O166	ends
	end