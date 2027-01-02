; /* target: seg030 */
; /* place: DOSFILE_TEXT seg030:0000 */
; /* place: _BSS DS:9424 */
; /* opts: /mu */
; /* in 3.0: 1 at 0230 */
; DOSFILE.ASM: DOS's file functions. They look first whether the right disk is in the drive when a computer has
; one floppy drive. The arguments are pascal's; an address of a buffer may have a handle for its segment.
; Errors are DOS's, negative, unless noted. The functions are described for C in FILES.H.
; The installation program has its own version of this module: bc20/install/src/DOSCALLS.ASM

	locals
DGROUP	group	_DATA, _BSS
_DATA	segment	word public 'DATA'
	extrn	slash:byte			; SWITCHAR.C
_DATA	ends
_BSS	segment	word public 'BSS'
	extrn	lastDirectory:byte		; what currentDirectory got last, without drive
	extrn	lastDirectoryDrive:byte		; and for which drive
	public	sizeOfFile
sizeOfFile	dd	?		; what fileExists found
_BSS	ends


; the compiler has a function of this name, too; here it has one of its own in 3.0 (name inferred)
ifdef	BC30
OPEN_FILE	equ	<openDosFile>
endif

DOSFILE_TEXT	segment	byte public 'CODE'
	assume	cs:DOSFILE_TEXT, ds:DGROUP, ss:DGROUP
	public	loadFile, saveFile, deleteFile, renameFile, fileAttributes, GET_DTA
	public	SET_DTA, selectDrive, currentDrive, selectDirectory, currentDirectory, FIND_FILE
	public	fileExists, isDirectory, OPEN_FILE, CLOSE_FILE, readFile, writeFile
	public	seekFile

; Makes sure that the right disk is in the drive that the path begins with. PATHSTART is the path's first two
; characters; without "x:" the current drive counts. On a computer with one floppy drive DOS uses it as A: and
; as B:, and keeps in ONE_FLOPPY which of them it is now. When the other one is meant, askForDisk asks for it.
; Carry: the disk was not changed. Keeps all registers but AX
PATHSTART	=	6
FLOPPIES	=	0c1h		; INT 11h: there are floppy drives, and how many more than one
HAS_FLOPPY	=	1
BIOS_SEG	=	40h
ONE_FLOPPY	=	104h		; there (0050:0004): 0 or 1, the drive that DOS takes the only one for
needDisk	proc	far
	push	bp
	mov	bp, sp
	push	es
	push	ds
	push	di
	push	si
	push	dx
	push	cx
	push	bx
	int	11h
	and	ax, FLOPPIES
	cmp	ax, HAS_FLOPPY		; one drive
	jne	@@right
	mov	ax, [bp+PATHSTART]
	or	al, al
	je	@@right
	cmp	ah, ':'
	je	@@letter
	mov	ah, 19h		; the current drive
	call	far ptr DOS_CALL
	jmp	short @@compare
@@letter:
	and	al, 0dfh
	sub	al, 'A'
@@compare:
	cmp	al, 1
	ja	@@right
	mov	si, BIOS_SEG
	mov	es, si
	mov	ah, es:[ONE_FLOPPY]
	cmp	ah, al
	je	@@right
	push	es
	push	ax
	push	ax
	mov	ax, DGROUP
	mov	ds, ax
	call	far ptr askForDisk
	or	ax, ax
	pop	ax
	pop	es
	je	@@notInserted
	mov	es:[ONE_FLOPPY], al
	jmp	short @@right
@@notInserted:
	stc
	jmp	short @@leave
@@right:
	clc
@@leave:
	pop	bx
	pop	cx
	pop	dx
	pop	si
	pop	di
	pop	ds
	pop	es
	pop	bp
	ret	2
needDisk	endp

; the same for the drive of the open file BX. A device needs no disk
needDiskOfFile	proc	far
	push	bp
	mov	bp, sp
	mov	ax, 4400h		; get the device information
	call	far ptr DOS_CALL
	test	dl, 80h
	jne	@@noFile
	and	dl, 3fh
	add	dl, 'A'
	mov	dh, ':'
	push	dx
	call	needDisk
	jmp	short @@leave
