; opts: /T /ML
; library: OVERLAY
; models: s
; OVRMAN.ASM: the overlay manager (VROOMM).
;
; TLINK makes a header segment for each overlay, with an entry of 5 bytes for each far procedure in it,
; and calls go to these entries. While the code is out, an entry is int 3Fh and the procedure's offset;
; the interrupt's handler reads the code into the buffer and changes the overlay's entries to far jumps.
;
; The buffer is a ring: code is put at __OvrHeapPtr, and when there is no room before the oldest code
; (__OvrLoadList), that goes. Before it goes, it is on probation: when little room is left after a load,
; the entries of the oldest overlays are set back to int 3Fh with their code still in place. An overlay
; that is called then gets credit, and is moved to the front of the buffer instead of discarded.
;
; Return addresses on the stack that are in an overlay's code have to follow it. The handler walks the
; chain of saved BPs; BCC's switch -Y makes near procedures, which have no return segment, save BP + 1. When code goes, its
; return addresses are changed to the header; a return then runs the int 3Fh at the header's start.
; Such an address needs offset 0, so the first one's real offset is kept in the header (OVH_RETURN).
	INCLUDE	RULES.ASI
	INCLUDE	_OVERLAY.INC
	LOCALS

OvrSegments@

_EXEINFO_	SEGMENT
	EXTRN	__EXENAME__:BYTE, __EXEDATE__:DWORD	; match: the date is not used
	EXTRN	__SEGTABLE__:WORD, __SEGTABEND__:WORD
_EXEINFO_	ENDS

_DATA	SEGMENT
	EXTRN	__psp:WORD, __envseg:WORD, __OvrSize:DWORD
_DATA	ENDS

_OVRDATA_	SEGMENT
	EXTRN	__CALLEXTEMSSWAP:WORD, __CALLEXTEXIT:WORD, __CALLEMSEXIT:WORD, __OVRHOOK__:DWORD
	EXTRN	__OVRFILENAME:BYTE
_OVRDATA_	ENDS

_STUB_	SEGMENT
	EXTRN	__OVRTRAP__:WORD, __OvrMemorySwap:WORD, __OvrFileBase:DWORD, __OvrRetrySize:WORD
	EXTRN	__OvrMinHeapSize:WORD, __OvrTrapCount:WORD, __OvrProbation:WORD, __OvrHeapPtr:WORD
	EXTRN	__OvrCodeList:WORD, __OvrHeapOrg:WORD, __OvrHeapEnd:WORD, __OvrDosHandle:WORD
	EXTRN	__OvrLoadCount:WORD, __OvrLoadList:WORD
_STUB_	ENDS

	EXTRN	__OverlayHalt:FAR

_OVRDATA_	SEGMENT
		dw	0
otherTrap	dd	trapHandler	; the int 3Fh handler that is not installed now
IFNDEF TC101
openMode	db	0		; DOS's mode to open the .EXE: 20h (deny writing) from DOS 3 on
ENDIF
_OVRDATA_	ENDS

; an entry of TLINK's segment table
ST_SEGMENT	equ	0	; the segment; an overlay's header
ST_MAX_OFFSET	equ	2	; its size: 0 when it is empty
ST_FLAGS	equ	4
ST_OVERLAY	equ	2	; flag: an overlay
ST_SIZE		equ	8

; __OVRINIT's results
NO_ROOM		equ	-5	; the buffer is too small
NOT_EXE		equ	-4	; the file has no overlays
CANNOT_READ	equ	-3
NO_FILE		equ	-2
FILE_ERROR	equ	-1

_OVRTEXT_	SEGMENT
	ASSUME	CS:_OVRTEXT_, DS:_OVRGROUP_
	PUBLIC	__OVRGROUP, __DGROUP, __OVRINIT, __OVREXIT, __InitModules, __ReadOvrDisk
	PUBLIC	__ISOVERLAYMOD, __CHECKSTACK, __CHECKOVERLAY

__OVRGROUP	dw	_OVRGROUP_
__DGROUP	dw	DGROUP
pathName	db	'PATH='
PATH_NAME_SIZE	equ	$ - pathName
loadSegment	dw	0		; the paragraph the program was loaded at

