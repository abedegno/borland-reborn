; opts: /mx
; DOSCALLS.ASM: DOS's file functions for FILEIO.C, which look first whether the right disk is in the drive when
; a computer has one floppy drive. The arguments are Pascal's: the first is pushed first, and the function
; takes them off. Errors are DOS's, negative, unless noted

	locals
DGROUP	group	_DATA, _BSS
_DATA	segment	word public 'DATA'
	extrn	_slash:byte
_DATA	ends
_BSS	segment	word public 'BSS'
	extrn	_cwd:byte, _currentdrive:word
_BSS	ends

	extrn	DOS:far, DOSFILE:far		; INT21.ASM
	extrn	CHANGEDISK:far			; FILEIO.C

_TEXT	segment	byte public 'CODE'
	assume	cs:_TEXT, ds:DGROUP
	public	DISKDELETE, DISKRENAME, DISKGETDTA, DISKSETDTA, DISKSETDRIVE, DISKGETDRIVE
	public	DISKMEDIA, DISKSETDIR, DISKGETDIR, DISKFIND, DISKISFILE, DISKOPEN
	public	DISKCLOSE, DISKREAD, DISKWRITE, DISKMAKEDIR, DISKSEEK

; Make sure that the right disk is in the drive that the path begins with. PATHSTART is the path's first two
; characters; without "x:" the current drive counts. On a computer with one floppy drive DOS uses it as A: and
; as B:, and keeps at 0:504h which of them it is now. When the other one is meant, CHANGEDISK asks for it.
; Carry: the disk was not changed. Keeps all registers
PATHSTART	=	4
FLOPPYNOW	=	504h		; 0: A:, 1: B:
NEEDDISK	proc	near
	push	bp
	mov	bp, sp
	push	bx
	push	cx
	push	dx
	push	si
	push	di
	push	ds
	push	es
	int	11h			; the equipment: bit 0 is a floppy drive, bits 6 and 7 how many more
	and	ax, 0c1h
	cmp	ax, 1
	jne	@@right
	mov	ax, [bp+PATHSTART]
	or	al, al
	je	@@right
	cmp	ah, ':'
	je	@@letter
	mov	ah, 19h		; the current drive
	call	DOS
	jmp	short @@compare
@@letter:
	and	al, 0dfh
	sub	al, 'A'
@@compare:
	cmp	al, 1
	ja	@@right
	xor	si, si
	mov	es, si
	mov	ah, es:[FLOPPYNOW]
	cmp	ah, al
	je	@@right
	push	es
	push	ax
	push	ax
	mov	ax, DGROUP
	mov	ds, ax
	call	CHANGEDISK
	or	ax, ax
	pop	ax
	pop	es
	je	@@failed
	mov	es:[FLOPPYNOW], al
	jmp	short @@right
@@failed:
	stc
	jmp	short @@leave
@@right:
	clc
@@leave:
	pop	es
	pop	ds
	pop	di
	pop	si
	pop	dx
	pop	cx
	pop	bx
	pop	bp
	ret	2
NEEDDISK	endp

; the same for the drive of the open file BX
NEEDHANDLEDISK	proc	near
	mov	ax, 4400h		; get the device information
	call	DOS
	test	dl, 80h
	jne	@@1
	and	dl, 3fh
	add	dl, 'A'
	mov	dh, ':'
	push	dx
	call	NEEDDISK
	jmp	short @@2
@@1:
	clc
@@2:
	ret
NEEDHANDLEDISK	endp

; open or create (AX) the file ds:dx. A device is closed again: error 5. Carry: error in AX
OPENDISKFILE	proc	near
	call	DOS
	jb	@@2
	push	ax
	push	bx
	push	dx
	mov	bx, ax
	mov	ax, 4400h		; get the device information
	call	DOS
	test	dl, 80h
	je	@@1
	test	dx, 0bh
	je	@@1
	mov	ah, 3eh		; close
	call	DOS
	pop	dx
	pop	bx
	pop	ax
	mov	ax, 5
	stc
	jmp	short @@2
@@1:
	pop	dx
	pop	bx
	pop	ax
	clc
@@2:
	ret
OPENDISKFILE	endp

; close the file BX
CLOSEFILE	proc	near
	mov	ah, 3eh		; close
	call	DOS
	ret
CLOSEFILE	endp

