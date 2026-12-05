	.286p
	locals
S0000	segment at 0
	org	38Bh
PM_0038B	label	far
S0000	ends
S0008	segment at 8
	org	0BFh
PM_000BF	label	far
S0008	ends
S0020	segment at 20h
	org	0C6h
PM_005D6	label	far
	org	10Dh
PM_0061D	label	far
S0020	ends
S0058	segment at 58h
	org	62h
PM_05DF2	label	far
	org	12Dh
PM_05EBD	label	far
S0058	ends
S0168	segment at 168h
	org	3
PM_0AAA3	label	far
S0168	ends
S0490	segment at 490h
	org	61h
PM_0C321	label	far
S0490	ends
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
	org	3Eh
PM_0C34E	label	far
	org	4Dh
PM_0C35D	label	far
S04A0	ends
S04E8	segment at 4E8h
	org	25h
PM_0C445_4E8	label	far
S04E8	ends
S04F0	segment at 4F0h
	org	4Dh
PM_0C4BD	label	far
S04F0	ends
S05A8	segment at 5A8h
	org	25h
PM_0C755_5A8	label	far
S05A8	ends

O172	segment para public 'CODE'
	assume	cs:O172
O172	ends
	end