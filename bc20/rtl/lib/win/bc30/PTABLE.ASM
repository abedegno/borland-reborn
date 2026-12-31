; opts: /T
; library: CWIN
; PTABLE.ASM: where Windows keeps what it knows of a program's data segment: offsets in it
	PUBLIC	pLocalHeap, pAtomTable, pStackTop, pStackMin, pStackBot

pLocalHeap	EQU	6
pAtomTable	EQU	8
pStackTop	EQU	0Ah		; the lowest address the stack may reach
pStackMin	EQU	0Ch		; the lowest it has reached
pStackBot	EQU	0Eh		; where it begins
	END
