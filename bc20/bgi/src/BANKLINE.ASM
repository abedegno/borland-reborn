; BANKLINE.ASM: the screen modes of the CGA, ATT, HERC and PC3270 drivers, their lines and bars.

	include	BGI.INC
	include	BANK.INC

	public	attBanks, clear3270, clipBottom, clipLeft, clipRight, clipTop
	public	colorBytes, crtMode, fromPixel, hercBanks, lastY, line, nextRow
	public	patternBar, pixelAddress, pixelStepAddress, screen, selectMode
	public	showBackground, upToPixel

CODE	segment	para public 'CODE'
	assume	cs:CODE, ds:CODE, es:nothing, ss:nothing

	extrn	background:byte, oneBit:byte, patternBits:byte, screenMode:byte
	extrn	writeMode:byte

screen		dw	0B800h			; its segment
crtMode		db	0			; the mode the screen is in: MODE_..
rowBytes	dw	0
dotPattern	dw	0			; the pattern of the line that is being drawn
lastX		dw	0
lastY		dw	0
clipLeft	dw	0			; setClip's
clipTop		dw	0
clipRight	dw	639
clipBottom	dw	199

displayModes	displayMode	<319, 199, 40, 0B800h, start320A>
		displayMode	<319, 199, 40, 0B800h, start320B>
		displayMode	<639, 199, 40, 0B800h, start640>
		displayMode	<639, 479, 80, 0A000h, startMCGA>
		displayMode	<719, 347, 90, 0B000h, startHerc>
		displayMode	<639, 399, 80, 0B800h, startATT>
		displayMode	<719, 349, 90, 0B800h, start3270>

; Sets the variables for mode AL and starts it; clips to the whole screen
selectMode:
	cmp	al, MODE_3270+1
	jb	@@known
	mov	al, MODE_640
@@known:
	mov	crtMode, al
	mov	ah, size displayMode
	mul	ah
	mov	bx, ax
	add	bx, offset displayModes
	mov	ax, [bx].dmMaxX
	mov	lastX, ax
	mov	clipRight, ax
	mov	ax, [bx].dmMaxY
	mov	lastY, ax
	mov	clipBottom, ax
	mov	ax, [bx].dmRowBytes
	mov	rowBytes, ax
	mov	ax, [bx].dmSegment
	mov	screen, ax
	call	word ptr [bx].dmStart
	ret

start320A:
	xor	al, al
	jmp	short start320

start320B:
	mov	al, 1

start320:
	push	ax
	mov	ax, 4
	int	10h
	pop	ax
	mov	bh, 1			; BL = the palette
	mov	bl, al
	mov	ah, 0Bh
	int	10h

; sets the background, and the bright or dark colours
showBackground:
	cmp	crtMode, MODE_HERC
	je	@@end
	mov	al, background
	mov	ah, 0Bh
	xor	bh, bh
	and	al, 1Fh
	mov	bl, al
	int	10h
@@end:
	ret

start640:
	mov	ax, 6
	int	10h
	ret

startMCGA:
	mov	ax, 11h
	int	10h
	ret

startATT:
	if	(DRIVER eq D_ATT) and (BC30 eq 0)
	mov	ax, 0FE00h		; 40h, but on AT&T's own card 74h: is there "T31" in its ROM?
	mov	es, ax
	xor	bx, bx
	mov	ax, 40h
	cmp	byte ptr es:[bx], 'T'
	jne	@@set
	cmp	word ptr es:[bx+1], '13'
	jne	@@set
	mov	ax, 74h
@@set:
	else
	mov	ax, 40h
	endif
	int	10h
	ret

; a mode of the 3270 PC's BIOS
start3270:
	cld
	mov	ax, 30h
	int	10h

clear3270:
	mov	ax, 0B800h
	mov	es, ax
	xor	ax, ax
	xor	di, di
	cld
	mov	cx, 4000h
	rep	stosw
	ret

hercTiming	db	35h, 2Dh, 2Eh, 7, 5Bh, 2, 57h, 57h, 2, 3, 0, 0	; the 6845's registers 0 to 11

; the Hercules card has no BIOS: 720 x 348, page 0; clears both pages
startHerc:
	mov	al, 3			; graphics and both pages
	mov	dx, HERC_CONFIG
	out	dx, al
	mov	al, 2			; graphics, screen off
	mov	si, offset hercTiming
	xor	bx, bx
	mov	cx, 8000h		; both pages
	push	ax
	push	bx
	push	cx
	mov	dx, HERC_CONTROL
	out	dx, al
	mov	ax, ds
	mov	es, ax
	mov	dx, HERC_INDEX
	mov	cx, 0Ch
	xor	ah, ah
