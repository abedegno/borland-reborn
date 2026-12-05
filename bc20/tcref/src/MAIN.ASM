; MAIN.ASM: Turbo CREF 2.0 of Borland C++ 2.0 (TCREF.EXE): the start, the command line
; (xrffiles, reffile [options], @response files) and the messages. TCREF.EXE keeps no
; symbols: the names are descriptive, and names like L01624 or v_0380 are addresses
; (linear in the image, or offsets in DATA).


	locals
CODE	segment word public 'CODE'
CODE	ends
DOSIO	segment byte public 'CODE'
DOSIO	ends
MAIN	segment byte public 'CODE'
MAIN	ends
DATA	segment word public 'DATA'
DATA	ends
STK	segment para stack 'STACK'
STK	ends
	extrn	L00000:far
	extrn	L0000F:far
	extrn	L00018:far
	extrn	L00021:far
	extrn	L00720:far
	extrn	dosinit:far
	extrn	dosexit:far
	extrn	dosopen:far
	extrn	dosclose:far
	extrn	dosread:far
	extrn	doswrite:far
	extrn	dosseek:far
	extrn	dosdelete:far
	public	s_Copyright_c_1988, s_Cref_defined_at, s_Global_Symbol_Name, s_Module, s_Symbol_Name, v_0002
	public	v_0016, v_068E, v_0690, v_0692, v_0694, v_0696
	public	v_0698, v_069A, v_069C, v_069E, v_06A0, v_06A2
	public	v_06A4, v_06A6, v_06A8, v_06AA, v_06AC, v_06AE
	public	v_06B0, v_06B1, v_06B2, v_06B4, v_06B6, v_06B8
	public	v_06BA, v_06C5, v_06C7, v_06DA, v_06DC, v_06DE
	public	v_06E0, v_06E2, v_06E3, v_0AE6, v_0AE8, v_0AEA
	public	v_0AEC, v_0AEE, v_0AF0, v_0AF2, v_0AF4, v_0AF6
	public	v_0AF8, v_0AFC, v_0AFE, v_0B00, v_0B02, v_0B06
	public	v_0B08, v_0B0A, v_0B0C, v_0B10, v_0B12, v_0B14
	public	v_0B16, v_0B1A, v_0B1C, v_0B1E, v_0B20, v_0B24
	public	v_0B26

MAIN	segment byte public 'CODE'
	assume	cs:MAIN,ds:DATA
start:	cld
	mov	ax, DATA
	mov	ds, ax
	cli
	mov	ss, ax
	mov	sp, 102Ah
	sti
	mov	bx, 81h
	mov	word ptr v_038E, bx
	mov	word ptr v_0390, es
	mov	ax, word ptr es:[2]
	mov	word ptr v_0392, ax
	add	bl, byte ptr es:[80h]
	mov	byte ptr es:[bx], 0
	push	ss
	pop	es
	mov	dx, offset s_Turbo_CREF_Version
	call	putstr
	mov	dx, offset s_Copyright_c_1988
	call	putstr
	call	init
	mov	ax, word ptr v_0388
	mov	cx, word ptr v_038A
	push	es
	call	far ptr L00720
	pop	es
	call	cmdline
	jb	L01227
	cmp	word ptr v_038C, 0
	jne	L01201
	mov	dx, offset s_Syntax_TCREF_xrffile
	call	putstr
	mov	byte ptr v_0018, 0
L01201:	mov	al, byte ptr v_0018
	cmp	al, 2
	jb	@@1
	mov	dx, 43Dh
	call	far ptr dosdelete
	mov	al, byte ptr v_0018
@@1:	cmp	al, 1
	jb	@@2
	mov	dx, 3EDh
	call	far ptr dosdelete
	mov	al, byte ptr v_0018
@@2:	jmp	far ptr dosexit
L01227:	push	ds
	push	es
	mov	dx, 0
	mov	es, word ptr v_0382
	lds	ax, dword ptr v_0380
	mov	bx, ax
	cmp	ax, 41h
	jb	@@1
	mov	dx, ax
	sub	dx, 37h
	mov	bx, 37h
	mov	si, dx
	mov	word ptr [si], 2E2Eh
	mov	byte ptr [si+2], 2Eh
@@1:	mov	si, dx
	mov	cx, 4Bh
