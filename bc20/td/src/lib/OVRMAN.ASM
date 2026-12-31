; /* target: seg002 */
; /* td bc30: seg002 */
; /* tprof: seg002 */
; /* tprof bc30: seg002 */
; /* opts: /ml */
; OVRMAN.ASM: the overlay manager itself.
;
; TLINK makes a header segment for each overlay, with an entry of 5 bytes for each far procedure in it,
; and calls go to these entries. While the code is out, an entry is int 0FEh and the procedure's offset;
; the interrupt's handler reads the code into the buffer and changes the overlay's entries to far jumps.
;
; The buffer is a ring: code is put at __OvrHeapPtr, and when there is no room before the oldest code
; (__OvrLoadList), that goes. Before it goes, it is on probation: when little room is left after a load,
; the entries of the oldest overlays are set back to int 0FEh with their code still in place. An overlay
; that is called then gets credit, and is moved to the front of the buffer instead of discarded.
;
; Return addresses on the stack that are in an overlay's code have to follow it. The handler walks the
; chain of saved BPs; -Y makes near procedures, which have no return segment, save BP + 1. When code goes,
; its return addresses are changed to the header; a return then runs the interrupt at the header's start.
; Such an address needs offset 0, so the first one's real offset is kept in the header (OVH_RETURN).
;
; This version also has tasks, each with a stack of its own, and so a chain of its own. A header has one
; more word for each further task (OVH_TASK_RETURN), and its entries begin after these.
;
; Turbo Debugger 2.5's overlay manager is a version of VROOMM older than any released OVERLAY.LIB;
; ../../../rtl/lib/overlay has the released one, with the same modules. They are linked in this order, which
; the relocation table of the .EXE shows: OVRMAN, OVRSWAP, OVRHALT, OVRDATA, OVRDAT, OVRDETEC. In
; TPROF.EXE the data of OVRDATA comes last.
	LOCALS

	INCLUDE	OVRDEFS.INC

	EXTRN	__EXITEMS:FAR, __EXITEXT:FAR
; TLINK makes these. match: the date is not used, but TLINK 3.0 writes it in any case, and without this line to a wrong place.
_EXEINFO_	SEGMENT
	EXTRN	__SEGTABLE__:WORD, __SEGTABEND__:WORD, __EXENAME__:BYTE, __EXEDATE__:DWORD
_EXEINFO_	ENDS
_DATA	SEGMENT
	EXTRN	__psp:WORD, __envseg:WORD, __OvrSize:DWORD
_DATA	ENDS
_OVRDATA_	SEGMENT
	EXTRN	__OVRHOOK__:DWORD, __OVRFILENAME:BYTE
_OVRDATA_	ENDS
_STUB_	SEGMENT
	EXTRN	__OVRTRAP__:WORD, __OvrFileBase:DWORD, __OvrRetrySize:WORD, __OvrMinHeapSize:WORD
	EXTRN	__OvrTrapCount:WORD, __OvrResult:WORD, __OvrHeapPtr:WORD, __OvrCodeList:WORD
	EXTRN	__OvrHeapOrg:WORD, __OvrHeapEnd:WORD, __OvrDosHandle:WORD, __OvrLoadCount:WORD
	EXTRN	__OvrLoadList:WORD
_STUB_	ENDS
_OVRTEXT_	SEGMENT
	EXTRN	__OVRGROUP:WORD, __DGROUP:WORD
	EXTRN	__SwapOverlay:NEAR
_OVRTEXT_	ENDS

_OVRDATA_	SEGMENT
		dw	0
otherTrap	dd	trapHandler	; the overlay interrupt's handler that is not installed now
; the first task is the program itself: it is in use, and has no state until it is left
tasks		taskState	<1, 1>, <>
returnSlot	dw	OVH_RETURN	; where a header has the current task's first return offset
currentTask	dw	0
taskCount	dw	1		; the tasks up to the last one in use
_OVRDATA_	ENDS

	EXTRN	__OverlayOddStack:FAR, __OverlayReadError:FAR, __OverlayHalt:FAR

; an entry of TLINK's segment table
ST_SEGMENT	equ	0	; the segment; an overlay's header
ST_MAX_OFFSET	equ	2	; its size: 0 when it is empty
ST_FLAGS	equ	4
ST_OVERLAY	equ	2	; flag: an overlay
ST_SIZE		equ	8

; a fixup that TLINK left for a far call or jump within the overlay itself, instead of a segment
FIXUP_SAME_SEGMENT	equ	0FFFFh

; __OVRINIT's results
NO_ROOM		equ	-5	; the buffer is too small
NOT_EXE		equ	-4	; the file has no overlays
CANNOT_READ	equ	-3
NO_FILE		equ	-2
FILE_ERROR	equ	-1

_OVRTEXT_	SEGMENT
	ASSUME	CS:_OVRTEXT_, DS:_OVRGROUP_
	PUBLIC	__ReadOvrDisk
	PUBLIC	__OVRINIT, __OVREXIT, OVRGETBUF, OVRMOVEEND, OVRMOVESTART, OVRCLEARBUF
	PUBLIC	OVRSETRETRY, OVRGETRETRY, SAVEFRAME, JUMPFRAME, TASKCREATE, TASKSWITCH, TASKREMOVE
	PUBLIC	_overlayFileClose, _overlayFileOpen

filePsp		dw	0		; the process that opened the overlays' file
savedPsp	dw	0		; the process to go back to after a read
pathName	db	'PATH='
PATH_NAME_SIZE	equ	$ - pathName
loadSegment	dw	0		; the paragraph the program was loaded at; not used
firstEntry	dw	OVH_ENTRIES	; where a header's entries begin; nothing changes it

; DOS has one current process, and file handles belong to it. A debugger changes it to that of the
; program it runs, so reading an overlay needs these two. They keep the flags.
; makes AX the current process
setPsp	PROC	NEAR
	pushf
	push	bx
	mov	bx, ax
	mov	ah, 50h
	int	21h
	pop	bx
	popf
	ret
setPsp	ENDP

; AX = the current process
getPsp	PROC	NEAR
	pushf
	push	bx
	mov	ah, 51h
	int	21h
	mov	ax, bx
	pop	bx
	popf
	ret
getPsp	ENDP