@@register:
	mov	al, ah
	out	dx, al
	inc	dx
	lodsb
	out	dx, al
	inc	ah
	dec	dx
	loop	@@register
	pop	cx
	mov	ax, screen
	cld
	mov	es, ax
	xor	di, di
	pop	ax
	rep	stosw
	mov	dx, HERC_CONTROL
	pop	ax
	or	al, 0Ah			; screen on
	out	dx, al
	mov	bx, BIOS_DATA
	mov	es, bx
	mov	bx, BIOS_CRT_MODE
	mov	es:[bx], al
	ret

nextRow		dw	offset down2		; the procedure for the row below the last one
rowSteps	dw	offset down2, offset up2	; for each screenMode, down and up. BX = the address
		dw	offset down2, offset up2	; in the row, AL = its number (all of it)
		dw	offset down2, offset up2
		dw	offset down1, offset up1
		dw	offset downHerc, offset upHerc
		dw	offset downATT, offset upATT

; two banks, the even rows in the first
down2:
	xor	al, 1
	test	al, 1
	jz	@@even
	add	bx, BANK_SIZE
	ret
@@even:
	sub	bx, BANK_SIZE-80
	ret

up2:
	xor	al, 1
	test	al, 1
	jz	@@even
	add	bx, BANK_SIZE-80
	ret
@@even:
	sub	bx, BANK_SIZE
	ret

; one piece
down1:
	add	bx, cs:rowBytes
	ret

up1:
	sub	bx, cs:rowBytes
	ret

hercBanks	dw	0B000h, 0B200h, 0B400h, 0B600h

; four banks: these change ES too
downHerc:
	push	cx
	mov	cl, al
	inc	cl
	and	cl, 3			; the bank
	jnz	hercBank
	add	bx, 90

hercBank:
	push	bx			; the new row's number, modulo 4
	and	al, 0FCh
	or	al, cl
	mov	bl, cl
	shl	bl, 1
	xor	bh, bh
	mov	es, cs:hercBanks[bx]
	pop	bx
	pop	cx
	ret

upHerc:
	push	cx
	mov	cl, al
	dec	cl
	and	cl, 3
	cmp	cl, 3
	jne	hercBank
	sub	bx, 90
	jmp	hercBank

attBanks	dw	0B800h, 0BA00h, 0BC00h, 0BE00h

downATT:
	push	cx
	mov	cl, al
	inc	cl
	and	cl, 3
	jnz	attBank
	add	bx, 80

attBank:
	push	bx
	and	al, 0FCh
	or	al, cl
	mov	bl, cl
	shl	bl, 1
	xor	bh, bh
	mov	es, cs:attBanks[bx]
	pop	bx
	pop	cx
	ret

upATT:
	push	cx
	mov	cl, al
	dec	cl
	and	cl, 3
	cmp	cl, 3
	jne	attBank
	sub	bx, 80
	jmp	attBank

; a line from AX, BX to CX, DX, colour SI, pattern DI. One that leaves the screen is not drawn at all.
; Bresenham's method, from left to right

lnColor		equ	[bp-2]			; low byte: the colour's bits at the first pixel
lnX		equ	[bp-4]
lnY		equ	[bp-6]
lnError		equ	[bp-8]			; the starting value
lnCount		equ	[bp-0Ah]		; the longer side, in pixels less 1
lnWidth		equ	[bp-0Ch]		; later what is added to the error: for a step sideways
lnHeight	equ	[bp-0Eh]		; .. and for one down
lnAddress	equ	[bp-10h]
lnMask		equ	[bp-12h]		; low byte: the bits that stay, at the first pixel
lnUp		equ	[bp-14h]		; low byte: 80h for upwards
lnLocals	equ	14h

line:
	cmp	ax, lastX
	ja	@@outside
	cmp	cx, lastX
	ja	@@outside
	cmp	bx, lastY
	ja	@@outside
	cmp	dx, lastY
	jbe	@@draw
@@outside:
	ret
@@draw:
	mov	bp, sp
	sub	sp, lnLocals
	mov	lnColor, si
	mov	dotPattern, di
	cmp	ax, cx
	jb	@@fromLeft
	xchg	cx, ax
	xchg	bx, dx
