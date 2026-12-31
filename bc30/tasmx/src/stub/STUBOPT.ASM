; STUBOPT.ASM: the part of the BOSS stub that differs from program to program: the name of a real-mode
; EXE to run without protected mode, and the options. TASMX runs TASM.EXE when protected mode is not
; there. TLINK, BCC, CPP and MAKE have another one, with no such EXE.
	.286
	include	STUB.INC
	extrn	STUB_OPTIONS:word
	public	REAL_MODE_NAME, SET_STUB_OPTIONS

CODE_BEGIN
REAL_MODE_NAME	dw	REAL_MODE_EXE
REAL_MODE_EXE	db	'tasm.exe', 0

SET_STUB_OPTIONS:	or	STUB_OPTIONS, OPT_NO_NOTES
	or	STUB_OPTIONS, OPT_REAL_MODE_EXE
	or	STUB_OPTIONS, OPT_PROTMODE_ONLY
	or	STUB_OPTIONS, OPT_DPMI16BI
	ret
CODE_END
	end