; int DISKDELETE(char far *name): 1 is an error
NAMEP	=	4
DISKDELETE	proc	near
	push	bp
	mov	bp, sp
	push	si
	push	di
	push	ds
	lds	bx, [bp+NAMEP]
	push	word ptr [bx]
	call	NEEDDISK
	jb	@@1
	mov	dx, bx
	mov	ah, 41h		; delete
	call	DOS
	jae	@@2
@@1:
	mov	ax, 1
	jmp	short @@3
@@2:
	xor	ax, ax
@@3:
	pop	ds
	pop	di
	pop	si
	pop	bp
	ret	4
DISKDELETE	endp

; int DISKRENAME(char far *to, char far *from): 1 is an error
FROMP	=	4
TOP	=	8
DISKRENAME	proc	near
	push	bp
	mov	bp, sp
	push	si
	push	di
	push	ds
	lds	dx, [bp+FROMP]
	les	di, [bp+TOP]
	push	word ptr es:[di]
	call	NEEDDISK
	jb	@@1
	mov	ah, 56h		; rename
	call	DOS
	jae	@@2
@@1:
	mov	ax, 1
	jmp	short @@3
@@2:
	xor	ax, ax
@@3:
	pop	ds
	pop	di
	pop	si
	pop	bp
	ret	8
DISKRENAME	endp

; int DISKATTRIBUTES(char far *name): 0 is an error. Not used
NAMEP	=	4
DISKATTRIBUTES	proc	near
	push	bp
	mov	bp, sp
	push	si
	push	di
	push	ds
	lds	bx, [bp+NAMEP]
	push	word ptr [bx]
	call	NEEDDISK
	jb	@@1
	mov	dx, bx
	mov	ax, 4300h		; get attributes
	call	DOS
	jae	@@2
@@1:
	xor	ax, ax
	jmp	short @@3
@@2:
	mov	ax, cx
@@3:
	pop	ds
	pop	di
	pop	si
	pop	bp
	ret	4
DISKATTRIBUTES	endp

; void DISKGETDTA(void far * far *dta)
DTAP	=	4
DISKGETDTA	proc	near
	push	bp
	mov	bp, sp
	push	si
	push	di
	push	ds
	mov	ah, 2fh		; get the DTA
	call	DOS
	mov	ax, bx
	push	ds
	lds	bx, [bp+DTAP]
	mov	[bx], ax
	mov	[bx+2], es
	pop	ds
	pop	ds
	pop	di
	pop	si
	pop	bp
	ret	4
DISKGETDTA	endp

; void DISKSETDTA(void far *dta)
DTAP	=	4
DISKSETDTA	proc	near
	push	bp
	mov	bp, sp
	push	si
	push	di
	push	ds
	push	ds
	lds	dx, [bp+DTAP]
	mov	ah, 1ah		; set the DTA
	call	DOS
	pop	ds
	pop	ds
	pop	di
	pop	si
	pop	bp
	ret	4
DISKSETDTA	endp

; int DISKSETDRIVE(char drive): -15 is an error
DRIVE	=	4
DISKSETDRIVE	proc	near
	push	bp
	mov	bp, sp
	push	si
	push	di
	push	ds
	mov	dl, [bp+DRIVE]
	cmp	dl, 'a'
	jb	@@1
	sub	dl, 20h
@@1:
	mov	dh, ':'
	cmp	dl, 'A'
	jb	@@2
	push	dx
	call	NEEDDISK
	jb	@@2
	mov	ah, 1ch		; information about the drive
	push	dx
	sub	dl, 40h
	call	DOS
	pop	dx
	cmp	al, 0ffh
	je	@@2
	push	dx
	call	NEEDDISK
	jb	@@2
	sub	dl, 41h
	mov	ah, 0eh		; select the drive
	call	DOS
	xor	ax, ax
	jmp	short @@3
@@2:
	mov	ax, 0fff1h
@@3:
	pop	ds
	pop	di
	pop	si
	pop	bp
	ret	2
DISKSETDRIVE	endp

; char DISKGETDRIVE(void): the letter of the current drive
DISKGETDRIVE	proc	near
	push	si
	push	di
	push	ds
	mov	ah, 19h		; the current drive
	call	DOS
	add	al, 41h
	pop	ds
	pop	di
	pop	si
	ret
DISKGETDRIVE	endp