; int far pascal __OVRINIT(unsigned bufferStart, unsigned bufferEnd, char far *name): opens the file
; that has the overlays, installs the int 3Fh handler and reads the first overlays. The buffer is from
; the paragraph after bufferStart to bufferEnd. The file is the .EXE or, if there is none in the
; directory the program came from, `name` (0: the .EXE's name) there, as it is, or along the PATH.
; Returns 0 or an error.
fileName	equ	word ptr [bp+6]
fileNameSeg	equ	word ptr [bp+8]
bufferEnd	equ	word ptr [bp+0Ah]
bufferStart	equ	word ptr [bp+0Ch]
header	equ	word ptr [bp-14h]	; the start of an .EXE's or an FBOV block's header
header2	equ	word ptr [bp-12h]
header4	equ	word ptr [bp-10h]
header6	equ	word ptr [bp-0Eh]
__OVRINIT	PROC	FAR
	push	bp
	mov	bp, sp
	sub	sp, 14h
	push	ds
	mov	ds, word ptr cs:__OVRGROUP
	push	si
	push	di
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
	mov	ax, FILE_ERROR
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
IFNDEF TC101
	add	ax, 0Fh			; blocks start on a paragraph
	adc	dx, 0
	and	ax, 0FFF0h
ENDIF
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
IFDEF TC101
	jne	@@close
ELSE
	je	@@block
	jmp	@@close
@@block:
ENDIF
	cmp	header2, 564Fh		; 'OV'
	je	@@found
	add	ax, header4		; some other block: skip it
	adc	dx, header6
	jmp	@@next_block
@@found:
	mov	word ptr __OvrFileBase, ax
	mov	word ptr __OvrFileBase+2, dx
	mov	es, word ptr cs:__DGROUP
	mov	ax, header4
	mov	word ptr es:__OvrSize, ax
	mov	ax, header6
	mov	word ptr es:__OvrSize+2, ax
	mov	ah, 3Eh
	int	21h
	mov	__OvrDosHandle, 0
	CallFar@	toggleTrap	; installs the handler and opens the file again
	mov	ax, bufferStart
	inc	ax
	mov	__OvrHeapOrg, ax
	mov	__OvrHeapPtr, ax
	mov	bx, bufferEnd
	mov	__OvrHeapEnd, bx
	call	__InitModules
	mov	bx, __OvrHeapEnd
	sub	bx, __OvrHeapOrg
	cmp	bx, __OvrMinHeapSize
	jae	@@room
	mov	cx, NO_ROOM
	jmp	@@close
@@room:
	shr	bx, 1			; a quarter of the buffer
	shr	bx, 1
	mov	__OvrRetrySize, bx
	call	firstLoad
	jae	@@ok
	mov	bx, __OvrDosHandle
	mov	cx, FILE_ERROR		; match: BX and CX as at the other errors, but the file stays open
	jmp	@@done
@@ok:
	xor	ax, ax
@@done:
	pop	di
	pop	si
	pop	ds
	mov	sp, bp
	pop	bp
	ret	8
__OVRINIT	ENDP

; void far toggleTrap(void): the first call installs the int 3Fh handler and opens the overlays' file,
; the next one puts the old handler back and closes the file.
toggleTrap	PROC	FAR
	push	bp
	mov	bp, sp
	push	ds
	mov	ds, word ptr cs:__OVRGROUP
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
	LeaMem@	dx, __OVRFILENAME
IFDEF TC101
	mov	ax, 3D00h
ELSE
	mov	ah, 3Dh
	mov	al, byte ptr openMode
ENDIF
	int	21h
	mov	__OvrDosHandle, ax
@@done:
	pop	ds
	pop	bp
	ret
toggleTrap	ENDP

; void far __OVREXIT(void): stops the manager. Called when the program ends.
__OVREXIT	PROC	FAR
	push	bp
	mov	bp, sp
	push	ds
	mov	ds, word ptr cs:__OVRGROUP
	cmp	__OvrDosHandle, 0
	je	@@memory
	CallFar@	toggleTrap
@@memory:
	push	cs			; give back the memory overlays are swapped to
	call	__CALLEMSEXIT
	push	cs
	call	__CALLEXTEXIT
	pop	ds
	pop	bp
	ret
__OVREXIT	ENDP

; the four procedures up to openFile open the file, in __OVRINIT's stack frame. They return the handle
; in AX, or the carry set.
; openByName: opens fileName as it is.
openByName	PROC	NEAR
	push	ds
	LeaMem@	di, __OVRFILENAME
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
IFNDEF TC101
	mov	byte ptr openMode, 20h	; deny others to write
ENDIF
	push	ds
	mov	ax, DGROUP
	mov	ds, ax
	ASSUME	DS:DGROUP
	mov	ds, __envseg
	ASSUME	DS:_OVRGROUP_
	xor	si, si
	cld
@@skip:
	lodsb				; to the empty string that ends the environment
	or	al, al
	jnz	@@skip
	lodsb
	or	al, al
	jnz	@@skip
	lodsw				; a count
	LeaMem@	di, __OVRFILENAME
	mov	ax, _OVRGROUP_
	mov	es, ax
	mov	bx, di
@@copy:
	lodsb
	stosb
	or	al, al
	jz	@@end_of_path
	cmp	al, 5Ch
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
	LeaMem@	di, __OVRFILENAME
	mov	ax, _OVRGROUP_
	mov	es, ax
	xor	al, al
@@copy:
	mov	ah, al
	lodsb
	or	al, al
	jz	@@last
	cmp	al, 3Bh
	je	@@separator
	stosb
	jmp	@@copy
@@last:
	dec	si
@@separator:
	cmp	ah, 3Ah
	je	@@open
	cmp	ah, 5Ch
	je	@@open
	mov	al, 5Ch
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
	LeaMem@	dx, __OVRFILENAME
	mov	ax, _OVRGROUP_
	mov	ds, ax
IFDEF TC101
	mov	ax, 3D00h
ELSE
	mov	ah, 3Dh
	mov	al, byte ptr openMode
ENDIF
	int	21h
	ret
appendAndOpen	ENDP

; reads CX bytes to the start of __OVRINIT's header. Returns the carry set when there were fewer.
headerBytes	equ	byte ptr [bp-14h]
readHeader	PROC	NEAR
	push	ds
	lea	dx, headerBytes
	push	ss
	pop	ds
	mov	ah, 3Fh
	int	21h
	pop	ds
	jc	@@done
	cmp	ax, cx
@@done:
	ret
readHeader	ENDP

; goes through TLINK's segment table (DS is _OVRGROUP_'s segment): links the overlays' headers in a list
; at __OvrCodeList, makes their file positions absolute, sets their loader, and finds the paragraphs
; the largest one needs (__OvrMinHeapSize).
__InitModules	PROC	NEAR
	mov	ax, DGROUP
	mov	es, ax
	mov	ax, es:__psp
	add	ax, 10h
	mov	word ptr cs:loadSegment, ax
	mov	ax, _STUB_		; the first "header" is _STUB_
	mov	es, ax
	xor	bx, bx			; the largest size
	xor	di, di
	LeaMem@	si, __SEGTABLE__
