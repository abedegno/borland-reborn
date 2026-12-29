; DOSIO.ASM: the DOS calls, as far procedures; some are never called.
; Each one returns DOS's carry flag; the file calls take the handle in BX.

; Fields of the DOS country-information block (INT 21h AH=38h), at COUNTRY_INFO.
CI_DATE_FORMAT		equ	0	; word: 0 = m/d/y, 1 = d/m/y, 2 = y/m/d
CI_DATE_SEPARATOR	equ	11	; DOS 3+: the date separator character
CI_TIME_SEPARATOR	equ	13	; DOS 3+: the time separator character

HANDLES_MAX		equ	16	; dosinit counts free handles up to this
; The file name that a find leaves in the DTA, and where dosfindfirst copies it to
DTA_NAME		equ	1Eh
DTA_NAME_SIZE		equ	14
DTA_NAME_COPY		equ	17h

; DOS functions (INT 21h)
DOS_GET_DRIVE		equ	19h
DOS_SET_DTA		equ	1Ah
DOS_GET_DATE		equ	2Ah
DOS_GET_TIME		equ	2Ch
DOS_VERSION		equ	30h
DOS_COUNTRY		equ	38h
DOS_CREATE		equ	3Ch
DOS_OPEN		equ	3Dh
DOS_CLOSE		equ	3Eh
DOS_READ		equ	3Fh
DOS_WRITE		equ	40h
DOS_DELETE		equ	41h
DOS_SEEK		equ	42h
DOS_GET_DIR		equ	47h
DOS_EXIT		equ	4Ch
DOS_FIND_NEXT		equ	4Fh
DOS_RENAME		equ	56h
DOS_FILE_TIME		equ	57h


	public	dosinit, dosexit, dostime, dosdate, dosopen, doscreate, dosclose, dosread, doswrite, dosseek, dosdelete
	locals
DATA	segment word public 'DATA'
	extrn	FREE_HANDLES:byte
	extrn	nulName:byte
	extrn	COUNTRY_INFO:byte
	extrn	DATE_SEPARATOR:byte
	extrn	TIME_SEPARATOR:byte
DATA	ends

DOSIO	segment byte public 'CODE'
	assume	cs:DOSIO,ds:DATA
; Startup: fail (CF) on DOS 1; count the free file handles by opening NUL up to
; 16 times (the handles are kept for a moment in the COUNTRY_INFO buffer), close
; them again, then read the country information.
dosinit:	mov	ax, ds
	mov	es, ax
	mov	ah, DOS_VERSION
	int	21h
	xchg	al, ah
	cmp	ax, 200h		; DOS 2.00
	jb	@@5
	mov	di, offset COUNTRY_INFO
	mov	si, di
	xor	cx, cx
@@1:	mov	dx, offset nulName
	mov	ax, DOS_OPEN*256+1
	int	21h
	cld
	jb	@@2
	stosw
	inc	cx
	cmp	cx, HANDLES_MAX
	jne	@@1
@@2:	mov	word ptr FREE_HANDLES, cx
	mov	dx, si
	jcxz	@@4
@@3:	lodsw
	mov	bx, ax
	mov	ah, DOS_CLOSE
	int	21h
	cld
	loop	@@3
@@4:	mov	di, dx
	mov	ax, DOS_COUNTRY*256
	int	21h
	mov	ah, DOS_VERSION
	int	21h
	xchg	al, ah
	cld
	cmp	ax, 20Bh		; on DOS 2.11 and later (the test looks
	cmc				; reversed: older DOSes have no separators)
	jae	@@5			; the separators become '/' and ':'
	mov	byte ptr [di+CI_DATE_SEPARATOR], '/'
	mov	byte ptr [di+CI_TIME_SEPARATOR], ':'
	clc
@@5:	retf
; Ends the program with exit code AL.
dosexit:	mov	ah, DOS_EXIT
	int	21h
; Returns the number of free file handles counted by dosinit (never called).
dosfiles:	mov	ax, word ptr FREE_HANDLES
	retf
; Returns the date and time of the file with handle BX in DX and CX (never called).
dosftime:	mov	ax, DOS_FILE_TIME*256
	int	21h
	retf
