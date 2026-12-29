; /* target: ovr339 */
; /* place: PAGEINIT_TEXT ovr339:0057 */
; /* place: _DATA DS:86B0 */
; /* opts: /mu */
; IDADAPT.ASM: finds out which video adapters and monitors the computer has, and reads the state of the one in use:
; void identifyVideo(videoState far *state). The debugger has a later form of it (td/src/screen/IDADAPT.ASM).
;
; Everywhere ES:DI is the address of the caller's videoState. The BIOS's memory is read through selectorOf(), because this
; program was also to run in protected mode, under a DOS extender (haveExtended); there the BIOS is called by a function of DOS.
	include	PAGES.INC
	include	VIDEO.INC
	extrn	selectorOf:far, freeSelector:far, correctForm:far

VIDEO		equ	10h		; the BIOS's interrupt
BIOS_SEGMENT	equ	40h		; its data
BIOS_BYTES	equ	90h
HERCULES_MODE	equ	65h		; there: what was written to the mode register
DOS_CALL_BIOS	equ	0E3h		; of the DOS extender: interrupt AL with the registers at DS:DX
SCAN_LINES_200	equ	200
SCAN_LINES_350	equ	350
SCAN_LINES_400	equ	400
STATUS_MONO	equ	3BAh
CURSOR_LOW	equ	0Fh		; the 6845's register that findCrtc writes to
TEST_VALUE	equ	66h

; adapters
VA_MDA		equ	1
VA_CGA		equ	2
VA_EGA		equ	4
VA_MCGA		equ	8
VA_VGA		equ	10h
VA_ATI		equ	20h		; an EGA with ATI's BIOS
VA_HERCULES	equ	40h
VA_HERCPLUS	equ	80h
VA_INCOLOR	equ	100h
VA_VIDEO7	equ	200h		; a VGA with the functions 6Fxxh of Video Seven
VIDEO7_ID	equ	'V7'

; monitors
VD_MONO		equ	1
VD_COLOUR	equ	2
VD_EGA		equ	4
VD_ANALOG	equ	8		; with VD_MONO: black and white
VD_VGA		equ	10h

; computers
PC_FIRST	equ	1
PC_XT		equ	2
PC_JUNIOR	equ	4
PC_AT		equ	8
PC_COMPAQ	equ	10h
PC_COMPAQ_PLUS	equ	30h		; it has the bit of PC_COMPAQ
PC_PS2		equ	40h

; colours, as in VIDEO.H
NO_COLOURS	equ	0
ALL_COLOURS	equ	1
GREY_COLOURS	equ	2

MODE_MONO	equ	7
MODE_HERCULES	equ	0Fh		; its graphics
MODE_44_LINES	equ	10h		; added to the mode with an ATI
MODE_132	equ	20h

; where some bytes that tell something are, and the bytes themselves
mark		struc
place		dd	?
bytes		db	?		; ended by 0
mark		ends

_DATA	segment	word public 'DATA'
	extrn	haveExtended:byte

; the monitor of an EGA, by its switches 1 to 4 without the first
egaDisplays	dw	VD_COLOUR, VD_EGA, VD_MONO, VD_COLOUR, VD_EGA, VD_MONO

; adapter and monitor for the numbers that function 1Ah of a PS/2's BIOS gives
combinations	dw	0, 0
		dw	VA_MDA, VD_MONO
		dw	VA_CGA, VD_COLOUR
		dw	0, 0
		dw	VA_EGA, VD_EGA
		dw	VA_EGA, VD_MONO
		dw	0, 0
		dw	VA_VGA, VD_ANALOG + VD_MONO
		dw	VA_VGA, VD_VGA
		dw	0, 0
		dw	VA_MCGA, VD_EGA
		dw	VA_MCGA, VD_ANALOG + VD_MONO
		dw	VA_MCGA, VD_VGA

; what is looked for, in this order. The flag goes to 0 when an earlier search has settled the question
search		struc
wanted		db	1
finder		dd	?
search		ends
searches	label	search
findsPs2	search	<, findPs2>
findsEga	search	<, searchEga>
findsCga	search	<, findCga>
findsMono	search	<, findMono>
SEARCH_COUNT	equ	4

atiMark		dd	0C0030000h
		db	' 761295520', 0
modelByte	dd	0FFFF000Eh
modelBytes	db	0FFh, 0FEh, 0FDh, 0FCh, 2Dh, 9Ah, 0F8h, 0
MODELS		equ	$ - modelBytes
models_		dw	PC_FIRST, PC_XT, PC_JUNIOR, PC_AT, PC_COMPAQ, PC_COMPAQ_PLUS, PC_PS2, 0
compaqMark	dd	0FFFE000Ah
		db	'COMPAQ', 0