@@segment:
	test	word ptr [si+ST_FLAGS], ST_OVERLAY
	jz	@@skip
	cmp	word ptr [si+ST_MAX_OFFSET], 0
	jne	@@overlay
@@skip:
	jmp	@@next
@@overlay:
	mov	ax, [si+ST_SEGMENT]
	push	es
	mov	es:[OVH_NEXT], ax	; link it after the one before
	mov	es, ax
	cmp	byte ptr es:[OVH_FLAGS], 0FFh
	jne	@@set_up
	pop	es
	mov	word ptr es:[OVH_NEXT], 0 ; not one for us: take it out of the list again
	jmp	@@next
@@set_up:
	pop	ax
	mov	word ptr es:[OVH_LOADER], offset __ReadOvrDisk
	mov	ax, word ptr __OvrFileBase ; still 0 when _OvrPrepare calls this for the size; __OVRINIT calls it again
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
	add	bx, 2
	mov	__OvrMinHeapSize, bx
	ret
__InitModules	ENDP

; fills the buffer with overlays, in the order of the file, with one read, and makes them ready.
; Returns the carry set when the read fails.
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
	jne	@@read
	jmp	@@ok
@@read:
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
	cmp	word ptr es:[OVH_ENTRY_COUNT], 0
	je	@@no_entries
	call	patchEntries
