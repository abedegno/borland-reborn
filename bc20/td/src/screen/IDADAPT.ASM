; /* target: seg030 */
; /* tprof: seg048 */
; /* tprof bc30: seg055 */
; /* tdw: seg034_1B5C */
; /* tdw bc30: seg044_0000 */
; /* tprofw bc30: seg037_1370 */
; /* td286: seg114 */
; /* td286 bc30: seg121 */
; /* opts: /mx /m */
; /* td bc30: seg030 */
; IDADAPT.ASM: finds out which video adapters and monitors the computer has, and reads the state of the one
; in use. NOSMART (from the profile) keeps LEA with a direct address and the far call of fitCursor as they
; are written; /m takes out the NOPs that one pass leaves behind short jumps.
;
; Everywhere DI has the offset of the caller's videoState (VIDEO.H). Its segment is in ES, but most of the code
; that fills in the monitors, and findActive, use DS: it must be in DGROUP.
;
; TDW and TD286.EXE run in protected mode: they need a selector for each segment of the BIOS. In TD286.EXE the kernel calls the video BIOS.

VIDEO		equ	10h		; the BIOS's interrupt
SCAN_LINES_200	equ	200
SCAN_LINES_350	equ	350
SCAN_LINES_400	equ	400
CRTC_MONO	equ	3B4h		; the 6845's index register
CRTC_COLOUR	equ	3D4h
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

MODE_MONO	equ	7
MODE_HERCULES	equ	0Fh		; its graphics
MODE_44_LINES	equ	10h		; added to the mode with an ATI
MODE_132	equ	20h

videoState	struc
adapter		dw	?
monitor		dw	?
otherAdapter	dw	?
otherMonitor	dw	?
equipment	dw	?		; 0040:0010
biosMode	db	?		; 30 bytes from 0040:0049
columns		dw	?
pageSize	dw	?
pageStart	dw	?
cursors		dw	8 dup (?)
cursorShape	dw	?
activePage	db	?
port		dw	?
modeRegister	db	?
palette		db	?
lastRow		db	?		; 12 bytes from 0040:0084
charHeight	dw	?
egaInfo		db	?
otherBytes	db	8 dup (?)	; the BIOS's, which only go back to it
screenSegment	dw	?
realMode	db	?
rows		db	?
shape		dw	?
scanLines	dw	?
colours		db	?
computer	db	?
snow		db	?
cells		dd	?
videoState	ends

; where some bytes that tell something are, and the bytes themselves
mark		struc
place		dd	?
bytes		db	?		; ended by 0
mark		ends

ifdef TD286
; what the kernel's service for an interrupt of real mode gets and gives (PROTECT.H)
DOS		equ	21h
REAL_INTERRUPT	equ	0E3h
realRegisters	struc
realAx		dw	0
realBx		dw	0
realCx		dw	0
realDx		dw	0
realBp		dw	0
realSi		dw	0
realDi		dw	0
realDs		dw	0
realEs		dw	0
realRegisters	ends

extrn	SELECTORINPROGRAM:far		; REALPART.C: a selector for a segment of real mode
selectorOf	equ	SELECTORINPROGRAM

videoBios	macro
	call	far ptr _realInt10
	endm
else
videoBios	macro
	int	VIDEO
	endm
endif

DGROUP	group	_DATA
ifdef TDW
; here, outside the segments: in one of them it would be taken for a part of it, and the linker could not reach it
	extrn	LOWSELECTOR:far			; DLLS.C: Windows' selector for a segment of the first megabyte
selectorOf	equ	LOWSELECTOR
endif

_DATA	segment	word public 'DATA'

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
wanted		db	0
finder		dw	?
search		ends
searches	label	search
findsPs2	search	<, findPs2>
findsEga	search	<, findEga>
findsCga	search	<, findCga>
findsMono	search	<, findMono>
SEARCH_COUNT	equ	4

atiMark		dd	0C0000030h
		db	' 761295520', 0
modelByte	dd	0F000FFFEh
modelBytes	db	0FFh, 0FEh, 0FDh, 0FCh, 2Dh, 9Ah, 0F8h, 0
MODELS		equ	$ - modelBytes
models_		dw	PC_FIRST, PC_XT, PC_JUNIOR, PC_AT, PC_COMPAQ, PC_COMPAQ_PLUS, PC_PS2, 0
compaqMark	dd	0F000FFEAh
		db	'COMPAQ', 0