; what was found the first time
foundAdapter	dw	0
foundOther	dw	0
foundDisplay	dw	0
foundOtherDisplay dw	0
foundComputer	db	0
foundMouse	db	0

_DATA	ends

PAGEINIT_TEXT	segment	byte public 'CODE'
	assume	cs:PAGEINIT_TEXT, ds:DGROUP
	public	identifyVideo, addAdapter, findPs2, searchEga, findCga, findMono

; int VIDEO, or the same through DOS; the caller takes two bytes off the stack. Changes no register of its own
CALL_VIDEO	macro	function
	local	extended, called
	mov	ax, VIDEO
	push	ax
	mov	ax, function
	push	ax
	push	es
	mov	ax, DGROUP
	mov	es, ax
	assume	es:DGROUP
	cmp	es:haveExtended, 0
	assume	es:nothing
	pop	es
	pop	ax
	jne	extended
	int	VIDEO
	jmp	short called
extended:
	call	callBiosByDos
called:
	inc	sp
	inc	sp
	endm

identifyVideo	proc	far
	push	bp
	mov	bp, sp
	push	si
	push	di
	cld
	les	di, [bp+6]
	call	readBiosData
	mov	al, foundComputer
	mov	es:[di].computer, al
	mov	ax, foundOtherDisplay
	mov	es:[di].otherMonitor, ax
	mov	ax, foundDisplay
	mov	es:[di].monitor, ax
	mov	al, foundMouse
	mov	es:[di].mouse, al
	mov	ax, foundOther
	mov	es:[di].otherAdapter, ax
	mov	ax, foundAdapter
	mov	es:[di].adapter, ax
	or	ax, ax
	je	firstTime
	call	putActiveFirst
	jmp	short known

firstTime:
	mov	cx, SEARCH_COUNT
	mov	si, offset DGROUP:searches
nextSearch:
	lodsb
	test	al, al
	lodsw
	lodsw
	je	skipped
	push	si
	push	cx
	call	dword ptr [si-4]
	pop	cx
	pop	si
skipped:
	loop	nextSearch
	call	putActiveFirst
	call	checkOther
	call	findMakers
	call	findComputer
	call	findMouse
	mov	ax, es:[di].adapter
	mov	foundAdapter, ax
	mov	ax, es:[di].otherAdapter
	mov	foundOther, ax
	mov	ax, es:[di].monitor
	mov	foundDisplay, ax
	mov	ax, es:[di].otherMonitor
	mov	foundOtherDisplay, ax
	mov	al, es:[di].computer
	mov	foundComputer, al
	mov	al, es:[di].mouse
	mov	foundMouse, al

known:
	call	describeScreen
	pop	di
	pop	si
	pop	bp
	ret	4
identifyVideo	endp

; AX is an adapter that was found and BX its monitor: put them in the first free place
addAdapter	proc	near
	push	si
	lea	si, [di].adapter
	cmp	byte ptr es:[si], 0
	je	isFree
	lea	si, [di].otherAdapter
isFree:
	mov	es:[si], ax
	mov	es:[si+2], bx
	pop	si
	ret
addAdapter	endp

; the BIOS of a PS/2 or a VGA knows both adapters
findPs2		proc	far
	mov	ax, 1A00h
	int	VIDEO
	cmp	al, 1Ah
	jne	noPs2
	mov	cx, bx
	mov	bh, 0
	or	ch, ch
	jz	onlyOne
	mov	bl, ch
	shl	bx, 1
	shl	bx, 1
	mov	ax, combinations[bx]
	mov	es:[di].otherAdapter, ax
	mov	ax, combinations[bx + 2]
	mov	es:[di].otherMonitor, ax
	mov	bl, cl
	mov	bh, 0
onlyOne:
	shl	bx, 1
	shl	bx, 1
	mov	ax, combinations[bx]
	mov	es:[di].adapter, ax
	mov	ax, combinations[bx + 2]
	mov	es:[di].monitor, ax
	mov	al, 0
	mov	findsCga.wanted, al
	mov	findsEga.wanted, al
	mov	findsMono.wanted, al
	lea	bx, [di].adapter		; an MDA may be a Hercules: let findMono do it
	test	word ptr es:[bx], VA_MDA
	jnz	isMda
	lea	bx, [di].otherAdapter
	test	word ptr es:[bx], VA_MDA
	jz	noPs2