@@noFile:
	clc
@@leave:
	pop	bp
	ret
needDiskOfFile	endp

; opens or creates (AX) the file ds:dx. The console and the clock are closed again: error 5,
; access denied.
; Carry: error in AX
openFile	proc	near
	call	far ptr DOS_CALL
	jb	@@leave
	push	ax
	push	bx
	push	dx
	mov	bx, ax
	mov	ax, 4400h		; get the device information
	call	far ptr DOS_CALL
	test	dl, 80h
	je	@@ordinary
	test	dx, 0bh
	je	@@ordinary
	mov	ah, 3eh		; close
	call	far ptr DOS_CALL
	pop	dx
	pop	bx
	pop	ax
	mov	ax, 5
	stc
	jmp	short @@leave
@@ordinary:
	pop	dx
	pop	bx
	pop	ax
	clc
@@leave:
	ret
openFile	endp

; closes the file BX
closeFile	proc	near
	mov	ah, 3eh		; close
	call	far ptr DOS_CALL
	ret
closeFile	endp

; int loadFile(char far *name, unsigned size, unsigned far *read, void far *buffer): the beginning of a file, SIZE
; bytes at most. 0; 1 it cannot be opened, 2 it cannot be read. Not used
BUFFER	=	6
READP	=	0ah
SIZE_	=	0eh
NAMEP	=	10h
loadFile	proc	far
	push	bp
	mov	bp, sp
	push	si
	push	di
	push	ds
	push	ds
	lds	bx, [bp+NAMEP]
	push	word ptr [bx]
	call	needDisk
	jb	@@noFile
	mov	dx, bx
	mov	ax, 3d00h		; open for reading
	call	openFile
	pop	ds
	jae	@@read
@@noFile:
	mov	ax, 1
	jmp	short @@leave
@@read:
	push	ax
	push	word ptr [bp+BUFFER+2]
	push	word ptr [bp+BUFFER]
	call	far ptr farAddress
	pop	bx
	push	ds
	mov	ds, dx
	mov	dx, ax
	mov	cx, [bp+SIZE_]
	mov	ah, 3fh		; read
	call	far ptr DOS_CALL
	pop	ds
	jae	@@done
	call	closeFile
	mov	ax, 2
	jmp	short @@leave
@@done:
	lds	di, [bp+READP]
	mov	[di], ax
	call	closeFile
	xor	ax, ax
@@leave:
	pop	ds
	pop	di
	pop	si
	pop	bp
	ret	0eh
loadFile	endp

; int saveFile(char far *name, unsigned size, void far *buffer): a new file. 0; 1 it cannot be created, 2 not
; everything could be written, 3 it cannot be closed. A device may take one byte less. Not used
BUFFER	=	6
SIZE_	=	0ah
NAMEP	=	0ch
saveFile	proc	far
	push	bp
	mov	bp, sp
	push	si
	push	di
	push	ds
	push	ds
	lds	bx, [bp+NAMEP]
	push	word ptr [bx]
	call	needDisk
	jb	@@noFile
	mov	dx, bx
	xor	cx, cx
	mov	ah, 3ch		; create
	call	openFile
	pop	ds
	jae	@@write
@@noFile:
	mov	ax, 1
	jmp	short @@leave
@@write:
	push	ax
	push	word ptr [bp+BUFFER+2]
	push	word ptr [bp+BUFFER]
	call	far ptr farAddress
	mov	ds, dx
	mov	dx, ax
	mov	cx, [bp+SIZE_]
	pop	bx
	mov	ah, 40h		; write
	call	far ptr DOS_CALL
	jb	@@failed
	sub	cx, ax
	je	@@close
	dec	cx
	jne	@@failed
	mov	ax, 4400h		; get the device information
	call	far ptr DOS_CALL
	test	dl, 80h
	jne	@@close
