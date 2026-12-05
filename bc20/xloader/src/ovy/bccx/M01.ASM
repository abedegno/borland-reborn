	.286p
	locals
S001F	segment at 1Fh
	org	2C9h
PM_003C9	label	far
	org	2D2h
PM_003D2	label	far
	org	3E3h
PM_004E3	label	far
S001F	ends
S016F	segment at 16Fh
	org	0Ch
PM_0AAAC	label	far
S016F	ends
S01DF	segment at 1DFh
	org	8
PM_0ABF8	label	far
S01DF	ends
S025F	segment at 25Fh
	org	4
PM_0AE24	label	far
S025F	ends
S029F	segment at 29Fh
	org	33h
PM_0AEF3	label	far
S029F	ends
S02BF	segment at 2BFh
	org	5
PM_0B235	label	far
S02BF	ends
S02DF	segment at 2DFh
	org	4
PM_0B384	label	far
S02DF	ends
S02EF	segment at 2EFh
	org	3
PM_0B403	label	far
S02EF	ends
S02FF	segment at 2FFh
	org	8
PM_0B458	label	far
S02FF	ends

F0AD80	segment byte public 'CODE'
	assume	cs:F0AD80
F0AD80	ends
F0ADA0	segment byte public 'CODE'
	assume	cs:F0ADA0
F0ADA0	ends
	end