; int DISKMEDIA(char drive): the media byte of the disk (in AL); -15 is an error
DRIVE	=	4
DISKMEDIA	proc	near
	push	bp
	mov	bp, sp
	push	si
	push	di
	push	ds
	mov	dl, [bp+DRIVE]
	cmp	dl, 'a'
	jb	@@1
	sub	dl, 20h
@@1:
	mov	dh, ':'
	cmp	dl, 'A'
	jb	@@2
	push	dx
	call	NEEDDISK
	jb	@@2
	mov	ah, 1ch		; information about the drive
	push	dx
	sub	dl, 40h
	call	DOS
	pop	dx
	cmp	al, 0ffh
	je	@@2
	sub	dl, 40h
	mov	ah, 1ch		; information about the drive
	push	ds
	call	DOS
	mov	dx, [bx]
	pop	ds
	cmp	al, 0ffh
	je	@@2
	mov	ax, dx
	jmp	short @@3
@@2:
	mov	ax, 0fff1h
@@3:
	pop	ds
	pop	di
	pop	si
	pop	bp
	ret	2
DISKMEDIA	endp

; AX = the end of the text ds:ax
ENDOFTEXT	proc	near
	push	di
	push	ds
	pop	es
	mov	di, ax
	cld
	xor	al, al
	mov	cx, 0ffffh
	repne scasb
	dec	di
	mov	ax, di
	pop	di
	ret
ENDOFTEXT	endp

; zero flag: AL is \ or /
ISSLASH	proc	near
	cmp	al, '\'
	je	@@1
	cmp	al, '/'
@@1:
	ret
ISSLASH	endp

; int DISKSETDIR(char far *path): a \ at the end does not matter
PATHP	=	4
DISKSETDIR	proc	near
	push	bp
	mov	bp, sp
	push	si
	push	di
	push	ds
	lds	ax, [bp+PATHP]
	push	ax
	call	ENDOFTEXT
	pop	dx
	dec	ax
	mov	di, ax
	cmp	di, dx
	jbe	@@1
	mov	al, [di]
	call	ISSLASH
	jne	@@1
	cmp	byte ptr [di-1], ':'
	jne	@@2
@@1:
	inc	di
@@2:
	mov	cl, [di]
	mov	byte ptr [di], 0
	mov	bx, dx
	push	word ptr [bx]
	call	NEEDDISK
	mov	ax, 1
	jb	@@3
	mov	ah, 3bh		; change the directory
	call	DOS
	jb	@@3
	xor	ax, ax
	jmp	short @@4
@@3:
	neg	ax
@@4:
	mov	[di], cl
	pop	ds
	pop	di
	pop	si
	pop	bp
	ret	4
DISKSETDIR	endp

; CLEANPATH(char far *path): capitals, and _slash for \ and /
PATHP	=	4
CLEANPATH	proc	near
	push	bp
	mov	bp, sp
	push	si
	push	di
	push	ds
	lds	bx, [bp+PATHP]
@@1:
	mov	al, [bx]
	or	al, al
	je	@@4
	call	ISSLASH
	jne	@@2
	mov	al, _slash
	mov	[bx], al
	jmp	short @@3
@@2:
	cmp	al, 'a'
	jb	@@3
	cmp	al, 'z'
	ja	@@3
	sub	al, 20h
@@3:
	inc	bx
	jmp	@@1
@@4:
	pop	ds
	pop	di
	pop	si
	pop	bp
	ret	4
CLEANPATH	endp

; int DISKGETDIR(char drive, char far *path): the current directory, with the drive before it and a \ after
; it. Drive 0 is the current one. _cwd remembers the last answer
PATHP	=	4
DRIVE	=	8
DISKGETDIR	proc	near
	push	bp
	mov	bp, sp
	push	si
	push	di
	push	ds
	les	di, [bp+PATHP]
	mov	byte ptr es:[di], 0
	mov	al, [bp+DRIVE]
	or	al, al
	jne	@@1
	mov	ah, 19h		; the current drive
	call	DOS
	add	al, 41h
@@1:
	mov	dl, al
	mov	ah, ':'
	push	ax
	call	NEEDDISK
	mov	ax, 1
	jb	@@5
	mov	si, offset DGROUP:_cwd
	cmp	dl, byte ptr _currentdrive
	je	@@2
	mov	byte ptr _currentdrive, dl
	push	dx
	sub	dl, 40h
	mov	ah, 47h		; get the current directory
	call	DOS
	pop	dx
	jb	@@5
@@2:
	add	di, 3
	push	di
	cld