; int far pascal __OvrInit(unsigned bufferStart, unsigned bufferEnd, char far *name): opens the file
; that has the overlays, installs the interrupt handler and prepares the buffer, which is from the
; paragraph after bufferStart to bufferEnd. The file is the .EXE or, if there is none in the directory the
; program came from, `name` (0: the .EXE's name) there, as it is, or along the PATH.
; Returns 0 or an error.
fileName	equ	word ptr [bp+6]
fileNameSeg	equ	word ptr [bp+8]
bufferEnd	equ	word ptr [bp+0Ah]
bufferStart	equ	word ptr [bp+0Ch]
header		equ	word ptr [bp-14h]	; the start of an .EXE's or an FBOV block's header
header2		equ	word ptr [bp-12h]
header4		equ	word ptr [bp-10h]
header6		equ	word ptr [bp-0Eh]
__OVRINIT	PROC	FAR
	push	bp
	mov	bp, sp
	sub	sp, 14h
	push	ds
	mov	ds, cs:__OVRGROUP
	push	si
	push	di
	cmp	__OvrCodeList, 0	; it has run already
	je	@@first
	jmp	@@ok
@@first:
	cld
	cmp	__OVRTRAP__, 0		; TLINK found no overlays
	jne	@@overlays
	jmp	@@ok
@@overlays:
	call	openInExeDir
	jae	@@opened
	mov	ax, fileName
	or	ax, fileNameSeg
	jnz	@@named
	mov	fileName, offset __EXENAME__
	mov	fileNameSeg, seg __EXENAME__
@@named:
	call	openByName
	jae	@@opened
	call	openAlongPath
	jae	@@opened
	mov	ax, NO_FILE
	jmp	@@done
@@close:
	mov	ah, 3Eh
	int	21h
	mov	ax, FILE_ERROR		; bug (read, not run): CX has the error, and nothing uses it
	jmp	@@done
@@opened:
	mov	bx, ax
	mov	__OvrDosHandle, bx
	mov	cx, 14h
	call	readHeader
	mov	cx, CANNOT_READ
	jb	@@close
	xor	ax, ax
	xor	dx, dx
	cmp	header, 5A4Dh		; 'MZ'
	je	@@exe
	mov	cx, NOT_EXE
	jmp	@@close
@@exe:
	mov	ax, header4		; the end of the .EXE's image: its size in pages of 512 bytes,
	mov	cx, header2		; and the bytes in the last page, 0 when that is full
	jcxz	@@full_page
	dec	ax
@@full_page:
	mov	dx, 200h
	mul	dx
	add	ax, cx
@@next_block:
	push	dx
	push	ax
	mov	cx, dx
	mov	dx, ax
	mov	ax, 4200h
	int	21h
	mov	cx, 10h
	call	readHeader
	pop	ax
	pop	dx
	mov	cx, CANNOT_READ
	jb	@@close
	add	ax, 10h
	adc	dx, 0
	cmp	header, 4246h		; 'FB'
	mov	cx, NOT_EXE
	jne	@@close
	cmp	header2, 564Fh		; 'OV'
	je	@@found
	add	ax, header4		; some other block: skip it
	adc	dx, header6
	jmp	@@next_block
@@found:
	mov	word ptr __OvrFileBase, ax
	mov	word ptr __OvrFileBase+2, dx
	mov	es, cs:__DGROUP
	mov	ax, header4
	mov	word ptr es:__OvrSize, ax
	mov	ax, header6
	mov	word ptr es:__OvrSize+2, ax
	mov	ah, 3Eh
	int	21h
	mov	__OvrDosHandle, 0
	call	far ptr toggleTrap	; installs the handler and opens the file again
	mov	ax, bufferStart
	inc	ax
	mov	__OvrHeapOrg, ax
	mov	__OvrHeapPtr, ax
	mov	bx, bufferEnd
	mov	__OvrHeapEnd, bx
	call	initModules
	mov	bx, __OvrHeapEnd
	sub	bx, __OvrHeapOrg
	cmp	bx, __OvrMinHeapSize
	jae	@@room
	mov	cx, NO_ROOM
	jmp	@@close			; bug (read, not run): BX is the buffer's size here, so the file stays open
@@room:
	shr	bx, 1			; a quarter of the buffer
	shr	bx, 1
	mov	__OvrRetrySize, bx
@@ok:
	xor	ax, ax
@@done:
	mov	__OvrResult, ax
	pop	di
	pop	si
	pop	ds
	mov	sp, bp
	pop	bp
	ret	8
__OVRINIT	ENDP

; void far toggleTrap(void): the first call installs the interrupt handler and opens the overlays' file,
; the next one puts the old handler back and closes the file.
toggleTrap	PROC	FAR
	push	bp
	mov	bp, sp
	push	ds
	mov	ds, cs:__OVRGROUP
	mov	al, byte ptr __OVRTRAP__+1
	mov	ah, 35h			; get the vector
	int	21h
	push	es
	push	bx
	push	ds
	mov	al, byte ptr __OVRTRAP__+1
	mov	dx, word ptr otherTrap
	mov	ds, word ptr otherTrap+2
	mov	ah, 25h			; set the vector
	int	21h
	pop	ds
	pop	word ptr otherTrap
	pop	word ptr otherTrap+2
	cmp	__OvrDosHandle, 0
	je	@@open
	mov	bx, __OvrDosHandle
	mov	ah, 3Eh
	int	21h
	mov	__OvrDosHandle, 0
	jmp	short @@done
@@open:
	lea	dx, __OVRFILENAME
	mov	ax, 3D00h
	int	21h
	mov	__OvrDosHandle, ax
@@done:
	pop	ds
	pop	bp
	ret
toggleTrap	ENDP

; void far pascal __OvrExit(void): stops the manager. The program must call it before it ends.
__OVREXIT	PROC	FAR
	push	bp
	mov	bp, sp
	push	ds
	mov	ds, cs:__OVRGROUP
	cmp	__OvrDosHandle, 0
	je	@@memory
	call	far ptr toggleTrap
@@memory:
	call	far ptr __EXITEMS	; give back the memory overlays are swapped to
	call	far ptr __EXITEXT
	pop	ds
	pop	bp
	ret
__OVREXIT	ENDP

; the four procedures up to appendAndOpen open the file, in __OVRINIT's stack frame. They return the
; handle in AX, or the carry set.
; openByName: opens fileName as it is.
openByName	PROC	NEAR
	push	ds
	lea	di, __OVRFILENAME
	push	ds
	pop	es
	call	appendAndOpen
	pop	ds
	ret
openByName	ENDP

; opens fileName in the directory the program came from, which DOS 3 has after the environment.
openInExeDir	PROC	NEAR
	mov	ah, 30h
	int	21h
	cmp	al, 3
	jb	@@done
	push	ds
	mov	ax, DGROUP
	mov	ds, ax
	ASSUME	DS:DGROUP
	mov	ds, __envseg
	ASSUME	DS:_OVRGROUP_
	xor	si, si
@@skip:
	lodsb				; to the empty string that ends the environment
	or	al, al
	jnz	@@skip
	lodsb
	or	al, al
	jnz	@@skip
	lodsw				; a count
	lea	di, __OVRFILENAME
	mov	ax, _OVRGROUP_
	mov	es, ax
	mov	bx, di
@@copy:
	lodsb
	stosb
	or	al, al
	jz	@@end_of_path
	cmp	al, '\'
	jne	@@copy
	mov	bx, di			; after the last backslash
	jmp	@@copy
@@end_of_path:
	mov	di, bx
	call	appendAndOpen
	pop	ds
@@done:
	ret
openInExeDir	ENDP

; tries fileName in each directory of the environment's PATH.
openAlongPath	PROC	NEAR
	push	ds
	mov	ax, DGROUP
	mov	ds, ax
	ASSUME	DS:DGROUP
	mov	ds, __envseg
	ASSUME	DS:_OVRGROUP_
	xor	si, si
@@compare:
	mov	di, offset pathName
	push	cs
	pop	es
	mov	cx, PATH_NAME_SIZE
	cld
	repe	cmpsb
	je	@@directory
	dec	si
@@skip:
	lodsb
	or	al, al
	jnz	@@skip
	cmp	al, [si]		; an empty string: there is no PATH
	jne	@@compare
@@fail:
	pop	ds
	stc
	ret
@@directory:
	cmp	byte ptr [si], 0
	je	@@fail
	lea	di, __OVRFILENAME
	mov	ax, _OVRGROUP_
	mov	es, ax
	xor	al, al
@@copy:
	mov	ah, al
	lodsb
	or	al, al
	jz	@@last
	cmp	al, ';'
	je	@@separator
	stosb
	jmp	@@copy
@@last:
	dec	si
@@separator:
	cmp	ah, ':'
	je	@@open
	cmp	ah, '\'
	je	@@open
	mov	al, '\'
	stosb
@@open:
	push	ds
	push	si
	call	appendAndOpen
	pop	si
	pop	ds
	jb	@@directory
	pop	ds
	ret
openAlongPath	ENDP

; puts fileName, up to 12 characters of it, after what is at ES:DI (nothing when fileName is 0), and
; opens __OVRFILENAME.
filePointer	equ	dword ptr [bp+6]
appendAndOpen	PROC	NEAR
	lds	si, filePointer
	mov	ax, ds
	or	ax, si
	jz	@@open
	mov	cx, 0Ch
@@copy:
	lodsb
	stosb
	or	al, al
	jz	@@open
	loop	@@copy
	sub	al, al
	stosb
@@open:
	call	getPsp
	mov	cs:filePsp, ax
	lea	dx, __OVRFILENAME
	mov	ax, _OVRGROUP_
	mov	ds, ax
	mov	ax, 3D00h
	int	21h
	ret
appendAndOpen	ENDP

; reads CX bytes to the start of __OVRINIT's header. Returns the carry set when there were fewer.
headerBytes	equ	byte ptr [bp-14h]
readHeader	PROC	NEAR
	call	getPsp
	mov	cs:savedPsp, ax
	mov	ax, cs:filePsp
	call	setPsp
	push	ds
	lea	dx, headerBytes
	push	ss
	pop	ds
	mov	ah, 3Fh
	int	21h
	pop	ds
	pushf
	mov	ax, cs:savedPsp		; bug (read, not run): the count that was read is lost: setPsp leaves 50h in AH, so
	call	setPsp			; the comparison below never finds that there were fewer
	popf
	jb	@@done
	cmp	ax, cx
@@done:
	ret
readHeader	ENDP

; goes through TLINK's segment table (DS is _OVRGROUP_'s segment): links the overlays' headers in a list
; at __OvrCodeList, makes their file positions absolute, sets their loader, and finds the paragraphs
; the largest one needs (__OvrMinHeapSize).
initModules	PROC	NEAR
	mov	ax, DGROUP
	mov	es, ax
	mov	ax, es:__psp
	add	ax, 10h
	mov	cs:loadSegment, ax
	mov	ax, _STUB_		; the first "header" is _STUB_
	mov	es, ax
	xor	bx, bx			; the largest size
	xor	di, di
	lea	si, __SEGTABLE__
