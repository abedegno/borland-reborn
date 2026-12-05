	.286p
	locals
S0010	segment at 10h
	org	1DEAh
PM_01EEA	label	far
	org	2FDEh
PM_030DE	label	far
	org	47D1h
PM_048D1	label	far
S0010	ends
S0020	segment at 20h
	org	0C6h
PM_005D6	label	far
S0020	ends
S0038	segment at 38h
	org	0Bh
PM_00A4B	label	far
S0038	ends
S0110	segment at 110h
	org	9
PM_0A709	label	far
S0110	ends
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
S0170	segment at 170h
	org	8
PM_0AAD8	label	far
S0170	ends
S03E0	segment at 3E0h
	org	25h
PM_0BF85	label	far
	org	2Fh
PM_0BF8F	label	far
	org	34h
PM_0BF94	label	far
S03E0	ends
S0410	segment at 410h
	org	20h
PM_0C060	label	far
S0410	ends
S0470	segment at 470h
	org	20h
PM_0C1A0	label	far
S0470	ends
S0488	segment at 488h
	org	61h
PM_0C221	label	far
S0488	ends
S0490	segment at 490h
	org	2Ah
PM_0C2EA	label	far
	org	34h
PM_0C2F4	label	far
	org	39h
PM_0C2F9	label	far
	org	3Eh
PM_0C2FE	label	far
	org	43h
PM_0C303	label	far
	org	48h
PM_0C308	label	far
	org	4Dh
PM_0C30D	label	far
	org	61h
PM_0C321	label	far
S0490	ends
S0498	segment at 498h
	org	20h
PM_0C2E0_498	label	far
	org	2Ah
PM_0C2EA_498	label	far
	org	2Fh
PM_0C2EF_498	label	far
	org	34h
PM_0C2F4_498	label	far
S0498	ends
S04A0	segment at 4A0h
	org	20h
PM_0C330_4A0	label	far
	org	25h
PM_0C335_4A0	label	far
	org	2Ah
PM_0C33A_4A0	label	far
	org	34h
PM_0C344	label	far
	org	48h
PM_0C358	label	far
S04A0	ends
S04B8	segment at 4B8h
	org	2Ah
PM_0C37A	label	far
S04B8	ends
S04C0	segment at 4C0h
	org	20h
PM_MAKE_MEMBER_POINTER_4C0	label	far
	org	25h
PM_MAKE_INITIALIZED_TEMP_4C0	label	far
S04C0	ends
S04C8	segment at 4C8h
	org	20h
PM_MAKE_MEMBER_POINTER	label	far
	org	25h
PM_MAKE_INITIALIZED_TEMP	label	far
	org	2Ah
PM_0C3CA	label	far
	org	57h
PM_0C3F7	label	far
S04C8	ends
S04D0	segment at 4D0h
	org	20h
PM_0C400	label	far
S04D0	ends
S04D8	segment at 4D8h
	org	2Ah
PM_0C40A	label	far
	org	2Fh
PM_0C40F	label	far
	org	34h
PM_0C414	label	far
	org	48h
PM_0C428	label	far
S04D8	ends
S04E0	segment at 4E0h
	org	20h
PM_0C440	label	far
	org	25h
PM_0C445	label	far
	org	2Ah
PM_0C44A	label	far
S04E0	ends
S04E8	segment at 4E8h
	org	2Fh
PM_0C44F	label	far
S04E8	ends
S04F0	segment at 4F0h
	org	2Fh
PM_0C49F	label	far
	org	48h
PM_0C4B8	label	far
	org	7Ah
PM_0C4EA	label	far
S04F0	ends
S04F8	segment at 4F8h
	org	20h
PM_0C490	label	far
	org	25h
PM_0C495	label	far
	org	2Fh
PM_0C49F_4F8	label	far
	org	34h
PM_0C4A4	label	far
	org	39h
PM_0C4A9	label	far
S04F8	ends
S0500	segment at 500h
	org	20h
PM_0C4C0	label	far
S0500	ends
S0510	segment at 510h
	org	20h
PM_STREAM_GET_TOKEN	label	far
S0510	ends
S0558	segment at 558h
	org	2Fh
PM_0C5FF	label	far
	org	34h
PM_0C604	label	far
S0558	ends
S0560	segment at 560h
	org	20h
PM_FORMAT_SPECIAL_MEMBER	label	far
S0560	ends
S0568	segment at 568h
	org	20h
PM_FORMAT_SPECIAL_MEMBER_568	label	far
S0568	ends
S0580	segment at 580h
	org	25h
PM_0C6E5_580	label	far
S0580	ends
S0588	segment at 588h
	org	20h
PM_0C6E0	label	far
	org	25h
PM_0C6E5	label	far
	org	2Fh
PM_0C6EF	label	far
	org	34h
PM_0C6F4	label	far
S0588	ends
S0590	segment at 590h
	org	20h
PM_0C710	label	far
S0590	ends

O145	segment para public 'CODE'
	assume	cs:O145
O145	ends
	end