@@fromLeft:
	mov	lnX, ax
	mov	lnY, bx
	mov	byte ptr lnUp, 0
	cmp	bx, dx
	jb	@@down
	xchg	bx, dx
	mov	byte ptr lnUp, 80h
@@down:
	xchg	cx, ax
	sub	ax, cx
	mov	lnWidth, ax
	xchg	bx, dx
	sub	bx, dx
	mov	lnHeight, bx
	call	lineAddress
	mov	ax, lnWidth
	mov	bx, lnHeight
	cmp	ax, bx
	jb	steep
	mov	lnCount, ax
	shl	bx, 1
	mov	lnHeight, bx		; twice the height
	sub	bx, ax
	mov	lnError, bx		; less the width
	sub	bx, ax
	mov	lnWidth, bx		; less twice the width
	call	lineStart
	jmp	flat

steep:
	mov	lnCount, bx
	shl	ax, 1
	mov	lnWidth, ax
	sub	ax, bx
	mov	lnError, ax
	sub	ax, bx
	mov	lnHeight, ax
	call	lineStart
	jmp	steepNext

; loads the registers for the loops, and draws the first pixel. AL = the row's number, 80h for upwards,
; 40h for one bit to a pixel, 20h for XOR; BP = the count. Leaves SP to the loops: they drop the locals
lineStart:
	mov	bx, lnAddress		; ES:BX, the pixel
	mov	dx, lnError		; DX = the error
	mov	di, lnWidth		; DI, SI = for the steps
	mov	si, lnHeight
	mov	ax, lnY
	and	al, 3			; its bank
	cmp	screenMode, MODE_HERC
	jae	@@row
	and	al, 1
@@row:
	or	al, lnUp
	cmp	oneBit, 0
	je	@@bits
	or	al, 40h
@@bits:
	cmp	writeMode, 0
	je	@@mode
	or	al, 20h
@@mode:
	mov	ah, lnColor		; AH = the pixel's bits
	mov	ch, lnMask		; CH = the other pixels' mask
	mov	bp, lnCount
	inc	bp
	rol	dotPattern, 1
	jnc	chooseStep
	test	al, 20h
	jz	@@replace
	xor	es:[bx], ah
	jmp	short chooseStep
@@replace:
	mov	cl, es:[bx]
	and	cl, ch
	or	cl, ah
	mov	es:[bx], cl

; Sets nextRow for screenMode, down or by bit 7 of AL up
chooseStep:
	push	bx
	mov	bl, screenMode
	shl	bl, 1
	shl	bl, 1
	xor	bh, bh
	add	bx, offset rowSteps
	and	al, al
	jns	@@set
	inc	bx
	inc	bx
@@set:
	mov	bx, [bx]
	mov	nextRow, bx
	pop	bx
	ret

; more to the side than down: a pixel in every column
flat:
	dec	bp
	jnz	@@next
	add	sp, lnLocals
	ret
@@next:
	test	dh, 80h
	jnz	@@sameRow
	add	dx, di
	call	nextRow
	jmp	short @@right
@@sameRow:
	add	dx, si
@@right:
	test	al, 40h
	jnz	@@oneBit
	ror	ah, 1
	ror	ch, 1
@@oneBit:
	ror	ah, 1
	ror	ch, 1
	test	ch, 80h
	jnz	@@sameByte
	inc	bx			; the mask came round: the next byte
@@sameByte:
	rol	dotPattern, 1
	jnc	@@done
	test	al, 20h
	jz	@@replace
	xor	es:[bx], ah
	jmp	short @@done
@@replace:
	mov	cl, es:[bx]
	and	cl, ch
	or	cl, ah
	mov	es:[bx], cl
@@done:
	jmp	flat

; more down than to the side: a pixel in every row
steepNext:
	dec	bp
	jnz	@@next
	add	sp, lnLocals
	ret
@@next:
	test	dh, 80h
	jnz	@@sameColumn
	add	dx, si
	test	al, 40h
	jnz	@@oneBit
	ror	ah, 1
	ror	ch, 1
@@oneBit:
	ror	ah, 1
	ror	ch, 1
	test	ch, 80h
	jnz	@@sameByte
	inc	bx
@@sameByte:
	jmp	short @@row
@@sameColumn:
	add	dx, di
@@row:
	call	nextRow
	rol	dotPattern, 1
	jnc	@@done
	test	al, 20h
	jz	@@replace
	xor	es:[bx], ah
	jmp	short @@done