isMda:
	mov	word ptr es:[bx], 0
	mov	findsMono.wanted, 0FFh
noPs2:
	mov	findsPs2.wanted, 0
	ret
findPs2		endp

searchEga		proc	far
	mov	bl, 10h				; what does the BIOS know of an EGA?
	mov	ah, 12h
	int	VIDEO
	cmp	bl, 10h
	je	noEga
	mov	ax, VA_EGA
	mov	bx, offset DGROUP:egaDisplays
	and	cx, 0FEh			; CL has the switches
	add	bx, cx
	mov	bx, [bx]
	call	addAdapter
	test	bx, VD_MONO
	jnz	egaIsMono
	mov	findsCga.wanted, 0		; they cannot be there together
	jmp	short noEga
egaIsMono:
	mov	findsMono.wanted, 0
noEga:
	mov	findsEga.wanted, 0
	ret
searchEga		endp

findCga		proc	far
	mov	dx, CRTC_COLOUR
	call	findCrtc
	jc	noCga
	mov	ax, VA_CGA
	mov	bx, VD_COLOUR
	call	addAdapter
noCga:
	mov	findsCga.wanted, 0
	ret
findCga		endp

; an MDA, or a Hercules, whose status port has a bit that changes and a number
findMono	proc	far
	mov	dx, CRTC_MONO
	call	findCrtc
	jc	noMono
	mov	cx, 0FFFFh
	call	waitVertical
	jcxz	plainMda
	mov	dl, STATUS_MONO and 0FFh
	in	al, dx
	mov	cl, al
	and	cl, 70h
	mov	ax, VA_INCOLOR + VA_HERCULES + VA_MDA
	mov	bx, VD_EGA
	cmp	cl, 50h
	je	addMono
	mov	ax, VA_HERCPLUS + VA_HERCULES + VA_MDA
	cmp	cl, 10h
	je	monoDisplay
	mov	ax, VA_HERCULES + VA_MDA
	jmp	short monoDisplay
plainMda:
	mov	ax, VA_MDA
monoDisplay:
	mov	bx, VD_MONO
addMono:
	call	addAdapter
noMono:
	mov	findsMono.wanted, 0
	ret
findMono	endp

; carry when there is no 6845 at the port DX: a register does not keep what is written to it
findCrtc	proc	near
	mov	al, CURSOR_LOW
	out	dx, al
	inc	dx
	in	al, dx
	mov	ah, al
	mov	al, TEST_VALUE
	out	dx, al
	mov	cx, 100h
settle:
	loop	settle
	in	al, dx
	xchg	ah, al
	out	dx, al
	cmp	ah, TEST_VALUE
	je	thereIsOne
	stc
thereIsOne:
	ret
findCrtc	endp

; exchanges the adapters when the BIOS's port is that of the other one
putActiveFirst	proc	near
	cmp	es:[di].otherAdapter, 0
	je	inOrder
	cmp	byte ptr es:[di].port, CRTC_MONO and 0FFh
	je	monoIsActive
	test	es:[di].monitor, VD_MONO
	jz	inOrder
	jmp	short exchange
monoIsActive:
	test	es:[di].monitor, VD_MONO
	jnz	inOrder
exchange:
	mov	ax, es:[di].adapter
	xchg	ax, es:[di].otherAdapter
	mov	es:[di].adapter, ax
	mov	ax, es:[di].monitor
	xchg	ax, es:[di].otherMonitor
	mov	es:[di].monitor, ax
inOrder:
	ret
putActiveFirst	endp

; forgets the other adapter when it has no 6845 that answers
checkOther	proc	near
	cmp	es:[di].otherAdapter, 0
	je	checked
	mov	dx, CRTC_MONO
	test	es:[di].otherMonitor, VD_MONO
	jnz	havePort
	mov	dx, CRTC_COLOUR
havePort:
	call	findCrtc
	jnc	checked
	xor	ax, ax
	mov	es:[di].otherAdapter, ax
	mov	es:[di].otherMonitor, ax
checked:
	ret
checkOther	endp

findMakers	proc	near
	lea	bx, [di].adapter
	call	findMaker
	lea	bx, [di].otherAdapter
	call	findMaker
	ret
findMakers	endp

; an EGA of ATI, or a VGA of Video Seven? BX has the offset of the adapter
findMaker	proc	near
	test	word ptr es:[bx], VA_EGA
	je	notEga
	mov	ax, offset DGROUP:atiMark
	call	compareMark
	mov	ax, VA_ATI
	je	isMaker
	jmp	short noMaker