; Returns the time (CH hours, CL minutes, DH seconds) and AL the time separator.
dostime:	mov	ah, DOS_GET_TIME
	int	21h
	cld
	mov	al, byte ptr TIME_SEPARATOR
	retf
; Returns the date as three two-digit numbers in CH, CL and DH, ordered by the
; country's date format, and AL the date separator.
dosdate:	mov	ah, DOS_GET_DATE
	int	21h
	cld
	sub	cx, 1900
	cmp	cx, 100
	jb	@@1
	sub	cx, 100
@@1:	mov	ch, cl
	mov	cl, dh
	mov	dh, dl
	mov	ax, word ptr COUNTRY_INFO+CI_DATE_FORMAT
	cmp	ax, 2
	je	@@3
	cmp	ax, 1
	je	@@2
	mov	dl, ch
	mov	ch, cl
	mov	cl, dh
	mov	dh, dl
	jmp	short @@3
@@2:	xchg	ch, dh
@@3:	mov	al, byte ptr DATE_SEPARATOR
	retf
; Opens the file named at DS:DX with access mode AL; the handle in BX.
dosopen:	mov	ah, DOS_OPEN
	int	21h
	cld
	jb	@@1
	mov	bx, ax
@@1:	retf
; Creates (truncates) the file named at DS:DX; the handle in BX.
doscreate:	xor	cx, cx
	mov	ah, DOS_CREATE
	int	21h
	cld
	jb	@@1
	mov	bx, ax
@@1:	retf
; Closes handle BX.
dosclose:	mov	ah, DOS_CLOSE
	int	21h
	cld
	retf
; Reads CX bytes from handle BX to AX:DX; AX = bytes read.
dosread:	push	ds
	mov	ds, ax
	mov	ah, DOS_READ
	int	21h
	cld
	pop	ds
	retf
; Writes CX bytes from AX:DX to handle BX; CF also when fewer were written.
doswrite:	push	ds
	mov	ds, ax
	mov	ah, DOS_WRITE
	int	21h
	cld
	pop	ds
	jb	@@1
	cmp	ax, cx
@@1:	retf
; Moves the file pointer of handle BX (AL = method, CX:DX = distance).
dosseek:	mov	ah, DOS_SEEK
	int	21h
	cld
	retf
; Deletes the file named at DS:DX.
dosdelete:	mov	ah, DOS_DELETE
	int	21h
	cld
	retf
; Renames the file at DS:DX to the name at DS:DI (never called).
dosrename:	mov	ax, ds
	mov	es, ax
	mov	ah, DOS_RENAME
	int	21h
	cld
	retf
; Writes the current drive and directory as "D:\\dir" at DS:DI (never called).
doscurdir:	mov	ah, DOS_GET_DRIVE
	int	21h
	add	al, 'A'
	mov	byte ptr [di], al
	inc	di
	mov	byte ptr [di], ':'
	inc	di
	mov	byte ptr [di], '\'
	inc	di
	mov	si, di
	xor	dl, dl
	mov	ah, DOS_GET_DIR
	int	21h
	cld
	retf
; Finds the first file matching DS:DX (attributes CX), with the DTA at AX:DI, and
; copies the 14 bytes of the found name (at DTA_NAME) down to DTA_NAME_COPY (never called).
dosfindfirst:	push	ax
	push	di
	push	dx
	push	ds
	mov	ds, ax
	mov	dx, di
	mov	ah, DOS_SET_DTA
	int	21h
	pop	ds
	pop	dx
	mov	ah, 4Eh
	jmp	short DOS_FIND_COPY
; Finds the next file, with the DTA at AX:DI, and moves the name down as
; dosfindfirst does (never called).
dosfindnext:	push	ax
	push	di
	mov	dx, di
	mov	ds, ax
	mov	ah, DOS_SET_DTA
	int	21h
	mov	ah, DOS_FIND_NEXT
DOS_FIND_COPY:	int	21h	; shared tail of dosfindfirst and dosfindnext
	cld
	pop	si
	mov	di, si
	pop	ds
	push	ds
	pop	es
	pushf
	add	di, DTA_NAME_COPY
	add	si, DTA_NAME
	mov	cx, DTA_NAME_SIZE/2
	rep movsw
	popf
	retf
DOSIO	ends
	end