@@3:	mov	al, byte ptr [si]
	or	al, al
	je	@@4
	cmp	al, 20h
	jae	@@2
	mov	byte ptr [si], 20h
@@2:	inc	si
	loop	@@3
	mov	word ptr [si], 2E2Eh
	mov	word ptr [si+2], 2Eh
@@4:	push	dx
	push	bx
	call	putstr
	pop	bx
	pop	dx
	pop	ds
	pop	es
	mov	cx, bx
	dec	cx
	mov	ax, ss
	mov	es, ax
	mov	di, 39Dh
	mov	ax, 0A0Dh
	stosw
	mov	al, 20h
	rep stosb
	mov	al, 5Eh
	stosb
	mov	ax, 0A0Dh
	stosw
	xor	al, al
	stosb
	mov	dx, 39Dh
	call	putstr
	mov	dx, offset s_Fatal_Invalid_comman
	call	putstr
	mov	byte ptr v_0018, 2
	jmp	L01201
L012A4:	push	ds
	push	cs
	pop	ds
	mov	dx, 116h
	mov	ax, 2523h
	int	21h
	pop	ds
	mov	byte ptr v_0386, 0
	ret
	push	ss
	pop	ds
	cmp	byte ptr v_0386, 0
	je	@@1
	call	far ptr L00021
@@1:	mov	byte ptr v_0018, 3
	jmp	L01201
	ret
L012CD:	cmp	al, 61h
	jb	@@1
	cmp	al, 7Ah
	ja	@@1
	sub	al, 20h
@@1:	ret
L012D8:	push	di
	push	di
	xor	al, al
	mov	cx, 0FFFFh
	repne scasb
	dec	di
	pop	ax
	sub	di, ax
	mov	cx, di
	pop	di
	ret
L012E9:	push	si
	push	di
@@1:	lodsb
	stosb
	or	al, al
	jne	@@1
	pop	di
	pop	si
	ret
L012F4:	cmp	byte ptr v_0019, 2Fh
	jne	@@1
	cmp	al, 2Dh
	je	@@2
@@1:	cmp	al, byte ptr v_0019
@@2:	ret
L01304:	cmp	al, byte ptr v_0019
	je	@@1
	cmp	al, 2Fh
	je	@@2
@@1:	cmp	al, 5Ch
@@2:	ret
L01311:	push	cx
	push	di
	push	es
	mov	ax, ds
	mov	es, ax
	mov	di, si
	xor	al, al
	mov	cx, 0FFFFh
	repne scasb
	dec	di
	std
	xchg	si, di
@@1:	lodsb
	call	L01304
	je	@@2
	cmp	si, di
	jae	@@1
@@2:	inc	si
	pop	es
	pop	di
	pop	cx
	cld
	ret
L01335:	lodsb
	or	al, al
	je	@@1
	cmp	al, 2Eh
	jne	L01335
@@1:	dec	si
	ret
@@6:	lodsb
	or	al, al
	je	@@7
	cmp	al, 3Fh
	je	@@5
	cmp	al, 2Ah
	je	@@2
	stosb
	jmp	short @@6
@@5:	mov	al, byte ptr [bx]
	inc	bx
	stosb
	jmp	short @@6
@@2:	xchg	si, bx
@@3:	lodsb
	or	al, al
	je	@@4
	stosb
	jmp	short @@3
@@4:	xchg	si, bx
	dec	bx
	jmp	short @@6
@@7:	xor	al, al
	stosb
	ret
L01369:	push	si
	push	di
	xchg	si, di
	call	L01311
	call	L01335
	cmp	byte ptr [si], 0
	jne	@@2
	xchg	si, di
@@1:	lodsb
	stosb
	or	al, al
	jne	@@1
@@2:	pop	di
	pop	si
	ret
L01383:	cmp	al, 20h
	ja	@@1
	cmp	al, al
	ret
@@1:	push	cx
	push	di
	mov	di, offset s_02F1
	mov	cx, 7
	repne scasb
	je	@@2
	call	L012F4
@@2:	pop	di
	pop	cx
	ret
L0139C:	cmp	al, 20h
	jbe	@@1
	push	cx
	push	di
	mov	di, 2F8h
	mov	cx, 11
	repne scasb
	pop	di
	pop	cx
	ret