@@failed:
	call	closeFile
	mov	ax, 2
	jmp	short @@leave
@@close:
	call	closeFile
	jae	@@done
	mov	ax, 3
	jmp	short @@leave
@@done:
	xor	ax, ax
@@leave:
	pop	ds
	pop	di
	pop	si
	pop	bp
	ret	0ah
saveFile	endp

; int deleteFile(char far *name): 1 is an error
NAMEP	=	6
deleteFile	proc	far
	push	bp
	mov	bp, sp
	push	si
	push	di
	push	ds
	lds	bx, [bp+NAMEP]
	push	word ptr [bx]
	call	needDisk
	jb	@@failed
	mov	dx, bx
	mov	ah, 41h		; delete
	call	far ptr DOS_CALL
	jae	@@done
@@failed:
	mov	ax, 1
	jmp	short @@leave
@@done:
	xor	ax, ax
@@leave:
	pop	ds
	pop	di
	pop	si
	pop	bp
	ret	4
deleteFile	endp

; int renameFile(char far *to, char far *from): 1 is an error
FROMP	=	6
TOP	=	0ah
renameFile	proc	far
	push	bp
	mov	bp, sp
	push	si
	push	di
	push	ds
	lds	dx, [bp+FROMP]
	les	di, [bp+TOP]
	push	word ptr es:[di]
	call	needDisk
	jb	@@failed
	mov	ah, 56h		; rename
	call	far ptr DOS_CALL
	jae	@@done
@@failed:
	mov	ax, 1
	jmp	short @@leave
@@done:
	xor	ax, ax
@@leave:
	pop	ds
	pop	di
	pop	si
	pop	bp
	ret	8
renameFile	endp

; int fileAttributes(char far *name): 0 is an error, too
NAMEP	=	6
fileAttributes	proc	far
	push	bp
	mov	bp, sp
	push	si
	push	di
	push	ds
	lds	bx, [bp+NAMEP]
	push	word ptr [bx]
	call	needDisk
	jb	@@failed
	mov	dx, bx
	mov	ax, 4300h		; get the attributes
	call	far ptr DOS_CALL
	jae	@@done
@@failed:
	xor	ax, ax
	jmp	short @@leave
@@done:
	mov	ax, cx
@@leave:
	pop	ds
	pop	di
	pop	si
	pop	bp
	ret	4
fileAttributes	endp

; void GET_DTA(void far * far *dta)
DTAP	=	6
GET_DTA	proc	far
	push	bp
	mov	bp, sp
	push	si
	push	di
	push	ds
	mov	ah, 2fh		; get the DTA
	call	far ptr DOS_CALL
	mov	ax, bx
	lds	bx, [bp+DTAP]
	mov	[bx], ax
	mov	[bx+2], es
	pop	ds
	pop	di
	pop	si
	pop	bp
	ret	4
GET_DTA	endp

; void SET_DTA(void far *dta)
DTAP	=	6
SET_DTA	proc	far
	push	bp
	mov	bp, sp
	push	ds
	lds	dx, [bp+DTAP]
	mov	ah, 1ah		; set the DTA
	call	far ptr DOS_CALL
	pop	ds
	pop	bp
	ret	4
SET_DTA	endp

; int selectDrive(char drive): -15 is an error
DRIVE	=	6
selectDrive	proc	far
	push	bp
	mov	bp, sp
	push	si
	push	di
	push	ds
	mov	dl, [bp+DRIVE]
	cmp	dl, 'a'
	jb	@@capital
	sub	dl, 20h
@@capital:
	mov	dh, ':'
	cmp	dl, 'A'
	jb	@@failed
	mov	ah, 1ch		; information about the drive
	push	dx
	sub	dl, 40h
	call	far ptr DOS_CALL
	pop	dx
	cmp	al, 0ffh
	je	@@failed
	push	dx
	call	needDisk
	jb	@@failed
	sub	dl, 'A'
	mov	ah, 0eh		; select the drive
	call	far ptr DOS_CALL
	xor	ax, ax
	jmp	short @@leave
