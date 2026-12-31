; /* target: seg043 */
; /* td286: seg005 */
; /* td286 bc30: seg005 */
; /* tdw: seg034_0000 */
; /* tdw bc30: seg043_0000 */
; /* opts: /mx */
; /* td bc30: seg043 */
; LINESCAN.ASM: runs a line of the program without stopping at each of its instructions. It follows the code of the
; line, and notes the points where the debugger has to look: calls, interrupts, memory that may be the screen's, and
; each place where the line can be left. Those get an INT 3 when the program runs; what is done at them is in
; STEPDONE.C and RUN.C. LINESCAN.H has the functions for C and the kinds of points.
; A map has a bit for each byte of the line, which is 1 when it has been scanned.
; Near procedures have the frame that the compiler's option -Y makes, with INC BP: the overlay manager needs it

; kinds of points: LINESCAN.H has the same
POINT_DS	equ	0
POINT_ES	equ	1
POINT_DS_ES	equ	2
POINT_CALL	equ	3
POINT_INT	equ	4
POINT_ODD	equ	5
POINT_EXIT	equ	6
POINT_FAR_CALL	equ	7
POINT_FAR_JUMP	equ	8
POINT_AGAIN	equ	9

; what findFlow() tells of an instruction
FLOW_PLAIN	equ	0
FLOW_ODD	equ	1
FLOW_JUMP	equ	2		; and returns
FLOW_BRANCH	equ	3		; a conditional jump
FLOW_CALL	equ	4
FLOW_PORTS	equ	5		; and interrupts
FLOW_DS		equ	6		; memory at DS is used
FLOW_ES		equ	7
FLOW_DS_ES	equ	8
FLOW_MASK	equ	7Fh
FLOW_UNKNOWN	equ	80h		; with a jump or call: where it goes to is not known

RUN_STEP_LINE	equ	5		; resumeManner in RUN.H
LANGUAGE_PASCAL	equ	2		; SYMTAB.H
INT3		equ	0CCh

scanPoint	struc
place		dd	?
kept		db	?		; the byte that INT 3 has replaced
kind		db	?
scanPoint	ends
POINT_SIZE	equ	size scanPoint

extrn	STARTOFLINE:far, LINEOFCALL:far			; STEPDONE.C
extrn	READBYTE:far, READWORD:far, WRITEBYTE:far	; PROGMEM.C
extrn	_findFlow:far				; int far f(address *at, int *flow): the length; at becomes the target
extrn	_restoreEmsMap:far, _saveEmsMap:far		; EMS.C

DGROUP	group	_DATA
_DATA	segment	word public 'DATA'
extrn	_overlayInstruction:word, _currentLanguage:byte, _startsPassed:byte, _originalKind:byte

