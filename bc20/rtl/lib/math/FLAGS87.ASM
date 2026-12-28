; opts: /T
; library: MATH
; models: s c m l
; FLAGS8087@: a word for the state of the coprocessor.
	INCLUDE	RULES.ASI

BSS_Seg@
	PUBLIC	FLAGS8087@
FLAGS8087@	DW	?
BSS_EndS@
	END