@@segment:
	test	word ptr [si+ST_FLAGS], ST_OVERLAY
	jz	@@skip
	cmp	word ptr [si+ST_MAX_OFFSET], 0
	jne	@@overlay
@@skip:
	jmp	short @@next
@@overlay:
	mov	ax, [si+ST_SEGMENT]
	push	es
	mov	es:[OVH_NEXT], ax	; link it after the one before
	mov	es, ax
	cmp	byte ptr es:[OVH_FLAGS], OVH_NOT_SET_UP
	jne	@@set_up
	pop	es			; not one for us. The next one takes its place in the list;
	jmp	short @@next		; bug (read, not run): when there is none, it stays in the list
@@set_up:
	pop	ax
	mov	word ptr es:[OVH_LOADER], offset __ReadOvrDisk
	mov	ax, word ptr __OvrFileBase
	mov	dx, word ptr __OvrFileBase+2
	add	es:[OVH_FILE_POS], ax
	adc	es:[OVH_FILE_POS+2], dx
	call	loadParagraphs
	cmp	bx, dx
	jae	@@next
	xchg	bx, dx
@@next:
	add	si, ST_SIZE
	cmp	si, offset _OVRGROUP_:__SEGTABEND__
	jae	@@end
	jmp	@@segment
@@end:
	xor	ax, ax
	mov	__OvrMinHeapSize, bx
	ret
initModules	ENDP

; fills the buffer with overlays, in the order of the file, with one read, and makes them ready.
; Returns the carry set when the read fails. Not used: the released __OVRINIT calls it.
firstLoad	PROC	NEAR
	mov	cx, __OvrCodeList
	mov	__OvrLoadList, cx
	mov	bx, cx
	mov	si, __OvrHeapOrg
	mov	di, __OvrHeapEnd
	push	ds
@@fits:
	mov	ds, cx
	mov	cx, ds:[OVH_NEXT]
	jcxz	@@full			; the last overlay
	mov	es, cx
	mov	ax, es:[OVH_FILE_POS]
	mov	dx, es:[OVH_FILE_POS+2]
	sub	ax, ds:[OVH_FILE_POS]	; the bytes from this overlay to the next one in the file: code and fixups
	sbb	dx, ds:[OVH_FILE_POS+2]
	mov	cx, 10h
	div	cx
	add	ax, si
	cmp	ax, di
	ja	@@full
	mov	ds:[OVH_LOADED], si	; it stays: this is where its code will be
	mov	si, ax
	mov	cx, es
	mov	ds:[OVH_CHAIN], cx
	mov	bx, ds
	jmp	@@fits
@@full:
	mov	ds, bx
	mov	word ptr ds:[OVH_CHAIN], 0 ; end the list of loaded overlays
	pop	ds
	mov	__OvrHeapPtr, si
	mov	ax, __OvrHeapOrg
	sub	si, ax			; the paragraphs to read
	mov	cl, 4
	rol	si, cl			; to bytes, in DI:SI
	mov	di, si
	and	di, 0Fh
	and	si, 0FFF0h
	mov	es, __OvrLoadList
	mov	dx, es:[OVH_FILE_POS]
	mov	cx, es:[OVH_FILE_POS+2]
	call	readFile
	jb	@@done
	mov	ax, __OvrLoadList
	push	ds
@@relocate:
	mov	es, ax
	mov	cx, es:[OVH_FIXUP_SIZE]
	jcxz	@@no_fixups
	call	relocate
@@no_fixups:
	call	patchEntries
	mov	ax, es:[OVH_LOADED]
	dec	ax			; the block's paragraph before the code names the header
	mov	ds, ax
	mov	ds:[BLOCK_HEADER], es
	push	es
	mov	ax, 0FFFFh		; tell the hook: an overlay was read, but not for a call
	mov	bx, bx			; the released one has mov bx, ax
	mov	ds, cs:__OVRGROUP
	call	__OVRHOOK__
	pop	es
	mov	ax, es:[OVH_CHAIN]
	or	ax, ax
	jnz	@@relocate
	pop	ds
	clc
@@done:
	ret
firstLoad	ENDP

; the next six procedures change the buffer while the program runs, as Turbo Pascal's unit Overlay does.
; Turbo Debugger calls none of them.
; unsigned far ovrGetBuf(void): the size of the buffer in paragraphs.
OVRGETBUF	PROC	FAR
	push	bp
	mov	bp, sp
	push	ds
	mov	ds, cs:__OVRGROUP
	mov	ax, __OvrHeapEnd
	sub	ax, __OvrHeapOrg
	pop	ds
	pop	bp
	ret
OVRGETBUF	ENDP

; discards the overlays that have code between the paragraphs BX and CX.
discardRange	PROC	NEAR
	push	ds
	sub	cx, bx
	mov	ax, _STUB_
	mov	ds, ax			; DS = the header before ES's in the list
	mov	es, ax
	jmp	short @@first
@@overlay:
	mov	es, ax
	mov	dx, es:[OVH_LOADED]
	push	cx
	call	codeParagraphs
	pop	cx
	add	ax, dx
	sub	ax, bx			; its end, from BX
	cmp	ax, cx
	jbe	@@discard
	sub	dx, bx			; its start
	cmp	dx, cx
	jb	@@discard
	mov	ax, es
	mov	ds, ax
@@first:
	mov	ax, es:[OVH_CHAIN]
	jmp	short @@next
