; DOSIO.ASM: the DOS calls, as far procedures; some are never called.


	public	dosinit, dosexit, dostime, dosdate, dosopen, doscreate, dosclose, dosread, doswrite, dosseek, dosdelete
	locals
DATA	segment word public 'DATA'
	extrn	DOS_VERSION:byte
	extrn	COUNTRY_INFO:byte
	extrn	DATE_SEPARATOR:byte
	extrn	TIME_SEPARATOR:byte
DATA	ends

DOSIO	segment byte public 'CODE'
	assume	cs:DOSIO,ds:DATA
dosinit:	mov	ax, ds
	mov	es, ax
	mov	ah, 30h
	int	21h
	xchg	al, ah
	cmp	ax, 200h
	jb	@@5
	mov	di, 6BAh
	mov	si, di
	xor	cx, cx
@@1:	mov	dx, 36Ch
	mov	ax, 3D01h
	int	21h
	cld
	jb	@@2
	stosw
	inc	cx
	cmp	cx, 10h
	jne	@@1
@@2:	mov	word ptr DOS_VERSION, cx
	mov	dx, si
	jcxz	@@4
@@3:	lodsw
	mov	bx, ax
	mov	ah, 3Eh
	int	21h
	cld
	loop	@@3
@@4:	mov	di, dx
	mov	ax, 3800h
	int	21h
	mov	ah, 30h
	int	21h
	xchg	al, ah
	cld
	cmp	ax, 20Bh
	cmc
	jae	@@5
	mov	byte ptr [di+11], 2Fh
	mov	byte ptr [di+13], 3Ah
	clc
@@5:	retf
dosexit:	mov	ah, 4Ch
	int	21h
	mov	ax, word ptr DOS_VERSION
dosftime:	retf
	mov	ax, 5700h
	int	21h
	retf
dostime:	mov	ah, 2Ch
	int	21h
	cld
	mov	al, byte ptr TIME_SEPARATOR
	retf
dosdate:	mov	ah, 2Ah
	int	21h
	cld
	sub	cx, 76Ch
	cmp	cx, 64h
	jb	@@1
	sub	cx, 64h
@@1:	mov	ch, cl
	mov	cl, dh
	mov	dh, dl
	mov	ax, word ptr COUNTRY_INFO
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
dosopen:	mov	ah, 3Dh
	int	21h
	cld
	jb	@@1
	mov	bx, ax
@@1:	retf
doscreate:	xor	cx, cx
	mov	ah, 3Ch
	int	21h
	cld
	jb	@@1
	mov	bx, ax
@@1:	retf
dosclose:	mov	ah, 3Eh
	int	21h
	cld
	retf
dosread:	push	ds
	mov	ds, ax
	mov	ah, 3Fh
	int	21h
	cld
	pop	ds
	retf
doswrite:	push	ds
	mov	ds, ax
	mov	ah, 40h
	int	21h
	cld
	pop	ds
	jb	@@1
	cmp	ax, cx
@@1:	retf
dosseek:	mov	ah, 42h
	int	21h
	cld
	retf
dosdelete:	mov	ah, 41h
	int	21h
	cld
	retf
dosrename:	mov	ax, ds
	mov	es, ax
	mov	ah, 56h
	int	21h
	cld
	retf
doscurdir:	mov	ah, 19h
	int	21h
	add	al, 41h
	mov	byte ptr [di], al
	inc	di
	mov	byte ptr [di], 3Ah
	inc	di
	mov	byte ptr [di], 5Ch
	inc	di
	mov	si, di
	xor	dl, dl
	mov	ah, 47h
	int	21h
	cld
	retf
	push	ax
	push	di
	push	dx
	push	ds
	mov	ds, ax
	mov	dx, di
	mov	ah, 1Ah
	int	21h
	pop	ds
	pop	dx
	mov	ah, 4Eh
	jmp	short DOS_FIND_COPY
	push	ax
	push	di
	mov	dx, di
	mov	ds, ax
	mov	ah, 1Ah
	int	21h
	mov	ah, 4Fh
DOS_FIND_COPY:	int	21h
	cld
	pop	si
	mov	di, si
	pop	ds
	push	ds
	pop	es
	pushf
	add	di, 17h
	add	si, 1Eh
	mov	cx, 7
	rep movsw
	popf
	retf
DOSIO	ends
	end