; what was found the first time
foundAdapter	dw	0
foundOther	dw	0
foundDisplay	dw	0
foundOtherDisplay dw	0
foundComputer	db	0
ifdef TD286
biosRegisters	realRegisters	<>
endif

ifdef TDW
; the registers for an interrupt in real mode, as DPMI wants them
realRegisters	struc
realDi		dd	?
realSi		dd	?
realBp		dd	?
		dd	?
realBx		dd	?
realDx		dd	?
realCx		dd	?
realAx		dd	?
realFlags	dw	?
realEs		dw	?
realDs		dw	?
realOthers	dw	6 dup (?)		; FS, GS, IP, CS, SP, SS
realRegisters	ends
SIMULATE_INT	equ	300h			; DPMI's function
real		realRegisters	<>
endif

_DATA	ends

IDADAPT_TEXT	segment	word public 'CODE'
	assume	cs:IDADAPT_TEXT, ds:DGROUP
	public	IDENTIFYVIDEO
ifdef TD286
	public	_realInt10

; int 10h in real mode, with the caller's registers. All but BP come back as the BIOS leaves them; DS is the caller's
_realInt10	proc	far
	push	ds
	push	ax
	mov	ax, DGROUP
	mov	ds, ax
	pop	biosRegisters.realAx
	pop	biosRegisters.realDs
	mov	biosRegisters.realBx, bx
	mov	biosRegisters.realCx, cx
	mov	biosRegisters.realDx, dx
	mov	biosRegisters.realSi, si
	mov	biosRegisters.realDi, di
	mov	biosRegisters.realEs, es
	mov	bx, size realRegisters
	mov	ax, REAL_INTERRUPT * 100h + VIDEO
	mov	dx, offset DGROUP:biosRegisters
	int	DOS
	mov	ax, DGROUP
	mov	ds, ax
	mov	ax, biosRegisters.realAx
	mov	bx, biosRegisters.realBx
	mov	cx, biosRegisters.realCx
	mov	dx, biosRegisters.realDx
	mov	si, biosRegisters.realSi
	mov	di, biosRegisters.realDi
	mov	ds, biosRegisters.realDs
	ret
_realInt10	endp
endif
ifdef TDW
	public	_realInt10

; the BIOS's interrupt 10h in real mode, by DPMI. AX, BX, CX, DX and DI go in and come back; SI is the segment for ES
_realInt10	proc	far
	push	ds
	push	ax
	mov	ax, seg real
	mov	ds, ax
	pop	word ptr real.realAx
	pop	word ptr real.realDs
	mov	word ptr real.realBx, bx
	mov	word ptr real.realCx, cx
	mov	word ptr real.realDx, dx
	mov	word ptr real.realDi, di
	mov	real.realEs, si
	mov	ax, ds
	mov	es, ax
	mov	di, offset DGROUP:real
	mov	bx, VIDEO
	xor	cx, cx
	mov	ax, SIMULATE_INT
	int	31h
	mov	ax, seg real
	mov	ds, ax
	mov	ax, word ptr real.realAx
	mov	bx, word ptr real.realBx
	mov	cx, word ptr real.realCx
	mov	dx, word ptr real.realDx
	mov	di, word ptr real.realDi
	mov	si, real.realEs
	mov	ds, real.realDs
	ret
_realInt10	endp
endif

; the cursor's shape in AX, for the adapter in DX: the BIOS does not always tell the truth about it
fitCursor	proc	far
	test	dx, VA_MDA
	jz	notMda
	cmp	ax, 607h
	jne	fitted
	mov	ax, 0B0Ch
	jmp	fitted
notMda:
	test	dx, VA_CGA
	jz	fitted
	cmp	ax, 67h
	jne	fitted
	mov	ax, 607h
fitted:
	ret
fitCursor	endp

