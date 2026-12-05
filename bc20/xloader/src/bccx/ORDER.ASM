; ORDER.ASM: the loader's code segments, declared empty in image order, so that TLINK lays
; them out as the original has them (MAIN.C's code comes before them).
	.286p
S32C	segment byte public 'CODE'
S32C	ends
S41D	segment byte public 'CODE'
S41D	ends
S438	segment byte public 'CODE'
S438	ends
S46C	segment para public 'CODE'
S46C	ends
S47C	segment para public 'CODE'
S47C	ends
S47E	segment para public 'CODE'
S47E	ends
S557	segment byte public 'CODE'
S557	ends
S5AD	segment para public 'CODE'
S5AD	ends
S6BE	segment byte public 'CODE'
S6BE	ends
S6F2	segment para public 'CODE'
S6F2	ends
S736	segment para public 'CODE'
S736	ends
S737	segment para public 'CODE'
S737	ends
S73F	segment para public 'CODE'
S73F	ends
	end