@@discard:
	push	bx
	push	cx
	push	ds
	mov	bx, _OVRGROUP_
	mov	ds, bx
	call	discard
	pop	ds
	pop	cx
	pop	bx
	mov	ax, es:[OVH_CHAIN]	; take it out of the list
	mov	ds:[OVH_CHAIN], ax
@@next:
	or	ax, ax
	jne	@@overlay
	pop	ds
	ret
discardRange	ENDP

; unsigned far pascal ovrMoveEnd(int change): moves the end of the buffer by `change` paragraphs, but
; leaves room for the largest overlay. Returns the new end.
endChange	equ	word ptr [bp+6]
OVRMOVEEND	PROC	FAR
	push	bp
	mov	bp, sp
	push	ds
	mov	ds, cs:__OVRGROUP
	mov	cx, __OvrHeapEnd
	mov	bx, endChange
	add	bx, cx
	cmp	bx, cx
	jae	@@set			; larger: nothing to discard
	sub	bx, __OvrHeapOrg
	cmp	bx, __OvrMinHeapSize
	jae	@@room
	mov	bx, __OvrMinHeapSize
@@room:
	add	bx, __OvrHeapOrg
	call	discardRange
	cmp	bx, __OvrHeapPtr
	jae	@@set
	mov	ax, __OvrHeapOrg
	mov	__OvrHeapPtr, ax
@@set:
	mov	__OvrHeapEnd, bx
	mov	ax, bx
	pop	ds
	pop	bp
	ret	2
OVRMOVEEND	ENDP

; unsigned far pascal ovrMoveStart(int change): the same for the start of the buffer. Returns the new start.
startChange	equ	word ptr [bp+6]
OVRMOVESTART	PROC	FAR
	push	bp
	mov	bp, sp
	push	ds
	mov	ds, cs:__OVRGROUP
	mov	bx, __OvrHeapOrg
	mov	cx, startChange
	add	cx, bx
	cmp	cx, bx
	jbe	@@set
	mov	ax, __OvrHeapEnd
	sub	ax, __OvrMinHeapSize
	cmp	cx, ax
	jbe	@@room
	mov	cx, ax
@@room:
	push	cx
	call	discardRange
	pop	cx
	cmp	cx, __OvrHeapPtr
	jbe	@@set
	mov	__OvrHeapPtr, cx
@@set:
	mov	__OvrHeapOrg, cx
	mov	ax, cx
	pop	ds
	pop	bp
	ret	2
OVRMOVESTART	ENDP

; void far ovrClearBuf(void): discards all overlays.
OVRCLEARBUF	PROC	FAR
	push	bp
	mov	bp, sp
	push	ds
	mov	ds, cs:__OVRGROUP
	mov	cx, __OvrHeapEnd
	mov	bx, __OvrHeapOrg
	call	discardRange
	mov	ax, __OvrHeapOrg
	mov	__OvrHeapPtr, ax
	pop	ds
	pop	bp
	ret
OVRCLEARBUF	ENDP

; void far pascal ovrSetRetry(long size): sets the space, in paragraphs, that overlays on probation are
; kept in. Only the low word counts.
retrySize	equ	word ptr [bp+6]
OVRSETRETRY	PROC	FAR
	push	bp
	mov	bp, sp
	push	ds
	mov	ds, cs:__OVRGROUP
	mov	ax, retrySize
	mov	__OvrRetrySize, ax
	pop	ds
	pop	bp
	ret	4
OVRSETRETRY	ENDP

; unsigned far ovrGetRetry(void)
OVRGETRETRY	PROC	FAR
	push	bp
	mov	bp, sp
	push	ds
	mov	ds, cs:__OVRGROUP
	mov	ax, __OvrRetrySize
	pop	ds
	pop	bp
	ret
OVRGETRETRY	ENDP

; AX = the segment of the linear address DX:AX. Not used.
linearToSegment	PROC	NEAR
	mov	cl, 4
	shr	ax, cl
	ror	dx, cl
	and	dx, 0F000h
	or	ax, dx
	ret
linearToSegment	ENDP

; __ReadOvrDisk as a far procedure. Not used.
farReadOvrDisk	PROC	FAR
	push	ds
	mov	ax, _OVRGROUP_
	mov	ds, ax
	call	__ReadOvrDisk
	pop	ds
	ret
farReadOvrDisk	ENDP

; reads DI:SI bytes from position CX:DX of the overlays' file to segment AX, up to 0FFF0h bytes at a
; time. Returns the carry set on an error.
readFile	PROC	NEAR
	push	ax
	mov	bx, __OvrDosHandle
	mov	ax, 4200h		; seek
	int	21h
	pop	ax
	push	ds
	mov	ds, ax
	jmp	short @@part
@@next_part:
	mov	ax, ds
	add	ax, 0FFFh
	mov	ds, ax
@@part:
	mov	cx, 0FFF0h
	or	di, di
	jnz	@@read
	mov	cx, si
@@read:
	xor	dx, dx
	mov	ah, 3Fh
	int	21h
	jc	@@done
	cmp	ax, cx			; the end of the file
	jb	@@done
	sub	si, ax
	sbb	di, 0
	mov	ax, si
	or	ax, di
	jnz	@@next_part
@@done:
	pop	ds
	ret
readFile	ENDP

; applies the fixups, CX bytes of offsets after the code of ES's overlay. The word at each offset is a
; place in TLINK's segment table, with flags in its low 3 bits, and becomes that segment. Or it is
; FIXUP_SAME_SEGMENT in a far jump or call, which then becomes a near one.
relocate	PROC	NEAR
	push	ds
	push	es
	mov	ax, es:[OVH_CODE_SIZE]
	mov	si, ax
	and	si, 0Fh			; the fixups start at segment DX + size/16, offset size%16
	shr	ax, 1
	shr	ax, 1
	shr	ax, 1
	shr	ax, 1
	mov	dx, es:[OVH_LOADED]
	add	ax, dx
	mov	ds, ax
	mov	es, dx
	shr	cx, 1
	cld
@@fixup:
	lodsw
	mov	bx, ax
	mov	di, es:[bx]
	cmp	di, FIXUP_SAME_SEGMENT
	jne	@@segment
	mov	al, es:[bx-3]
	cmp	al, INSN_JMP_FAR
	jne	@@not_jump
	mov	byte ptr es:[bx-3], INSN_JMP_NEAR
	mov	ax, es:[bx-2]
	sub	ax, bx
	mov	es:[bx-2], ax
	jmp	short @@next
@@not_jump:
	cmp	al, INSN_CALL_FAR
	jne	@@unknown
	mov	ax, es:[bx-2]		; push cs; call near; nop
	sub	ax, bx
	dec	ax
	mov	es:[bx-1], ax
	mov	byte ptr es:[bx-3], INSN_PUSH_CS
	mov	byte ptr es:[bx-2], INSN_CALL_NEAR
	mov	byte ptr es:[bx+1], INSN_NOP
	jmp	short @@next
@@unknown:
	jmp	__OverlayHalt
@@segment:
	push	ds
	mov	ax, _EXEINFO_
	mov	ds, ax
	mov	ax, di
	and	di, 0FFF8h		; ST_SEGMENT is at the start of an entry
	mov	dx, [di]
	mov	es:[bx], dx
	test	ax, 1			; the segment of a procedure's address
	jz	@@fixed
	call	fixPushedAddress
@@fixed:
	pop	ds
@@next:
	loop	@@fixup
	pop	es
	pop	ds
	ret
relocate	ENDP

