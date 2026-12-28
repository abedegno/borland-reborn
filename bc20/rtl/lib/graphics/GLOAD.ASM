; opts: /T
; library: GRAPHICS
; models: s
; GLOAD.ASM: tells the graphics library where its driver manager is, and to load drivers itself.

	EXTRN	__GRP_ovr:FAR

_DATA	SEGMENT	WORD PUBLIC 'DATA'
	PUBLIC	__BGI_ovr, __BGI_auto

__BGI_ovr	dd	__GRP_ovr	; BGIOVR's code
__BGI_auto	dw	1
_DATA	ENDS
	END
