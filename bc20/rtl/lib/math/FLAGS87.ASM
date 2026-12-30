; opts: /T
; library: MATH
; models: s c m l
; FLAGS8087@: a word for the state of the coprocessor.
	INCLUDE	CODERULE.ASI

IFDEF TC101
Code_Seg@
Code_EndS@
Data_Seg@
Data_EndS@
BSS_Seg@
BSS_EndS@
DGROUP	GROUP	_DATA, _BSS
ENDIF

BSS_Seg@
	PUBLIC	FLAGS8087@
FLAGS8087@	DW	?
BSS_EndS@
	END