notEga:
	test	word ptr es:[bx], VA_VGA
	je	noMaker
	push	bx
	CALL_VIDEO 6F00h
	cmp	bx, VIDEO7_ID
	mov	ax, VA_VIDEO7
	pop	bx
	jne	noMaker
isMaker:
	or	es:[bx], ax
noMaker:
	ret
findMaker	endp

readBiosData	proc	near
	push	si
	push	di
	push	ds
	push	es
	mov	ax, BIOS_SEGMENT
	push	ax
	mov	ax, BIOS_BYTES
	push	ax
	call	selectorOf
	pop	es
	mov	ds, ax
	sub	si, si
	lea	di, [di].biosData
	mov	cx, BIOS_WORDS
	rep	movsw
	pop	ax
	push	es
	push	ds
	mov	ds, ax
	call	freeSelector
	pop	es
	pop	di
	pop	si
	ret
readBiosData	endp

; the computer, by the last byte but one of its BIOS, or by the name of Compaq
findComputer	proc	near
	push	di
	push	es
	push	word ptr modelByte+2
	mov	ax, 10h
	push	ax
	call	selectorOf
	mov	es, ax
	mov	di, word ptr modelByte
	mov	al, es:[di]
	push	ax
	push	es
	call	freeSelector
	pop	ax
	push	ds
	pop	es
	mov	di, offset DGROUP:modelBytes
	mov	cx, MODELS
	repne	scasb
	dec	di				; the last when there is none that is equal
	mov	ax, offset DGROUP:modelBytes
	sub	di, ax
	shl	di, 1
	mov	ax, models_[di]
	cmp	al, PC_COMPAQ
	je	haveComputer
	cmp	al, PC_COMPAQ_PLUS
	je	haveComputer
	push	ax
	mov	ax, offset DGROUP:compaqMark
	call	compareMark
	pop	ax
	jne	haveComputer
	mov	al, PC_COMPAQ
haveComputer:
	pop	es
	pop	di
	mov	es:[di].computer, al
	ret
findComputer	endp

; fills in what is behind the BIOS's data: mode, lines, cursor, memory
describeScreen	proc	near
	push	es
	push	ds
	push	ds
	push	es
	pop	ds
	pop	es
	assume	ds:nothing, es:DGROUP
	mov	al, 25
	test	[di].adapter, VA_EGA + VA_MCGA + VA_VGA
	je	haveRows
	push	ax
	push	di
	push	bp
	push	es
	mov	ax, VIDEO
	push	ax
	mov	ax, 1130h			; CX: lines of a character, DL: the last row
	mov	bh, 0
	mov	dl, 0ffh
	push	ax
	push	es
	mov	ax, DGROUP
	mov	es, ax
	cmp	es:haveExtended, 0
	pop	es
	pop	ax
	jne	rowsByDos
	int	VIDEO
	jmp	short rowsKnown
rowsByDos:
	call	callBiosByDos
rowsKnown:
	inc	sp
	inc	sp
	pop	es
	pop	bp
	pop	di
	pop	ax
	inc	dl
	je	haveRows			; the BIOS does not have the function
	mov	al, dl
	push	ax
	mul	cl
	mov	cx, SCAN_LINES_200
	cmp	ax, cx
	jbe	haveLines
	mov	cx, SCAN_LINES_350
	cmp	ax, cx
	jbe	haveLines
	mov	cx, SCAN_LINES_400
haveLines:
	mov	[di].scanLines, cx
	pop	ax
haveRows:
	mov	[di].rows, al

	mov	ax, [di].adapter
	test	ax, VA_VIDEO7
	je	notVideo7
	CALL_VIDEO 6F04h
	jmp	short haveMode
notVideo7:
	test	ax, VA_ATI
	je	ordinary
	mov	al, [di].biosMode
	cmp	al, 4
	jb	atiText
	cmp	al, MODE_MONO
	jne	ordinary
atiText:
	cmp	[di].lastRow, 44
	jne	not44
	or	al, MODE_44_LINES
not44:
	cmp	[di].columns, 132
	jne	haveMode
	or	al, MODE_132
	jmp	short haveMode
ordinary:
	mov	al, [di].biosMode
	and	al, 7fh
	test	word ptr [di].adapter, VA_HERCULES
	je	haveMode
	call	herculesMode