; void far pascal identifyVideo(videoState far *v)
IDENTIFYVIDEO	proc	far
	push	bp
	mov	bp, sp
	push	bx
	push	si
	push	di
	push	es
	les	di, [bp + 6]
	call	readBiosData
	mov	al, foundComputer
	mov	es:[di].computer, al
	mov	ax, foundOtherDisplay
	mov	es:[di].otherMonitor, ax
	mov	ax, foundDisplay
	mov	es:[di].monitor, ax
	mov	ax, foundOther
	mov	es:[di].otherAdapter, ax
	mov	ax, foundAdapter
	mov	es:[di].adapter, ax
	or	ax, ax
	jz	firstTime
	call	putActiveFirst
	jmp	known

firstTime:
	mov	al, 0FFh
	mov	findsPs2.wanted, al
	mov	findsCga.wanted, al
	mov	findsEga.wanted, al
	mov	findsMono.wanted, al
	mov	cx, SEARCH_COUNT
	lea	si, searches
nextSearch:
	cld
	lodsb
	test	al, al
	lodsw
	jz	skipped
	push	si
	push	cx
	call	ax
	pop	cx
	pop	si
skipped:
	loop	nextSearch
	call	putActiveFirst
	call	checkOther
	call	findMakers
	call	findComputer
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

known:
	call	describeScreen
	pop	es
	pop	di
	pop	si
	pop	bx
	pop	bp
	ret	4
IDENTIFYVIDEO	endp

; AX is an adapter that was found and BX its monitor: put them in the first free place
addAdapter	proc	near
	push	si
	lea	si, [di].adapter
	cmp	byte ptr [si], 0
	je	isFree
	lea	si, [di].otherAdapter
isFree:
	mov	[si], ax
	mov	[si + 2], bx
	pop	si
	ret
addAdapter	endp

; the BIOS of a PS/2 or a VGA knows both adapters
findPs2		proc	near
	mov	ax, 1A00h
	videoBios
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
	test	word ptr [bx], VA_MDA
	jnz	isMda
	lea	bx, [di].otherAdapter
	test	word ptr [bx], VA_MDA
	jz	noPs2
isMda:
	mov	word ptr [bx], 0
	mov	findsMono.wanted, 0FFh
noPs2:
	mov	findsPs2.wanted, 0
	ret
findPs2		endp

findEga		proc	near
	mov	bl, 10h				; what does the BIOS know of an EGA?
	mov	ah, 12h
	videoBios
	cmp	bl, 10h
	je	noEga
	mov	ax, VA_EGA
	lea	bx, egaDisplays
	and	cx, 0FEh			; CL has the switches
	add	bx, cx
	mov	bx, [bx]
	call	addAdapter
	test	bx, VD_MONO
	jnz	egaIsMono
	mov	findsCga.wanted, 0		; they cannot be there together
	jmp	noEga
egaIsMono:
	mov	findsMono.wanted, 0
noEga:
	mov	findsEga.wanted, 0
	ret
findEga		endp

findCga		proc	near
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
findMono	proc	near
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
	jmp	monoDisplay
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
	cmp	byte ptr [di].port, CRTC_MONO and 0FFh
	je	monoIsActive
	test	es:[di].monitor, VD_MONO
	jz	inOrder
	jmp	exchange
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
	test	word ptr [bx], VA_EGA
	jz	notEga
	lea	ax, atiMark
	call	compareMark
	mov	ax, VA_ATI
	je	isMaker
	jmp	noMaker
notEga:
	test	word ptr [bx], VA_VGA
	jz	noMaker
	push	bx
	mov	ax, 6F00h
	videoBios
	cmp	bx, VIDEO7_ID
	mov	ax, VA_VIDEO7
	pop	bx
	jne	noMaker
isMaker:
	or	[bx], ax
noMaker:
	ret
findMaker	endp

readBiosData	proc	near
	push	si
	push	di
	push	ds
	push	ax
ifdef selectorOf
	push	es
	xor	ax, ax
	push	ax
	call	selectorOf
	mov	ds, ax
	pop	es
else
	xor	si, si
	mov	ds, si
endif
	mov	ax, di
	mov	si, 410h
	lea	di, [di].equipment
	cld
	movsw
	mov	di, ax
	mov	si, 449h
	lea	di, [di].biosMode
	mov	cx, lastRow - biosMode
	rep	movsb
	mov	di, ax
	mov	si, 484h
	lea	di, [di].lastRow
	mov	cx, (screenSegment - lastRow) / 2
	rep	movsw
	pop	ax
	pop	ds
	pop	di
	pop	si
	ret