@@3:
	lodsb
	stosb
	or	al, al
	je	@@4
	jmp	@@3
@@4:
	pop	di
	sub	di, 3
	mov	[di], dl
	mov	word ptr [di+1], 5c3ah
	push	ds
	push	di
	call	CLEANPATH
	mov	ax, di
	call	ENDOFTEXT
	mov	di, ax
	mov	al, [di-1]
	call	ISSLASH
	mov	ax, 0
	je	@@6
	mov	al, _slash
	mov	ah, 0
	mov	[di], ax
	jmp	short @@6
@@5:
	neg	ax
@@6:
	pop	ds
	pop	di
	pop	si
	pop	bp
	ret	6
DISKGETDIR	endp

; int DISKFIND(char far *pattern, char next, int attributes)
ATTRIBUTES	=	4
NEXT	=	6
PATTERNP	=	8
DISKFIND	proc	near
	push	bp
	mov	bp, sp
	push	si
	push	di
	push	ds
	lds	bx, [bp+PATTERNP]
	mov	ah, [bp+NEXT]
	or	ah, ah
	jne	@@1
	push	word ptr [bx]
	call	NEEDDISK
	mov	ax, 1
	jb	@@2
@@1:
	mov	dx, bx
	mov	cx, [bp+ATTRIBUTES]
	add	ah, 4eh
	call	DOS
	jb	@@2
	xor	ax, ax
	jmp	short @@3
@@2:
	neg	ax
@@3:
	pop	ds
	pop	di
	pop	si
	pop	bp
	ret	8
DISKFIND	endp

; int DISKISFILE(char far *name): 1 when it can be opened and is not a device
NAMEP	=	4
DISKISFILE	proc	near
	push	bp
	mov	bp, sp
	push	si
	push	di
	push	ds
	lds	bx, [bp+NAMEP]
	push	word ptr [bx]
	call	NEEDDISK
	jb	@@2
	mov	dx, bx
	mov	ax, 3d00h		; open for reading
	call	OPENDISKFILE
	jb	@@2
	mov	bx, ax
	mov	ax, 4400h		; get the device information
	call	DOS
	test	dl, 80h
	je	@@1
	call	CLOSEFILE
	jmp	short @@2
@@1:
	call	CLOSEFILE
	mov	ax, 1
	jmp	short @@3
@@2:
	xor	ax, ax
@@3:
	pop	ds
	pop	di
	pop	si
	pop	bp
	ret	4
DISKISFILE	endp

; int DISKISDIR(char far *path): 1 when the path without its last character is a directory: goes there and
; back again. Not used
OLDDIR	=	2
PATHP	=	72
DISKISDIR	proc	near
	sub	sp, 44h
	push	bp
	mov	bp, sp
	push	si
	push	di
	push	ds
	lds	bx, [bp+PATHP]
	push	word ptr [bx]
	call	NEEDDISK
	jb	@@5
	mov	ax, [bx]
	cmp	ah, ':'
	je	@@1
	mov	ah, 19h		; the current drive
	call	DOS
	add	al, 41h
	mov	ah, ':'
@@1:
	push	ss
	pop	ds
	mov	[bp+OLDDIR], ax
	mov	byte ptr [bp+OLDDIR+2], 5ch
	lea	si, [bp+OLDDIR+3]
	mov	dl, al
	sub	dl, 40h
	mov	ah, 47h		; get the current directory
	call	DOS
	jb	@@5
	lds	dx, [bp+PATHP]
	mov	ax, dx
	call	ENDOFTEXT
	dec	ax
	mov	bx, ax
	cmp	byte ptr [bx], ':'
	je	@@4
	mov	al, [bx]
	call	ISSLASH
	jne	@@2
	cmp	bx, dx
	je	@@4
	cmp	byte ptr [bx-1], ':'
	je	@@4
@@2:
	push	word ptr [bx]
	mov	al, [bx]
	call	ISSLASH
	jne	@@3
	mov	byte ptr [bx], 0
@@3:
	mov	ah, 3bh		; change the directory
	call	DOS
	pop	word ptr [bx]
	jb	@@5
	push	ss
	pop	ds
	lea	dx, [bp+OLDDIR]
	mov	ah, 3bh		; change the directory
	call	DOS
@@4:
	mov	ax, 1
	jmp	short @@6
@@5:
	xor	ax, ax