; for a fixup that is in a far address the code pushes (mov reg, segment; push reg; mov reg, offset;
; push reg): when the segment is an overlay's header, DX, the offset becomes that of the procedure's
; entry. ES:BX is the segment word.
fixPushedAddress	PROC	NEAR
	push	cx
	mov	ds, dx
	mov	ah, es:[bx-1]		; mov reg, segment
	mov	al, ah
	and	ax, 0F807h		; AL = the register, AH = the instruction
	cmp	ah, 0B8h
	jne	@@done
	mov	cx, ax
	mov	ah, es:[bx+2]		; push of the same register
	mov	al, ah
	and	ax, 0F807h
	cmp	ah, 50h
	jne	@@done
	cmp	al, cl
	jne	@@done
	mov	dx, ax
	mov	ah, es:[bx+3]		; mov of the same register
	mov	al, ah
	and	ax, 0F807h
	cmp	cx, ax
	jne	@@done
	mov	ah, es:[bx+6]		; push again
	mov	al, ah
	and	ax, 0F807h
	cmp	ax, dx
	jne	@@done
	mov	di, cs:firstEntry
	mov	cx, ds:[OVH_ENTRY_COUNT]
	mov	ax, es:[bx+4]		; the offset
@@entry:
	cmp	ax, [di+2]		; the interrupt, then the offset
	je	@@found
	add	di, OVH_ENTRY_SIZE
	loop	@@entry
	jmp	short @@none
@@found:
	mov	es:[bx+4], di
@@done:
	pop	cx
	ret
@@none:
	pop	cx
	ret
fixPushedAddress	ENDP

; reads the code of ES's overlay from the file and applies its fixups: the header's first OVH_LOADER.
; Returns the carry set on an error.
__ReadOvrDisk	PROC	NEAR
	mov	si, es:[OVH_CODE_SIZE]
	xor	di, di
	add	si, es:[OVH_FIXUP_SIZE]
	add	di, 0			; bug (read, not run): adc was meant (the released one has it)
	mov	dx, es:[OVH_FILE_POS]
	mov	cx, es:[OVH_FILE_POS+2]
	mov	ax, es:[OVH_LOADED]
	call	readFile
	jb	@@done
	mov	cx, es:[OVH_FIXUP_SIZE]
	jcxz	@@ok
	call	relocate
@@ok:
	clc
@@done:
	ret
__ReadOvrDisk	ENDP

; the overlay interrupt's handler. The return address on the stack is that of the word after the
; interrupt: in an entry, the procedure's offset; or in a header's first word, where a return address
; that was moved to the header leads.
trapHandler	PROC	FAR
	push	bp
	mov	bp, sp
	test	bp, 1			; an odd SP: the chain of BPs cannot be right
	jz	@@even
	jmp	__OverlayOddStack
@@even:
	push	ax
	push	bx
	push	cx
	push	dx
	push	si
	push	di
	push	ds
	push	es
	mov	ax, _OVRGROUP_
	mov	ds, ax
	sti
	les	bx, [bp+2]		; ES = the header
	push	word ptr es:[bx]	; for the hook
	sub	word ptr [bp+2], 2	; return to the interrupt, which by then is a far jump
	jne	@@call
	call	getOverlay		; a return into the overlay: its frame is fixed like the others
	jmp	short @@hook
@@call:
	add	bp, 6			; a call: the frame to look at first is the caller's, not ours: move the
	mov	ax, [bp]		; saved BP over the interrupted flags for that time
	xchg	ax, [bp-6]
	mov	[bp], ax
	call	getOverlay
	mov	ax, [bp]
	xchg	ax, [bp-6]
	mov	[bp], ax
@@hook:
	pop	bx			; tell the hook: BX = the offset, AX = -1. Not when there is credit
	xor	ah, ah
	mov	al, es:[OVH_CREDIT]
	cmp	al, 1
	jae	@@no_hook
	sbb	ax, ax
	mov	ds, cs:__OVRGROUP
	call	__OVRHOOK__
@@no_hook:
	pop	es
	pop	ds
	pop	di
	pop	si
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	pop	bp
	iret
trapHandler	ENDP

; makes room for ES's overlay at __OvrHeapPtr and sets its OVH_LOADED. While there is not enough, the
; oldest overlay goes, or, if it has credit, moves to __OvrHeapPtr.
makeRoom	PROC	NEAR
	push	es
	inc	__OvrLoadCount
	call	loadParagraphs
	jmp	short @@check
@@too_little:
	popf
	push	dx
	jae	@@oldest		; free to the end of the buffer, but the oldest code is not after it
	call	startOver
@@oldest:
	mov	es, __OvrLoadList
	mov	ax, es:[OVH_CHAIN]
	mov	__OvrLoadList, ax
	cmp	byte ptr es:[OVH_CREDIT], 0
	jne	@@keep
	call	discard
	call	codeParagraphs
	jmp	short @@next
@@keep:
	dec	byte ptr es:[OVH_CREDIT]
	call	moveCode
	call	appendLoaded
@@next:
	pop	dx
@@check:
	call	roomLeft
	pushf
	cmp	dx, ax
	ja	@@too_little
	popf
	pop	es
	mov	ax, __OvrHeapPtr
	mov	es:[OVH_LOADED], ax
	ret
makeRoom	ENDP

; brings the code of ES's overlay to memory if it is not, sets its entries, and gives it credit. Then
; puts the oldest overlays on probation while less than __OvrRetrySize paragraphs are free.
getOverlay	PROC	NEAR
	inc	__OvrTrapCount
	cmp	word ptr es:[OVH_LOADED], 0
	je	@@load
	mov	byte ptr es:[OVH_CREDIT], 1
	or	byte ptr es:[OVH_FLAGS], OVH_CALLED ; its entries were the interrupt, so it was on probation, and passed
	jmp	short @@loaded
@@load:
	call	makeRoom
	push	ds
	dec	ax			; the paragraph before the code names the header
	mov	ds, ax
	mov	ds:[BLOCK_HEADER], es
	pop	ds
	call	word ptr es:[OVH_LOADER]
	jae	@@read
	call	far ptr _overlayFileOpen	; the handle may be closed, or another process current: once more
	call	word ptr es:[OVH_LOADER]
	jb	@@fail
@@read:
	call	appendLoaded
@@loaded:
	call	setEntries
	mov	al, es:[OVH_FLAGS]
	and	al, OVH_CREDITS
	add	es:[OVH_CREDIT], al
	push	es
	call	roomLeft
	mov	es, __OvrLoadList
@@probation:
	mov	cx, es:[OVH_CHAIN]
	jcxz	@@done
	cmp	ax, __OvrRetrySize
	jae	@@done
	push	cx
	push	ax
	cmp	byte ptr es:[OVH_CREDIT], 0
	jne	@@next
	call	trapEntries
@@next:
	call	codeParagraphs
	pop	cx
	pop	es
	add	ax, cx			; what would be free without it
	jmp	@@probation
@@done:
	pop	es
	ret
@@fail:
	jmp	__OverlayReadError
getOverlay	ENDP

; the code of ES's overlay goes: to EMS or extended memory, unless it still has a copy there.
discard	PROC	NEAR
	call	trapEntries
	cmp	word ptr es:[OVH_LOADER], offset __ReadOvrDisk
	jne	@@forget
	call	__SwapOverlay
@@forget:
	mov	word ptr es:[OVH_LOADED], 0
	ret
discard	ENDP

; the free space is at the end of the buffer and too small: moves all the code to the end, so that the
; space is at the start.
startOver	PROC	NEAR
	mov	ax, __OvrLoadList
	xor	cx, cx