@@replace:
	mov	cl, es:[bx]
	and	cl, ch
	or	cl, ah
	mov	es:[bx], cl
@@done:
	jmp	steepNext

; the address and bits of the line's first pixel
lineAddress:
	mov	cx, lnX
	mov	dx, lnY
	mov	al, screenMode
	cmp	al, MODE_MCGA
	jae	@@even
	and	dx, 0FEh
@@even:
	cmp	al, MODE_HERC
	jb	@@row
	shr	dx, 1
	shr	dx, 1
@@row:
	mov	ax, rowBytes
	mul	dx
	mov	si, ax
	mov	dx, cx
	cmp	oneBit, 0
	je	@@twoBits
	mov	cx, 703h		; 8 pixels to a byte
	mov	al, 0FEh
	jmp	short @@shift
@@twoBits:
	mov	cx, 302h		; 4
	mov	al, 0FCh
@@shift:
	and	ch, dl
	shr	dx, cl
	add	si, dx
	inc	ch
	mov	ah, lnColor
	mov	dh, al
	mov	al, oneBit
@@turn:
	ror	ah, 1
	ror	dh, 1
	and	al, al
	jnz	@@last
	ror	ah, 1
	ror	dh, 1
@@last:
	dec	ch
	jnz	@@turn
	mov	al, screenMode
	mov	lnColor, ah
	mov	lnMask, dh
	mov	bx, si
	cmp	al, MODE_MCGA
	jae	@@bank
	test	word ptr lnY, 1
	jz	@@bank
	add	bx, BANK_SIZE
@@bank:
	mov	lnAddress, bx
	mov	es, screen
	cmp	al, MODE_HERC
	jb	@@end
	mov	bx, lnY
	and	bx, 3
	shl	bx, 1
	mov	es, hercBanks[bx]
	cmp	al, MODE_ATT
	jne	@@end
	mov	es, attBanks[bx]
@@end:
	ret

barRows		dw	0
barRow		db	0			; the first row's number, for nextRow
barPut		dw	offset barCopy		; one of the five below
barWidth	db	0			; less 1, its low byte
barLeft		db	0			; the left column, its low byte
barPuts		dw	offset barOr, offset barXor, offset barAnd, offset barCopy, offset barNot

; for these: AL = the pattern, BL = the bits of the byte that belong to the bar. Only barCopy is used
barOr:
	or	es:[di], al
	ret

barXor:
	xor	es:[di], al
	ret

barAnd:
	not	bl
	or	al, bl
	and	es:[di], al
	ret

barNot:
	not	al
	jmp	short barCopy

barCopy:
	and	al, bl
	not	bl
	and	bl, es:[di]
	or	al, bl
	mov	es:[di], al
	ret

; 12h: fill AX, BX to CX, DX with the pattern
patternBar:
	cmp	ax, cx
	jb	@@columns
	xchg	cx, ax
@@columns:
	cmp	bx, dx
	jb	@@rows
	xchg	bx, dx
@@rows:
	mov	si, ax
	mov	barLeft, al
	mov	di, bx
	mov	al, 3			; barCopy
	push	cs
	pop	es
	and	bx, 7			; the row of the pattern
	cmp	oneBit, 0
	jne	@@pattern
	shl	bx, 1
@@pattern:
	add	bx, offset patternBits
	sub	dx, di
	inc	dx
	mov	barRows, dx
	push	bx
	xor	bh, bh
	mov	bl, al
	shl	bl, 1
	add	bx, offset barPuts
	mov	bx, [bx]
	mov	barPut, bx
	mov	bx, si
	mov	ax, cx
	sub	ax, bx
	mov	barWidth, al
	shr	ax, 1			; the bytes, less 1
	shr	ax, 1
	cmp	oneBit, 0
	je	@@width
	shr	ax, 1
@@width:
	inc	ax
	pop	bx
	push	ax
	push	si
	push	cx
	push	es
	push	bx
	call	pixelAddress
	mov	barRow, bl
	cld
	pop	si
	pop	ds
	mov	cl, al
	pop	bx
	call	pixelInByte
	cmp	cs:oneBit, 0
	jne	@@right
	inc	bl
@@right:
	mov	ch, cs:upToPixel[bx]	; the last byte's part
	pop	bx
	call	pixelInByte
	mov	bh, cs:fromPixel[bx]	; the first byte's part
	mov	bl, ch
	pop	bp			; BP = the bytes, CL = the first pixel's shift
	mov	al, cs:barRow
