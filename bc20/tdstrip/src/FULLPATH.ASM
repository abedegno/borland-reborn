; opts: /MX
; FULLPATH.ASM: fullPath(), a file name with its drive and directories
	TITLE	fullPath

DOS		EQU	21h
CURRENT_DRIVE	EQU	19h		; DOS: gives al, 0 for A:
CURRENT_DIR	EQU	47h		; DOS: drive dl (1 for A:) to ds:si, without the first \
BACKSLASH	EQU	'\'

_TEXT	SEGMENT	BYTE PUBLIC 'CODE'
	ASSUME	cs:_TEXT

;----------------------------------------------------------------------------
; void far pascal fullPath(char far *name, char far *path)
;
; Writes name to path as D:\DIR\FILE in capitals: with the current drive and directory when it
; has none, and with . and .. worked out. path needs room for the longest path there is.
;
; bug: returns with "ret 4", though its arguments take 8 bytes. The callers take sp back from bp when
; they end, so nothing comes of it.
;----------------------------------------------------------------------------
	PUBLIC	FULLPATH
FULLPATH PROC	FAR
name_	EQU	DWORD PTR [bp+10]
path_	EQU	DWORD PTR [bp+6]
	push	bp
	mov	bp, sp
	push	ds
	push	si
	push	di
	cld
	les	di, name_		; cx = the end of name
	xor	al, al
	mov	cx, -1
	repne scasb
	not	cx
	dec	cx
	lds	si, name_
	add	cx, si
	les	di, path_

	lodsw				; does it start with a drive?
	cmp	si, cx
	ja	noDrive
	cmp	ah, ':'
	jne	noDrive
	cmp	al, 'a'
	jb	putDrive
	cmp	al, 'z'
	ja	putDrive
	sub	al, 'a'-'A'
	jmp	SHORT putDrive
noDrive:
	dec	si
	dec	si
	mov	ah, CURRENT_DRIVE
	int	DOS
	add	al, 'A'
	mov	ah, ':'
putDrive:
	stosw
	cmp	si, cx			; and then with a \?
	je	addDirectory
	cmp	BYTE PTR [si], BACKSLASH
	je	putRest
addDirectory:
	sub	al, 'A'-1		; al still has the drive's letter
	mov	dl, al
	mov	al, BACKSLASH
	stosb
	push	si
	push	ds
	mov	ah, CURRENT_DIR
	mov	si, di
	push	es
	pop	ds
	int	DOS
	pop	ds
	pop	si
	jc	putRest
	cmp	BYTE PTR es:[di], 0	; the root: it has its \ already
	je	putRest
	push	cx
	mov	cx, -1
	xor	al, al
	repne scasb
	dec	di
	mov	al, BACKSLASH
	stosb
	pop	cx
putRest:
	sub	cx, si
	rep movsb
	xor	al, al
	stosb

; Go through path again and copy it onto itself, in capitals. At the end of each name, take out a
; . or .. just copied.
	lds	si, path_
	inc	si			; after the drive's letter
	mov	di, si
nextChar:
	lodsb
	or	al, al
	je	nameEnd
	cmp	al, BACKSLASH
	je	nameEnd
	cmp	al, 'a'
	jb	putChar
	cmp	al, 'z'
	ja	putChar
	sub	al, 'a'-'A'
putChar:
	stosb
	jmp	nextChar
nameEnd:
	cmp	WORD PTR [di-2], '.\'	; a \ and then a .
	jne	notDot
	dec	di			; \. goes
	dec	di
	jmp	SHORT nameDone
notDot:
	cmp	WORD PTR [di-2], '..'
	jne	nameDone
	cmp	BYTE PTR [di-3], BACKSLASH
	jne	nameDone
	sub	di, 3			; \.. goes, and the directory before it
	cmp	BYTE PTR [di-1], ':'
	je	nameDone
dropName:
	dec	di
	cmp	BYTE PTR [di], BACKSLASH
	jne	dropName
nameDone:
	or	al, al
	jne	putChar
	cmp	BYTE PTR [di-1], ':'	; only the drive is left
	jne	theEnd
	mov	al, BACKSLASH
	stosb
theEnd:
	xor	al, al
	stosb
	pop	di
	pop	si
	pop	ds
	pop	bp
	ret	4
FULLPATH ENDP
_TEXT	ENDS
	END