@@count:
	inc	cx
	push	ax			; push the headers, so that the last comes off first
	mov	es, ax
	mov	ax, es:[OVH_CHAIN]
	or	ax, ax
	jnz	@@count
	mov	__OvrLoadList, ax
	mov	ax, __OvrHeapEnd
	mov	__OvrHeapPtr, ax
@@move:
	pop	es
	push	cx
	mov	ax, __OvrLoadList
	mov	es:[OVH_CHAIN], ax
	mov	__OvrLoadList, es
	call	codeParagraphs
	sub	__OvrHeapPtr, ax
	call	moveCode
	pop	cx
	loop	@@move
	mov	ax, __OvrHeapOrg
	mov	__OvrHeapPtr, ax
	ret
startOver	ENDP

; sets the entries of ES's overlay to far jumps to its code, and gives each task's return address that
; was changed to the header its place in the code again.
setEntries	PROC	NEAR
	cmp	word ptr es:[OVH_ENTRY_COUNT], 0
	jne	@@has_entries
	ret
@@has_entries:
	mov	bx, cs:firstEntry
	cmp	byte ptr es:[bx], INSN_JMP_FAR
	je	@@done
	lea	si, tasks
	mov	cx, es:[OVH_RETURN]
	jcxz	@@other_tasks
	push	bp
	cmp	currentTask, 0
	je	@@current		; the current task's chain starts at BP
	mov	bp, [si].ts_frame
@@current:
	mov	ax, es:[OVH_LOADED]
	mov	dx, es
	call	fixReturns
	pop	bp
@@other_tasks:
	mov	cx, 1
	mov	bx, OVH_TASK_RETURN
	jmp	short @@check
@@task:
	add	si, size taskState
	cmp	word ptr es:[bx], 0
	je	@@next
	cmp	[si].ts_frame, 0
	je	@@next
	push	bp
	cmp	cx, currentTask
	je	@@this_one
	mov	bp, [si].ts_frame
@@this_one:
	mov	ax, es:[OVH_LOADED]
	mov	dx, es
	push	bx
	push	cx
	mov	cx, es:[bx]
	call	fixReturns
	pop	cx
	pop	bx
	pop	bp
@@next:
	inc	bx
	inc	bx
	inc	cx
@@check:
	cmp	cx, taskCount
	jb	@@task
patchEntries:
	mov	bx, es:[OVH_LOADED]
	mov	cx, es:[OVH_ENTRY_COUNT]
	mov	di, cs:firstEntry
	cld
@@entry:
	mov	dx, es:[di+2]
	mov	al, INSN_JMP_FAR
	stosb
	mov	ax, dx
	stosw
	mov	ax, bx
	stosw
	loop	@@entry
@@done:
	ret
setEntries	ENDP

; sets the entries of ES's overlay to the interrupt, and changes each task's return addresses in its code
; to the header.
trapEntries	PROC	NEAR
	mov	bx, cs:firstEntry
	cmp	byte ptr es:[bx], INSN_INT
	je	@@done
	lea	si, tasks
	push	bp
	cmp	currentTask, 0
	je	@@current
	mov	bp, [si].ts_frame
@@current:
	mov	ax, es
	mov	dx, es:[OVH_LOADED]
	xor	cx, cx
	call	fixReturns
	pop	bp
	mov	es:[OVH_RETURN], cx
	mov	cx, 1
	mov	bx, OVH_TASK_RETURN
	jmp	short @@check
@@task:
	add	si, size taskState
	cmp	[si].ts_frame, 0
	je	@@next
	push	bp
	cmp	cx, currentTask
	je	@@this_one
	mov	bp, [si].ts_frame
@@this_one:
	mov	ax, es
	mov	dx, es:[OVH_LOADED]
	push	cx
	push	bx
	xor	cx, cx
	call	fixReturns
	pop	bx
	mov	es:[bx], cx
	pop	cx
	pop	bp
@@next:
	inc	bx
	inc	bx
	inc	cx
@@check:
	cmp	cx, taskCount
	jb	@@task
	mov	cx, es:[OVH_ENTRY_COUNT]
	mov	di, cs:firstEntry
	cld
@@entry:
	mov	dx, es:[di+1]
	mov	ax, __OVRTRAP__
	stosw
	mov	ax, dx
	stosw
	xor	al, al
	stosb
	loop	@@entry
@@done:
	ret
trapEntries	ENDP

; moves the code of ES's overlay to __OvrHeapPtr, and changes its entries and return addresses.
moveCode	PROC	NEAR
	mov	ax, __OvrHeapPtr
	mov	dx, es:[OVH_LOADED]
	mov	es:[OVH_LOADED], ax
	mov	cx, es:[OVH_CODE_SIZE]	; words
	inc	cx
	shr	cx, 1
	xor	si, si
	cld
	cmp	ax, dx
	jb	@@copy			; copy upwards from the end
	mov	si, cx
	dec	si
	shl	si, 1
	std
@@copy:
	mov	di, si
	push	ds
	push	es
	mov	ds, dx
	mov	es, ax
	rep	movsw
	dec	ax			; the paragraph before the code names the header
	mov	ds, ax
	pop	es
	mov	ds:[BLOCK_HEADER], es
	inc	ax
	pop	ds
	mov	bx, cs:firstEntry
	cmp	byte ptr es:[bx], INSN_INT
	je	@@done			; bug (read, not run): after a copy from the end the direction flag is still set
	lea	di, tasks
	mov	cx, 0
@@task:
	push	bp
	cmp	cx, currentTask
	je	@@this_one
	mov	bp, [di].ts_frame	; bug (read, not run): this can be 0, for no task; the search then starts at SS:0
@@this_one:
	push	cx
	call	scanReturns
	pop	cx
	pop	bp
	inc	cx
	add	di, size taskState
	cmp	cx, taskCount
	jb	@@task
	mov	cx, es:[OVH_ENTRY_COUNT]
	mov	di, cs:firstEntry
	add	di, 3
	cld
@@entry:
	stosw
	add	di, OVH_ENTRY_SIZE-2
	loop	@@entry
@@done:
	ret
moveCode	ENDP

; puts ES's overlay at the end of the list of loaded ones, and __OvrHeapPtr after its code.
appendLoaded	PROC	NEAR
	call	codeParagraphs
	add	__OvrHeapPtr, ax
	push	ds
	mov	ax, _STUB_
@@next:
	mov	ds, ax			; the list starts in _STUB_, at the same offset as in a header
	mov	ax, ds:[OVH_CHAIN]
	or	ax, ax
	jnz	@@next
	mov	ds:[OVH_CHAIN], es
	mov	es:[OVH_CHAIN], ax
	pop	ds
	ret
appendLoaded	ENDP

; changes return addresses from segment DX to segment AX. Exchanges the offset of the first one with CX.
fixReturns	PROC	NEAR
	call	scanReturns
	or	bx, bx
	jz	@@done
	xchg	cx, ss:[bx+2]
@@done:
	ret
fixReturns	ENDP

; the same without the offset. Returns BX = the first frame that was changed, or 0.
scanReturns	PROC	NEAR
	xor	bx, bx
	push	cx
	push	bp
	jmp	short @@frame
@@next:
	shl	cx, 1
	mov	bp, cx
@@frame:
	mov	cx, [bp]
	shr	cx, 1			; the end of the chain
	je	@@done
	jb	@@next			; an odd BP: a near procedure's frame
	cmp	dx, [bp+4]
	jne	@@next
	mov	[bp+4], ax
	or	bx, bx
	jnz	@@next
	mov	bx, bp
	jmp	@@next
@@done:
	pop	bp
	pop	cx
	ret
scanReturns	ENDP