@@6:
	pop	ds
	pop	di
	pop	si
	pop	bp
	add	sp, 44h
	ret	4
DISKISDIR	endp

; int DISKOPEN(char far *name, int mode): mode 0 reads, 1 writes, 2 both; 1 and 2 create the file when it is
; not there; 3 creates it always
MODE	=	4
NAMEP	=	6
DISKOPEN	proc	near
	push	bp
	mov	bp, sp
	push	si
	push	di
	push	ds
	lds	bx, [bp+NAMEP]
	push	word ptr [bx]
	call	NEEDDISK
	mov	ax, 1
	jb	@@2
	mov	dx, bx
	mov	al, [bp+MODE]
	cmp	al, 3
	je	@@1
	mov	ah, 3dh		; open
	call	OPENDISKFILE
	jae	@@3
	cmp	ax, 2
	jne	@@2
@@1:
	cmp	byte ptr [bp+MODE], 0
	je	@@2
	xor	cx, cx
	mov	ah, 3ch		; create
	call	DOS
	jae	@@3
@@2:
	neg	ax
@@3:
	pop	ds
	pop	di
	pop	si
	pop	bp
	ret	6
DISKOPEN	endp

; void DISKCLOSE(int handle)
HANDLE	=	4
DISKCLOSE	proc	near
	push	bp
	mov	bp, sp
	push	si
	push	di
	push	ds
	mov	bx, [bp+HANDLE]
	call	NEEDHANDLEDISK
	jb	@@1
	call	CLOSEFILE
@@1:
	pop	ds
	pop	di
	pop	si
	pop	bp
	ret	2
DISKCLOSE	endp

; int DISKREAD(int handle, void far *buffer, unsigned count)
COUNT	=	4
BUFFERP	=	6
HANDLE	=	10
DISKREAD	proc	near
	push	bp
	mov	bp, sp
	push	si
	push	di
	push	ds
	mov	bx, [bp+HANDLE]
	call	NEEDHANDLEDISK
	mov	ax, 0fffbh
	jb	@@1
	mov	cx, [bp+COUNT]
	lds	dx, [bp+BUFFERP]
	mov	ah, 3fh		; read
	call	DOSFILE
	jae	@@1
	neg	ax
@@1:
	pop	ds
	pop	di
	pop	si
	pop	bp
	ret	8
DISKREAD	endp

; int DISKWRITE(int handle, void far *buffer, unsigned count)
COUNT	=	4
BUFFERP	=	6
HANDLE	=	10
DISKWRITE	proc	near
	push	bp
	mov	bp, sp
	push	si
	push	di
	push	ds
	mov	bx, [bp+HANDLE]
	call	NEEDHANDLEDISK
	mov	ax, 0fffbh
	jb	@@1
	mov	cx, [bp+COUNT]
	lds	dx, [bp+BUFFERP]
	mov	ah, 40h		; write
	call	DOSFILE
	jae	@@1
	neg	ax
@@1:
	pop	ds
	pop	di
	pop	si
	pop	bp
	ret	8
DISKWRITE	endp

; int DISKMAKEDIR(char far *path): 1 is an error
PATHP	=	4
DISKMAKEDIR	proc	near
	push	bp
	mov	bp, sp
	push	si
	push	di
	push	ds
	lds	bx, [bp+PATHP]
	push	word ptr [bx]
	call	NEEDDISK
	jb	@@1
	mov	dx, bx
	mov	ah, 39h		; make a directory
	call	DOS
	jae	@@2
@@1:
	mov	ax, 1
	jmp	short @@3
@@2:
	xor	ax, ax
@@3:
	pop	ds
	pop	di
	pop	si
	pop	bp
	ret	4
DISKMAKEDIR	endp

; long DISKSEEK(int handle, long offset, int from)
WHENCE	=	4
OFFLOW	=	6
OFFHIGH	=	8
HANDLE	=	10
DISKSEEK	proc	near
	push	bp
	mov	bp, sp
	push	si
	push	di
	push	ds
	mov	bx, [bp+HANDLE]
	call	NEEDHANDLEDISK
	jb	@@1
	mov	dx, [bp+OFFLOW]
	mov	cx, [bp+OFFHIGH]
	mov	al, [bp+WHENCE]
	mov	ah, 42h		; seek
	call	DOS
@@1:
	pop	ds
	pop	di
	pop	si
	pop	bp
	ret	8
DISKSEEK	endp

_TEXT	ends
	end