readBiosData	endp

; the computer, by the last byte but one of its BIOS, or by the name of Compaq
findComputer	proc	near
	push	di
	push	es
	lea	di, modelByte
ifdef selectorOf
	push	word ptr [di + 2]
	call	selectorOf
	mov	es, ax
	mov	di, [di]
else
	les	di, [di]
endif
	mov	al, es:[di]
	push	ds
	pop	es
	lea	di, modelBytes
	mov	cx, MODELS
	repne	scasb
	dec	di				; the last when there is none that is equal
	lea	ax, modelBytes
	sub	di, ax
	shl	di, 1
	mov	ax, models_[di]
	cmp	al, PC_COMPAQ
	je	haveComputer
	cmp	al, PC_COMPAQ_PLUS
	je	haveComputer
	push	ax
	lea	ax, compaqMark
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
	push	ds
	push	es
	pop	ds
	mov	al, 25
	test	[di].adapter, VA_EGA + VA_MCGA + VA_VGA
	jz	haveRows
	push	ax
	push	di
	push	bp
	push	es
	mov	ax, 1130h			; CX: lines of a character, DL: the last row
	mov	bh, 0
	mov	dl, 0FFh
	videoBios
	pop	es
	pop	bp
	pop	di
	pop	ax
	inc	dl
	jz	haveRows			; the BIOS does not have the function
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
	jz	notVideo7
	mov	ax, 6F04h
	videoBios
	jmp	haveMode
notVideo7:
	test	ax, VA_ATI
	jz	ordinary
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
	jmp	haveMode
ordinary:
	mov	al, [di].biosMode
	and	al, 7Fh
	test	[di].adapter, VA_HERCULES
	jz	haveMode
	call	herculesMode
haveMode:
	mov	[di].realMode, al

	mov	ah, 0
	mov	bx, 0B000h
	cmp	byte ptr [di].port, CRTC_MONO and 0FFh
	je	haveSegment
	mov	bh, 0B8h
	mov	ah, 1
	cmp	al, 0				; modes 0 and 2 have no colours
	je	haveSegment
	cmp	al, 2
	je	haveSegment
	mov	ah, 2
haveSegment:
	mov	[di].colours, ah
	mov	[di].screenSegment, bx

	mov	al, 0
	test	[di].adapter, VA_CGA
	jz	haveSnow
	test	[di].computer, PC_COMPAQ	; Compaq's CGA shows none
	jnz	haveSnow
	mov	al, 0FFh
haveSnow:
	mov	[di].snow, al
	mov	ax, [di].cursorShape
	mov	dx, [di].adapter
	call	far ptr fitCursor
	mov	[di].shape, ax
	pop	ds
	ret
describeScreen	endp

; AL: the mode of a Hercules, by what was written to its mode register. Changes ES
herculesMode	proc	near
	xor	ax, ax
ifdef selectorOf
	push	ax
	call	selectorOf
endif
	mov	es, ax
	mov	al, es:[465h]
	test	al, 2				; graphics
	mov	al, MODE_HERCULES
	jnz	haveHercules
	mov	al, MODE_MONO
haveHercules:
	sti
	ret
herculesMode	endp

; the zero flag is set when the bytes of the mark at AX are where its address says
compareMark	proc	near
	push	si
	push	di
	push	es
	mov	di, ax
ifdef selectorOf
	push	ax
	push	word ptr [di].place + 2
	call	selectorOf
	mov	es, ax
	mov	di, word ptr [di].place
	pop	ax
else
	les	di, [di].place
endif
	mov	si, ax
	add	si, bytes
nextByte:
	cmp	byte ptr [si], 0
	je	compared
	cmpsb
	je	nextByte
compared:
	pop	es
	pop	di
	pop	si
	ret
compareMark	endp

; waits for a whole pulse of bit 7 of an MDA's status port, each change at most CX readings long. CX is 0
; when the bit does not change, as on an MDA. BX counts the readings
waitVertical	proc	near
	push	si
	mov	dx, STATUS_MONO
	mov	si, cx
	xor	bx, bx
	cli
untilOff:
	in	al, dx
	test	al, 80h
	loopnz	untilOff
	jnz	noPulse
	mov	cx, si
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

IDADAPT_TEXT	ends
	end
