; opts: /T
; library: CWIN
; WINMAIN.ASM: the WinMain of a program that has only main(): EasyWin opens a window for it. It is not in the library's
; way when the program has its own WinMain.
_TEXT	SEGMENT	WORD PUBLIC 'CODE'
_TEXT	ENDS
_DATA	SEGMENT	WORD PUBLIC 'DATA'
_DATA	ENDS
_BSS	SEGMENT	WORD PUBLIC 'BSS'
_BSS	ENDS
DGROUP	GROUP	_DATA, _BSS

	EXTRN	__InitEasyWin:ABS		; brings in EASYWIN
LCODE	=	0				; 1 where functions are far
LDATA	=	0				; 1 where data pointers are far
IFDEF __COMPACT__
LDATA	=	1
ENDIF
IFDEF __LARGE__
LDATA	=	1
LCODE	=	1
	EXTRN	_main:FAR
ELSE
IFDEF __MEDIUM__
LCODE	=	1
	EXTRN	_main:FAR
ELSE
	EXTRN	_main:NEAR
ENDIF
ENDIF
_DATA	SEGMENT
	EXTRN	_environ:WORD, __argv:WORD, __argc:WORD
_DATA	ENDS

_TEXT	SEGMENT
	ASSUME	CS:_TEXT, DS:DGROUP
	PUBLIC	WINMAIN
IF LCODE
WINMAIN	LABEL	FAR
ELSE
WINMAIN	LABEL	NEAR
ENDIF
IF LCODE
	inc	bp				; so that Windows sees a far call
ENDIF
	push	bp
	mov	bp, sp
IF LDATA
	push	_environ+2
	push	_environ
	push	__argv+2
	push	__argv
ELSE
	push	_environ
	push	__argv
ENDIF
	push	__argc
	call	_main
	add	sp, 6+4*LDATA
	pop	bp
IF LCODE
	dec	bp
	retf	10
ELSE
	ret	10
ENDIF
_TEXT	ENDS
	END