; AX = the paragraphs from __OvrHeapPtr to the oldest code, with the carry clear; or, when the oldest
; code is not after it, to the end of the buffer, with the carry set.
roomLeft	PROC	NEAR
	mov	ax, __OvrLoadList
	or	ax, ax
	jz	@@to_end
	mov	es, ax
	mov	ax, es:[OVH_LOADED]
	sub	ax, __OvrHeapPtr
	jae	@@done
@@to_end:
	mov	ax, __OvrHeapEnd
	sub	ax, __OvrHeapPtr
	stc
@@done:
	ret
roomLeft	ENDP

; AX = the paragraphs of ES's code, with the one before it that names the header.
codeParagraphs	PROC	NEAR
	mov	ax, es:[OVH_CODE_SIZE]
	add	ax, 11h
	mov	cl, 4
	shr	ax, cl
	ret
codeParagraphs	ENDP

; AX = the same, and DX = that plus the paragraphs of the fixups.
loadParagraphs	PROC	NEAR
	mov	cl, 4
	mov	ax, es:[OVH_CODE_SIZE]
	add	ax, 11h
	shr	ax, cl
	mov	dx, es:[OVH_FIXUP_SIZE]
	add	dx, 0Fh
	shr	dx, cl
	add	dx, ax
	ret
loadParagraphs	ENDP

; if AX is the segment of an overlay's code in the buffer, returns its header in AX. Else returns AX = 0
; and the carry set.
isOverlayMod	PROC	FAR
	push	ds
	push	es
	mov	ds, cs:__OVRGROUP
	cmp	ax, __OvrHeapOrg
	jb	@@no
	cmp	ax, __OvrHeapEnd
	jae	@@no
	dec	ax
	mov	es, ax
	mov	es, es:[BLOCK_HEADER]
	inc	ax
	mov	bx, __OVRTRAP__
	cmp	bx, es:[OVH_TRAP]
	jne	@@no
	cmp	ax, es:[OVH_LOADED]
	mov	ax, es
	je	@@done
@@no:
	xor	ax, ax
	stc
@@done:
	pop	es
	pop	ds
	ret
isOverlayMod	ENDP

; int far pascal saveFrame(taskState near *state): like setjmp, for a program with overlays: keeps where
; the caller is, in a buffer in DGROUP. Returns 0, and later jumpFrame's value.
frameState	equ	word ptr [bp+6]
SAVEFRAME	PROC	FAR
	push	bp
	mov	bp, sp
	push	di
	push	di
	mov	es, cs:__DGROUP
	mov	di, frameState
	cld
	mov	ax, bp
	stosw				; ts_frame
	mov	ax, [bp]
	stosw				; ts_bp
	mov	ax, [bp+2]
	stosw				; ts_ip
	mov	ax, [bp+4]
	call	far ptr isOverlayMod	; ts_cs: the header, if the caller is in an overlay
	jae	@@segment
	mov	ax, [bp+4]
@@segment:
	stosw
	pop	ax
	stosw				; ts_di
	mov	ax, ds
	stosw				; ts_ds
	mov	ax, si
	stosw				; ts_si
	xor	ax, ax
	pop	di
	pop	bp
	ret	2
SAVEFRAME	ENDP

; void far pascal jumpFrame(taskState near *state, int value): like longjmp: goes back to where saveFrame
; was called, which now returns value, or 1 for 0.
; The frames before that one go. When one of them has a return address that was moved to a header with
; offset 0, the header's kept offset is that frame's; it is cleared. Then the frames that stay are
; searched for return addresses to headers with none kept, and the first gives its offset.
jumpValue	equ	word ptr [bp+6]
jumpState	equ	word ptr [bp+8]
found		equ	byte ptr [bp-2]
JUMPFRAME	PROC	FAR
	push	bp
	mov	bp, sp
	sub	sp, 2
	mov	ds, cs:__OVRGROUP
	mov	found, 0
	mov	es, cs:__DGROUP
	mov	si, jumpState
	mov	cx, es:[si].ts_frame
	mov	bx, bp
	mov	ax, __OVRTRAP__
	mov	dx, __OvrHeapOrg
	jmp	short @@going
@@next_going:
	shl	si, 1
	mov	bx, si
@@going:
	cmp	bx, cx
	jae	@@gone
	mov	si, ss:[bx]
	shr	si, 1
	je	@@gone
	jb	@@next_going
	mov	di, ss:[bx+4]		; the return segment
	cmp	di, dx			; code that is in the buffer
	jae	@@next_going
	mov	es, di
	mov	di, ss:[bx+2]		; the return offset: 0 for the first one of a header
	or	di, di
	jnz	@@next_going
	cmp	es:[di], ax
	jne	@@next_going
	mov	found, 1
	mov	bx, returnSlot
	mov	es:[bx], di
	jmp	@@next_going
@@gone:
	cmp	found, 1
	je	@@staying
	jmp	short @@go
@@next_staying:
	shl	si, 1
	mov	bx, si
@@staying:
	mov	si, ss:[bx]
	shr	si, 1
	je	@@go
	jb	@@next_staying
	mov	di, ss:[bx+4]
	cmp	di, dx
	jae	@@next_staying
	mov	es, di
	mov	di, ss:[bx+2]
	or	di, di
	jz	@@next_staying
	cmp	es:[OVH_TRAP], ax
	jne	@@next_staying
	mov	di, returnSlot
	cmp	word ptr es:[di], 0
	jne	@@next_staying
	xchg	di, es:[di]		; bug (read, not run): DI is no longer the frame's offset but returnSlot, 2 or 1Eh, so
	mov	ss:[bx+2], di		; the header keeps that, and the return goes there. Released: right
	jmp	@@next_staying
@@go:
	mov	di, jumpValue
	mov	es, cs:__DGROUP
	mov	si, jumpState
	cld
	lods	word ptr es:[si]	; ts_frame
	xchg	bp, ax
	lods	word ptr es:[si]	; ts_bp
	mov	[bp], ax
	lods	word ptr es:[si]	; ts_ip
	mov	[bp+2], ax
	lods	word ptr es:[si]	; ts_cs
	push	es
	mov	es, ax
	mov	cx, __OVRTRAP__
	cmp	cx, es:[OVH_TRAP]
	jne	@@resident
	cmp	word ptr es:[OVH_LOADED], 0 ; an overlay's header: bring its code to memory
	je	@@load
	mov	bx, cs:firstEntry
	cmp	byte ptr es:[bx], INSN_INT
	jne	@@loaded
@@load:
	push	si
	push	di
	call	getOverlay
	pop	di
	pop	si
	mov	bx, [bp+2]		; tell the hook, as the interrupt's handler does
	mov	ds, cs:__OVRGROUP
	xor	ah, ah
	mov	al, es:[OVH_CREDIT]
	cmp	al, 1
	jae	@@loaded
	sbb	ax, ax
	push	es
	call	__OVRHOOK__
	pop	es
@@loaded:
	mov	ax, es:[OVH_LOADED]
@@resident:
	pop	es
	mov	[bp+4], ax
	mov	dx, di
	lods	word ptr es:[si]	; ts_di
	xchg	di, ax
	lods	word ptr es:[si]	; ts_ds
	mov	ds, ax
	lods	word ptr es:[si]	; ts_si
	xchg	si, ax
	cmp	dx, 1			; 0 becomes 1
	adc	dx, 0
	xchg	dx, ax
	mov	sp, bp
	pop	bp
	ret	2			; saveFrame's argument
JUMPFRAME	ENDP