@@1:	cmp	al, al
	ret
L013B0:	mov	di, word ptr v_0394
@@1:	call	L01892
	call	L0139C
	je	@@2
	call	L0184E
	stosb
	jmp	short @@1
@@2:	cmp	di, word ptr v_0394
	je	@@3
	mov	byte ptr es:[di], 0
	xor	al, al
	ret
@@3:	xor	al, al
	inc	al
	ret
L013D4:	call	L01892
	or	al, al
	je	@@2
	cmp	al, 20h
	ja	@@1
	call	L0184E
	jmp	short L013D4
@@1:	call	L012F4
	je	@@3
	call	L013B0
	je	@@4
	call	L0184E
	mov	byte ptr v_001C, al
	mov	ax, 3
	ret
@@2:	mov	ax, 0
	ret
@@3:	call	L0184E
	mov	ax, 2
	ret
@@4:	mov	ax, 1
	ret
L01407:	push	word ptr v_0384
	call	L018A6
	push	ax
@@1:	call	L013D4
	cmp	ax, 2
	jne	@@2
	call	L015DB
	pop	ax
	call	L018A6
	push	ax
	jmp	short @@1
@@2:	mov	bx, ax
	pop	ax
	push	bx
	call	L018AA
	pop	ax
	pop	word ptr v_0384
	ret
L0142E:	call	L013D4
	cmp	ax, 2
	jne	@@1
	call	L015DB
	jmp	short L0142E
@@1:	ret
L0143C:	push	bp
	sub	sp, 20h
	mov	bp, sp
	push	si
	mov	bl, 10
	xor	si, si
@@2:	push	si
	call	L01892
	call	L012CD
	call	L01383
	pop	si
	je	@@3
	cmp	si, 20h
	jae	@@8
	cmp	al, 30h
	jb	@@3
	cmp	al, 39h
	jbe	@@1
	cmp	al, 41h
	jb	@@3
	cmp	al, 46h
	ja	@@3
	mov	bl, 10h
	sub	al, 7
@@1:	sub	al, 30h
	mov	byte ptr [bp+si], al
	push	si
	call	L0184E
	pop	si
	inc	si
	jmp	short @@2
@@3:	mov	byte ptr [bp+si], 0FFh
	call	L01892
	call	L012CD
	cmp	al, 48h
	jne	@@4
	call	L0184E
	mov	bl, 10h
	jmp	short @@5
@@4:	cmp	bl, 10h
	je	@@8
@@5:	call	L01892
	call	L01383
	jne	@@8
	xor	si, si
	xor	bh, bh
	xor	ax, ax
@@6:	cmp	byte ptr [bp+si], 0FFh
	je	@@7
	mul	bx
	add	al, byte ptr [bp+si]
	adc	ah, 0
	inc	si
	jmp	short @@6
@@7:	or	si, si
	jne	@@9
@@8:	xor	ax, ax
	stc
	jmp	short @@10
@@9:	clc
@@10:	pop	si
	pushf
	pop	bp
	add	sp, 20h
	push	bp
	popf
	pop	bp
	ret
L014C3:	call	L01407
	cmp	ax, 1
	clc
	jne	@@2
	call	L0142E
	mov	si, word ptr v_0396
	mov	di, word ptr v_0394
	call	L01369
	cmp	byte ptr v_001D, 1
	jne	@@1
	mov	si, word ptr v_0394
	call	L01311
	mov	di, 3EDh
	call	L012E9
	mov	si, 3EDh
	call	L01335
	mov	byte ptr [si], 0
	mov	byte ptr v_001D, 0
@@1:	xor	ax, ax
@@2:	ret
L014FF:	call	L014C3
	jb	@@1
	jne	@@1
	mov	dx, word ptr v_0394
	inc	word ptr v_038C
	push	es
	call	far ptr L0000F
	pop	es
	jae	L014FF
	call	fatal
	jmp	L01201
@@1:	xor	ax, ax
	ret
L01520:	call	L01407
	cmp	ax, 3
	jne	@@1
	cmp	byte ptr v_001C, 2Ch
	jne	@@2
	call	L0142E
	call	L01407
@@1:	cmp	ax, 1
	jne	@@2
	call	L014C3
@@2:	xor	ax, ax
	ret