@@failed:
	mov	ax, -15
@@leave:
	pop	ds
	pop	di
	pop	si
	pop	bp
	ret	2
selectDrive	endp

; char currentDrive(void): its letter
currentDrive	proc	far
	push	bp
	mov	bp, sp
	mov	ah, 19h		; the current drive
	call	far ptr DOS_CALL
	add	al, 'A'
	pop	bp
	ret
currentDrive	endp

; AX = the end of the text ds:ax
endOfText	proc	near
	push	di
	push	ds
	pop	es
	mov	di, ax
	cld
	xor	al, al
	mov	cx, 0FFFFh
	repne	scasb
	dec	di
	mov	ax, di
	pop	di
	ret
endOfText	endp

; zero flag: AL is \ or /
compareSlash	proc	near
	cmp	al, '\'
	je	@@leave
	cmp	al, '/'
@@leave:
	ret
compareSlash	endp

; int selectDirectory(char far *path): a slash at the end does not matter. Below 0 is an error
PATHP	=	6
selectDirectory	proc	far
	push	bp
	mov	bp, sp
	push	si
	push	di
	push	ds
	push	es
	lds	ax, [bp+PATHP]
	push	ax
	call	endOfText
	pop	dx
	dec	ax
	mov	di, ax
	cmp	di, dx
	jbe	@@keepSlash
	mov	al, [di]
	call	compareSlash
	jne	@@keepSlash
	cmp	byte ptr [di-1], ':'
	jne	@@cut
@@keepSlash:
	inc	di
@@cut:
	mov	cl, [di]
	mov	byte ptr [di], 0
	mov	bx, dx
	push	word ptr [bx]
	call	needDisk
	mov	ax, 1
	jb	@@failed
	mov	ah, 3bh		; change the directory
	call	far ptr DOS_CALL
	jb	@@failed
	xor	ax, ax
	jmp	short @@leave
@@failed:
	neg	ax
@@leave:
	mov	[di], cl
	pop	es
	pop	ds
	pop	di
	pop	si
	pop	bp
	ret	4
selectDirectory	endp

; void cleanPath(char far *path): capitals, and `slash` for \ and /. DS has the path's segment, so
; `slash` is reached through SS
PATHP	=	6
cleanPath	proc	far
	push	bp
	mov	bp, sp
	push	si
	push	di
	push	ds
	push	es
	lds	bx, [bp+PATHP]
@@next:
	mov	al, [bx]
	or	al, al
	je	@@leave
	call	compareSlash
	jne	@@letter
	mov	al, ss:slash
	jmp	short @@store
@@letter:
	cmp	al, 'a'
	jb	@@skip
	cmp	al, 'z'
	ja	@@skip
	sub	al, 20h
@@store:
	mov	[bx], al
@@skip:
	inc	bx
	jmp	@@next
@@leave:
	pop	es
	pop	ds
	pop	di
	pop	si
	pop	bp
	ret	4
cleanPath	endp

; int currentDirectory(char drive, char *to), in 3.0 char far *to: the current directory, with the drive before it and a slash
; after it. Drive 0 is the current one. lastDirectory remembers the answer for lastDirectoryDrive.
; Below 0 is an error. bug (read, not run): lastDirectoryDrive is set before DOS is asked.  When DOS fails, for a drive without
; a disk, the next call for that drive gives the directory of the drive before it, without an error
TO	=	6
ifdef	BC30
DRIVE	=	0ah
else
DRIVE	=	8
endif
currentDirectory	proc	far
	push	bp
	mov	bp, sp
	push	si
	push	di
	push	ds
	push	es
ifdef	BC30
	les	di, [bp+TO]
	mov	byte ptr es:[di], 0
else
	mov	di, [bp+TO]
	mov	byte ptr [di], 0
endif
	mov	al, [bp+DRIVE]
	or	al, al
	jne	@@haveDrive
	mov	ah, 19h		; the current drive
	call	far ptr DOS_CALL
	add	al, 'A'