@@row:
	push	ax
	push	bx
	push	bp
	push	di
	cmp	cs:oneBit, 0
	je	@@twoBits
	lodsb
	mov	ah, al
	jmp	short @@put
@@twoBits:
	lodsw
	test	cs:barLeft, 4
	jnz	@@put
	xchg	ah, al
@@put:
	push	si
	mov	dx, ax
	call	barLine
	pop	si
	mov	ax, 10h
	cmp	cs:oneBit, 0
	je	@@size
	mov	ax, 8
@@size:
	add	ax, offset patternBits
	cmp	si, ax
	jb	@@next
	mov	si, offset patternBits	; the pattern starts again
@@next:
	pop	di
	pop	bp
	pop	bx
	pop	ax
	xchg	bx, di
	call	nextRow
	xchg	bx, di
	dec	cs:barRows
	jnz	@@row
	push	cs
	pop	ds
	ret

; one row: DL, DH = the pattern of even and odd bytes; BH, BL = the first and last byte's parts
barLine:
	push	bx
	mov	al, dl
	dec	bp
	mov	bl, bh
	and	bp, bp
	jz	@@last
@@byte:
	call	cs:barPut
	mov	bl, 0FFh
	inc	di
	xchg	dh, dl
	mov	al, dl
	dec	bp
	jnz	@@byte
@@last:
	mov	ah, dh
	mov	dh, 3
	cmp	cs:oneBit, 0
	je	@@bits
	mov	dh, 7
@@bits:
	mov	dl, cs:barWidth
	and	dl, dh
	sub	dh, dl			; does the last byte end before the bar?
	mov	dl, cl
	cmp	cs:oneBit, 0
	jne	@@shift
	shr	dl, 1
@@shift:
	cmp	dh, dl
	pop	dx
	jge	@@end
	call	cs:barPut
	inc	di
	mov	al, ah
	mov	bl, 0FFh
@@end:
	and	bl, dl
	call	cs:barPut
	ret

; AL, BL = the first bit of column BX in its byte
pixelInByte:
	and	bx, 7
	cmp	cs:oneBit, 0
	jne	@@oneBit
	and	bl, 3
	shl	bl, 1
@@oneBit:
	mov	al, bl
	ret

; the bits from a pixel on, and up to a pixel; with two bits to a pixel, twice the pixel (and 1 more for the end)
fromPixel	db	0FFh, 7Fh, 3Fh, 1Fh, 0Fh, 7, 3, 1
upToPixel	db	80h, 0C0h, 0E0h, 0F0h, 0F8h, 0FCh, 0FEh, 0FFh
colorBytes	db	0, 55h, 0AAh, 0FFh	; four pixels of each colour

; ES:DI = the byte of the pixel SI, DI; CL = the first bit's number in it, AL = the mask of the other pixels
; (turned right), BL = the row's number for nextRow, which is set for down
pixelAddress:
	xor	al, al

; the same with AL = 80h for up
pixelStepAddress:
	call	chooseStep
	mov	dx, di
	push	di
	mov	al, screenMode
	cmp	al, MODE_MCGA
	jae	@@even
	and	dx, 0FEh
@@even:
	cmp	al, MODE_HERC
	jb	@@row
	shr	dx, 1
	shr	dx, 1
@@row:
	mov	ax, rowBytes
	mul	dx
	mov	bx, ax
	mov	dx, si
	mov	cx, 302h
	mov	al, 3Fh
	mov	ah, oneBit
	and	ah, ah
	jz	@@column
	mov	cx, 703h
	mov	al, 7Fh
@@column:
	and	ch, dl
	shr	dx, cl
	add	bx, dx
	and	ah, ah
	jnz	@@mask
	shl	ch, 1
@@mask:
	mov	cl, ch
	ror	al, cl
	xchg	al, cl
	mov	di, bx
	mov	es, screen
	pop	bx
	mov	ah, screenMode
	cmp	ah, MODE_MCGA
	jae	@@banks
	and	bl, 1
	jz	@@end
	add	di, BANK_SIZE
@@end:
	ret
@@banks:
	cmp	ah, MODE_HERC
	jb	@@return
	and	bx, 3
	shl	bl, 1
	mov	es, hercBanks[bx]
	cmp	ah, MODE_ATT
	jne	@@number
	mov	es, attBanks[bx]
@@number:
	shr	bl, 1
@@return:
	ret
CODE	ends

	end