option:	mov	al, byte ptr v_0019
	mov	byte ptr v_0398, al
	call	L0184E
	mov	byte ptr v_0399, al
	call	L012CD
	cmp	al, 0
	je	@@1
	cmp	al, 43h
	je	@@3
	cmp	al, 52h
	je	@@4
	cmp	al, 50h
	je	@@5
	cmp	al, 57h
	je	@@6
	cmp	al, 58h
	je	@@2
	cmp	al, 4Dh
	je	@@2
	cmp	al, 53h
	je	@@2
	cmp	al, 49h
	je	@@2
	cmp	al, 4Ch
	je	@@2
	cmp	al, 4Eh
	je	@@2
	cmp	al, 44h
	je	@@2
	cmp	al, 56h
	je	@@2
	mov	byte ptr v_00D5, al
	mov	dx, offset s_Fatal_Bad_switch
	call	putstr
	stc
	ret
@@1:	mov	dx, offset s_Fatal_Missing_switch
	call	putstr
	stc
	ret
@@2:	clc
	ret
@@3:	or	byte ptr v_0016, 1
	ret
@@4:	or	byte ptr v_0016, 2
	ret
@@5:	mov	word ptr v_0394, 39Dh
	call	L0143C
	jb	@@7
	mov	word ptr v_0692, ax
	ret
@@6:	mov	word ptr v_0394, 39Dh
	call	L0143C
	jb	@@7
	mov	word ptr v_0694, ax
	ret
@@7:	mov	dx, offset s_Fatal_Invalid_number
	call	putstr
	mov	byte ptr v_039A, 0
	mov	dx, 398h
	call	putstr
	mov	dx, 75h
	call	putstr
	stc
	ret
L015DB:	call	L0184E
	call	L012CD
	cmp	al, 50h
	je	@@1
	cmp	al, 57h
	je	@@1
	clc
	ret
@@1:	push	word ptr v_0394
	mov	word ptr v_0394, 39Dh
	call	L0143C
	pop	word ptr v_0394
	clc
	ret
L015FE:	call	L018A6
	push	ax
@@1:	call	L01892
	or	al, al
	je	@@2
	call	L013D4
	cmp	ax, 2
	jne	@@1
	push	word ptr v_0394
	call	option
	pop	word ptr v_0394
	jae	@@1
	pop	ax
	ret
@@2:	pop	ax
	jmp	L018AA
cmdline:	mov	byte ptr v_0385, 1
	xor	ax, ax
	mov	word ptr v_038C, ax
	mov	byte ptr v_039D, al
	mov	byte ptr v_03ED, al
	mov	byte ptr v_043D, al
	mov	word ptr v_0394, 39Dh
	call	L015FE
	jb	@@1
	push	es
	mov	bx, word ptr v_001A
	call	far ptr L00000
	pop	es
	jae	L01657
	jmp	L0170D
@@1:	clc
	ret
L01654:	jmp	L01717
L01657:	mov	byte ptr v_0386, 1
	mov	word ptr v_0394, 39Dh
	mov	word ptr v_0396, 1Eh
	call	L014FF
	jb	L01654
	jne	L01654
	mov	word ptr v_0394, 3EDh
	mov	word ptr v_0396, 23h
	call	L01520
	mov	si, 3EDh
	mov	di, 43Dh
	call	L012E9
	mov	si, 43Dh
	call	L01311
	call	L01335
	mov	byte ptr [si], 0
	mov	word ptr v_0394, 43Dh
	mov	word ptr v_0396, 23h
	call	L01520
	mov	word ptr v_0394, 39Dh
	mov	word ptr v_0396, 1Eh
	call	L01407
	cmp	ax, 3
	jne	@@1
	cmp	byte ptr v_001C, 2Ch
	jne	@@2
	call	L0142E
	call	L01407
@@1:	cmp	ax, 1
	jne	@@2
	call	L014C3
	jmp	short @@1
@@2:	mov	byte ptr v_0385, 0
	call	L01407
	cmp	ax, 3
	jne	@@3
	cmp	byte ptr v_001C, 3Bh
	jne	@@3
	call	L0142E
	call	L01407