@@haveDrive:
	mov	dl, al
	mov	ah, ':'
	push	ax
	call	needDisk
	mov	ax, 1
	jb	@@failed
	mov	si, offset DGROUP:lastDirectory
	cmp	dl, ss:lastDirectoryDrive
	je	@@known
	mov	ss:lastDirectoryDrive, dl
	push	dx
	sub	dl, 40h
	mov	ah, 47h		; get the current directory
	call	far ptr DOS_CALL
	pop	dx
	jb	@@failed
@@known:
	push	di
	add	di, 3
ifndef	BC30
	push	ds
	pop	es
endif
	cld
@@next:
	lodsb
	stosb
	or	al, al
	je	@@copied
	jmp	@@next
@@copied:
	pop	di
ifdef	BC30
	mov	es:[di], dl
	mov	word ptr es:[di+1], '\:'
	push	es
	push	di
	call	cleanPath
	cld
	xor	al, al
	mov	cx, -1
	repne	scasb
	dec	di
	mov	al, es:[di-1]
else
	mov	[di], dl
	mov	word ptr [di+1], '\:'
	push	ds
	push	di
	call	cleanPath
	mov	ax, di
	call	endOfText
	mov	di, ax
	mov	al, [di-1]
endif
	call	compareSlash
	mov	ax, 0
	je	@@leave
	mov	al, ss:slash
	mov	ah, 0
ifdef	BC30
	mov	es:[di], ax
else
	mov	[di], ax
endif
	jmp	short @@leave
@@failed:
	neg	ax
@@leave:
	pop	es
	pop	ds
	pop	di
	pop	si
	pop	bp
ifdef	BC30
	ret	6
else
	ret	4
endif
currentDirectory	endp

; int FIND_FILE(char far *pattern, char next, int attributes): 0, or DOS's error, negative
ATTRIBUTES	=	6
NEXT	=	8
PATTERNP	=	0ah
FIND_FILE	proc	far
	push	bp
	mov	bp, sp
	push	si
	push	di
	push	ds
	push	es
	lds	bx, [bp+PATTERNP]
	mov	ah, [bp+NEXT]
	or	ah, ah
	jne	@@find
	push	word ptr [bx]
	call	needDisk
	mov	ax, 1
	jb	@@failed
@@find:
	mov	dx, bx
	mov	cx, [bp+ATTRIBUTES]
	add	ah, 4eh
	call	far ptr DOS_CALL
	jb	@@failed
	xor	ax, ax
	jmp	short @@leave
@@failed:
	neg	ax
@@leave:
	pop	es
	pop	ds
	pop	di
	pop	si
	pop	bp
	ret	8
FIND_FILE	endp

; int fileExists(char far *name): 1 when it can be opened and is not a device; its size is in sizeOfFile then
NAMEP	=	6
fileExists	proc	far
	push	bp
	mov	bp, sp
	push	si
	push	di
	push	ds
	push	es
	xor	ax, ax
	mov	ss:word ptr sizeOfFile, ax
	mov	ss:word ptr sizeOfFile+2, ax
	lds	bx, [bp+NAMEP]
	push	word ptr [bx]
	call	needDisk
	jb	@@no
	mov	dx, bx
	mov	ax, 3d00h		; open for reading
	call	openFile
	jb	@@no
	mov	bx, ax
	mov	ax, 4400h		; get the device information
	call	far ptr DOS_CALL
	test	dl, 80h
	je	@@file
	call	closeFile
	jmp	short @@no
@@file:
	mov	ax, DGROUP
	mov	ds, ax
	mov	ax, 4202h		; to the end
	xor	cx, cx
	xor	dx, dx
	call	far ptr DOS_CALL
	jb	@@close
	mov	ss:word ptr sizeOfFile, ax
	mov	ss:word ptr sizeOfFile+2, dx
@@close:
	call	closeFile
	mov	ax, 1
	jmp	short @@leave
@@no:
	xor	ax, ax
