; opts: /T
; library: MATH
; models: s c m l
; models30: s c m l h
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

IFDEF __HUGE__
_BSS	SEGMENT	WORD PUBLIC 'BSS'	; (there is no BSS_Seg@ in the huge model)
ELSE
BSS_Seg@
ENDIF
	PUBLIC	FLAGS8087@
FLAGS8087@	DW	?
_BSS	ENDS
	END