@@3:	cmp	ax, 0
	jne	L01713
	mov	si, offset s_REF
	mov	di, 3EDh
	call	L01369
	cmp	word ptr v_038C, 0
	je	L01717
	mov	dx, 3EDh
	mov	bx, offset s_Turbo_CREF_Version
	push	es
	call	far ptr L00018
	pop	es
	jb	L0170D
	clc
	ret
L0170D:	call	fatal
	jmp	L01201
L01713:	call	L0142E
	stc
L01717:	ret
	inc	al
	mov	bl, al
	xor	bh, bh
	mov	al, byte ptr [bx+306h]
	call	L018AE
	mov	dx, si
	mov	bx, 1
	mov	ax, ds
	call	far ptr doswrite
	mov	ax, ss
	mov	es, ax
	mov	dx, 303h
	call	putstr
	clc
	ret
putstr:	push	si
	push	di
	mov	si, dx
	mov	di, dx
	push	ds
	pop	es
	call	L012D8
	mov	bx, 1
	mov	ax, ds
	call	far ptr doswrite
	pop	di
	pop	si
	ret
L01755:	push	ds
	push	es
	mov	ax, word ptr v_0388
	mov	es, ax
	xor	di, di
	mov	word ptr v_0382, ax
	mov	word ptr v_0380, di
	mov	byte ptr v_0384, 0
	lds	si, dword ptr v_038E
@@2:	lodsb
	and	al, al
	je	@@3
	cmp	al, 40h
	je	@@1
	stosb
	jmp	short @@2
@@1:	call	L0182B
	call	respfile
	jmp	short @@2
@@3:	stosb
	mov	bx, di
	add	bx, 15
	mov	cl, 4
	shr	bx, cl
	pop	es
	pop	ds
	add	word ptr v_0388, bx
	sub	word ptr v_038A, bx
	ret
respfile:	push	si
	push	ds
	mov	ax, ss
	mov	ds, ax
	mov	dx, 39Dh
	mov	al, 0
	call	far ptr dosopen
	jb	@@6
@@3:	mov	cx, 200h
	mov	dx, 48Dh
	mov	ax, ds
	call	far ptr dosread
	jb	@@5
	mov	bx, ax
	mov	byte ptr [bx+48Dh], 0
	mov	si, 48Dh
@@2:	lodsb
	and	al, al
	je	@@4
	cmp	al, 40h
	je	@@1
	stosb
	cmp	si, 68Dh
	je	@@3
	jmp	short @@2
@@1:	mov	dx, cx
	neg	dx
	mov	cx, 0FFFFh
	mov	al, 1
	call	far ptr dosseek
	mov	cx, 200h
	mov	dx, 48Dh
	mov	ax, ds
	call	far ptr dosread
	mov	bx, ax
	mov	byte ptr [bx+48Dh], 0
	call	L0182B
	call	respfile
	jmp	short @@2
@@4:	call	far ptr dosclose
	pop	ds
	pop	si
	ret
@@5:	call	far ptr dosclose
@@6:	mov	ax, ss
	mov	ds, ax
	mov	es, ax
	mov	dx, offset s_Fatal_Can_t
	call	putstr
	mov	dx, 39Dh
	call	putstr
	mov	dx, 115h
	call	putstr
	mov	byte ptr v_0018, 2
	jmp	L01201
L0182B:	push	di
	push	es
	mov	ax, ss
	mov	es, ax
	mov	di, 39Dh
@@1:	mov	al, byte ptr [si]
	and	al, al
	je	@@2
	push	ds
	mov	dx, ss
	mov	ds, dx
	call	L01383
	pop	ds
	je	@@2
	movsb
	jmp	short @@1
@@2:	xor	al, al
	stosb
	pop	es
	pop	di
	ret
L0184E:	push	ds
	lds	si, dword ptr v_0380
	lodsb
	pop	ds
	mov	ah, al
	cmp	byte ptr v_0385, 1
	jne	L01866
	cmp	al, 2Bh
	je	L01873
	cmp	al, 13
	je	L01877
L01866:	mov	byte ptr v_0384, ah
	or	al, al
	je	@@1
	inc	word ptr v_0380
@@1:	ret
L01873:	mov	al, 20h
	jmp	short L01866
L01877:	mov	al, 20h
	cmp	byte ptr v_0384, 2Bh
	je	L01866
	cmp	byte ptr v_0384, 2Ch
	je	L01866
	cmp	byte ptr v_0384, 20h
	je	L01866
	mov	al, 2Ch
	jmp	short L01866