@@no_entries:
	mov	ax, es:[OVH_LOADED]
	dec	ax			; the block's paragraph before the code names the header
	mov	ds, ax
	mov	ds:[BLOCK_HEADER], es
	push	es
	mov	ax, 0FFFFh		; tell the hook: an overlay was read, but not for a call
	mov	bx, ax
	mov	ds, word ptr cs:__OVRGROUP
	call	__OVRHOOK__
	pop	es
	mov	ax, es:[OVH_CHAIN]
	or	ax, ax
	jnz	@@relocate
	pop	ds
@@ok:
	clc
@@done:
	ret
firstLoad	ENDP

; AX = the segment of the linear address DX:AX. Not used.
linearToSegment	PROC	NEAR
	mov	cl, 4
	shr	ax, cl
	ror	dx, cl
	and	dx, 0F000h
	or	ax, dx
	ret
linearToSegment	ENDP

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
; place in TLINK's segment table, with flags in its low 3 bits, and becomes that segment.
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
	push	ds
	mov	ax, _EXEINFO_
	mov	ds, ax
	mov	ax, di
	and	di, 0FFF8h		; ST_SEGMENT is at the start of an entry
	mov	dx, [di]
	mov	es:[bx], dx
	test	ax, 1			; the segment of a procedure's address
	jz	@@next
	call	fixPushedAddress
@@next:
	pop	ds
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
	mov	di, OVH_ENTRIES
	mov	cx, ds:[OVH_ENTRY_COUNT]
	mov	ax, es:[bx+4]		; the offset
@@entry:
	cmp	ax, [di+2]		; int 3Fh, then the offset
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
	adc	di, 0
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

; the int 3Fh handler. The return address on the stack is that of the word after the int 3Fh: in an
; entry, the procedure's offset; or in a header's first word, where a return address that was moved to
; the header leads.
trapHandler	PROC	FAR
	push	bp
	mov	bp, sp
	test	bp, 1			; an odd SP: the chain of BPs cannot be right
	jz	@@even
	jmp	__OverlayHalt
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
	sub	word ptr [bp+2], 2	; return to the int 3Fh, which by then is a far jump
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
	pop	bx			; tell the hook: BX = the offset, AX = 8 when the code was read
	mov	al, es:[OVH_FLAGS]
	and	al, OVH_WAS_OUT
	and	byte ptr es:[OVH_FLAGS], not OVH_WAS_OUT
	cbw
	mov	ds, word ptr cs:__OVRGROUP
	call	__OVRHOOK__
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
	or	byte ptr es:[OVH_FLAGS], OVH_CALLED ; its entries were int 3Fh, so it was on probation, and passed
	jmp	@@loaded
@@load:
	or	byte ptr es:[OVH_FLAGS], OVH_WAS_OUT
	call	makeRoom
	push	ds
	dec	ax			; the paragraph before the code names the header
	mov	ds, ax
	mov	ds:[BLOCK_HEADER], es
	pop	ds
	call	word ptr es:[OVH_LOADER]
	jb	@@fail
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
	je	@@no_credit
	xor	ax, ax
	jmp	short @@next
@@no_credit:
	call	trapEntries
	call	codeParagraphs
@@next:
	pop	cx
	pop	es
	add	ax, cx			; what would be free without it
	jmp	@@probation
@@done:
	pop	es
	ret
@@fail:
	jmp	__OverlayHalt
getOverlay	ENDP

; the code of ES's overlay goes: to EMS or extended memory, unless it still has a copy there.
discard	PROC	NEAR
	call	trapEntries
	cmp	word ptr es:[OVH_LOADER], offset __ReadOvrDisk
	jne	@@forget
	call	__CALLEXTEMSSWAP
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

; sets the entries of ES's overlay to far jumps to its code, and gives return addresses to the header
; their place in the code again.
setEntries	PROC	NEAR
	cmp	word ptr es:[OVH_ENTRY_COUNT], 0
	jne	@@has_entries
	ret
@@has_entries:
	cmp	byte ptr es:[OVH_ENTRIES], INSN_JMP_FAR
	je	@@done
	mov	cx, es:[OVH_RETURN]
	jcxz	patchEntries
	mov	ax, es:[OVH_LOADED]
	mov	dx, es
	call	fixReturns
