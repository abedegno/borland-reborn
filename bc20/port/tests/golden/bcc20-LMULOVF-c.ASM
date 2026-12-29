	ifndef	??version
?debug	macro
	endm
publicdll macro	name
	public	name
	endm
$comm	macro	name,dist,size,count
	comm	dist name:BYTE:count*size
	endm
	else
$comm	macro	name,dist,size,count
	comm	dist name[size]:BYTE:count
	endm
	endif
	?debug	S "t.c"
	?debug	C E90000212803742E63
T_TEXT	segment byte public 'CODE'
T_TEXT	ends
DGROUP	group	_DATA,_BSS
	assume	cs:T_TEXT,ds:DGROUP
_DATA	segment word public 'DATA'
d@	label	byte
d@w	label	word
_DATA	ends
_BSS	segment word public 'BSS'
b@	label	byte
b@w	label	word
_BSS	ends
T_TEXT	segment byte public 'CODE'
	assume	cs:T_TEXT
LMUL_WITH_OVERFLOW	proc	far
	push	bp
	mov	bp,sp
	push	si
 	mov	 ax,word ptr [bp+10]+2
 	mov	 bx,word ptr [bp+6]
 	test	 ax,ax
	je	short @1@170
 	imul	 bx
	jo	short @1@458
@1@170:
 	mov	 cx,word ptr [bp+6]+2
 	xchg	 cx,ax              
 	mov	 si,word ptr [bp+10]
 	test	 ax,ax
	je	short @1@386
 	imul	 si
	jo	short @1@458
 	add	 cx,ax
	jo	short @1@458
@1@386:
 	mov	 ax,si
 	mul	 bx
 	add	 dx,cx
@1@458:
	pop	si
	pop	bp
	ret	8
LMUL_WITH_OVERFLOW	endp
	?debug	C E9
T_TEXT	ends
_DATA	segment word public 'DATA'
s@	label	byte
_DATA	ends
T_TEXT	segment byte public 'CODE'
T_TEXT	ends
	public	LMUL_WITH_OVERFLOW
	end