L01892:	push	word ptr v_0384
	push	word ptr v_0380
	call	L0184E
	pop	word ptr v_0380
	pop	word ptr v_0384
	ret
L018A6:	mov	ax, word ptr v_0380
	ret
L018AA:	mov	word ptr v_0380, ax
	ret
L018AE:	cmp	al, byte ptr v_0018
	jbe	@@1
	mov	byte ptr v_0018, al
@@1:	ret
fatal:	mov	bl, byte ptr v_0696
	xor	bh, bh
	shl	bx, 1
	mov	dx, word ptr [bx+258h]
	or	dx, dx
	je	@@1
	push	dx
	mov	dx, offset s_Fatal
	call	putstr
	pop	dx
	call	putstr
@@1:	mov	al, 2
	call	L018AE
	stc
	ret
init:	mov	ax, 102Ah
	add	ax, 15
	mov	cl, 4
	shr	ax, cl
	mov	cx, ds
	add	ax, cx
	mov	word ptr v_0388, ax
	mov	ax, word ptr v_0392
	sub	ax, word ptr v_0388
	mov	word ptr v_038A, ax
	push	es
	call	far ptr dosinit
	pop	es
	jb	baddos
	call	L012A4
	call	L01755
	mov	word ptr v_0692, 3Eh
	mov	word ptr v_0694, 84h
	mov	word ptr v_0016, 0
	mov	ax, 3700h
	int	21h
	mov	byte ptr v_0019, dl
	ret
baddos:	push	word ptr v_0390
	xor	ax, ax
	push	ax
	push	ss
	pop	ds
	mov	dx, offset s_Fatal_Incorrect_DOS
	mov	ah, 9
	int	21h
	retf
MAIN	ends

DATA	segment word public 'DATA'
	assume	cs:DATA,ds:DATA