; int far pascal taskCreate(void (far *entry)(void), char far *stack, unsigned size): makes a task that
; starts at `entry` when it is switched to. The stack must be in SS; its segment is not looked at.
; Returns the task's number, or 0 when there are MAX_TASKS already.
stackSize	equ	word ptr [bp+6]
stackStart	equ	word ptr [bp+8]
entryOffset	equ	word ptr [bp+0Ch]
entrySeg	equ	word ptr [bp+0Eh]
newTask		equ	word ptr [bp-2]
TASKCREATE	PROC	FAR
	push	bp
	mov	bp, sp
	sub	sp, 2
	push	ds
	mov	ds, cs:__OVRGROUP
	push	di
	xor	ax, ax
	lea	di, tasks
@@look:
	cmp	ax, taskCount
	je	@@all_in_use
	cmp	[di].ts_frame, 0
	je	@@found
	add	di, size taskState
	inc	ax
	jmp	@@look
@@all_in_use:
	cmp	ax, MAX_TASKS
	jb	@@one_more
	xor	ax, ax
	jmp	short @@done
@@one_more:
	inc	taskCount
@@found:
	mov	newTask, ax
	push	ds
	pop	es
	cld
	mov	ax, stackStart
	add	ax, stackSize
	mov	bx, ax
	dec	bx
	dec	bx
	mov	word ptr ss:[bx], 0	; the end of its chain of frames
	sub	ax, 0Ah
	stosw				; ts_frame: BP, return address, and taskSwitch's argument
	xchg	bx, ax
	mov	ss:[bx], ax
	mov	ss:[bx+4], cs
	xor	ax, ax
	stosw				; ts_bp
	mov	ss:[bx+2], ax
	push	es
	mov	bx, entryOffset
	mov	es, entrySeg
	mov	dx, __OVRTRAP__
	cmp	dx, es:[OVH_TRAP]
	jne	@@entry			; bug (read, not run): leaves AX = 0, so a procedure that is not in an overlay is lost
	cmp	byte ptr es:[bx], INSN_INT
	je	@@is_int
	dec	bx			; jmp far has the offset one byte earlier
@@is_int:
	mov	bx, es:[bx+2]
	mov	ax, es
@@entry:
	pop	es
	xchg	bx, ax
	stosw				; ts_ip
	xchg	bx, ax
	stosw				; ts_cs
	mov	ax, [bp-4]		; bug (read, not run): DI and DS were meant, but these are DS and the task's number.
	stosw				; ts_di
	mov	ax, [bp-2]		; Harmless: taskSwitch does not load DS from here
	stosw				; ts_ds
	mov	ax, si
	stosw				; ts_si
	mov	ax, newTask
@@done:
	pop	di
	pop	ds
	mov	sp, bp
	pop	bp
	ret	0Ah
TASKCREATE	ENDP

; void far pascal taskSwitch(unsigned task): keeps the state of the current task, and goes on with
; another one, where that called taskSwitch.
nextTask	equ	word ptr [bp+6]
TASKSWITCH	PROC	FAR
	push	bp
	mov	bp, sp
	push	ds
	mov	ds, cs:__OVRGROUP
	push	di
	mov	ax, currentTask
	mov	dx, size taskState
	mul	dx
	lea	di, tasks
	add	di, ax
	push	ds
	pop	es
	cld
	mov	ax, bp
	stosw				; ts_frame
	mov	ax, [bp]
	stosw				; ts_bp
	mov	ax, [bp+2]
	stosw				; ts_ip
	mov	ax, [bp+4]
	call	far ptr isOverlayMod
	jae	@@segment
	mov	ax, [bp+4]
@@segment:
	stosw				; ts_cs
	mov	ax, [bp-4]
	stosw				; ts_di
	mov	ax, [bp-2]
	stosw				; ts_ds
	mov	ax, si
	stosw				; ts_si
	mov	ax, nextTask
	mov	currentTask, ax
	mov	bx, OVH_RETURN
	or	ax, ax
	jz	@@slot
	mov	bx, ax
	shl	bx, 1
	add	bx, OVH_TASK_RETURN-2
@@slot:
	mov	returnSlot, bx
	mov	dx, size taskState
	mul	dx
	mov	dx, si
	lea	si, tasks
	add	si, ax
	lodsw				; ts_frame
	xchg	bp, ax
	lodsw				; ts_bp
	mov	[bp], ax
	lodsw				; ts_ip
	mov	[bp+2], ax
	lodsw				; ts_cs
	mov	es, ax
	mov	cx, __OVRTRAP__
	cmp	cx, es:[OVH_TRAP]
	jne	@@resident
	cmp	word ptr es:[OVH_LOADED], 0
	je	@@load
	mov	bx, cs:firstEntry
	cmp	byte ptr es:[bx], INSN_INT
	jne	@@loaded
@@load:
	push	si
	push	di
	call	getOverlay
	pop	di
	pop	si
	mov	bx, [bp+2]		; tell the hook, as the interrupt's handler does
	mov	ds, cs:__OVRGROUP
	xor	ah, ah
	mov	al, es:[OVH_CREDIT]
	cmp	al, 1
	jae	@@loaded
	sbb	ax, ax
	push	es
	call	__OVRHOOK__
	pop	es
@@loaded:
	mov	ax, es:[OVH_LOADED]
@@resident:
	mov	[bp+4], ax
	lodsw				; ts_di
	xchg	di, ax
	lodsw				; ts_ds
	mov	[bp-2], ax
	lodsw				; ts_si
	xchg	si, ax
	pop	ax			; from the old stack: the DI and DS pushed above
	pop	ds
	mov	sp, bp
	pop	bp
	ret	2
TASKSWITCH	ENDP

; int far pascal taskRemove(unsigned task): gives a task's place back. Returns -1 for the current task.
freeTask	equ	word ptr [bp+6]
TASKREMOVE	PROC	FAR
	push	bp
	mov	bp, sp
	push	ds
	mov	ds, cs:__OVRGROUP
	push	di
	mov	ax, freeTask
	cmp	ax, currentTask
	jne	@@not_current
	mov	ax, 0FFFFh
	jmp	short @@done
@@not_current:
	inc	ax
	cmp	ax, taskCount
	jne	@@not_last
	dec	taskCount
@@not_last:
	dec	ax
	mov	dx, size taskState
	mul	dx
	lea	di, tasks
	add	di, ax
	push	ds
	pop	es
	cld
	mov	cx, size taskState / 2
	xor	ax, ax
	rep	stosw
@@done:
	pop	di
	pop	ds
	pop	bp
	ret	2
TASKREMOVE	ENDP

; void far overlayFileClose(void): closes the overlays' file; when code is needed, reading it fails and
; getOverlay opens the file again.
_overlayFileClose	PROC	FAR
	push	bp
	mov	bp, sp
	push	ds
	mov	ds, cs:__OVRGROUP
	mov	bx, __OvrDosHandle
	mov	ah, 3Eh
	int	21h
	mov	__OvrDosHandle, 0FFFFh
	pop	ds
	pop	bp
	ret
_overlayFileClose	ENDP

; void far overlayFileOpen(void): opens it.
; bug (read, not run): an error is not noticed: DOS's error code becomes the handle.
_overlayFileOpen	PROC	FAR
	push	bp
	mov	bp, sp
	push	ds
	mov	ds, cs:__OVRGROUP
	lea	dx, __OVRFILENAME
	mov	ax, _OVRGROUP_
	mov	ds, ax
	mov	ax, 3D00h
	int	21h
	mov	__OvrDosHandle, ax
	pop	ds
	pop	bp
	ret
_overlayFileOpen	ENDP
_OVRTEXT_	ENDS
	END
