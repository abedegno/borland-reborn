; /* target: seg002 */
; /* tprof: seg002 */
; /* opts: /ml */
; OVERLAY.ASM: Turbo Debugger 2.5's overlay manager, a version of VROOMM older than any released
; OVERLAY.LIB. ../../rtl/lib/overlay has the released one; names are the same where the code is.
;
; It was at least three modules with code: the .EXE's relocation table has the relocations module by
; module. In it OVRMAN's code is followed by OVRMAN's data, OVRSWAP's code, OVRHALT (in seg001),
; OVRDATA's data and OVRDETEC's code. The data of each module starts on a paragraph, too. Assembled as
; modules of their own, OVRMAN and OVRSWAP have their relocations in the same order as TD.EXE; in this
; file the order differs a little. The tools here take one source for a segment, so the modules are include
; files:
;
;   OVRMAN.INC	0005-0D4A	starts and stops the manager, the interrupt handler, the buffer
;   OVRSWAP.INC	0D4B-10BA	swaps overlays to expanded or extended memory
;   OVRDETEC.INC	10BB-15AD	finds, claims and copies expanded and extended memory
;   OVRDATA.INC	no code		the data of these and of the modules OVRDATA and OVRDAT
;
; The data comes first here, so that TASM knows it when it reads the code.
; OVRHALT.ASM has the error messages, which are in seg001.
	LOCALS

	INCLUDE	OVRDEFS.INC
	INCLUDE	OVRDATA.INC
	INCLUDE	OVRMAN.INC
	INCLUDE	OVRSWAP.INC
	INCLUDE	OVRDETEC.INC
	END