@@leave:
	pop	es
	pop	ds
	pop	di
	pop	si
	pop	bp
	ret	4
fileExists	endp

; int isDirectory(char far *name): tries to make it the current one, and goes back. A slash at the end does not
; matter
NAMEP	=	6
HERE	=	-44h			; where to go back to: drive, colon, slash, the directory from DOS
isDirectory	proc	far
	push	bp
	mov	bp, sp
	sub	sp, 44h
	push	si
	push	di
	push	ds
	push	es
	lds	bx, [bp+NAMEP]
	push	word ptr [bx]
	call	needDisk
	jb	@@no
	mov	ax, [bx]
	cmp	ah, ':'
	je	@@haveDrive
	mov	ah, 19h		; the current drive
	call	far ptr DOS_CALL
	add	al, 'A'
	mov	ah, ':'
@@haveDrive:
	push	ss
	pop	ds
	mov	[bp+HERE], ax
	mov	byte ptr [bp+HERE+2], '\'
	lea	si, [bp+HERE+3]
	mov	dl, al
	sub	dl, 40h
	mov	ah, 47h		; get the current directory
	call	far ptr DOS_CALL
	jb	@@no
	lds	dx, [bp+NAMEP]
	mov	ax, dx
	call	endOfText
	dec	ax
	mov	bx, ax
	cmp	byte ptr [bx], ':'
	je	@@yes
	mov	al, [bx]
	call	compareSlash
	jne	@@tryIt
	cmp	bx, dx
	je	@@yes
	cmp	byte ptr [bx-1], ':'
	je	@@yes
@@tryIt:
	push	word ptr [bx]
	mov	al, [bx]
	call	compareSlash
	jne	@@cut
	mov	byte ptr [bx], 0
@@cut:
	mov	ah, 3bh		; change the directory
	call	far ptr DOS_CALL
	pop	word ptr [bx]
	jb	@@no
	push	ss
	pop	ds
	lea	dx, [bp+HERE]
	mov	ah, 3bh		; change the directory
	call	far ptr DOS_CALL
@@yes:
	mov	ax, 1
	jmp	short @@leave
@@no:
	xor	ax, ax
@@leave:
	pop	es
	pop	ds
	pop	di
	pop	si
	mov	sp, bp
	pop	bp
	ret	4
isDirectory	endp

; int OPEN_FILE(char far *name, int mode): the handle, or DOS's error, negative. MODE is DOS's: 0 read, 1 write,
; 2 both. For 1 and 2 a file that is not there is created; 3 creates always. 3.0 has 4: both, and nothing is created
MODE_	=	6
NAMEP	=	8
OPEN_FILE	proc	far
	push	bp
	mov	bp, sp
	push	si
	push	di
	push	ds
	push	es
	lds	bx, [bp+NAMEP]
	push	word ptr [bx]
	call	needDisk
	mov	ax, 1
	jb	@@failed
	mov	dx, bx
	mov	al, [bp+MODE_]
	cmp	al, 3
	je	@@create
ifdef	BC30
	cmp	al, 4
	jne	@@open
	sub	al, 2
@@open:
endif
	mov	ah, 3dh		; open
	call	openFile
	jae	@@leave
	cmp	ax, 2
	jne	@@failed
@@create:
	cmp	byte ptr [bp+MODE_], 0
	je	@@failed
ifdef	BC30
	cmp	byte ptr [bp+MODE_], 4
	je	@@failed
endif
	xor	cx, cx
	mov	ah, 3ch		; create
	call	far ptr DOS_CALL
	jae	@@leave
@@failed:
	neg	ax
@@leave:
	pop	es
	pop	ds
	pop	di
	pop	si
	pop	bp
	ret	6
OPEN_FILE	endp

; void CLOSE_FILE(int file)
FILE_	=	6
CLOSE_FILE	proc	far
	push	bp
	mov	bp, sp
	push	si
	push	di
	push	ds
	push	es
	mov	bx, [bp+FILE_]
	call	needDiskOfFile
	jb	@@leave
	call	closeFile