patchEntries:
	mov	bx, es:[OVH_LOADED]
	mov	cx, es:[OVH_ENTRY_COUNT]
	mov	di, OVH_ENTRIES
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

; sets the entries of ES's overlay to int 3Fh, and changes return addresses in its code to the header.
trapEntries	PROC	NEAR
	cmp	byte ptr es:[OVH_ENTRIES], INSN_INT
	je	@@done
	mov	ax, es
	mov	dx, es:[OVH_LOADED]
	xor	cx, cx
	call	fixReturns
	mov	es:[OVH_RETURN], cx
	mov	cx, es:[OVH_ENTRY_COUNT]
	mov	di, OVH_ENTRIES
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
	cld
	dec	ax			; the paragraph before the code names the header
	mov	ds, ax
	pop	es
	mov	ds:[BLOCK_HEADER], es
	inc	ax
	pop	ds
	cmp	byte ptr es:[OVH_ENTRIES], INSN_INT
	je	@@done
	call	scanReturns
	mov	cx, es:[OVH_ENTRY_COUNT]
	mov	di, OVH_ENTRIES+3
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

; for setjmp: if AX is the segment of an overlay's code in the buffer, returns its header in AX. Else
; returns AX = 0 and the carry set.
__ISOVERLAYMOD	PROC	FAR
	push	ds
	push	es
	mov	ds, word ptr cs:__OVRGROUP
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
__ISOVERLAYMOD	ENDP

; for longjmp: the frames below SS:CX are about to go. When one of them has a return address that was
; moved to a header, the header's OVH_RETURN is that frame's; it is cleared. Then the frames that stay
; are searched for the return addresses to headers with none kept, and the first gives its offset.
found	equ	byte ptr [bp-2]
__CHECKSTACK	PROC	FAR
	push	bp
	mov	bp, sp
	sub	sp, 2
	mov	found, 0
	push	ds
	mov	ds, word ptr cs:__OVRGROUP
	push	si
	push	di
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
	mov	es:[di+OVH_RETURN], di
	jmp	@@next_going
@@gone:
	cmp	found, 1
	je	@@staying
	jmp	@@done
@@next_staying:
	shl	si, 1
	mov	bx, si
@@staying:
	mov	si, ss:[bx]
	shr	si, 1
	je	@@done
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
	cmp	word ptr es:[OVH_RETURN], 0
	jne	@@next_staying
	xchg	di, es:[OVH_RETURN]
	mov	ss:[bx+2], di
	jmp	@@next_staying
@@done:
	pop	di
	pop	si
	pop	ds
	mov	sp, bp
	pop	bp
	ret
__CHECKSTACK	ENDP

; for longjmp, with the segment to go to and an offset on the stack: if the segment is an overlay's
; header, brings the code to memory and changes it to the code's segment.
offs	equ	word ptr [bp+6]
segm	equ	word ptr [bp+8]
__CHECKOVERLAY	PROC	FAR
	push	bp
	mov	bp, sp
	push	ds
	mov	ds, word ptr cs:__OVRGROUP
	mov	es, segm
	mov	cx, __OVRTRAP__
	cmp	cx, es:[OVH_TRAP]
	jne	@@done
	cmp	word ptr es:[OVH_LOADED], 0
	je	@@load
	cmp	byte ptr es:[OVH_ENTRIES], INSN_INT
	jne	@@loaded
@@load:
	mov	segm, 0			; not a return address to look at now
	push	si
	push	di
	call	getOverlay
	pop	di
	pop	si
	mov	bx, offs
	push	es
	mov	al, es:[OVH_FLAGS]	; tell the hook, as the int 3Fh handler does
	and	al, OVH_WAS_OUT
	and	byte ptr es:[OVH_FLAGS], not OVH_WAS_OUT
	cbw
	mov	ds, word ptr cs:__OVRGROUP
	call	__OVRHOOK__
	pop	es
@@loaded:
	mov	ax, es:[OVH_LOADED]
	mov	segm, ax
@@done:
	pop	ds
	pop	bp
	ret
__CHECKOVERLAY	ENDP
_OVRTEXT_	ENDS
	END