haveMode:
	mov	[di].realMode, al

	mov	ah, NO_COLOURS
	mov	bx, 0b000h
	cmp	byte ptr [di].port, CRTC_MONO and 0ffh
	je	haveSegment
	mov	bh, 0b8h
	mov	ah, GREY_COLOURS
	cmp	al, 0				; modes 0 and 2 have no colours
	je	haveSegment
	cmp	al, 2
	je	haveSegment
	mov	ah, ALL_COLOURS
haveSegment:
	mov	[di].tableNumber, ah
; DS is the segment of the caller's videoState here, so this is right only for one in DGROUP
	assume	ds:DGROUP
	cmp	byte ptr ds:haveExtended, 0
	assume	ds:nothing
	je	realSegment
	xchg	bh, bl				; the extender's selectors for it: B0h and B8h
realSegment:
	mov	[di].screenSegment, bx

	mov	al, 0
	test	[di].adapter, VA_CGA
	je	haveSnow
	test	[di].computer, PC_COMPAQ	; Compaq's CGA shows none
	jne	haveSnow
	mov	al, 0ffh
haveSnow:
	mov	[di].snowy, al
	pop	ds
	pop	es
	assume	ds:DGROUP, es:nothing
	push	es:[di].adapter
	push	es:[di].cursorShape
	call	correctForm
	mov	es:[di].shape, ax
	ret
describeScreen	endp

; AL: the mode of a Hercules, by what was written to its mode register
herculesMode	proc	near
	push	es
	mov	ax, BIOS_SEGMENT
	push	ax
	mov	ax, BIOS_BYTES
	push	ax
	call	selectorOf
	mov	es, ax
	mov	al, es:[HERCULES_MODE]
	push	ax
	push	es
	call	freeSelector
	pop	ax
	test	al, 2				; graphics
	mov	al, MODE_HERCULES
	jne	haveHercules
	mov	al, MODE_MONO
haveHercules:
	pop	es
	ret
herculesMode	endp

; the zero flag is set when the bytes of the mark at AX are where its address says
compareMark	proc	near
	push	bx
	push	cx
	push	dx
	push	si
	push	di
	push	es
	mov	si, ax
	add	si, bytes
	mov	di, ax
	push	word ptr [di].place+2
	mov	ax, 10h
	push	ax
	call	selectorOf
	mov	es, ax
	mov	di, word ptr [di].place
nextByte:
	cmp	byte ptr [si], 0
	je	compared
	cmpsb
	je	nextByte
compared:
	pushf
	push	es
	call	freeSelector
	popf
	pop	es
	pop	di
	pop	si
	pop	dx
	pop	cx
	pop	bx
	ret
compareMark	endp

; waits for a whole pulse of bit 7 of an MDA's status port, each change at most CX readings long. CX is 0
; when the bit does not change, as on an MDA. BX counts the readings
waitVertical	proc	near
	push	si
	mov	dx, STATUS_MONO
	mov	si, cx
	xor	bx, bx
untilOff:
	in	al, dx
	test	al, 80h
	loopnz	untilOff
	jne	noPulse
	mov	cx, si
	cli
untilOn:
	in	al, dx
	inc	bx
	test	al, 80h
	loopz	untilOn
	jz	noPulse
	mov	cx, si
untilOffAgain:
	in	al, dx
	inc	bx
	test	al, 80h
	loopnz	untilOffAgain
noPulse:
	sti
	pop	si
	ret
waitVertical	endp

; how many buttons the mouse has. This resets its driver
findMouse	proc	near
	push	es
	push	di
	mov	ax, 3533h			; is there a driver?
	int	21h
	mov	ax, es
	or	ax, bx
	pop	di
	pop	es
	je	noMouse
	xor	ax, ax
	int	33h
	or	ax, ax
	je	noMouse
	mov	es:[di].mouse, bl
noMouse:
	ret
findMouse	endp

; the interrupt that is on the stack, through the DOS extender. No register comes back
callBiosByDos	proc	near
	push	bp
	mov	bp, sp
	push	es
	push	ds
	push	di
	push	si
	pushf
	push	dx
	push	cx
	push	bx
	push	ax
	mov	dx, sp
	push	ss
	pop	ds
	mov	bx, 8				; meaning not known
	mov	al, [bp+4]
	mov	ah, DOS_CALL_BIOS
	int	21h
	pop	ax
	pop	bx
	pop	cx
	pop	dx
	popf
	pop	si
	pop	di
	pop	ds
	pop	es
	pop	bp
	ret
callBiosByDos	endp

PAGEINIT_TEXT	ends
	end