@@leave:
	pop	es
	pop	ds
	pop	di
	pop	si
	pop	bp
	ret	2
CLOSE_FILE	endp

; int readFile(int file, char far *text, int size): the bytes read, or an error below 0; -5 when the disk was not
; changed
SIZE_	=	6
BUFFER	=	8
FILE_	=	0ch
readFile	proc	far
	push	bp
	mov	bp, sp
	push	si
	push	di
	push	ds
	push	es
	mov	bx, [bp+FILE_]
	call	needDiskOfFile
	mov	ax, -5
	jb	@@leave
	push	word ptr [bp+BUFFER+2]
	push	word ptr [bp+BUFFER]
	call	far ptr farAddress
	mov	ds, dx
	mov	dx, ax
	mov	cx, [bp+SIZE_]
	mov	bx, [bp+FILE_]
	mov	ah, 3fh		; read
	call	far ptr DOS_CALL
	jae	@@leave
	neg	ax
@@leave:
	pop	es
	pop	ds
	pop	di
	pop	si
	pop	bp
	ret	8
readFile	endp

; int writeFile(int file, char far *text, int size): so, too
SIZE_	=	6
BUFFER	=	8
FILE_	=	0ch
writeFile	proc	far
	push	bp
	mov	bp, sp
	push	si
	push	di
	push	es
	push	ds
	mov	bx, [bp+FILE_]
	call	needDiskOfFile
	mov	ax, -5
	jb	@@leave
	push	word ptr [bp+BUFFER+2]
	push	word ptr [bp+BUFFER]
	call	far ptr farAddress
	mov	ds, dx
	mov	dx, ax
	mov	cx, [bp+SIZE_]
	mov	bx, [bp+FILE_]
	mov	ah, 40h		; write
	call	far ptr DOS_CALL
	jae	@@leave
	neg	ax
@@leave:
	pop	ds
	pop	es
	pop	di
	pop	si
	pop	bp
	ret	8
writeFile	endp

; long seekFile(int file, long place, int from): the new place, or -1. bug (read, not run): when the user does not change
; the disk, the result is not -1 but what is left in DX:AX
FROM	=	6
PLACE	=	8
FILE_	=	0ch
seekFile	proc	far
	push	bp
	mov	bp, sp
	push	si
	push	di
	push	ds
	push	es
	mov	bx, [bp+FILE_]
	call	needDiskOfFile
	jb	@@leave
	mov	dx, [bp+PLACE]
	mov	cx, [bp+PLACE+2]
	mov	al, [bp+FROM]
	mov	ah, 42h		; move the place
	call	far ptr DOS_CALL
	jae	@@leave
	mov	ax, 0FFFFh
	cwd
@@leave:
	pop	es
	pop	ds
	pop	di
	pop	si
	pop	bp
	ret	8
seekFile	endp

ifdef	BC30
; void setFileTime(int file, unsigned date, unsigned time). Nothing calls this and the next one (names inferred)
	public	setFileTime, getFileTime
setFileTime	proc	far
	push	bp
	mov	bp, sp
	push	cx
	mov	cx, [bp+6]
	mov	dx, [bp+8]
	mov	bx, [bp+0ah]
	mov	ax, 5701h
	call	far ptr DOS_CALL
	pop	cx
	pop	bp
	ret	6
setFileTime	endp

; unsigned getFileTime(int file): the time, without the date
getFileTime	proc	far
	push	bp
	mov	bp, sp
	mov	bx, [bp+6]
	mov	ax, 5700h
	call	far ptr DOS_CALL
	mov	ax, cx
	pop	bp
	ret	2
getFileTime	endp
endif

DOSFILE_TEXT	ends
; Behind the code: TASM then writes the fixups of the calls after the others, and the .EXE has its relocations in that order
	extrn	DOS_CALL:far			; DOSVIDEO.ASM: INT 21h
	extrn	askForDisk:far			; 0 when the user gives up
	extrn	farAddress:far			; HANDLES.ASM
	end