v_0002	db	24h, 2Ah, 24h, 2Ah, 24h, 2Ah, 1, 3, 0, 2
s_TURBOCREF	db	'TURBOCREF', 0
v_0016	db	0, 0
v_0018	db	0
v_0019	db	2Fh
v_001A	db	0FFh, 1Fh
v_001C	db	0
v_001D	db	1
s_XRF	db	'.XRF', 0
s_REF	db	'.REF', 0
s_Turbo_CREF_Version	db	'Turbo CREF  Version 2.0', 0
s_Copyright_c_1988	db	'  Copyright (c) 1988, 1991 Borland International', 13, 10, 13, 10, 0, 13, 10, 0
s_Fatal_Invalid_comman	db	'**Fatal** Invalid command line', 13, 10, 0
s_Fatal_Missing_switch	db	'**Fatal** Missing switch character', 13, 10, 0
s_Fatal_Bad_switch	db	'**Fatal** Bad switch: /'
v_00D5	db	0, 13, 10, 0
s_Fatal_Invalid_number	db	'**Fatal** Invalid number after ', 0
s_Fatal_Can_t	db	'**Fatal** Can', 27h, 't find @file ', 0, 13, 10, 0
s_Fatal_Incorrect_DOS	db	'**Fatal** Incorrect DOS version', 13, 10, '$'
s_Syntax_TCREF_xrffile	db	'Syntax:  TCREF xrffiles, reffile [options]', 13, 10, 13, 10, '@xxxx indicates use response file xxxx', 13, 10, 'Options:', 13, 10, '         /c  = lower case significant in symbols', 13, 10, '         /r  = full module level report', 13, 10, '         /p# = page length (# in lines)', 13, 10, '         /w# = page width  (# in characters)', 13, 10, 0
s_Fatal	db	'**Fatal** ', 0, 'd', 2, 7Fh, 2, 8Fh, 2, 0A6h, 2, 0BCh, 2, 0DAh, 2
s_Internal_undefined_e	db	'Internal undefined error', 13, 10, 0
s_Out_of_memory	db	'Out of memory', 13, 10, 0
s_Can_t_write	db	'Can', 27h, 't write REF file', 13, 10, 0
s_Invalid_file_format	db	'Invalid file format', 13, 10, 0
s_Maximum_hash_space	db	'Maximum hash space exceeded', 13, 10, 0
s_Array_overflowed_64K	db	'Array overflowed 64K', 13, 10, 0
s_02F1	db	' ,;=+[]/+;[]"|<>=,', 13, 10, 0, 0, 0, 1, 2, 0, 0, 15h, 2, 8, 1, '<', 2, 10h, 2, '`', 0, 18h, 3, 0, 1, 0FFh, 0FFh, 0, 0, 0FAh, 0, '(', 14h, 18h, 3, 0FFh, 0FFh, 3
s_Page	db	'(Page ', 0
s_Global_Symbol_Name	db	'Global Symbol Name', 0
s_Module	db	'Module "', 0
s_Symbol_Name	db	'" Symbol Name', 0
s_Cref_defined_at	db	'Cref (defined at #)', 0, 'NUL', 0, 8Dh, 11, 8Dh, 11, 8Eh, 11, 0DBh, 11, 0AFh, 12, 8Dh, 11, 8Eh, 11, 0D6h, 11
v_0380	db	2 dup (?)
v_0382	db	2 dup (?)
v_0384	db	1 dup (?)
v_0385	db	1 dup (?)
v_0386	db	2 dup (?)
v_0388	db	2 dup (?)
v_038A	db	2 dup (?)
v_038C	db	2 dup (?)
v_038E	db	2 dup (?)
v_0390	db	2 dup (?)
v_0392	db	2 dup (?)
v_0394	db	2 dup (?)
v_0396	db	2 dup (?)
v_0398	db	1 dup (?)
v_0399	db	1 dup (?)
v_039A	db	3 dup (?)
v_039D	db	50h dup (?)
v_03ED	db	50h dup (?)
v_043D	db	251h dup (?)
v_068E	db	2 dup (?)
v_0690	db	2 dup (?)
v_0692	db	2 dup (?)
v_0694	db	2 dup (?)
v_0696	db	2 dup (?)
v_0698	db	2 dup (?)
v_069A	db	2 dup (?)
v_069C	db	2 dup (?)
v_069E	db	2 dup (?)
v_06A0	db	2 dup (?)
v_06A2	db	2 dup (?)
v_06A4	db	2 dup (?)
v_06A6	db	2 dup (?)
v_06A8	db	2 dup (?)
v_06AA	db	2 dup (?)
v_06AC	db	2 dup (?)
v_06AE	db	2 dup (?)
v_06B0	db	1 dup (?)
v_06B1	db	1 dup (?)
v_06B2	db	2 dup (?)
v_06B4	db	2 dup (?)
v_06B6	db	2 dup (?)
v_06B8	db	2 dup (?)
v_06BA	db	11 dup (?)
v_06C5	db	2 dup (?)
v_06C7	db	13h dup (?)
v_06DA	db	2 dup (?)
v_06DC	db	2 dup (?)
v_06DE	db	2 dup (?)
v_06E0	db	2 dup (?)
v_06E2	db	1 dup (?)
v_06E3	db	403h dup (?)
v_0AE6	db	2 dup (?)
v_0AE8	db	2 dup (?)
v_0AEA	db	2 dup (?)
v_0AEC	db	2 dup (?)
v_0AEE	db	2 dup (?)
v_0AF0	db	2 dup (?)
v_0AF2	db	2 dup (?)
v_0AF4	db	2 dup (?)
v_0AF6	db	2 dup (?)
v_0AF8	db	4 dup (?)
v_0AFC	db	2 dup (?)
v_0AFE	db	2 dup (?)
v_0B00	db	2 dup (?)
v_0B02	db	4 dup (?)
v_0B06	db	2 dup (?)
v_0B08	db	2 dup (?)
v_0B0A	db	2 dup (?)
v_0B0C	db	4 dup (?)
v_0B10	db	2 dup (?)
v_0B12	db	2 dup (?)
v_0B14	db	2 dup (?)
v_0B16	db	4 dup (?)
v_0B1A	db	2 dup (?)
v_0B1C	db	2 dup (?)
v_0B1E	db	2 dup (?)
v_0B20	db	4 dup (?)
v_0B24	db	2 dup (?)
v_0B26	db	0FAh dup (?)
DATA	ends

STK	segment para stack 'STACK'
	assume	cs:STK,ds:DATA
	db	40Ah dup (?)
STK	ends
	end	start