mapOffset	dw	0
mapSegment	dw	0
mapBits		dw	0
points		dd	0		; scanPoint, one behind the other
pointsEnd	dw	0		; behind the last one
pointsLimit	dw	0		; the end of the room for them
pointCount	dw	0
pending		dw	0		; addresses that are still to be scanned: a stack that grows down from pointsLimit
lineStart	dw	0
lineSegment	dw	0
sameSegment	dw	0
lineEnd		dw	0
at		dw	0		; the instruction at the moment
mode		dw	0
found		dw	0		; the point that findScanPoint() has found
unused		dw	0
mapWord		dw	0		; the place of `at' in the map
mapBit		dw	0
bitsLeft	dw	0
flow		dw	0		; the instruction: FLOW_
instructionLength dw	0
target		dw	0
targetSegment	dw	0
callAddress	dd	0
portsWatched	dw	0		; the instruction before was one with ports, and has a point
flowRoutines	dw	0		; by FLOW_
		dw	flowOdd, flowJump, flowBranch, flowCall, flowPorts, flowDs, flowEs, flowDsEs
; for each bit of a word in the map: the bit, and how many are left from there
bits		label	word
BIT_NUMBER	=	0
		rept	16
		dw	1 shl BIT_NUMBER, 16 - BIT_NUMBER
BIT_NUMBER	=	BIT_NUMBER + 1
		endm
_DATA	ends

	public	_startScan, _scanLine, _moveScanPoints, _findScanPoint, _putPointsIn, _takePointsFrom, _dropScanPoints
	public	_allowScreen, _takeScanPoint, _putScanPoint, _addExit, _isInLine

LINESCAN_TEXT	segment	byte public 'CODE'
ifdef TDW
; match: TLINK begins a new segment of the program at one that is in a group, and packs the next sources into it
LINECODE	group	LINESCAN_TEXT
	assume	cs:LINECODE, ds:DGROUP
else
	assume	cs:LINESCAN_TEXT, ds:DGROUP
endif

; The map is at SI:DI and has CX bytes; the points are at AX:BX and get DX bytes
clearScan	proc	near
	mov	word ptr points + 2, ax
	mov	word ptr points, bx
	mov	pointsEnd, bx
	mov	pointCount, 0
	add	bx, dx
	mov	pointsLimit, bx
	mov	mapOffset, di
	mov	mapSegment, si
	mov	ax, cx
	shl	ax, 1
	shl	ax, 1
	shl	ax, 1
	mov	mapBits, ax
	shr	cx, 1
	xor	ax, ax
	mov	es, si
	rep	stosw
	mov	flowRoutines, ax		; the entry of FLOW_PLAIN, which nothing uses
	mov	_startsPassed, al
	ret
clearScan	endp

; DI: segment, SI: where to begin, BX: start of the line, CX: its length, AX: mode. Carry: there is no room
scan	proc	near
	inc	bp
	push	bp
	mov	bp, sp
	cmp	cx, mapBits
	jbe	roomInMap
	jmp	near ptr noRoom
roomInMap:
	mov	mode, ax
	mov	lineStart, bx
	mov	lineSegment, di
	mov	sameSegment, dx		; never read
	add	cx, bx
	mov	lineEnd, cx
	mov	portsWatched, 0
	mov	_originalKind, -1
	mov	ax, pointsLimit
	mov	pending, ax
scanFrom:
	mov	at, si
	call	mapPlace
	mov	mapWord, bx
	mov	mapBit, dx
	mov	bitsLeft, cx
nextInstruction:
	mov	si, mapWord
	mov	es, mapSegment
	mov	ax, mapBit
	test	es:[si], ax
	jne	nextPending		; this instruction has been scanned
	mov	di, at
	mov	bx, lineSegment
	call	decode
	mov	instructionLength, cx
	mov	target, di
	mov	targetSegment, si
	mov	flow, ax
	mov	si, mapWord
	mov	es, mapSegment
	mov	ax, mapBit
	mov	dx, bitsLeft
markByte:
	or	es:[si], ax
	shl	ax, 1
	dec	dx
	jne	sameWord		; or on to the next word of the map
	mov	ax, 1
	mov	dx, 10h
	add	si, 2
	add	mapWord, 2
sameWord:
	loop	markByte
	mov	mapBit, ax
	mov	bitsLeft, dx
	mov	ax, flow
	cmp	ax, FLOW_PORTS		; ports in a row need only one point: portsWatched stays
	je	special
	mov	portsWatched, 0
	and	ax, ax			; FLOW_PLAIN
	jne	special
goOn:
	mov	ax, instructionLength
	add	at, ax
	mov	ax, at
	cmp	ax, lineEnd
	jae	nextPending
	jmp	short nextInstruction
nextPending:
	mov	si, pending
	cmp	si, pointsLimit
	je	allDone
	mov	es, mapSegment		; match: the points are in DGROUP, where the map is, too
	mov	si, es:[si]
	add	pending, 2
	mov	portsWatched, 0
	jmp	near ptr scanFrom
allDone:
	clc
	pop	bp
	dec	bp
	ret
special:
	mov	bx, ax
	and	bx, FLOW_MASK
	shl	bx, 1
	jmp	word ptr flowRoutines[bx]
flowOdd:
	mov	al, POINT_ODD
	call	addPointHere
	jmp	short goOn
flowJump:
	test	ax, FLOW_UNKNOWN
	je	flowBranch
farJump:
	mov	al, POINT_FAR_JUMP
	call	addPointHere
	jmp	short nextPending
insideLine:
	cmp	flow, FLOW_BRANCH
	je	bothWays
followJump:
	mov	si, target
	jmp	near ptr scanFrom
bothWays:
	mov	si, target
	call	mapPlace
	mov	es, mapSegment
	test	es:[bx], dx		; the target has been scanned already
	jne	alreadyKnown
	mov	bx, mapWord
	mov	ax, mapBit
	and	ax, es:[bx]		; and what follows the jump as well
	jne	followJump
	sub	pending, 2
	mov	di, pending		; the list of pending addresses grows down from the end of the points
	cmp	di, pointsEnd
	jb	noRoom
	mov	ax, target
	stosw
alreadyKnown:
	jmp	near ptr goOn
noRoom:
	stc		; also from addPoint
	pop	bp
	dec	bp
	ret
flowBranch:
	mov	ax, targetSegment
	cmp	ax, lineSegment
	jne	leavesLine
	mov	ax, target
	cmp	ax, lineStart
	jb	leavesLine
	je	toStart
	cmp	ax, lineEnd
	jb	insideLine
leavesLine:
	push	targetSegment
	push	target
	push	ds
	mov	ax, offset DGROUP:callAddress
	push	ax
	call	far ptr STARTOFLINE		; 0: there is no source at the target
	or	ax, dx
	je	farJump
	mov	al, POINT_EXIT
	mov	di, target
	mov	bx, targetSegment
	call	addPoint
	cmp	flow, FLOW_BRANCH
	je	callDone
	jmp	near ptr nextPending
toStart:
	cmp	_currentLanguage, LANGUAGE_PASCAL		; not in Pascal
	je	startIsKnown
	mov	al, POINT_AGAIN
	mov	di, target
	mov	bx, targetSegment
	call	addPoint
startIsKnown:
	jmp	near ptr insideLine
flowPorts:
	cmp	portsWatched, 0
	jne	portsDone
	mov	portsWatched, 1
	mov	al, POINT_INT
	call	addPointHere
portsDone:
	jmp	near ptr goOn
flowCall:
	cmp	mode, RUN_STEP_LINE		; the call runs as a whole
	je	plainCall
	test	ax, FLOW_UNKNOWN		; the target is not known
	je	knownCall
	mov	al, POINT_FAR_CALL
	call	addPointHere
callDone:
	jmp	near ptr goOn
knownCall:
	push	targetSegment
	push	target
	push	ds
	mov	ax, offset DGROUP:callAddress
	push	ax
	call	far ptr LINEOFCALL		; 0: the function has no source
	or	ax, dx
	je	plainCall
	mov	al, POINT_EXIT
	mov	di, word ptr callAddress
	mov	bx, word ptr callAddress + 2
	call	addPoint
	jmp	near ptr goOn
plainCall:
	mov	al, POINT_CALL
	call	addPointHere
	jmp	near ptr goOn
flowDs:
	mov	al, POINT_DS
	call	addPointHere
	jmp	near ptr goOn
flowEs:
	mov	al, POINT_ES
	call	addPointHere
	jmp	near ptr goOn
flowDsEs:
	mov	al, POINT_DS_ES
	call	addPointHere
	jmp	near ptr goOn
scan	endp

; SI: an address in the line. BX: the word of the map, DX: the bit in it, CX: how many bits are left from there
mapPlace	proc	near
	inc	bp
	push	bp
	mov	bp, sp
	sub	si, lineStart
	mov	bx, si
	mov	cl, 4
	shr	bx, cl
	shl	bx, 1
	add	bx, mapOffset
	and	si, 0Fh
	shl	si, 1
	shl	si, 1
	mov	dx, bits[si]
	mov	cx, bits[si + 2]
	pop	bp
	dec	bp
	ret
mapPlace	endp

; BX: a segment. When it is that of an overlay's stub, BX becomes the segment where the overlay is;
; carry: it is not in memory
loadedSegment	proc	near
	inc	bp
	push	bp
	mov	bp, sp
	push	ax
	push	di
	xor	di, di
	call	wordAt
	pop	di
	cmp	ax, _overlayInstruction		; an overlay's stub begins with INT 3Fh
	jne	isLoaded
	push	di
	mov	di, 10h		; where the overlay is
	call	wordAt
	pop	di
	and	ax, ax
	je	notLoaded
	mov	bx, ax
isLoaded:
	clc
	pop	ax
	pop	bp
	dec	bp
	ret
notLoaded:
	stc
	pop	ax
	pop	bp
	dec	bp
	ret
loadedSegment	endp

; the same for the instruction at the moment
addPointHere	proc	near
	mov	di, at
	mov	bx, lineSegment

; AL: the kind, BX:DI: the address. Carry: there is no room.
; bug (read, not run): scan() does not look at that, and goes on without the point
addPoint	label	near
	inc	bp
	push	bp
	mov	bp, sp
	push	ax
	push	di
	push	bx
	call	far ptr _findScanPoint		; match: a far call, although the procedure is in this file
	pop	cx
	pop	cx
	cmp	ax, -1		; -1: there is none yet
	pop	ax
	jne	pointExists
	mov	si, pointsEnd
	lea	dx, [si + POINT_SIZE]
	cmp	dx, pending
	ja	pointsFull
	push	ds
	mov	ds, word ptr points + 2
	mov	[si], di
	mov	[si + 2], bx
	mov	[si.kind], al
	call	loadedSegment
	jb	isPlaced
	call	byteAt
	mov	[si.kept], al
	mov	ax, INT3
	call	putByte
isPlaced:
	pop	ds
	add	word ptr pointsEnd, POINT_SIZE
	inc	pointCount
added:
	pop	bp
	dec	bp
	ret
pointExists:
	cmp	al, POINT_AGAIN		; only the start of the line can take the place of another
	jne	added
	mov	cx, pointCount
	jcxz	added
	push	ds
	lds	si, points
	mov	dx, bx
tryPoint:
	cmp	di, [si]
	jne	notThisPoint
	cmp	dx, [si + 2]
	jne	notThisPoint
	mov	al, [si.kind]
	mov	[si.kind], POINT_AGAIN
	pop	ds
	cmp	al, POINT_AGAIN
	je	added
	mov	_originalKind, al
	pop	bp
	dec	bp
	ret
notThisPoint:
	add	si, POINT_SIZE
	loop	tryPoint
	pop	ds
	pop	bp
	dec	bp
	ret
pointsFull:
	jmp	near ptr noRoom
addPointHere	endp

; takes all away and forgets them
removePoints	proc	near
	inc	bp
	push	bp
	mov	bp, sp
	mov	cx, pointCount
	jcxz	noPoints
	push	ds
	lds	si, points
removePoint:
	mov	di, [si]
	mov	bx, [si + 2]
	call	loadedSegment
	jb	removed
	call	byteAt
	cmp	al, INT3		; an INT 3 that the program itself has changed stays
	jne	removed
	mov	al, [si.kept]
	call	putByte
removed:
	add	si, POINT_SIZE
	loop	removePoint
	pop	ds
	mov	ax, word ptr points
	mov	pointsEnd, ax
	mov	pointCount, 0
noPoints:
	pop	bp
	dec	bp
	ret
removePoints	endp

; AL = the byte at BX:DI, in the program's memory
byteAt	proc	near
	inc	bp
	push	bp
	push	bx
	push	cx
	push	dx
	mov	bp, sp
	sub	sp, 4
	mov	[bp - 4], di
	mov	[bp - 2], bx
	lea	ax, [bp - 4]
	push	ax
	call	far ptr READBYTE
	mov	sp, bp
	pop	dx
	pop	cx
	pop	bx
	pop	bp
	dec	bp
	ret
byteAt	endp

; AX = the word at BX:DI
wordAt	proc	near
	inc	bp
	push	bp
	push	bx
	push	cx
	push	dx
	mov	bp, sp
	sub	sp, 4
	mov	[bp - 4], di
	mov	[bp - 2], bx
	lea	ax, [bp - 4]
	push	ax
	call	far ptr READWORD
	mov	sp, bp
	pop	dx
	pop	cx
	pop	bx
	pop	bp
	dec	bp
	ret
wordAt	endp

; AL goes to BX:DI
putByte	proc	near
	inc	bp
	push	bp
	push	bx
	push	cx
	push	dx
	mov	bp, sp
	sub	sp, 4
	mov	[bp - 4], di
	mov	[bp - 2], bx
	lea	dx, [bp - 4]
	push	dx
	push	ax
	call	far ptr WRITEBYTE
	mov	sp, bp
	pop	dx
	pop	cx
	pop	bx
	pop	bp
	dec	bp
	ret
putByte	endp

; the instruction at BX:DI. AX: FLOW_, CX: its length, SI:DI: where it goes to
decode	proc	near
	inc	bp
	push	bp
	mov	bp, sp
	sub	sp, 6
	call	loadedSegment
	mov	[bp - 6], di
	mov	[bp - 4], bx
	lea	ax, [bp - 2]
	push	ax
	lea	ax, [bp - 6]
	push	ax
	call	far ptr _findFlow
	pop	cx
	pop	cx
	mov	di, [bp - 6]
	mov	si, [bp - 4]
	mov	cx, ax
	mov	ax, [bp - 2]
	mov	sp, bp
	pop	bp
	dec	bp
	ret
decode	endp

; void far startScan(char far *map, int words, scanPoint *points, int bytes)
_startScan	proc	far
	push	bp
	mov	bp, sp
	push	di
	push	si
	mov	ax, ds
	mov	si, ax
	mov	di, [bp + 6]
	mov	cx, [bp + 8]
	mov	bx, [bp + 10]
	mov	dx, [bp + 12]
	call	clearScan
	pop	si
	pop	di
	pop	bp
	retf
_startScan	endp

; int far scanLine(unsigned segment, unsigned from, unsigned start, int length, int mode): 0 when there is no room
_scanLine	proc	far
	push	bp
	mov	bp, sp
	push	si
	push	di
	mov	di, [bp + 6]
	mov	dx, [bp + 6]
	mov	si, [bp + 8]
	mov	bx, [bp + 10]
	mov	cx, [bp + 12]
	mov	ax, [bp + 14]
	call	scan
	mov	ax, 0
	jb	answered
	mov	ax, 1
answered:
	pop	di
	pop	si
	pop	bp
	retf
_scanLine	endp

; void far moveScanPoints(unsigned from, unsigned to): a segment has moved. Nothing calls it.
; bug (read, not run): another segment leads to nextPoint in findScanPoint(), and not to the LOOP here
_moveScanPoints	proc	far
	push	bp
	mov	bp, sp
	push	ds
	push	di
	mov	bx, [bp + 6]
	mov	dx, [bp + 8]
	mov	cx, pointCount
	jcxz	allMoved
	cld
	mov	si, word ptr points
	mov	ds, word ptr points + 2
	add	si, 2
movePoint:
	lodsw
	cmp	ax, bx
	jne	nextPoint
	mov	[si - 2], dx
	add	si, 4
	loop	movePoint
allMoved:
	pop	di
	pop	ds
	pop	bp
	retf
_moveScanPoints	endp

; int far findScanPoint(unsigned segment, unsigned offset): the kind, or -1
_findScanPoint	proc	far
	push	bp
	mov	bp, sp
	push	es
	push	di
	mov	dx, [bp + 6]
	mov	ax, [bp + 8]
	mov	cx, pointCount
	jcxz	notFound
	cld
	mov	di, word ptr points
	mov	es, word ptr points + 2
comparePoint:
	scasw
	jne	nextPoint
	cmp	dx, es:[di]
	jne	nextPoint
	sub	di, 2
	mov	found, di
	mov	ah, 0
	mov	al, es:[di.kind]
	jmp	short foundIt
nextPoint:
	add	di, 4
	loop	comparePoint
notFound:
	mov	ax, 0FFFFh
foundIt:
	pop	di
	pop	es
	pop	bp
	retf
_findScanPoint	endp

; void far putPointsIn(unsigned segment)
_putPointsIn	proc	far
	push	bp
	mov	bp, sp
	push	es
	push	di
	push	si
	mov	dx, [bp + 6]
	mov	cx, pointCount
	jcxz	allPut
	mov	si, word ptr points
	mov	es, word ptr points + 2
putPoint:
	cmp	dx, es:[si + 2]
	jne	otherSegment
	push	es
	mov	di, [si]
	mov	bx, [si + 2]
	call	loadedSegment
	jb	putDone
	call	byteAt
	mov	[si.kept], al
	mov	ax, INT3
	call	putByte
putDone:
	pop	es
otherSegment:
	add	si, POINT_SIZE
	loop	putPoint
allPut:
	pop	si
	pop	di
	pop	es
	pop	bp
	retf
_putPointsIn	endp

; void far takePointsFrom(unsigned segment)
_takePointsFrom	proc	far
	push	bp
	mov	bp, sp
	push	es
	push	di
	push	si
	mov	dx, [bp + 6]
	mov	cx, pointCount
	jcxz	allTaken
	mov	si, word ptr points
	mov	es, word ptr points + 2
takePoint:
	xor	ax, ax
	cmp	dx, es:[si + 2]
	jne	notInSegment
	push	es
	mov	di, [si]
	mov	bx, [si + 2]
	call	loadedSegment
	jb	takeDone
	mov	al, [si.kept]
	call	putByte
takeDone:
	pop	es
notInSegment:
	add	si, POINT_SIZE
	loop	takePoint
allTaken:
	pop	si
	pop	di
	pop	es
	pop	bp
	retf
_takePointsFrom	endp

; void far dropScanPoints(void)
_dropScanPoints	proc	far
	push	bp
	mov	bp, sp
	push	si
	push	di
	call	far ptr _restoreEmsMap
	call	removePoints
	call	far ptr _saveEmsMap
	pop	di
	pop	si
	pop	bp
	retf
_dropScanPoints	endp

; void far allowScreen(void)
_allowScreen	proc	far
	push	bp
	mov	bp, sp
	push	si
	push	di
	mov	cx, pointCount
	push	ds
	lds	si, points
testPoint:
	cmp	[si.kind], POINT_INT
	ja	keepPoint
	mov	di, [si]
	mov	bx, [si + 2]
	call	loadedSegment
	jb	keepPoint
	call	byteAt
	cmp	al, INT3
	jne	keepPoint
	mov	al, [si.kept]
	xor	ah, ah
	call	putByte
keepPoint:
	add	si, POINT_SIZE
	loop	testPoint
	pop	ds
	pop	di
	pop	si
	pop	bp
	retf
_allowScreen	endp

; void far takeScanPoint(void): the one that findScanPoint() has found
_takeScanPoint	proc	far
	push	bp
	mov	bp, sp
	push	si
	push	di
	mov	si, found
	mov	es, word ptr points + 2
	mov	di, es:[si]
	mov	bx, es:[si + 2]
	call	loadedSegment
	jb	taken
	call	byteAt
	cmp	al, INT3
	jne	taken
	mov	al, [si.kept]
	call	putByte
taken:
	pop	di
	pop	si
	pop	bp
	retf
_takeScanPoint	endp

; void far putScanPoint(void): the same
_putScanPoint	proc	far
	push	bp
	mov	bp, sp
	push	si
	push	di
	mov	si, found
	mov	es, word ptr points + 2
	mov	di, es:[si]
	mov	bx, es:[si + 2]
	call	loadedSegment
	jb	isBack
	call	byteAt
	mov	[si.kept], al
	mov	al, INT3
	call	putByte
isBack:
	pop	di
	pop	si
	pop	bp
	retf
_putScanPoint	endp

; void far addExit(unsigned segment, unsigned offset)
_addExit	proc	far
	push	bp
	mov	bp, sp
	push	di
	mov	bx, [bp + 6]
	mov	di, [bp + 8]
	mov	al, POINT_EXIT
	call	addPoint
	pop	di
	pop	bp
	retf
_addExit	endp

; int far isInLine(unsigned segment, unsigned offset)
_isInLine	proc	far
	push	bp
	mov	bp, sp
	push	si
	mov	ax, 0
	mov	si, [bp + 6]
	cmp	si, lineSegment
	jne	outside
	mov	si, [bp + 8]
	cmp	si, lineStart
	jb	outside
	cmp	si, lineEnd
	jae	outside
	mov	ax, 1
outside:
	pop	si
	pop	bp
	retf
_isInLine	endp

LINESCAN_TEXT	ends
	end
