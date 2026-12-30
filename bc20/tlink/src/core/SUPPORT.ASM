; /* target: ovr323 */ /* place: CODE0 ovr323:7612 */ /* bcx place: CODE0 ovr323:7487 */ /* opts: /ml /m2 /dIDE */ (for BC.EXE: bc20/bc/tools/ideasm.py, for BCX.OVY: bc20/bcx/tools/ovycheck.py)
; SUPPORT.ASM: what the other modules share: the pages of the output image, the cache of object modules, the list of files,
; the hash table of names, sorting, small routines for the map, and searching files.
	include	LINKER.INC

CODE_BEGIN
ifndef	TC101
; END_FAILED: the error exit: end the console output (a last line, WRITE_OUT_OUTPUT), close the map and
; output files (CLOSE_OUTPUT), delete the output file if one is named, and end TLINK with errorlevel 2
; (TERMINATE). Used after the usage screen (so /? also exits with 2), fatal messages (severity 4),
; link errors (LINK_ERROR_FLAGS) and a bad option kind in FILE_LIST_OPTION.
END_FAILED:	mov	di, word ptr ds:[OUTPUT_POINTER]	;@087D0
	call	END_LINE	;@087D4
	call	WRITE_OUT_OUTPUT	;@087D7
endif
ifdef	IDE4
	mov	ax, 0FFFFh	;+761C
	jmp	near ptr FINISH_LINK	;+761F
else
ifndef	TC101
	call	CLOSE_OUTPUT	;@087DA
	call	TERMINATE	;@087DD
endif
endif
ifndef	TC101
	ret	;@087E0
endif
; READ_MORE_INPUT: move the CX bytes left at SI so that their whole kilobytes start at INPUT_BUFFER (the
; rest just before it), then read the file after them up to INPUT_BUFFER_SIZE bytes past INPUT_BUFFER (in a library
; not past its dictionary, LIBRARY_DICT_POS). Returns SI = the moved bytes, INPUT_BUFFER_END set;
; nothing read is "Bad object file" (CORRUPT_OBJECT), fatal.
READ_MORE_INPUT:	push	ax	;@087E1
	push	bx	;@087E2
	push	dx	;@087E3
	push	di	;@087E4
	push	es	;@087E5
	mov	bx, cx	;@087E6
	and	cx, 3FFh	;@087E8
	xor	bx, cx	;@087EC
	mov	di, INPUT_BUFFER	;@087EE
	sub	di, cx	;@087F1
	push	di	;@087F3
	or	cx, bx	;@087F4
	je	@@1	;@087F6
	push	ds	;@087F8
	pop	es	;@087F9
	shr	cx, 1	;@087FA
	rep movsw	;@087FC
	rcl	cx, 1	;@087FE
	rep movsb	;@08800
@@1:	mov	ax, word ptr ds:[FILE_READ_POS]	;@08802
	mov	dx, word ptr ds:[FILE_READ_POS+2]	;@08805
	sub	ax, bx	;@08809
	sbb	dl, dh	;@0880B
	mov	word ptr ds:[BUFFER_FILE_POS], ax	;@0880D
	mov	word ptr ds:[BUFFER_FILE_POS+2], dx	;@08810
	mov	cx, INPUT_BUFFER_SIZE	;@08814
	sub	cx, bx	;@08817
	cmp	byte ptr ds:[INPUT_IS_LIBRARY], 0	;@08819
	je	@@2	;@0881E
	mov	ax, word ptr ds:[LIBRARY_DICT_POS]	;@08820
	mov	dx, word ptr ds:[LIBRARY_DICT_POS+2]	;@08823
	sub	ax, word ptr ds:[FILE_READ_POS]	;@08827
	sbb	dx, word ptr ds:[FILE_READ_POS+2]	;@0882B
	jne	@@2	;@0882F
	cmp	ax, cx	;@08831
	ja	@@2	;@08833
	xchg	ax, cx	;@08835
@@2:	mov	ah, 3Fh	;@08836
	mov	bx, word ptr ds:[INPUT_FILE_HANDLE]	;@08838
	mov	dx, di	;@0883C
	call	DOS_CALL	;@0883E
	or	ax, ax	;@08841
	je	@@3	;@08843
	add	word ptr ds:[FILE_READ_POS], ax	;@08845
	adc	word ptr ds:[FILE_READ_POS+2], 0	;@08849
	add	ax, di	;@0884E
	mov	word ptr ds:[INPUT_BUFFER_END], ax	;@08850
	pop	si	;@08853
	pop	es	;@08854
	pop	di	;@08855
	pop	dx	;@08856
	pop	bx	;@08857
	pop	ax	;@08858
	ret	;@08859
@@3:	call	CORRUPT_OBJECT	;@0885A
; CORRUPT_OBJECT: "Bad object file", fatal.
ifdef	IDE3
; match: the second is this one's address, so it runs twice
CORRUPT_OBJECT:	les	si, dword ptr ds:[DATA_SEGMENT_PTR]
	push	word ptr es:[si]
	push	word ptr ds:[INPUT_NAME]
	STOP	M_BAD_OBJECT_FILE, 4
else
CORRUPT_OBJECT:	push	ds	;@0885D
endif
ifdef	TL3
	call	BEGIN_CONSOLE_COPY	;~073CD
	pop	ds	;~073D0
	call	PUT_INLINE	;~073D1
	db	16, 'Bad object file '	;~073D4
	call	WRITE_PATH_NAME	;~073E5
	call	CLOSE_LINE	;~073E8
	call	FATAL_INLINE	;~073EB
	db	1, 0	;~073EE
endif
ifndef	TC101
	mov	ax, INPUT_FILE_NAME	;@0885E
	push	ax	;@08861
	mov	ax, 4	;@08862
	push	ax	;@08865
	mov	ax, M_BAD_OBJECT_FILE	;@08866
	push	ax	;@08869
	call	FATAL	;@0886A
endif
; SWAP_IMAGE_PAGE: read or write (AH = 3Fh/40h) the image page BX (index * 2 into IMAGE_PAGE_SEGS) at
; its own place in the output file (OUTPUT_FILE_HANDLE, offset BX * IMAGE_PAGE_SIZE/2); the last page only
; IMAGE_LAST_PAGE_BYTES. The output file is built in these 8 KB pages, which the heap may discard.
; A page is 8 KB in TLINK.EXE, 32 KB in TLINKX and 4 KB in the IDE (IMAGE_PAGE_SIZE).
SWAP_IMAGE_PAGE:	xchg	bx, si	;@0886D
	push	bx	;@0886F
	push	cx	;@08870
	push	dx	;@08871
	push	ds	;@08872
	push	ax	;@08873
ifdef	TC101
	mov	ax, 4200h	;~073F7
endif
	mov	dx, si	;@08874
	mov	cl, IMAGE_PAGE_SHIFT-9	;@08876
	shl	dx, cl	;@08878
	xchg	dl, dh	;@0887A
	sub	cx, cx	;@0887C
	xchg	dl, cl	;@0887E
	mov	bx, word ptr ds:[OUTPUT_FILE_HANDLE]	;@08880
ifndef	TC101
	mov	ax, 4200h	;@08884
endif
ifdef	IDE
	call	SEEK_FILE	;+76C9
else
	call	DOS_CALL	;@08887
endif
	mov	bx, word ptr ds:[OUTPUT_FILE_HANDLE]	;@0888A
	mov	cx, IMAGE_PAGE_SIZE	;@0888E
	cmp	si, word ptr ds:[IMAGE_LAST_PAGE]	;@08891
	jne	@@1	;@08895
	mov	cx, word ptr ds:[IMAGE_LAST_PAGE_BYTES]	;@08897
@@1:	pop	ax	;@0889B
	xor	dx, dx	;@0889C
ifndef	IDE
	mov	ds, word ptr [si+IMAGE_PAGE_SEGS]	;@0889E
endif
	call	DOS_CALL_FULL	;@088A2
	pop	ds	;@088A5
	pop	dx	;@088A6
	pop	cx	;@088A7
	pop	bx	;@088A8
	xchg	bx, si	;@088A9
	ret	;@088AB
ifdef	IDE
; DOS_CALL_FULL: read (AH = 3Fh) or write (AH = 40h) CX bytes of page SI/2 of the image, from offset DX in it; BX = the handle. The IDE does
; it (IDE_READ, IDE_WRITE). Fewer bytes written than asked for is message M_WRITE_FAILED, fatal.
DOS_CALL_FULL:	push	cx	;+76EA
	push	bx	;+76EB
	push	ds	;+76EC
	lea	bx, [si+IMAGE_PAGE_SEGS]	;+76ED
	push	bx	;+76F1
	push	dx	;+76F2
	push	cx	;+76F3
	cmp	ah, 40h	;+76F4
	je	@@1	;+76F7
	OUTCALL	IDE_READ	;+76F9
	add	sp, 2	;+770F
	jmp	short @@2	;+7712
@@1:	OUTCALL	IDE_WRITE	;+7714
	pop	cx	;+772A
	cmp	ax, cx	;+772B
	jne	@@3	;+772D
@@2:	ret	;+772F
@@3:
ifdef	IDE3
	STOP	M_WRITE_FAILED
else
	xor	cx, cx	;+7730
	push	cx	;+7732
	mov	ax, M_WRITE_FAILED	;+7733
	push	ax	;+7736
	call	FATAL	;+7737
endif
endif
; FLUSH_OUTPUT_PAGES: (the end of PERFORM_LINK) write every page of the output image up to IMAGE_LAST_PAGE
; to the output file and free them: a page never made is written as zeros (in page 0's buffer),
; a discarded page is already in the file, a page in memory is written; page 0 is locked first
; and freed last. "Out of memory" if a page cannot be locked. Nothing when IMAGE_LAST_PAGE is
; still FFFFh.
FLUSH_OUTPUT_PAGES:	cmp	word ptr ds:[IMAGE_LAST_PAGE], -1	;@088AC
	jne	@@1	;@088B1
	ret	;@088B3
@@1:	push	ds	;@088B4
	mov	ax, IMAGE_PAGE_SEGS	;@088B5
	push	ax	;@088B8
	OUTCALL	HEAP_MODE_SET_BIT13	;@088B9
	and	ax, ax	;@088BE
	je	@@2	;@088C0
	jmp	@@7	;@088C2
@@2:	xor	bx, bx	;@088C5
@@3:	cmp	word ptr [bx+IMAGE_PAGE_SEGS], -1	;@088C7
	jne	@@4	;@088CC
	push	bx	;@088CE
	push	ds	;@088CF
	mov	ax, IMAGE_PAGE_SEGS	;@088D0
	push	ax	;@088D3
	OUTCALL	HEAP_MODE_SET_BIT13	;@088D4
	and	ax, ax	;@088D9
	pop	bx	;@088DB
	JFAR	jne, je, @@7	;@088DC
	mov	es, word ptr ds:[IMAGE_PAGE_SEGS]	;@088DE
	sub	di, di	;@088E2
	sub	ax, ax	;@088E4
	mov	cx, IMAGE_PAGE_SIZE/2	;@088E6
	cld	;@088E9
	rep stosw	;@088EA
	mov	word ptr [bx+IMAGE_PAGE_SEGS], es	;@088EC
	mov	ah, 40h	;@088F0
	call	SWAP_IMAGE_PAGE	;@088F2
	JMPN	@@6	;@088F5
@@4:	push	bx	;@088F7
	push	ds	;@088F8
	add	bx, IMAGE_PAGE_SEGS	;@088F9
	push	bx	;@088FD
	OUTCALL	HANDLE_IS_DISCARDED	;@088FE
	pop	bx	;@08903
	and	ax, ax	;@08904
	JFAR	jne, je, @@6	;@08906
	push	bx	;@08908
	push	ds	;@08909
	add	bx, IMAGE_PAGE_SEGS	;@0890A
	push	bx	;@0890E
	OUTCALL	HEAP_MODE_SET_BIT13	;@0890F
	pop	bx	;@08914
	and	ax, ax	;@08915
ifdef	IDE
	je	@@8	;+77F0
	jmp	near ptr @@7	;+77F2
@@8:	push	bx	;+77F5
	push	ds	;+77F6
	add	bx, IMAGE_PAGE_SEGS	;+77F7
	push	bx	;+77FB
	OUTCALL	LOCK_HEAP_NODE	;+77FC
	pop	bx	;+7812
else
	jne	@@7	;@08917
endif
	mov	ah, 40h	;@08919
	call	SWAP_IMAGE_PAGE	;@0891B
	and	bx, bx	;@0891E
	jne	@@5	;@08920
ifdef	IDE
	push	bx	;+781C
	push	ds	;+781D
	add	bx, IMAGE_PAGE_SEGS	;+781E
	push	bx	;+7822
	OUTCALL	UNLOCK_HEAP_NODE	;+7823
	pop	bx	;+7839
endif
	jmp	short @@6	;@08922
@@5:	push	bx	;@08924
	push	ds	;@08925
	add	bx, IMAGE_PAGE_SEGS	;@08926
	push	bx	;@0892A
	OUTCALL	FREE_HANDLE_BLOCK	;@0892B
	pop	bx	;@08930
@@6:	add	bx, 2	;@08931
	cmp	bx, word ptr ds:[IMAGE_LAST_PAGE]	;@08934
	JFAR	jbe, ja, @@3	;@08938
	push	ds	;@0893A
	mov	ax, IMAGE_PAGE_SEGS	;@0893B
	push	ax	;@0893E
	OUTCALL	FREE_HANDLE_BLOCK	;@0893F
	ret	;@08944
@@7:	jmp	FAIL_OUT_OF_MEMORY	;@08945
; HEAP_PAGE_CALLBACK frame: far heap callback: push bp / mov bp,sp; retf 8. Called from CALL_NODE_CALLBACK (heap OVREXMEM.ASM) as pascal (option, metadata far, operation); +6 option and +0Ah metadata segment not used.
IPC_REQUEST	equ	0Ch	; argument: the heap's operation: 1 discard (write the page out), 2 reload (read it back)
IPC_HANDLE	equ	8	; argument: offset of the registered handle word; minus IMAGE_PAGE_SEGS gives the image page index
; HEAP_PAGE_CALLBACK, IMAGE_PAGE_CALLBACK_PTR: the heap's call back for an image page: request
; 1 writes it to its place in the output file before it is discarded, request 2 reads it back.
HEAP_PAGE_CALLBACK:	push	bp	;@08948
	mov	bp, sp	;@08949
	push	ds	;@0894B
	push	si	;@0894C
	push	di	;@0894D
ifdef	IDE
	push	word ptr ss:IDE_BP	;+788B
	mov	word ptr ss:IDE_BP, bp	;+7890
endif
	mov	ds, word ptr TABLES_SEGMENT	;@0894E
	mov	ax, word ptr [bp+IPC_REQUEST]	;@08953
	dec	ax	;@08956
	je	@@1	;@08957
	dec	ax	;@08959
	jne	@@3	;@0895A
	mov	ah, 3Fh	;@0895C
	jmp	short @@2	;@0895E
@@1:	mov	ah, 40h	;@08960
@@2:	mov	bx, word ptr [bp+IPC_HANDLE]	;@08962
	sub	bx, IMAGE_PAGE_SEGS	;@08965
	call	SWAP_IMAGE_PAGE	;@08969
@@3:	xor	ax, ax	;@0896C
ifdef	IDE
	pop	word ptr ss:IDE_BP	;+78B5
endif
	pop	di	;@0896E
	pop	si	;@0896F
	pop	ds	;@08970
	pop	bp	;@08971
	retf	8	;@08972
; IMAGE_PAGE_CALLBACK_PTR: far pointer to HEAP_PAGE_CALLBACK, given to the heap by SET_PAGE_INFO.
ifdef	TLINKX
IMAGE_PAGE_CALLBACK_PTR	dw	HEAP_PAGE_CALLBACK, 1Fh	; offset, then the core's code selector	;=087B5
else
IMAGE_PAGE_CALLBACK_PTR	dd	HEAP_PAGE_CALLBACK	;@08975
endif
; SET_PAGE_INFO: register the image page BX with the heap (its call back and its mode bits).
SET_PAGE_INFO:	push	bx	;@08979
	push	ds	;@0897A
	add	bx, IMAGE_PAGE_SEGS	;@0897B
	push	bx	;@0897F
	push	word ptr cs:IMAGE_PAGE_CALLBACK_PTR+2	;@08980
	push	word ptr cs:IMAGE_PAGE_CALLBACK_PTR	;@08985
	OUTCALL	SET_NODE_INFO	;@0898A
	pop	bx	;@0898F
	push	bx	;@08990
	push	ds	;@08991
	add	bx, IMAGE_PAGE_SEGS	;@08992
	push	bx	;@08996
	OUTCALL	HEAP_MODE_SET_BITS56	;@08997
	pop	bx	;@0899C
	ret	;@0899D
; ADDRESS_TO_IMAGE_BYTE: a segment (DX) and offset (CX) made linear, then as LOCATE_IMAGE_BYTE
; (ES:DI = that byte of the output image), keeping AX, CX and DX.
ADDRESS_TO_IMAGE_BYTE:	push	ax	;@0899E
	push	cx	;@0899F
	push	dx	;@089A0
	xchg	ax, cx	;@089A1
	mov	cl, 4	;@089A2
	rol	dx, cl	;@089A4
	mov	cx, 0FFF0h	;@089A6
	and	cx, dx	;@089A9
	xor	dx, cx	;@089AB
	add	ax, cx	;@089AD
	adc	dl, dh	;@089AF
	jmp	short LOCATE_IMAGE_BYTE	;@089B1
; COM_DATA_BELOW_ENTRY: "Cannot generate COM file : data below initial CS:IP defined", fatal:
; image data below the start offset (COM_ENTRY_OFFSET).
ifdef	TL3
COM_DATA_BELOW_ENTRY:	mov	si, offset S_COM_LOW_DATA	;~07536
	jmp	COM_IMPOSSIBLE	;~07539
S_COM_LOW_DATA	db	32, 'data below initial CS:IP defined'	;~0753C
endif
ifndef	IDE
ifndef	TC101
COM_DATA_BELOW_ENTRY:	xor	ax, ax	;@089B3
	push	ax	;@089B5
	mov	ax, M_COM_DATA_BELOW_IP	;@089B6
	push	ax	;@089B9
	call	FATAL	;@089BA
endif
endif
; LOCATE_IMAGE_BYTE_KEEP: LOCATE_IMAGE_BYTE, keeping AX, CX and DX (it pops them before returning).
LOCATE_IMAGE_BYTE_KEEP:	push	ax	;@089BD
	push	cx	;@089BE
	push	dx	;@089BF
; LOCATE_IMAGE_BYTE: ES:DI = the byte of the output image at the linear address DX:AX less
; COM_ENTRY_OFFSET (nonzero only for a COM file; below it is COM_DATA_BELOW_ENTRY), through its
; 8 KB page: a discarded page is reloaded, a new one allocated and zeroed (IMAGE_LAST_PAGE raised),
; "Out of memory" if that fails. BX = the page's index * 2, also kept in CURRENT_IMAGE_PAGE. Pops
; DX, CX, AX: enter through LOCATE_IMAGE_BYTE_KEEP or ADDRESS_TO_IMAGE_BYTE.
ifdef	IDE
LOCATE_IMAGE_BYTE:
else
LOCATE_IMAGE_BYTE:	sub	ax, word ptr ds:[COM_ENTRY_OFFSET]	;@089C0
	sbb	dx, 0	;@089C4
	jb	COM_DATA_BELOW_ENTRY	;@089C7
endif
ifdef	TLINKX
	mov	bx, 8000h	;=08809
else
	mov	bx, -IMAGE_PAGE_SIZE	;@089C9
endif
	and	bx, ax	;@089CC
	xor	ax, bx	;@089CE
	xchg	ax, di	;@089D0
	or	bx, dx	;@089D1
ifdef	IDE
	mov	cl, 5	;+792E
else
ifdef	TLINKX
	mov	cl, 2	;=08813
else
	mov	cl, 4	;@089D3
endif
endif
	rol	bx, cl	;@089D5
	mov	ax, word ptr [bx+IMAGE_PAGE_SEGS]	;@089D7
	cmp	ah, 0FFh	;@089DB
	je	@@5	;@089DE
ifdef	TC101
	cmp	ah, 10h	;~07580
else
	cmp	ax, 1000h	;@089E0
endif
	jb	@@2	;@089E3
	mov	es, ax	;@089E5
@@1:	mov	word ptr ds:[CURRENT_IMAGE_PAGE], bx	;@089E7
	pop	dx	;@089EB
	pop	cx	;@089EC
	pop	ax	;@089ED
	ret	;@089EE
@@2:	push	di	;@089EF
	push	bx	;@089F0
	push	ds	;@089F1
	add	bx, IMAGE_PAGE_SEGS	;@089F2
	push	bx	;@089F6
	OUTCALL	HEAP_MODE_SET_BIT13	;@089F7
	pop	bx	;@089FC
	pop	di	;@089FD
	and	ax, ax	;@089FE
	jne	@@4	;@08A00
@@3:	call	SET_PAGE_INFO	;@08A02
	mov	es, word ptr [bx+IMAGE_PAGE_SEGS]	;@08A05
	jmp	@@1	;@08A09
@@4:	jmp	FAIL_OUT_OF_MEMORY	;@08A0B
@@5:	cmp	bx, word ptr ds:[IMAGE_LAST_PAGE]	;@08A0E
	jle	@@6	;@08A12
	mov	word ptr ds:[IMAGE_LAST_PAGE], bx	;@08A14
	mov	word ptr ds:[IMAGE_LAST_PAGE_BYTES], 0	;@08A18
@@6:	push	di	;@08A1E
	push	bx	;@08A1F
	push	ds	;@08A20
	add	bx, IMAGE_PAGE_SEGS	;@08A21
	push	bx	;@08A25
	mov	ax, IMAGE_PAGE_SIZE	;@08A26
	push	ax	;@08A29
	OUTCALL	POOL_INIT	;@08A2A
	and	ax, ax	;@08A2F
	jne	@@4	;@08A31
	pop	bx	;@08A33
	mov	es, word ptr [bx+IMAGE_PAGE_SEGS]	;@08A34
	mov	cx, IMAGE_PAGE_SIZE/2	;@08A38
	xor	di, di	;@08A3B
	mov	ax, di	;@08A3D
	cld	;@08A3F
	rep stosw	;@08A40
	pop	di	;@08A42
	jmp	@@3	;@08A43
ifdef	IDE
; LOCK_BUFFER, UNLOCK_BUFFER: the block whose segment word is at ES:DI must stay where it is while a page of the image is loaded.
; The segments of the tables and of the code are not blocks of the heap.
LOCK_BUFFER:	push	ax	;+79C2
	push	bx	;+79C3
	push	cx	;+79C4
	push	dx	;+79C5
	push	si	;+79C6
	push	di	;+79C7
	mov	ax, word ptr es:[di]	;+79C8
	cmp	ax, word ptr ds:[TABLES_SEGMENT_WORD]	;+79CB
	je	@@1	;+79CF
	cmp	ax, word ptr ds:[CODE_SEGMENT_WORD]	;+79D1
	je	@@1	;+79D5
	cmp	ax, 1000h	;+79D7
	jae	@@2	;+79DA
	push	es	;+79DC
	push	di	;+79DD
	OUTCALL	HEAP_MODE_SET_BIT13	;+79DE
@@2:	push	es	;+79F4
	push	di	;+79F5
	OUTCALL	LOCK_HEAP_NODE	;+79F6
@@1:	pop	di	;+7A0C
	pop	si	;+7A0D
	pop	dx	;+7A0E
	pop	cx	;+7A0F
	pop	bx	;+7A10
	pop	ax	;+7A11
	ret	;+7A12
UNLOCK_BUFFER:	push	ax	;+7A13
	push	bx	;+7A14
	push	cx	;+7A15
	push	dx	;+7A16
	push	si	;+7A17
	push	di	;+7A18
	mov	ax, word ptr es:[di]	;+7A19
	cmp	ax, word ptr ds:[TABLES_SEGMENT_WORD]	;+7A1C
	je	@@1	;+7A20
	cmp	ax, word ptr ds:[CODE_SEGMENT_WORD]	;+7A22
	je	@@1	;+7A26
	push	es	;+7A28
	push	di	;+7A29
	OUTCALL	UNLOCK_HEAP_NODE	;+7A2A
@@1:	pop	di	;+7A40
	pop	si	;+7A41
	pop	dx	;+7A42
	pop	cx	;+7A43
	pop	bx	;+7A44
	pop	ax	;+7A45
	ret	;+7A46
endif
; SET_IMAGE, IMAGE_PUT_BUFFER: copy AX bytes to the output image at the address DX:CX, from SI
; in the segment held in the word at DI:BX (SET_IMAGE) or in DS (IMAGE_PUT_BUFFER, through
; DS_SEGMENT_SLOT), through the image's 8 KB pages.
SET_IMAGE:	mov	word ptr ds:[IMAGE_SOURCE_PTR+2], di	;@08A45
	mov	word ptr ds:[IMAGE_SOURCE_PTR], bx	;@08A49
	jmp	short IMAGE_PUT_COMMON	;@08A4D
; IMAGE_PUT_BUFFER: as SET_IMAGE, from DS:SI.
IMAGE_PUT_BUFFER:	mov	word ptr ds:[IMAGE_SOURCE_PTR+2], ds	;@08A4F
	mov	word ptr ds:[IMAGE_SOURCE_PTR], OVERLAY_INT_INSTRUCTION+2	;@08A53
; IMAGE_PUT_COMMON: copy the bytes into the paged output image, page by page.
IMAGE_PUT_COMMON:	push	ax	;@08A59
	push	bx	;@08A5A
	push	cx	;@08A5B
ifdef	IDE
	les	di, ds:[IMAGE_SOURCE_PTR]	;+7A5E
endif
@@1:
ifdef	IDE
	call	LOCK_BUFFER	;+7A62
else
	call	ADDRESS_TO_IMAGE_BYTE	;@08A5C
endif
ifdef	IDE
@@8:	call	ADDRESS_TO_IMAGE_BYTE	;+7A65
	mov	word ptr ds:[CODE_SEGMENT_WORD], cs	;+7A68
endif
	push	ds	;@08A5F
	lds	bx, dword ptr ds:[IMAGE_SOURCE_PTR]	;@08A60
	mov	ds, word ptr [bx]	;@08A64
	mov	bx, cx	;@08A66
	mov	cx, IMAGE_PAGE_SIZE	;@08A68
	sub	cx, di	;@08A6B
	cmp	cx, ax	;@08A6D
	jb	@@4	;@08A6F
	mov	cx, ax	;@08A71
	shr	cx, 1	;@08A73
	rep movsw	;@08A75
	rcl	cx, 1	;@08A77
	rep movsb	;@08A79
	pop	ds	;@08A7B
	mov	cx, word ptr ds:[CURRENT_IMAGE_PAGE]	;@08A7C
	cmp	cx, word ptr ds:[IMAGE_LAST_PAGE]	;@08A80
	je	@@5	;@08A84
@@2:	cmp	cx, word ptr ds:[IMAGE_HIGH_PAGE]	;@08A86
	jge	@@6	;@08A8A
ifdef	IDE
@@9:	les	di, ds:[IMAGE_SOURCE_PTR]	;+7A99
	call	UNLOCK_BUFFER	;+7A9D
endif
@@3:	pop	cx	;@08A8C
	pop	bx	;@08A8D
	pop	ax	;@08A8E
	ret	;@08A8F
@@4:	add	bx, cx	;@08A90
	sub	ax, cx	;@08A92
	shr	cx, 1	;@08A94
	rep movsw	;@08A96
	rcl	cx, 1	;@08A98
	rep movsb	;@08A9A
	pop	ds	;@08A9C
	mov	cx, bx	;@08A9D
ifdef	IDE
	jmp	short @@8	;+7AB3
else
	jmp	@@1	;@08A9F
endif
@@5:	cmp	di, word ptr ds:[IMAGE_LAST_PAGE_BYTES]	;@08AA1
	jb	@@2	;@08AA5
	mov	word ptr ds:[IMAGE_LAST_PAGE_BYTES], di	;@08AA7
	jmp	@@2	;@08AAB
@@6:	jg	@@7	;@08AAD
	cmp	di, word ptr ds:[IMAGE_HIGH_OFFSET]	;@08AAF
ifdef	IDE
	jb	@@9	;+7AC7
else
	jb	@@3	;@08AB3
endif
	mov	word ptr ds:[IMAGE_HIGH_OFFSET], di	;@08AB5
ifdef	IDE
	jmp	short @@9	;+7ACD
else
	jmp	@@3	;@08AB9
endif
@@7:	mov	word ptr ds:[IMAGE_HIGH_PAGE], cx	;@08ABB
	mov	word ptr ds:[IMAGE_HIGH_OFFSET], di	;@08ABF
ifdef	IDE
	jmp	short @@9	;+7AD7
else
	jmp	@@3	;@08AC3
endif
; IMAGE_WRITE_FAR: CX bytes into the output image (pages of IMAGE_PAGE_SIZE) at the linear address DX:AX
; (DH 0; made a file offset by LOCATE_IMAGE_BYTE), from offset SI of the segment held in the word at
; DS:BX (a table segment variable). AX, BX, CX and DX are kept; SI is advanced.
IMAGE_WRITE_FAR:	push	ax	;@08AC5
	push	bx	;@08AC6
	push	cx	;@08AC7
	push	dx	;@08AC8
	mov	word ptr ds:[IMAGE_SOURCE_PTR+2], ds	;@08AC9
	mov	word ptr ds:[IMAGE_SOURCE_PTR], bx	;@08ACD
ifdef	IDE
	les	di, ds:[IMAGE_SOURCE_PTR]	;+7AE5
endif
@@1:
ifdef	IDE
	call	LOCK_BUFFER	;+7AE9
else
	call	LOCATE_IMAGE_BYTE_KEEP	;@08AD1
endif
ifdef	IDE
@@5:	call	LOCATE_IMAGE_BYTE_KEEP	;+7AEC
	mov	word ptr ds:[CODE_SEGMENT_WORD], cs	;+7AEF
endif
	push	ds	;@08AD4
	lds	bx, dword ptr ds:[IMAGE_SOURCE_PTR]	;@08AD5
	mov	ds, word ptr [bx]	;@08AD9
	mov	bx, IMAGE_PAGE_SIZE	;@08ADB
	sub	bx, di	;@08ADE
	cmp	cx, bx	;@08AE0
	ja	@@3	;@08AE2
	shr	cx, 1	;@08AE4
	rep movsw	;@08AE6
	rcl	cx, 1	;@08AE8
	rep movsb	;@08AEA
	pop	ds	;@08AEC
	mov	cx, word ptr ds:[CURRENT_IMAGE_PAGE]	;@08AED
	cmp	cx, word ptr ds:[IMAGE_LAST_PAGE]	;@08AF1
	je	@@4	;@08AF5
ifdef	IDE
@@6:	les	di, ds:[IMAGE_SOURCE_PTR]	;+7B16
	call	UNLOCK_BUFFER	;+7B1A
endif
@@2:	pop	dx	;@08AF7
	pop	cx	;@08AF8
	pop	bx	;@08AF9
	pop	ax	;@08AFA
	ret	;@08AFB
@@3:	push	cx	;@08AFC
	mov	cx, bx	;@08AFD
	shr	cx, 1	;@08AFF
	rep movsw	;@08B01
	rcl	cx, 1	;@08B03
	rep movsb	;@08B05
	pop	cx	;@08B07
	pop	ds	;@08B08
	add	ax, bx	;@08B09
	adc	dl, dh	;@08B0B
	sub	cx, bx	;@08B0D
ifdef	IDE
	jmp	short @@5	;+7B35
else
	jmp	@@1	;@08B0F
endif
@@4:	cmp	di, word ptr ds:[IMAGE_LAST_PAGE_BYTES]	;@08B11
ifdef	IDE
	jb	@@6	;+7B3B
else
	jb	@@2	;@08B15
endif
	mov	word ptr ds:[IMAGE_LAST_PAGE_BYTES], di	;@08B17
ifdef	IDE
	jmp	short @@6	;+7B41
else
	jmp	@@2	;@08B1B
endif
; STORE_IMAGE: CX bytes from DS:SI into the output image (pages of IMAGE_PAGE_SIZE).
STORE_IMAGE:	push	bx	;@08B1D
	push	cx	;@08B1E
@@1:	call	LOCATE_IMAGE_BYTE_KEEP	;@08B1F
	mov	bx, IMAGE_PAGE_SIZE	;@08B22
	sub	bx, di	;@08B25
	cmp	cx, bx	;@08B27
	ja	@@3	;@08B29
	add	ax, cx	;@08B2B
	adc	dl, dh	;@08B2D
	shr	cx, 1	;@08B2F
	rep movsw	;@08B31
	rcl	cx, 1	;@08B33
	rep movsb	;@08B35
	mov	cx, word ptr ds:[CURRENT_IMAGE_PAGE]	;@08B37
	cmp	cx, word ptr ds:[IMAGE_LAST_PAGE]	;@08B3B
	je	@@4	;@08B3F
@@2:	pop	cx	;@08B41
	pop	bx	;@08B42
ifndef	TC101
	push	cs	;@08B43
	pop	es	;@08B44
endif
	ret	;@08B45
@@3:	push	cx	;@08B46
	mov	cx, bx	;@08B47
	add	ax, cx	;@08B49
	adc	dl, dh	;@08B4B
	shr	cx, 1	;@08B4D
	rep movsw	;@08B4F
	rcl	cx, 1	;@08B51
	rep movsb	;@08B53
	pop	cx	;@08B55
	sub	cx, bx	;@08B56
	jmp	@@1	;@08B58
@@4:	cmp	di, word ptr ds:[IMAGE_LAST_PAGE_BYTES]	;@08B5A
	jb	@@2	;@08B5E
	mov	word ptr ds:[IMAGE_LAST_PAGE_BYTES], di	;@08B60
	jmp	@@2	;@08B64
; HASH_BUFFERED_NAME: hash the counted name in HASH_NAME_BUFFER (ES = the tables); AX = its entry, or FFFFh when empty.
HASH_BUFFERED_NAME:	push	di	;@08B66
	push	si	;@08B67
	push	bx	;@08B68
	push	cx	;@08B69
	push	dx	;@08B6A
	mov	word ptr es:[HASH_NAME_SEGMENT], es	;@08B6B
	mov	si, HASH_NAME_BUFFER	;@08B70
	mov	ax, 0FFFFh	;@08B73
	cmp	byte ptr es:[si], 0	;@08B76
	je	@@1	;@08B7A
	mov	ds, word ptr TABLES_SEGMENT	;@08B7C
	mov	ah, 80h	;@08B81
	call	LOOKUP_COUNTED_NAME	;@08B83
	mov	ax, bx	;@08B86
	mov	es, word ptr TABLES_SEGMENT	;@08B88
	lds	bx, dword ptr es:[DATA_SEGMENT_PTR]	;@08B8D
	mov	ds, word ptr [bx]	;@08B92
@@1:	pop	dx	;@08B94
	pop	cx	;@08B95
	pop	bx	;@08B96
	pop	si	;@08B97
	pop	di	;@08B98
	ret	;@08B99
; COPY_NAME_TO_BUFFER: copy the zero-ended name at SI to HASH_NAME_BUFFER as a counted name (64 bytes at
; most).
COPY_NAME_TO_BUFFER:	push	di	;@08B9A
	push	bx	;@08B9B
	mov	di, HASH_NAME_BUFFER+1	;@08B9C
ifdef	TC101
	xor	ah, ah	;~0773D
endif
	mov	cx, 40h	;@08B9F
@@1:	lodsb	;@08BA2
ifdef	TC101
	cmp	al, 2Ch	;~07743
	je	@@3	;~07745
endif
	or	al, al	;@08BA3
	je	@@3	;@08BA5
ifdef	TC101
	or	cx, cx	;~0774B
	je	@@2	;~0774D
else
	jcxz	@@2	;@08BA7
endif
	dec	cx	;@08BA9
	stosb	;@08BAA
@@2:	jmp	@@1	;@08BAB
@@3:	sub	cx, 40h	;@08BAD
	neg	cx	;@08BB0
	mov	byte ptr es:[HASH_NAME_BUFFER], cl	;@08BB2
ifdef	TC101
	xor	ax, ax	;~0775D
endif
	pop	bx	;@08BB7
	pop	di	;@08BB8
	ret	;@08BB9
; STOP_OVERLAYS: turn the overlay option off: OVERLAY_OPTION_ON = 0 and the table of noted
; overlay class names emptied (NAME_WORD_TABLE_END = 0). PERFORM_LINK calls it before each PROCESS_FILE_LIST;
; the /o- marker in a file list calls it too (FILE_LIST_OPTION kind 2).
ifdef	TC101
STOP_OVERLAYS:	push	ax	;~07762
	push	cx	;~07763
else
STOP_OVERLAYS:	push	ds	;@08BBA
	mov	ds, word ptr TABLES_SEGMENT	;@08BBB
	mov	word ptr ds:[OVERLAY_OPTION_ON], 0	;@08BC0
	mov	word ptr ds:[NAME_WORD_TABLE_END], 0	;@08BC6
	pop	ds	;@08BCC
	ret	;@08BCD
; ADD_UNIQUE_WORD: append AX to the word table NAME_WORD_TABLE_SEG (ALLOC_FROM_POOL, which
; moves NAME_WORD_TABLE_END; FAIL_POOL_FULL when full) unless it is found there. The search runs
; for CX words, CX being whatever the caller left (the name length from NOTE_NAME), not up to
; NAME_WORD_TABLE_END, so it may miss a duplicate or read past the end.
ADD_UNIQUE_WORD:	push	ds	;@08BCE
	mov	ds, word ptr TABLES_SEGMENT	;@08BCF
	xor	di, di	;@08BD4
	LOADTAB	es, <NAME_WORD_TABLE_SEG>	;@08BD6
	cmp	di, word ptr ds:[NAME_WORD_TABLE_END]	;@08BDA
	jae	@@2	;@08BDE
@@1:	scasw	;@08BE0
	je	@@4	;@08BE1
	loop	@@1	;@08BE3
@@2:	mov	di, 2	;@08BE5
endif
	push	di	;@08BE8
ifdef	TC101
	mov	es, word ptr TABLES_SEGMENT	;~07765
	mov	word ptr es:[OVERLAY_OPTION_ON], 0	;~0776A
	mov	di, NAME_WORDS	;~07771
	xor	ax, ax	;~07774
	dec	ax	;~07776
	mov	cx, 80h	;~07777
	shr	cx, 1	;~0777A
	rep stosw	;~0777C
	pop	di	;~0777E
	pop	cx	;~0777F
	pop	ax	;~07780
else
	mov	di, NAME_WORD_TABLE_END-2	;@08BE9
	call	ALLOC_FROM_POOL	;@08BEC
	jae	@@3	;@08BEF
	call	FAIL_POOL_FULL	;@08BF1
@@3:	mov	word ptr es:[di], ax	;@08BF4
@@4:	pop	ds	;@08BF7
endif
	ret	;@08BF8
; NOTE_NAME: the zero-ended name at SI+2: copied, hashed and kept in the word table NAME_WORD_TABLE_SEG
; (FFFEh for an empty name).
NOTE_NAME:	push	si	;@08BF9
	inc	si	;@08BFA
	inc	si	;@08BFB
ifdef	TC101
	mov	es, word ptr TABLES_SEGMENT	;~07785
	mov	di, NAME_WORDS	;~0778A
	xor	ax, ax	;~0778D
	dec	ax	;~0778F
	mov	cx, 80h	;~07790
	shr	cx, 1	;~07793
	repne scasw	;~07795
	jb	@@5	;~07797
	jne	@@5	;~07799
	dec	di	;~0779B
	dec	di	;~0779C
	cmp	byte ptr [si], 0	;~0779D
	jne	@@2	;~077A0
	mov	word ptr es:[di], 0FFFEh	;~077A2
	jmp	short @@4	;~077A7
@@2:	cmp	di, NAME_WORDS_END	;~077A9
	jb	@@3	;~077AD
	jmp	short @@4	;~077AF
else
	mov	ax, 0FFFEh	;@08BFC
	cmp	byte ptr [si], 0	;@08BFF
	je	@@1	;@08C02
endif
@@3:	call	COPY_NAME_TO_BUFFER	;@08C04
ifdef	TC101
	push	ax	;~077B4
endif
	call	HASH_BUFFERED_NAME	;@08C07
ifdef	TC101
	mov	word ptr es:[di], ax	;~077B8
	inc	di	;~077BB
	inc	di	;~077BC
	pop	ax	;~077BD
	or	ax, ax	;~077BE
	jne	@@2	;~077C0
else
@@1:	call	ADD_UNIQUE_WORD	;@08C0A
endif
@@4:	pop	si	;@08C0D
	ret	;@08C0E
ifdef	TC101
@@5:	call	FATAL_INLINE	;~077C4
	db	35, 'Number of overlay classes exceeded.'	;~077C7
endif
; FILE_LIST_OPTION: if the file list entry at SI is an option marker (FFh, a kind byte, then
; text), act on it and return carry set with SI = the next entry; else return carry clear.
; Kind 1 (/o): for NE output only warn once "Overlays ignored"; else set OVERLAY_OPTION_ON and
; OVERLAYS_PRESENT and note the class name that follows (NOTE_NAME). Kind 2 (/o-): STOP_OVERLAYS.
; Kind 3 (/v+): KEEP_DEBUG_RECORDS = 1 (not for COM output). Kind 4 (/v-): KEEP_DEBUG_RECORDS = 0.
; Any other kind: END_FAILED. Only caller PROCESS_FILE_LIST.
FILE_LIST_OPTION:	push	bx	;@08C0F
	push	ds	;@08C10
	push	es	;@08C11
	mov	es, word ptr TABLES_SEGMENT	;@08C12
	lds	bx, dword ptr es:[DATA_SEGMENT_PTR]	;@08C17
	mov	ds, word ptr [bx]	;@08C1C
	cmp	byte ptr [si], 0FFh	;@08C1E
ifdef	TC101
	jne	@@11	;~077FD
else
	je	@@1	;@08C21
	jmp	@@11	;@08C23
endif
@@1:	mov	al, byte ptr [si+1]	;@08C26
	cmp	al, 1	;@08C29
ifdef	TC101
	je	@@4	;~07804
else
	je	@@2	;@08C2B
endif
	cmp	al, 2	;@08C2D
	je	@@6	;@08C2F
	cmp	al, 3	;@08C31
	je	@@7	;@08C33
	cmp	al, 4	;@08C35
	je	@@8	;@08C37
ifndef	TC101
	call	END_FAILED	;@08C39
@@2:	cmp	byte ptr es:[NEW_EXE_OUTPUT], 1	;@08C3C
	jne	@@4	;@08C42
	cmp	byte ptr es:[OVERLAYS_IGNORED_WARNED], 1	;@08C44
	je	@@3	;@08C4A
	mov	byte ptr es:[OVERLAYS_IGNORED_WARNED], 1	;@08C4C
	push	si	;@08C52
	xor	ax, ax	;@08C53
	push	ax	;@08C55
	mov	ax, M_OVERLAYS_IGNORED	;@08C56
	push	ax	;@08C59
	call	WARNING	;@08C5A
	mov	es, word ptr TABLES_SEGMENT	;@08C5D
	lds	bx, dword ptr es:[DATA_SEGMENT_PTR]	;@08C62
	mov	ds, word ptr [bx]	;@08C67
	pop	si	;@08C69
@@3:	jmp	short @@10	;@08C6A
endif
@@4:	xor	ah, ah	;@08C6C
	mov	word ptr es:[OVERLAY_OPTION_ON], ax	;@08C6E
	mov	byte ptr es:[OVERLAYS_PRESENT], 1	;@08C72
ifndef	TC101
	cmp	word ptr es:[NAME_WORD_TABLE_SEG], -1	;@08C78
	jne	@@5	;@08C7E
	push	es	;@08C80
	pop	ds	;@08C81
	push	si	;@08C82
	mov	di, NAME_WORD_TABLE_END-2	;@08C83
	call	SET_UP_POOL	;@08C86
	pop	si	;@08C89
	mov	es, word ptr TABLES_SEGMENT	;@08C8A
	lds	bx, dword ptr es:[DATA_SEGMENT_PTR]	;@08C8F
	mov	ds, word ptr [bx]	;@08C94
endif
@@5:	call	NOTE_NAME	;@08C96
	jmp	short @@10	;@08C99
@@6:	call	STOP_OVERLAYS	;@08C9B
	jmp	short @@10	;@08C9E
@@7:
ifdef	IDE
	mov	al, 1	;+7CCC
else
	mov	al, 0	;@08CA0
endif
ifndef	IDE
	cmp	byte ptr es:[OUTPUT_FILE_KIND], 1	;@08CA2
	je	@@10	;@08CA8
	mov	al, 1	;@08CAA
endif
	jmp	short @@9	;@08CAC
@@8:	xor	ax, ax	;@08CAE
@@9:	mov	byte ptr es:[KEEP_DEBUG_RECORDS], al	;@08CB0
@@10:	dec	si	;@08CB4
	dec	si	;@08CB5
	mov	si, word ptr [si]	;@08CB6
	stc	;@08CB8
	jmp	short @@12	;@08CB9
@@11:	clc	;@08CBB
@@12:	pop	es	;@08CBC
	pop	ds	;@08CBD
	pop	bx	;@08CBE
	ret	;@08CBF
; FIND_DEBUG_ENTRY: walk the list at SI for an entry marked FFh, kind 3; finding one sets
; DEBUG_INFO_WANTED.
FIND_DEBUG_ENTRY:	push	bx	;@08CC0
	push	es	;@08CC1
	les	bx, dword ptr ds:[DATA_SEGMENT_PTR]	;@08CC2
	mov	es, word ptr es:[bx]	;@08CC6
@@1:	and	si, si	;@08CC9
	je	@@3	;@08CCB
	cmp	byte ptr es:[si+2], 0FFh	;@08CCD
	jne	@@2	;@08CD2
	mov	al, byte ptr es:[si+3]	;@08CD4
	cmp	al, 3	;@08CD8
	jne	@@2	;@08CDA
	mov	byte ptr ds:[DEBUG_INFO_WANTED], 1	;@08CDC
@@2:	mov	si, word ptr es:[si]	;@08CE1
	jmp	@@1	;@08CE4
@@3:	pop	es	;@08CE6
	pop	bx	;@08CE7
	ret	;@08CE8
; TEST_DEBUG_ENTRIES: FIND_DEBUG_ENTRY in OBJ_FILE_LIST and LIBRARY_LIST.
TEST_DEBUG_ENTRIES:	push	si	;@08CE9
	mov	si, word ptr ds:[OBJ_FILE_LIST]	;@08CEA
	call	FIND_DEBUG_ENTRY	;@08CEE
	jb	@@1	;@08CF1
	mov	si, word ptr ds:[LIBRARY_LIST]	;@08CF3
	call	FIND_DEBUG_ENTRY	;@08CF7
	jae	@@2	;@08CFA
@@1:	mov	byte ptr ds:[DEBUG_INFO_WANTED], 1	;@08CFC
@@2:	pop	si	;@08D01
	ret	;@08D02
; PROCESS_FILE_LIST frame: push bp / mov bp,sp / sub sp,80h; no arguments.
PF_PATH_BUFFER	equ	-80h	; 80h-byte buffer: the file found along the LIB search paths (SCAN_PATHS), copied to INPUT_FILE_NAME
; PROCESS_FILE_LIST: run the current pass ([PASS_RECORD_TABLE]: PASS1_RECORDS or PASS2_RECORDS) over the
; files of the list at SI: each object module, and each needed module of a library.  PERFORM_LINK
; calls it for the object files, then for the libraries, in each pass.
ifdef	TC101
PROCESS_FILE_LIST:
else
PROCESS_FILE_LIST:	push	bp	;@08D03
	mov	bp, sp	;@08D04
	sub	sp, 80h	;@08D06
endif
@@1:	and	si, si	;@08D0A
ifdef	IDE3
	je	@@24
else
	jne	@@2	;@08D0C
ifdef	TC101
	jmp	@@24	;~0788F
else
	jmp	@@23	;@08D0E
endif
endif
@@2:	add	si, 2	;@08D11
	call	FILE_LIST_OPTION	;@08D14
ifdef	TC101
	jb	PROCESS_FILE_LIST	;~07898
	mov	word ptr ds:[FILE_CACHING_ENABLED+2], si	;~0789A
else
	jb	@@1	;@08D17
endif
	push	si	;@08D19
ifndef	TC101
	push	ds	;@08D1A
	mov	bx, INPUT_FILE_NAME	;@08D1B
	push	bx	;@08D1E
	les	bx, dword ptr ds:[DATA_SEGMENT_PTR]	;@08D1F
	push	word ptr es:[bx]	;@08D23
	push	si	;@08D26
	OUTCALL	STRING_COPY	;@08D27
	cmp	word ptr ds:[LIB_SEARCH_PATHS], 0	;@08D2C
endif
ifdef	IDE4
	je	@@25	;+7D64
else
ifndef	TC101
	je	@@4	;@08D31
endif
endif
ifndef	TC101
	cmp	byte ptr ds:[LINK_PHASE], 1	;@08D33
	je	@@3	;@08D38
	cmp	byte ptr ds:[LINK_PHASE], 4	;@08D3A
	je	@@3	;@08D3F
	mov	ax, word ptr ds:[INPUT_FILE_NAME]	;@08D41
	cmp	ax, 3043h	;@08D44
	je	@@3	;@08D47
	cmp	ax, 3063h	;@08D49
endif
ifdef	IDE4
	jne	@@25	;+7D7F
else
ifndef	TC101
	jne	@@4	;@08D4C
endif
endif
ifndef	TC101
@@3:	push	ds	;@08D4E
	pop	es	;@08D4F
	mov	di, INPUT_FILE_NAME	;@08D50
	push	es	;@08D53
	push	di	;@08D54
	OUTCALL	STRING_LENGTH	;@08D55
	mov	cx, ax	;@08D5A
	mov	al, 5Ch	;@08D5C
	repne scasb	;@08D5E
endif
ifdef	IDE4
	je	@@25	;+7DA4
else
ifndef	TC101
	je	@@4	;@08D60
endif
endif
ifndef	TC101
	push	ds	;@08D62
	mov	ax, INPUT_FILE_NAME	;@08D63
	push	ax	;@08D66
	call	LOCATE_FILE	;@08D67
endif
ifdef	IDE4
	jae	@@25	;+7DAE
else
ifndef	TC101
	jae	@@4	;@08D6A
endif
endif
ifndef	TC101
	les	bx, dword ptr ds:[DATA_SEGMENT_PTR]	;@08D6C
	push	word ptr es:[bx]	;@08D70
	mov	ax, word ptr ds:[LIB_SEARCH_PATHS]	;@08D73
	push	ax	;@08D76
	mov	di, INPUT_FILE_NAME	;@08D77
	push	ds	;@08D7A
	push	di	;@08D7B
	lea	ax, [bp+PF_PATH_BUFFER]	;@08D7C
	push	ss	;@08D7F
	push	ax	;@08D80
	mov	ax, 80h	;@08D81
	push	ax	;@08D84
	call	SCAN_PATHS	;@08D85
endif
ifdef	IDE4
	jb	@@25	;+7DCC
else
ifndef	TC101
	jb	@@4	;@08D88
endif
endif
ifndef	TC101
	mov	di, INPUT_FILE_NAME	;@08D8A
	push	ds	;@08D8D
	pop	es	;@08D8E
	push	ss	;@08D8F
	pop	ds	;@08D90
	lea	si, [bp+PF_PATH_BUFFER]	;@08D91
	mov	cx, 80h	;@08D94
	rep movsb	;@08D97
	mov	ds, word ptr TABLES_SEGMENT	;@08D99
endif
ifdef	IDE
@@25:	call	UPDATE_STATUS	;+7DE2
endif
@@4:	xor	dx, dx	;@08D9E
	mov	word ptr ds:[BUFFER_FILE_POS], dx	;@08DA0
	mov	word ptr ds:[BUFFER_FILE_POS+2], dx	;@08DA4
	mov	word ptr ds:[FILE_READ_POS], dx	;@08DA8
	mov	word ptr ds:[FILE_READ_POS+2], dx	;@08DAC
	mov	byte ptr ds:[INPUT_IS_LIBRARY], dl	;@08DB0
	cmp	byte ptr ds:[PASS_TWO_FLAG], 1	;@08DB4
ifdef	IDE
	je	@@13	;+7E00
else
ifdef	TLINKX
	je	@@13	;=08BF9
	push	ds	;=08BFB
else
	jne	@@5	;@08DB9
	jmp	@@13	;@08DBB
endif
endif
ifndef	TLINKX
@@5:	push	ds	;@08DBE
endif
ifndef	IDE
	cmp	byte ptr ds:[LINK_PHASE], 1	;@08DBF
	jne	@@6	;@08DC4
ifdef	TC101
	mov	dx, word ptr ds:[FILE_CACHING_ENABLED+2]	;~078C7
	lds	si, dword ptr ds:[DATA_SEGMENT_PTR]	;~078CB
	mov	ds, word ptr [si]	;~078CF
endif
endif
ifndef	TC101
	mov	dx, INPUT_FILE_NAME	;@08DC6
endif
ifdef	IDE
ifdef	IDE3
	mov	dx, word ptr ds:[INPUT_NAME]
	les	bx, ds:[DATA_SEGMENT_PTR]
else
	push	ds	;+7E06
	pop	es	;+7E07
	mov	bx, TABLES_SEGMENT_WORD	;+7E08
endif
	xor	ax, ax	;+7E0B
else
	call	FILE_SIZE	;@08DC9
ifdef	TC101
	pop	ds	;~078D4
	push	ds	;~078D5
endif
	mov	word ptr ds:[LIBRARY_FILE_SIZE], ax	;@08DCC
	mov	word ptr ds:[LIBRARY_FILE_SIZE+2], dx	;@08DCF
@@6:	mov	ax, 3D00h	;@08DD3
ifdef	TC101
	mov	dx, word ptr ds:[FILE_CACHING_ENABLED+2]	;~078E0
	lds	si, dword ptr ds:[DATA_SEGMENT_PTR]	;~078E4
	mov	ds, word ptr [si]	;~078E8
else
	mov	dx, INPUT_FILE_NAME	;@08DD6
endif
endif
	call	OPEN_INPUT	;@08DD9
	pop	ds	;@08DDC
	cmp	word ptr ds:[FILE_CACHING_ENABLED], 0	;@08DDD
	je	@@7	;@08DE2
	mov	si, word ptr ds:[CURRENT_LIBRARY_ENTRY]	;@08DE4
	mov	word ptr [si], ax	;@08DE8
	mov	word ptr [si+FL_PAGE_SIZE], 0	;@08DEA
@@7:	mov	word ptr ds:[INPUT_FILE_HANDLE], ax	;@08DEF
	xchg	ax, bx	;@08DF2
	mov	ah, 3Fh	;@08DF3
	mov	dx, INPUT_BUFFER	;@08DF5
	mov	cx, INPUT_BUFFER_SIZE	;@08DF8
ifndef	IDE
	cmp	byte ptr ds:[NO_EXT_DICTIONARY], 0	;@08DFB
	jne	@@8	;@08E00
	cmp	byte ptr ds:[LINK_PHASE], 1	;@08E02
	jne	@@8	;@08E07
	mov	cx, 200h	;@08E09
endif
@@8:	call	DOS_CALL	;@08E0C
	or	ax, ax	;@08E0F
ifdef	IDE
	je	@@11	;+7E34
else
	je	@@12	;@08E11
endif
	add	word ptr ds:[FILE_READ_POS], ax	;@08E13
	adc	word ptr ds:[FILE_READ_POS+2], 0	;@08E17
	add	dx, ax	;@08E1C
	mov	word ptr ds:[INPUT_BUFFER_END], dx	;@08E1E
ifndef	IDE
ifdef	TLINKX
	jmp	short @@19	;=08C5F
else
	cmp	byte ptr ds:[LINK_PHASE], 1	;@08E22
	jne	@@9	;@08E27
endif
endif
ifndef	TLINKX
	JMPS	@@19	;@08E29
endif
ifndef	IDE
ifndef	TLINKX
@@9:	cmp	ax, INPUT_BUFFER_SIZE	;@08E2C
	jb	@@10	;@08E2F
	jmp	@@19	;@08E31
@@10:	cmp	byte ptr ds:[MODULE_CACHE_ENABLED], 0	;@08E34
	jne	@@11	;@08E39
	jmp	@@19	;@08E3B
endif
endif
ifndef	TLINKX
@@11:
endif
ifdef	IDE
	call	CORRUPT_OBJECT	;+7E47
else
ifndef	TLINKX
ifdef	TC101
@@11:	call	KEEP_FILE_IN_HEAP	;~0794F
else
	call	@@24	;@08E3E
endif
endif
endif
ifdef	IDE4
@@12:
else
ifndef	TLINKX
ifndef	IDE3
	jmp	@@19	;@08E41
endif
endif
ifndef	IDE3
@@12:	call	CORRUPT_OBJECT	;@08E44
endif
ifdef	TC101
@@24:	ret	;~07958
endif
endif
@@13:	mov	si, word ptr ds:[CURRENT_LIBRARY_ENTRY]	;@08E47
ifndef	IDE
	mov	al, byte ptr [si+FL_FLAGS]	;@08E4B
	mov	byte ptr ds:[FILE_NO_DEBUG], al	;@08E4E
endif
	mov	ax, word ptr [si+FL_PAGE_SIZE]	;@08E51
	mov	word ptr ds:[LIBRARY_PAGE_SIZE], ax	;@08E54
	or	al, ah	;@08E57
	mov	byte ptr ds:[INPUT_IS_LIBRARY], al	;@08E59
	mov	ax, word ptr [si+FL_DICT_POS]	;@08E5C
	mov	word ptr ds:[LIBRARY_DICT_POS], ax	;@08E5F
	mov	ax, word ptr [si+FL_DICT_POS+2]	;@08E62
	mov	word ptr ds:[LIBRARY_DICT_POS+2], ax	;@08E65
ifndef	IDE
ifdef	TLINKX
	mov	ax, word ptr [si]	;=08C85
else
	cmp	byte ptr [si+FL_CACHED], 1	;@08E68
	jne	@@15	;@08E6C
	cmp	word ptr [si+FL_CACHE_HANDLE], 1000h	;@08E6E
	jae	@@14	;@08E73
	push	si	;@08E75
	lea	bx, [si+FL_CACHE_HANDLE]	;@08E76
	push	ds	;@08E79
	push	bx	;@08E7A
	call	far ptr HEAP_MODE_SET_BIT13	;@08E7B
	pop	si	;@08E80
	and	ax, ax	;@08E81
	je	@@14	;@08E83
	mov	byte ptr [si+FL_CACHED], 0	;@08E85
	jmp	short @@15	;@08E89
@@14:	mov	bx, ds	;@08E8B
	mov	di, INPUT_BUFFER	;@08E8D
	sub	ax, ax	;@08E90
	mov	cx, word ptr [si+FL_CACHE_SIZE]	;@08E92
	mov	ds, word ptr [si+FL_CACHE_HANDLE]	;@08E95
	mov	es, bx	;@08E98
	xchg	ax, si	;@08E9A
	cld	;@08E9B
	shr	cx, 1	;@08E9C
	rep movsw	;@08E9E
	rcl	cx, 1	;@08EA0
	rep movsb	;@08EA2
	xchg	ax, si	;@08EA4
	mov	ds, bx	;@08EA5
	mov	word ptr ds:[INPUT_BUFFER_END], di	;@08EA7
	mov	byte ptr [si+FL_CACHED], 0	;@08EAB
	push	ds	;@08EAF
	lea	ax, [si+FL_CACHE_HANDLE]	;@08EB0
	push	ax	;@08EB3
	call	far ptr FREE_HANDLE_BLOCK	;@08EB4
	jmp	short @@19	;@08EB9
endif
endif
ifndef	TLINKX
@@15:	mov	ax, word ptr [si]	;@08EBB
endif
	and	ax, ax	;@08EBD
	je	@@16	;@08EBF
	mov	word ptr ds:[INPUT_FILE_HANDLE], ax	;@08EC1
	mov	bx, ax	;@08EC4
	xor	cx, cx	;@08EC6
	mov	dx, cx	;@08EC8
	mov	ax, 4200h	;@08ECA
ifdef	IDE
	call	SEEK_FILE	;+7E77
else
	call	DOS_CALL	;@08ECD
endif
	jmp	short @@17	;@08ED0
@@16:	push	ds	;@08ED2
ifdef	TC101
	mov	dx, word ptr ds:[FILE_CACHING_ENABLED+2]	;~079E5
ifdef	IDE
	les	bx, ds:[DATA_SEGMENT_PTR]
	xor	ax, ax
else
	lds	bx, dword ptr ds:[DATA_SEGMENT_PTR]	;~079E9
	mov	ds, word ptr [bx]	;~079ED
endif
else
	mov	dx, INPUT_FILE_NAME	;@08ED3
endif
ifdef	IDE4
	push	ds	;+7E80
	pop	es	;+7E81
	mov	bx, TABLES_SEGMENT_WORD	;+7E82
	xor	ax, ax	;+7E85
endif
ifndef	IDE
	mov	ax, 3D00h	;@08ED6
endif
	call	OPEN_INPUT	;@08ED9
	pop	ds	;@08EDC
	mov	word ptr ds:[INPUT_FILE_HANDLE], ax	;@08EDD
@@17:	mov	bx, word ptr ds:[INPUT_FILE_HANDLE]	;@08EE0
	mov	ah, 3Fh	;@08EE4
	mov	dx, INPUT_BUFFER	;@08EE6
	mov	cx, INPUT_BUFFER_SIZE	;@08EE9
	call	DOS_CALL	;@08EEC
	or	ax, ax	;@08EEF
ifdef	IDE
	je	@@11	;+7E9F
else
ifdef	TLINKX
	je	@@12	;=08CBB
	add	word ptr ds:[FILE_READ_POS], ax	;=08CBD
else
	jne	@@18	;@08EF1
	jmp	@@12	;@08EF3
endif
endif
ifndef	TLINKX
@@18:	add	word ptr ds:[FILE_READ_POS], ax	;@08EF6
endif
	adc	word ptr ds:[FILE_READ_POS+2], 0	;@08EFA
	add	dx, ax	;@08EFF
	mov	word ptr ds:[INPUT_BUFFER_END], dx	;@08F01
ifndef	TC101
@@19:	push	bp	;@08F05
	call	READ_MODULE	;@08F06
else
@@19:	call	READ_MODULE	;~07A1E
endif
ifndef	TC101
	pop	bp	;@08F09
endif
	mov	bx, word ptr ds:[INPUT_FILE_HANDLE]	;@08F0A
	mov	si, word ptr ds:[CURRENT_LIBRARY_ENTRY]	;@08F0E
	cmp	byte ptr ds:[PASS_TWO_FLAG], 1	;@08F12
ifdef	IDE
	je	@@26	;+7EC2
else
ifdef	TLINKX
	je	@@21	;=08CDE
else
	je	@@20	;@08F17
endif
endif
	cmp	word ptr ds:[FILE_CACHING_ENABLED], 0	;@08F19
ifdef	IDE
	je	@@26	;+7EC9
else
	je	@@21	;@08F1E
endif
ifndef	IDE
ifndef	TLINKX
	cmp	byte ptr [si+FL_CACHED], 0	;@08F20
	je	@@22	;@08F24
endif
endif
ifdef	IDE
	jmp	short @@22	;+7ECB
else
ifndef	TLINKX
	jmp	short @@21	;@08F26
endif
endif
ifndef	TLINKX
@@20:
endif
ifdef	IDE
@@26:	mov	word ptr [si], 0	;+7ECD
	push	bx	;+7ED1
	OUTCALL	IDE_CLOSE	;+7ED2
else
ifndef	TLINKX
	cmp	byte ptr [si+FL_CACHED], 0	;@08F28
	je	@@21	;@08F2C
	push	bx	;@08F2E
	push	ds	;@08F2F
	add	si, 0Ch	;@08F30
	push	si	;@08F33
	call	far ptr FREE_HANDLE_BLOCK	;@08F34
	pop	bx	;@08F39
endif
	jmp	short @@22	;@08F3A
@@21:	mov	word ptr [si], 0	;@08F3C
	call	CLOSE_FILE	;@08F40
endif
ifdef	IDE
@@21:
endif
@@22:	mov	word ptr ds:[INPUT_FILE_HANDLE], 0FFFFh	;@08F43
	add	word ptr ds:[CURRENT_LIBRARY_ENTRY], FILE_ENTRY_SIZE	;@08F49
	les	si, dword ptr ds:[DATA_SEGMENT_PTR]	;@08F4E
	mov	es, word ptr es:[si]	;@08F52
	pop	si	;@08F55
	mov	si, word ptr es:[si-2]	;@08F56
ifdef	TC101
	jmp	PROCESS_FILE_LIST	;~07A71
else
	jmp	@@1	;@08F5A
@@23:	mov	sp, bp	;@08F5D
	pop	bp	;@08F5F
	ret	;@08F60
endif
; HEAP_CALLBACK_PTR, HEAP_CALLBACK: the far routine the heap calls back (retf 8): for request 1,
; it clears MODULE_CACHE_ENABLED and the file's FL_CACHED; it returns 1.
ifdef	IDE
; TOUCH_HEAP_BLOCK: SI = the address of a word that is a segment, or below 1000h a handle of the heap. HEAP_MODE_SET_BIT13 brings the
; block into memory, and the word becomes its segment. LOADSEG and LOADTAB call this before each use.
TOUCH_HEAP_BLOCK:	cmp	word ptr [si], 1000h	;+7F06
	jb	@@1	;+7F0A
	ret	;+7F0C
@@1:	push	ax	;+7F0D
	push	bx	;+7F0E
	push	cx	;+7F0F
	push	dx	;+7F10
	push	si	;+7F11
	push	di	;+7F12
	push	es	;+7F13
	push	ds	;+7F14
	push	bp	;+7F15
	mov	ds, TABLES_SEGMENT	;+7F16
	push	ds	;+7F1B
	push	si	;+7F1C
	OUTCALL	HEAP_MODE_SET_BIT13	;+7F1D
	or	ax, ax	;+7F33
	je	@@2	;+7F35
	nop	;+7F37
@@2:	pop	bp	;+7F38
	pop	ds	;+7F39
	pop	es	;+7F3A
	pop	di	;+7F3B
	pop	si	;+7F3C
	pop	dx	;+7F3D
	pop	cx	;+7F3E
	pop	bx	;+7F3F
	pop	ax	;+7F40
	ret	;+7F41
else
ifndef	TLINKX
HEAP_CALLBACK_PTR	dd	HEAP_CALLBACK	;@08F61
ifdef	TC101
KEEP_FILE_IN_HEAP:
endif
@@24:	push	si	;@08F65
	push	di	;@08F66
	push	ax	;@08F67
	call	far ptr HEAP_SPACE_BELOW_LIMIT	;@08F68
	pop	bx	;@08F6D
	shr	dx, 1	;@08F6E
	rcr	ax, 1	;@08F70
	shr	dx, 1	;@08F72
	rcr	ax, 1	;@08F74
	sub	ax, bx	;@08F76
	sbb	dl, dh	;@08F78
	jl	@@25	;@08F7A
	mov	si, word ptr ds:[CURRENT_LIBRARY_ENTRY]	;@08F7C
	mov	word ptr [si+FL_CACHE_SIZE], bx	;@08F80
	push	ds	;@08F83
	add	si, 0Ch	;@08F84
	push	si	;@08F87
	push	bx	;@08F88
	call	far ptr POOL_INIT	;@08F89
	and	ax, ax	;@08F8E
	jne	@@25	;@08F90
	mov	si, word ptr ds:[CURRENT_LIBRARY_ENTRY]	;@08F92
	mov	byte ptr [si+FL_CACHED], 1	;@08F96
	mov	es, word ptr [si+FL_CACHE_HANDLE]	;@08F9A
	sub	di, di	;@08F9D
	mov	cx, word ptr [si+FL_CACHE_SIZE]	;@08F9F
	mov	ax, INPUT_BUFFER	;@08FA2
	cld	;@08FA5
	xchg	ax, si	;@08FA6
	shr	cx, 1	;@08FA7
	rep movsw	;@08FA9
	rcl	cx, 1	;@08FAB
	rep movsb	;@08FAD
	xchg	ax, si	;@08FAF
	push	ds	;@08FB0
	lea	ax, [si+FL_CACHE_HANDLE]	;@08FB1
	push	ax	;@08FB4
	push	word ptr cs:HEAP_CALLBACK_PTR+2	;@08FB5
	push	word ptr cs:HEAP_CALLBACK_PTR	;@08FBA
	call	far ptr SET_NODE_INFO	;@08FBF
	push	ds	;@08FC4
	mov	si, word ptr ds:[CURRENT_LIBRARY_ENTRY]	;@08FC5
	lea	ax, [si+FL_CACHE_HANDLE]	;@08FC9
	push	ax	;@08FCC
	call	far ptr HEAP_MODE_SET_BITS56	;@08FCD
	pop	di	;@08FD2
	pop	si	;@08FD3
	ret	;@08FD4
@@25:	mov	byte ptr ds:[MODULE_CACHE_ENABLED], 0	;@08FD5
	pop	di	;@08FDA
	pop	si	;@08FDB
	ret	;@08FDC
; HEAP_CALLBACK frame: far heap callback: push bp / mov bp,sp; retf 8 (same arguments as HEAP_PAGE_CALLBACK).
HC_REQUEST	equ	0Ch	; argument: the heap's operation; 1 = block discarded
HC_HANDLE	equ	8	; argument: offset of the handle word, the FL_CACHE_HANDLE field of a file table entry (FILE_ENTRY); minus the field's offset gives the entry, whose FL_CACHED is cleared
; HEAP_CALLBACK: (far, called by the heap with four word arguments) a cached module's block is being discarded (reason 1): stop caching modules and clear the module's cached flag.
HEAP_CALLBACK:	push	bp	;@08FDD
	mov	bp, sp	;@08FDE
	push	ds	;@08FE0
	mov	ds, word ptr cs:DATA_SEGMENT	;@08FE1
	cmp	word ptr [bp+HC_REQUEST], 1	;@08FE6
	jne	@@1	;@08FEA
	mov	byte ptr ds:[MODULE_CACHE_ENABLED], 0	;@08FEC
	mov	bx, word ptr [bp+HC_HANDLE]	;@08FF1
	sub	bx, 0Ch	;@08FF4
	mov	byte ptr [bx+FL_CACHED], 0	;@08FF7
@@1:	mov	ax, 1	;@08FFB
	pop	ds	;@08FFE
	pop	bp	;@08FFF
	retf	8	;@09000
endif
endif
; GO_TO_NEXT_LINKED_MODULE: (pass 2, in a library; entered by jmp) find the next module entry of
; this library that is linked (MD_LINK_ORDER 2 or more) and go on reading at it (jmp NEXT_RECORD):
; from the record buffer if its page (MD_LIBRARY_PAGE) is there, else seek to it and refill.
; When there is none (the next entry's page is not higher, or the module pools end) it sets
; CURRENT_MODULE and returns, which ends this library.
GO_TO_NEXT_LINKED_MODULE:	mov	dx, word ptr es:[di+MD_LIBRARY_PAGE]	;@09003
ifdef	TC101
	mov	bp, word ptr ds:[CURRENT_MODULE_NUMBER]	;~07B1A
	sub	bp, 18h	;~07B1E
else
	push	si	;@09007
	mov	si, MODULE_POOLS	;@09008
	push	si	;@0900B
	mov	si, word ptr [si+PL_FREE]	;@0900C
	sub	si, 18h	;@0900F
endif
@@1:	mov	bl, byte ptr es:[di+MD_DEBUG_KIND]	;@09012
	mov	bh, 0	;@09016
	add	di, word ptr cs:MODULE_ENTRY_SIZES[bx]	;@09018
ifdef	TC101
	cmp	di, bp	;~07B2C
	jae	@@6	;~07B2E
else
	cmp	di, si	;@0901D
	jae	@@4	;@0901F
endif
@@2:	cmp	dx, word ptr es:[di+MD_LIBRARY_PAGE]	;@09021
ifdef	TC101
	jae	@@6	;~07B34
else
	jae	@@5	;@09025
endif
	cmp	word ptr es:[di+MD_LINK_ORDER], 2	;@09027
	jb	@@1	;@0902C
ifndef	TC101
	add	sp, 2	;@0902E
	pop	si	;@09031
endif
	mov	word ptr ds:[CURRENT_MODULE], di	;@09032
	mov	ax, word ptr es:[di+MD_LIBRARY_PAGE]	;@09036
	mul	word ptr ds:[LIBRARY_PAGE_SIZE]	;@0903A
	cmp	dx, word ptr ds:[FILE_READ_POS+2]	;@0903E
	ja	@@7	;@09042
	jb	@@3	;@09044
	cmp	ax, word ptr ds:[FILE_READ_POS]	;@09046
	jae	@@7	;@0904A
@@3:	mov	si, INPUT_BUFFER	;@0904C
	sub	ax, word ptr ds:[BUFFER_FILE_POS]	;@0904F
	add	si, ax	;@09053
	jmp	NEXT_RECORD	;@09055
ifndef	TC101
@@4:	pop	si	;@09058
	cmp	si, MODULE_POOL2_FREE-2	;@09059
	ja	@@6	;@0905D
	and	di, 3	;@0905F
	add	si, 8	;@09062
	push	si	;@09065
	push	di	;@09066
	and	di, 3	;@09067
	shl	di, 1	;@0906A
	shl	di, 1	;@0906C
	shl	di, 1	;@0906E
	LOADSEG	es, <di+MODULE_POOL_SEGMENTS>	;@09070
	pop	di	;@09074
	jmp	@@2	;@09075
@@5:	add	sp, 2	;@09077
endif
@@6:	mov	word ptr ds:[CURRENT_MODULE], di	;@0907A
ifndef	TC101
	pop	si	;@0907E
endif
	ret	;@0907F
@@7:	mov	cx, ax	;@09080
	and	ax, 0FC00h	;@09082
	xor	cx, ax	;@09085
	push	cx	;@09087
	mov	cx, dx	;@09088
	xchg	ax, dx	;@0908A
	mov	bx, word ptr ds:[INPUT_FILE_HANDLE]	;@0908B
	mov	ax, 4200h	;@0908F
ifdef	IDE
	call	SEEK_FILE	;+7FD8
else
	call	DOS_CALL	;@09092
endif
	mov	word ptr ds:[BUFFER_FILE_POS], ax	;@09095
	mov	word ptr ds:[BUFFER_FILE_POS+2], dx	;@09098
	mov	word ptr ds:[FILE_READ_POS], ax	;@0909C
	mov	word ptr ds:[FILE_READ_POS+2], dx	;@0909F
	mov	cx, INPUT_BUFFER_SIZE	;@090A3
	cmp	byte ptr ds:[INPUT_IS_LIBRARY], 0	;@090A6
	je	@@8	;@090AB
	sub	ax, word ptr ds:[LIBRARY_DICT_POS]	;@090AD
	sbb	dx, word ptr ds:[LIBRARY_DICT_POS+2]	;@090B1
	not	dx	;@090B5
	neg	ax	;@090B7
	sbb	dx, -1	;@090B9
	jne	@@8	;@090BC
	cmp	ax, cx	;@090BE
	ja	@@8	;@090C0
	xchg	ax, cx	;@090C2
@@8:	mov	ah, 3Fh	;@090C3
	mov	bx, word ptr ds:[INPUT_FILE_HANDLE]	;@090C5
	mov	dx, INPUT_BUFFER	;@090C9
	call	DOS_CALL	;@090CC
	add	word ptr ds:[FILE_READ_POS], ax	;@090CF
	adc	word ptr ds:[FILE_READ_POS+2], 0	;@090D3
	add	ax, INPUT_BUFFER	;@090D8
	mov	word ptr ds:[INPUT_BUFFER_END], ax	;@090DB
	pop	si	;@090DE
	add	si, INPUT_BUFFER	;@090DF
	jmp	NEXT_RECORD	;@090E3
ifdef	TC101
; BEGIN_ERROR: start a message on the console, too: 'Error: '; the exit code becomes 1.
BEGIN_ERROR:	call	BEGIN_CONSOLE_COPY	;~07BCE
	mov	byte ptr ds:[EXIT_CODE], 1	;~07BD1
	call	PUT_INLINE	;~07BD6
	db	7, 'Error: '	;~07BD9
	ret	;~07BE1
; BEGIN_WARNING: the same for 'Warning: '.
BEGIN_WARNING:	call	BEGIN_CONSOLE_COPY	;~07BE2
	call	PUT_INLINE	;~07BE5
	db	9, 'Warning: '	;~07BE8
	ret	;~07BF2
endif
; WRITE_NAME_OF_MODULE: the current module's name ([MODULE_NAME]).
WRITE_NAME_OF_MODULE:	mov	si, word ptr ds:[MODULE_NAME]	;@090E6
	call	WRITE_ENTRYS_NAME	;@090EA
	ret	;@090ED
; PUT_OTHER_MODULE_NAME: WRITE_ENTRYS_NAME of the name (MD_NAME) of module entry SI (nothing calls
; this).
ifdef	TC101
PUT_OTHER_MODULE_NAME:	LOADTAB	es, MODULE_POOL_SEGMENTS	;~07BFB
else
PUT_OTHER_MODULE_NAME:	push	si	;@090EE
	and	si, 3	;@090EF
	shl	si, 1	;@090F2
	shl	si, 1	;@090F4
	shl	si, 1	;@090F6
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>	;@090F8
	pop	si	;@090FC
endif
	mov	si, word ptr es:[si]	;@090FD
	call	WRITE_ENTRYS_NAME	;@09100
	ret	;@09103
; CLOSE_LINE: end a message line and stop copying to the console.
CLOSE_LINE:	call END_LINE	;@09104
	call	END_CONSOLE	;@09107
	ret	;@0910A
; GET_NAME_DS: LOOKUP_COUNTED_NAME of a name in DS.
GET_NAME_DS:	mov	word ptr ds:[HASH_NAME_SEGMENT], ds	;@0910B
; LOOKUP_COUNTED_NAME frame: no frame: push bp only to save it; BP is the name entry being compared, returned in BX.
HN_CHAIN_LINK	equ	-2	; of the name entry at BP: the next entry in the same hash bucket, FFFFh at the end
; LOOKUP_COUNTED_NAME: copy the counted name at [HASH_NAME_SEGMENT]:SI to HASH_NAME_BUFFER (upper-cased unless
; [CASE_SENSITIVE]; AH's bits ORed into the length byte, and compared with it) and look it up
; in the hash table DEF_HASH_TABLE. A missing name gets a new name entry (NM_SYMBOL FFFFh) at the end
; of its bucket chain, unless HASH_LOOKUP_MODE is 2, when carry is returned. ES:BX = the name
; entry, carry clear; SI is left after the source name.
LOOKUP_COUNTED_NAME:	push	bp	;@0910F
	push	dx	;@09110
	push	di	;@09111
	mov	dl, byte ptr ds:[CASE_SENSITIVE]	;@09112
	push	ds	;@09116
	pop	es	;@09117
	mov	di, HASH_NAME_BUFFER	;@09118
	mov	ds, word ptr ds:[HASH_NAME_SEGMENT]	;@0911B
	cld	;@0911F
	lodsb	;@09120
	and	al, 3Fh	;@09121
	mov	bx, ax	;@09123
	or	ah, al	;@09125
	mov	byte ptr es:[di], ah	;@09127
	inc	di	;@0912A
	mov	ah, 0	;@0912B
	mov	cx, ax	;@0912D
	jcxz	@@5	;@0912F
	push	cx	;@09131
	or	dl, dl	;@09132
	jne	@@3	;@09134
@@1:	lodsb	;@09136
	cmp	al, 61h	;@09137
	jb	@@2	;@09139
	cmp	al, 7Ah	;@0913B
	ja	@@2	;@0913D
	sub	al, 20h	;@0913F
@@2:	stosb	;@09141
	xor	bl, al	;@09142
	rol	bx, 1	;@09144
	loop	@@1	;@09146
	jmp	short @@4	;@09148
@@3:	lodsb	;@0914A
	stosb	;@0914B
	xor	bl, al	;@0914C
	rol	bx, 1	;@0914E
	dec	cx	;@09150
	je	@@4	;@09151
	lodsb	;@09153
	stosb	;@09154
	xor	bl, al	;@09155
	rol	bx, 1	;@09157
	loop	@@3	;@09159
@@4:	pop	ax	;@0915B
@@5:	push	si	;@0915C
	inc	ax	;@0915D
	push	es	;@0915E
	pop	ds	;@0915F
	xor	bl, bh	;@09160
	mov	si, HASH_NAME_BUFFER	;@09162
	and	bx, NAME_HASH_BYTES-2	;@09165
	mov	word ptr ds:[HASH_BUCKET], bx	;@09169
	add	bx, DEF_HASH_TABLE	;@0916D
	mov	dx, ds	;@09171
	mov	di, word ptr [bx]	;@09173
	cmp	di, -1	;@09175
	je	@@10	;@09178
	mov	dx, si	;@0917A
@@6:	mov	bp, di	;@0917C
	mov	cx, ax	;@0917E
	push	di	;@09180
	and	di, 3	;@09181
	shl	di, 1	;@09184
	shl	di, 1	;@09186
	shl	di, 1	;@09188
	LOADSEG	es, <di+NAME_POOL_SEGMENTS>	;@0918A
	pop	di	;@0918E
	inc	di	;@0918F
	inc	di	;@09190
	repe cmpsb	;@09191
	jne	@@9	;@09193
@@7:	mov	bx, bp	;@09195
	pop	si	;@09197
	pop	di	;@09198
	pop	dx	;@09199
	pop	bp	;@0919A
	clc	;@0919B
	ret	;@0919C
@@8:	pop	si	;@0919D
	pop	di	;@0919E
	pop	dx	;@0919F
	pop	bp	;@091A0
	stc	;@091A1
	ret	;@091A2
@@9:	mov	si, dx	;@091A3
	lea	bx, [bp+HN_CHAIN_LINK]	;@091A5
	mov	di, word ptr es:[bx]	;@091A8
	cmp	di, -1	;@091AB
	jne	@@6	;@091AE
	xor	dx, dx	;@091B0
@@10:	cmp	byte ptr ds:[HASH_LOOKUP_MODE], 2	;@091B2
	je	@@8	;@091B7
	mov	cx, ax	;@091B9
	add	ax, 7	;@091BB
	and	al, 0FCh	;@091BE
	cmp	byte ptr ds:[DEBUG_INFO_WANTED], 0	;@091C0
	je	@@11	;@091C5
	add	ax, 4	;@091C7
@@11:	push	bx	;@091CA
	mov	bx, word ptr ds:[NAME_LIST_CURRENT_POOL]	;@091CB
	TOUCHSEG	<bx+4>
	les	di, dword ptr [bx+PL_FREE]	;@091CF
	add	di, ax	;@091D2
	cmp	di, word ptr [bx]	;@091D4
	ja	@@15	;@091D6
	xchg	word ptr [bx+PL_FREE], di	;@091D8
	RELOADSEG	es, <bx+4>	;+812F
	pop	bx	;@091DB
@@12:	xor	ax, ax	;@091DC
	cmp	byte ptr ds:[DEBUG_INFO_WANTED], 0	;@091DE
	je	@@13	;@091E3
	stosw	;@091E5
	stosw	;@091E6
@@13:	dec	ax	;@091E7
	stosw	;@091E8
	push	di	;@091E9
	stosw	;@091EA
	shr	cx, 1	;@091EB
	rep movsw	;@091ED
	rcl	cx, 1	;@091EF
	rep movsb	;@091F1
	pop	di	;@091F3
	push	ds	;@091F4
	and	dx, dx	;@091F5
	jne	@@14	;@091F7
	inc	bx	;@091F9
	inc	bx	;@091FA
	push	bx	;@091FB
	and	bx, 3	;@091FC
	shl	bx, 1	;@091FF
	shl	bx, 1	;@09201
	shl	bx, 1	;@09203
	LOADSEG	ds, <bx+NAME_POOL_SEGMENTS>	;@09205
	pop	bx	;@09209
	dec	bx	;@0920A
	dec	bx	;@0920B
@@14:	mov	word ptr [bx], di	;@0920C
	mov	bp, di	;@0920E
	pop	ds	;@09210
ifdef	IDE
	push	bp	;+8176
	and	bp, 3	;+8177
	shl	bp, 1	;+817A
	shl	bp, 1	;+817C
	shl	bp, 1	;+817E
	LOADSEG	es, <bp+NAME_POOL_SEGMENTS>	;+8180
	pop	bp	;+818B
endif
ifdef	TLINKX
	jmp	@@7	;=08F1C
else
	JMPN	@@7	;@09211
endif
@@15:	call	POOL_ALLOC_CHAIN	;@09213
	pop	bx	;@09216
	jae	@@12	;@09217
; GOTO_TABLES_FULL: FAIL_POOL_FULL, for a jump from further away.
ifdef	IDE3
GOTO_TABLES_FULL:	STOP	M_TABLE_LIMIT
else
GOTO_TABLES_FULL:	call	FAIL_POOL_FULL	;@09219
endif
; LOOK_UP_SYMBOL: BX = the symbol of a name (LOOKUP_COUNTED_NAME, which adds the name if new). Carry set when the
; name has no symbol, or the symbol is not SYF_REFERENCED and its segment was dropped (SD_ACBP
; FFh). ES is the symbol pool only when the symbol is SYF_REFERENCED, else SEGDEF_TABLE_SEG.
LOOK_UP_SYMBOL:	call	LOOKUP_COUNTED_NAME	;@0921C
	cmp	word ptr es:[bx], -1	;@0921F
	jne	@@2	;@09223
@@1:	stc	;@09225
	ret	;@09226
@@2:	mov	bx, word ptr es:[bx]	;@09227
	push	bx	;@0922A
	and	bx, 3	;@0922B
	shl	bx, 1	;@0922E
	shl	bx, 1	;@09230
	shl	bx, 1	;@09232
	LOADSEG	es, <bx+SYMBOL_POOL_SEGS>	;@09234
	pop	bx	;@09238
	test	byte ptr es:[bx+SY_FLAGS], SYF_REFERENCED	;@09239
	jne	@@3	;@0923E
	push	bx	;@09240
	mov	bx, word ptr es:[bx]	;@09241
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@09244
	cmp	byte ptr es:[bx+SD_ACBP], 0FFh	;@09248
	pop	bx	;@0924D
	je	@@1	;@0924E
@@3:	clc	;@09250
	ret	;@09251
; SORT: heap sort of the word entries at ES:0, CX bytes long (2 bytes an entry); BP is the
; compare routine, called with SI and DI, carry when SI goes before DI. Used for the
; debug lists, segment and export lists and the map's publics.
SORT:	cmp	cx, 2	;@09252
	ja	@@1	;@09255
	ret	;@09257
@@1:	mov	dx, cx	;@09258
	shr	dx, 1	;@0925A
	and	dx, -2	;@0925C
@@2:	mov	ax, dx	;@0925F
	mov	bx, ax	;@09261
@@3:	shl	bx, 1	;@09263
	cmp	bx, cx	;@09265
	ja	@@5	;@09267
	mov	si, word ptr es:[bx-2]	;@09269
	je	@@4	;@0926D
	mov	di, word ptr es:[bx]	;@0926F
	call	bp	;@09272
	jae	@@4	;@09274
	add	bx, 2	;@09276
	mov	si, di	;@09279
@@4:	mov	di, si	;@0927B
	mov	si, ax	;@0927D
	mov	si, word ptr es:[si-2]	;@0927F
	call	bp	;@09283
	jae	@@5	;@09285
	mov	word ptr es:[bx-2], si	;@09287
	mov	si, ax	;@0928B
	mov	word ptr es:[si-2], di	;@0928D
	mov	ax, bx	;@09291
	jmp	@@3	;@09293
@@5:	sub	dx, 2	;@09295
	jne	@@2	;@09298
	mov	dx, cx	;@0929A
	sub	dx, 2	;@0929C
@@6:	sub	bx, bx	;@0929F
	mov	ax, word ptr es:[bx]	;@092A1
	mov	di, dx	;@092A4
	push	word ptr es:[di]	;@092A6
	mov	word ptr es:[di], ax	;@092A9
	sub	dx, 2	;@092AC
@@7:	mov	ax, bx	;@092AF
	inc	bx	;@092B1
	shl	bx, 1	;@092B2
	cmp	bx, dx	;@092B4
	ja	@@9	;@092B6
	mov	si, word ptr es:[bx]	;@092B8
	je	@@8	;@092BB
	mov	di, word ptr es:[bx+2]	;@092BD
	call	bp	;@092C1
	jae	@@8	;@092C3
	mov	si, di	;@092C5
	add	bx, 2	;@092C7
@@8:	mov	di, ax	;@092CA
	mov	word ptr es:[di], si	;@092CC
	jmp	@@7	;@092CF
@@9:	pop	di	;@092D1
@@10:	or	ax, ax	;@092D2
	je	@@11	;@092D4
	mov	bx, ax	;@092D6
	shr	bx, 1	;@092D8
	dec	bx	;@092DA
	and	bx, -2	;@092DB
	mov	si, word ptr es:[bx]	;@092DE
	call	bp	;@092E1
	jae	@@11	;@092E3
	xchg	ax, bx	;@092E5
	mov	word ptr es:[bx], si	;@092E6
	jmp	@@10	;@092E9
@@11:	mov	bx, ax	;@092EB
	mov	word ptr es:[bx], di	;@092ED
	or	dx, dx	;@092F0
	jne	@@6	;@092F2
	ret	;@092F4
ifdef	IDE
; UPDATE_STATUS: tell the IDE's status window the file (name at SI in the text of LINKTEXT) and the pass, 1 or 2.
UPDATE_STATUS:	push	ax	;+827E
	push	bx	;+827F
	push	cx	;+8280
	push	dx	;+8281
	push	es	;+8282
	push	ds	;+8283
	push	bp	;+8284
	mov	al, byte ptr ds:[PASS_TWO_FLAG]	;+8285
	lds	bx, ds:[DATA_SEGMENT_PTR]	;+8288
	mov	ds, word ptr [bx]	;+828C
	push	ds	;+828E
	push	si	;+828F
	inc	al	;+8290
	cbw	;+8292
	push	ax	;+8293
	push	ss	;+8294
	pop	ds	;+8295
	OUTCALL	SHOWLINKMODULE	;+8296
	pop	bp	;+82AC
	pop	ds	;+82AD
	pop	es	;+82AE
	pop	dx	;+82AF
	pop	cx	;+82B0
	pop	bx	;+82B1
	pop	ax	;+82B2
	ret	;+82B3
endif
; PRINT_DECIMAL_PADDED: AX in decimal, right-aligned in CX+1 columns (CX spaces less one per extra
; digit, at least one space; CX must be at least the digit count; recursive, a digit per call).
PRINT_DECIMAL_PADDED:	cmp	ax, 0Ah	;@092F5
	jb	@@1	;@092F8
	push	dx	;@092FA
	push	bx	;@092FB
	mov	bx, 0Ah	;@092FC
	sub	dx, dx	;@092FF
	div	bx	;@09301
	pop	bx	;@09303
	dec	cx	;@09304
	call	PRINT_DECIMAL_PADDED	;@09305
	mov	ax, dx	;@09308
	pop	dx	;@0930A
	jmp	short @@3	;@0930B
@@1:	push	ax	;@0930D
	mov	al, 20h	;@0930E
@@2:	mov	al, 20h	;@09310
	call	EMIT_CHAR	;@09312
	loop	@@2	;@09315
	pop	ax	;@09317
@@3:	add	al, 30h	;@09318
	call	EMIT_CHAR	;@0931A
	ret	;@0931D
; PRINT_LINEAR_ADDRESS: frame BX plus the 20-bit offset DL:AX as one five-digit hex address,
; then "H ".
PRINT_LINEAR_ADDRESS:	mov	dh, 0Fh	;@0931E
	and	dl, dh	;@09320
	and	dh, al	;@09322
	xor	al, dh	;@09324
	or	al, dl	;@09326
	mov	cl, 4	;@09328
	ror	ax, cl	;@0932A
	add	ax, bx	;@0932C
	call	WRITE_HEXWORD	;@0932E
	mov	al, dh	;@09331
	call	PUT_HEX_DIGIT	;@09333
	call	PUT_INLINE	;@09336
	db	2, 48h, 20h	;@09339
	ret	;@0933C
; PUT_NAME_PADDED: a name (WRITE_ENTRYS_NAME), then spaces up to CX columns, and always one more.
PUT_NAME_PADDED:	push	cx	;@0933D
	call	WRITE_ENTRYS_NAME	;@0933E
	mov	al, 20h	;@09341
	sub	cx, word ptr ds:[LAST_NAME_LENGTH]	;@09343
	jbe	@@2	;@09347
@@1:	call EMIT_CHAR	;@09349
	loop	@@1	;@0934C
@@2:	call EMIT_CHAR	;@0934E
	pop	cx	;@09351
	ret	;@09352
; DELETE_OUTPUT: (Ctrl-Break, from CTRL_BREAK_HANDLER while the output is being written) delete
; the output file named in OUTPUT_NAME_LIST, when its name is known
; (OUTPUT_NAME_KNOWN) and DATA_SEGMENT_PTR is set (not FFFFh).
DELETE_OUTPUT:	push	ds	;@09353
ifndef	IDE
	mov	ds, word ptr cs:DATA_SEGMENT	;@09354
	cmp	byte ptr ds:[OUTPUT_NAME_KNOWN], 0	;@09359
	pop	ds	;@0935E
	je	@@2	;@0935F
	push	ds	;@09361
endif
	mov	dx, word ptr ds:[DATA_SEGMENT_PTR]	;@09362
	cmp	dx, -1	;@09366
	je	@@1	;@09369
	mov	dx, word ptr ds:[OUTPUT_NAME_LIST]	;@0936B
	lds	bx, dword ptr ds:[DATA_SEGMENT_PTR]	;@0936F
	mov	ds, word ptr [bx]	;@09373
	add	dx, 2	;@09375
	mov	ah, 41h	;@09378
	int	21h	;@0937A
@@1:	pop	ds	;@0937C
@@2:	ret	;@0937D
; IS_COM_OUTPUT: zero flag set when the output file's extension is .com.
ifndef	IDE
IS_COM_OUTPUT:	mov	di, word ptr ds:[OUTPUT_NAME_LIST]	;@0937E
	les	bx, dword ptr ds:[DATA_SEGMENT_PTR]	;@09382
	mov	es, word ptr es:[bx]	;@09386
	add	di, 2	;@09389
	xor	al, al	;@0938C
	mov	cx, 64h	;@0938E
	repne scasb	;@09391
	cmp	word ptr es:[di-4], 6F63h	;@09393
	jne	@@1	;@09399
	cmp	byte ptr es:[di-2], 6Dh	;@0939B
@@1:	ret	;@093A0
endif
; FIND_EXTERNAL_LINK_ENTRY: for the external of index BX (from 4001h), the entry of [CURRENT_MODULE_NUMBER] in its
; symbol's list of COMMUNAL_RECs (SY_COMMUNAL_LIST); carry when there is none.
FIND_EXTERNAL_LINK_ENTRY:	push	ax	;@093A1
	sub	bx, 4001h	;@093A2
	shl	bx, 1	;@093A6
	add	bx, word ptr ds:[MODULE_EXTERN_BASE]	;@093A8
	LOADTAB	es, <EXTERN_TABLE_SEG>	;@093AC
	mov	bx, word ptr es:[bx]	;@093B0
	push	bx	;@093B3
	and	bx, 3	;@093B4
	shl	bx, 1	;@093B7
	shl	bx, 1	;@093B9
	shl	bx, 1	;@093BB
	LOADSEG	es, <bx+SYMBOL_POOL_SEGS>	;@093BD
	pop	bx	;@093C1
	push	bx	;@093C2
	mov	bx, word ptr es:[bx+SY_COMMUNAL_LIST]	;@093C3
	LOADTAB	es, <COMMUNAL_LIST_SEG>	;@093C7
	mov	ax, word ptr ds:[CURRENT_MODULE_NUMBER]	;@093CB
	jmp	short @@2	;@093CE
@@1:	cmp	ax, word ptr es:[bx+CM_MODULE]	;@093D0
	je	@@3	;@093D4
	mov	bx, word ptr es:[bx]	;@093D6
@@2:	cmp	bx, -1	;@093D9
	jne	@@1	;@093DC
	stc	;@093DE
	pop	bx	;@093DF
	jmp	short @@4	;@093E0
@@3:	clc	;@093E2
	add	sp, 2	;@093E3
@@4:	pop	ax	;@093E6
	ret	;@093E7
; GET_FRAME: AX = the frame value of frame entry SI (GROUP_TABLE_SEG): its number
; (GE_NUMBER) for NE output; else its paragraph, or for an overlay frame (kind 3/4) the
; paragraph of the frame of its first segment's stub segment.
GET_FRAME:	push	si	;@093E8
	LOADTAB	es, <GROUP_TABLE_SEG>	;@093E9
	mov	ax, word ptr es:[si+GE_NUMBER]	;@093ED
ifndef	TC101
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@093F1
	jne	@@2	;@093F6
endif
	cmp	byte ptr es:[si+GE_KIND], 3	;@093F8
	jl	@@1	;@093FD
	mov	si, word ptr es:[si+GE_FIRST_SEGMENT]	;@093FF
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@09403
	mov	si, word ptr es:[si+SG_STUB_SEGMENT]	;@09407
	mov	si, word ptr es:[si+SG_FRAME]	;@0940B
	LOADTAB	es, <GROUP_TABLE_SEG>	;@0940E
@@1:	mov	ax, word ptr es:[si+GE_PARAGRAPH]	;@09412
@@2:	pop	si	;@09416
	ret	;@09417
; SYMBOL_IS_USED: carry when the symbol DI is defined in a linked module, or (Windows) is an
; import that was used.
SYMBOL_IS_USED:	push	di	;@09418
ifdef	TC101
	test	byte ptr es:[di+SY_FLAGS], 2	;~07F14
else
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@09419
	je	@@1	;@0941E
	test	byte ptr es:[di+SY_FLAGS], SYF_IMPORTED	;@09420
	jne	@@5	;@09425
endif
@@1:	mov	di, word ptr es:[di+SY_MODULE]	;@09427
	cmp	di, -1	;@0942B
	je	@@3	;@0942E
ifdef	TC101
	LOADTAB	es, MODULE_POOL_SEGMENTS	;~07F22
else
	push	di	;@09430
	and	di, 3	;@09431
	shl	di, 1	;@09434
	shl	di, 1	;@09436
	shl	di, 1	;@09438
	LOADSEG	es, <di+MODULE_POOL_SEGMENTS>	;@0943A
	pop	di	;@0943E
endif
	cmp	word ptr es:[di+MD_LINK_ORDER], 2	;@0943F
	jb	@@3	;@09444
@@2:	stc	;@09446
	jmp	short @@4	;@09447
@@3:	clc	;@09449
@@4:	pop	di	;@0944A
	lahf	;@0944B
	push	di	;@0944C
	and	di, 3	;@0944D
	shl	di, 1	;@09450
	shl	di, 1	;@09452
	shl	di, 1	;@09454
	LOADSEG	es, <di+SYMBOL_POOL_SEGS>	;@09456
	pop	di	;@0945A
	sahf	;@0945B
	ret	;@0945C
ifndef	TC101
@@5:	mov	di, word ptr es:[di+SY_IMPORT]	;@0945D
	LOADTAB	es, <IMPORT_TABLE_SEG>	;@09461
	cmp	word ptr es:[di+IMP_REFERENCED], 0	;@09465
	jne	@@2	;@0946A
	jmp	@@3	;@0946C
endif
; CLOSE_CACHED_FILES: (OPEN_INPUT, too many open files) stop keeping input files open
; (FILE_CACHING_ENABLED = 0) and close the first one in the file table that is open; carry when
; there is none.
CLOSE_CACHED_FILES:	mov	word ptr ds:[FILE_CACHING_ENABLED], 0	;@0946E
	mov	cx, word ptr ds:[FILE_COUNT]	;@09474
	jcxz	@@2	;@09478
	mov	si, word ptr ds:[FILE_TABLE]	;@0947A
@@1:	mov	bx, word ptr [si]	;@0947E
	and	bx, bx	;@09480
	jne	@@3	;@09482
	add	si, FILE_ENTRY_SIZE	;@09484
	loop	@@1	;@09487
@@2:	stc	;@09489
	ret	;@0948A
@@3:	mov	word ptr [si], 0	;@0948B
	push	dx	;@0948F
ifdef	IDE
	push	bx	;+8457
	OUTCALL	IDE_CLOSE	;+8458
else
	call	CLOSE_FILE	;@09490
endif
	pop	dx	;@09493
	clc	;@09494
	ret	;@09495
; MAKE_FILE_TABLE: count the object and library files (OBJ_FILE_LIST, LIBRARY_LIST; FILE_COUNT;
; FILE_LIST_TAIL = the last entry of the library list, LIBRARY_LIST itself when empty) and allocate a zeroed
; table (FILE_TABLE) of 0Eh-byte entries for them plus 20h spare ones; then the 200h-byte buffer
; of default library names (20h slots).
MAKE_FILE_TABLE:	xor	dx, dx	;@09496
	xor	ax, ax	;@09498
	mov	cx, FILE_ENTRY_SIZE	;@0949A
	mov	si, OBJ_FILE_LIST	;@0949D
	call	@@1	;@094A0
	mov	si, LIBRARY_LIST	;@094A3
	call	@@1	;@094A6
	mov	word ptr ds:[FILE_LIST_TAIL], si	;@094A9
	mov	word ptr ds:[FILE_COUNT], dx	;@094AD
	add	ax, 20h*FILE_ENTRY_SIZE	;@094B1
	push	ax	;@094B4
	call	ALLOC_NEAR_BYTES	;@094B5
	pop	cx	;@094B8
	mov	word ptr ds:[FILE_TABLE], di	;@094B9
	xor	ax, ax	;@094BD
	shr	cx, 1	;@094BF
	rep stosw	;@094C1
	mov	ax, 200h	;@094C3
	call	ALLOC_NEAR_BYTES	;@094C6
	mov	word ptr ds:[DEFAULT_LIB_NAMES_FREE], di	;@094C9
	add	di, 200h	;@094CD
	mov	word ptr ds:[DEFAULT_LIB_NAMES_END], di	;@094D1
	mov	word ptr ds:[DEFAULT_LIB_SLOTS_LEFT], 20h	;@094D5
	ret	;@094DB
@@1:	push	ds	;@094DC
	mov	es, word ptr TABLES_SEGMENT	;@094DD
	lds	bx, dword ptr ds:[DATA_SEGMENT_PTR]	;@094E2
	mov	ds, word ptr [bx]	;@094E6
@@2:	mov	bx, word ptr es:[si]	;@094E8
	push	ds	;@094EB
	pop	es	;@094EC
	and	bx, bx	;@094ED
	je	@@3	;@094EF
	add	ax, cx	;@094F1
	inc	dx	;@094F3
	mov	si, bx	;@094F4
	jmp	@@2	;@094F6
@@3:	pop	ds	;@094F8
	ret	;@094F9
; ALLOC_NEAR_BYTES: AX more bytes at the top of TLINK's tables ([TABLE_ALLOC_PTR]), up to their limit
; ([TABLE_ALLOC_LIMIT]).
ALLOC_NEAR_BYTES:	mov	di, word ptr ds:[TABLE_ALLOC_PTR]	;@094FA
	add	ax, di	;@094FE
	mov	word ptr ds:[TABLE_ALLOC_PTR], ax	;@09500
	cmp	ax, word ptr ds:[TABLE_ALLOC_LIMIT]	;@09503
ifdef	IDE
	jb	@@2	;+84E2
@@3:	add	word ptr ds:[TABLE_ALLOC_LIMIT], 400h	;+84E4
	jb	@@1	;+84EA
	cmp	ax, word ptr ds:[TABLE_ALLOC_LIMIT]	;+84EC
	jae	@@3	;+84F0
	push	di	;+84F2
	push	ss	;+84F3
	mov	ax, offset LINKER_TABLES_SEGMENT	;+84F4
	push	ax	;+84F7
	push	ss	;+84F8
	push	ax	;+84F9
	push	word ptr ds:[TABLE_ALLOC_LIMIT]	;+84FA
	push	ss	;+84FE
	push	ax	;+84FF
	OUTCALL	UNFIXHEAPNODE	;+8500
	OUTCALL	RESIZE_POOL_BLOCK	;+8516
	OUTCALL	FIX_HEAP_NODE_LOW	;+852C
	mov	ds, TABLES_SEGMENT	;+8542
	pop	di	;+8547
	and	ax, ax	;+8548
	jne	@@1	;+854A
else
	jae	@@1	;@09507
endif
@@2:	push	ds	;@09509
	pop	es	;@0950A
	ret	;@0950B
@@1:	jmp	FAIL_OUT_OF_MEMORY	;@0950C
; FIND_OPTION_CHAR: DOS's switch character (int 21h AX=3700h) in AL.
FIND_OPTION_CHAR:	push	dx	;@0950F
	mov	ax, 3700h	;@09510
	int	21h	;@09513
	mov	al, dl	;@09515
	pop	dx	;@09517
	ret	;@09518
; CLASS_KIND, SEGMENT_CLASS_KIND: what a segment is, from its class (SI) and ACBP (AL); AL = FFh the
; stack (class STACK with stack combine), 2 STUBSEG, 4 @OVYDATA or 3 the overlay class (only
; when OVERLAYS_PRESENT), FDh __GHOST__, 1 a class ending in CODE, else 0 (also no class).
; SEGMENT_CLASS_KIND takes them from the SEGDEF entry at ES:SI.
CLASS_KIND:	push	bx	;@09519
	push	ds	;@0951A
	mov	ah, 0	;@0951B
	cmp	si, word ptr ds:[STACK_NAME]	;@0951D
	jne	@@1	;@09521
	inc	ah	;@09523
@@1:	and	al, 1Ch	;@09525
	cmp	al, 14h	;@09527
	jne	@@2	;@09529
	inc	ah	;@0952B
@@2:	mov	al, 0FFh	;@0952D
	dec	ah	;@0952F
	jg	@@5	;@09531
	mov	al, 2	;@09533
	cmp	si, word ptr ds:[STUBSEG_NAME]	;@09535
	je	@@5	;@09539
	mov	al, 0	;@0953B
	cmp	si, -1	;@0953D
	je	@@5	;@09540
ifndef	TC100
	cmp	byte ptr ds:[OVERLAYS_PRESENT], 0	;@09542
	je	@@3	;@09547
endif
	mov	al, 4	;@09549
	cmp	si, word ptr ds:[OVYDATA_NAME]	;@0954B
	je	@@5	;@0954F
	mov	al, 3	;@09551
	cmp	si, word ptr ds:[OVERLAY_CLASS_NAME]	;@09553
	je	@@5	;@09557
@@3:	mov	al, 0FDh	;@09559
	cmp	si, word ptr ds:[GHOST_NAME]	;@0955B
	je	@@5	;@0955F
	mov	al, 1	;@09561
	push	si	;@09563
	and	si, 3	;@09564
	shl	si, 1	;@09567
	shl	si, 1	;@09569
	shl	si, 1	;@0956B
	LOADSEG	ds, <si+NAME_POOL_SEGMENTS>	;@0956D
	pop	si	;@09571
	mov	bl, byte ptr [si+NM_LENGTH]	;@09572
	and	bx, 3Fh	;@09575
	cmp	bl, 4	;@09578
	jb	@@4	;@0957B
	cmp	word ptr [bx+si+1], 4544h	;@0957D
	jne	@@4	;@09582
	cmp	word ptr [bx+si-1], 4F43h	;@09584
	je	@@5	;@09589
@@4:	mov	al, 0	;@0958B
@@5:	cbw	;@0958D
	pop	ds	;@0958E
	pop	bx	;@0958F
	ret	;@09590
; SEGMENT_CLASS_KIND: AL = the attributes of segment entry SI, AX = the kind of its class (CLASS_KIND).
SEGMENT_CLASS_KIND:	push	si	;@09591
	mov	al, byte ptr es:[si+SD_ACBP]	;@09592
	mov	si, word ptr es:[si+SD_CLASS]	;@09596
	call	CLASS_KIND	;@0959A
	pop	si	;@0959D
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@0959E
	ret	;@095A2
; PASCAL_TO_ASCIZ frame: push bp / mov bp,sp, no locals; ret 8, pascal. Callers push the destination then the source.
P2A_SOURCE	equ	4	; argument: far pointer to the counted string
P2A_DEST	equ	8	; argument: far pointer to the ASCIZ buffer
ifndef	TL3
; PASCAL_TO_ASCIZ: copy a counted string ([bp+P2A_SOURCE]) to [bp+P2A_DEST] as an ASCIZ string.
PASCAL_TO_ASCIZ:	push	bp	;@095A3
	mov	bp, sp	;@095A4
	push	ds	;@095A6
	push	es	;@095A7
	push	si	;@095A8
	push	di	;@095A9
	push	ax	;@095AA
	push	cx	;@095AB
	les	di, dword ptr [bp+P2A_DEST]	;@095AC
	lds	si, dword ptr [bp+P2A_SOURCE]	;@095AF
	lodsb	;@095B2
	mov	cl, al	;@095B3
	and	cx, 3Fh	;@095B5
	rep movsb	;@095B8
	xor	ax, ax	;@095BA
	stosb	;@095BC
	pop	cx	;@095BD
	pop	ax	;@095BE
	pop	di	;@095BF
	pop	si	;@095C0
	pop	es	;@095C1
	pop	ds	;@095C2
	mov	sp, bp	;@095C3
	pop	bp	;@095C5
	ret	8	;@095C6
endif
; CLOSE_OUTPUT: close the map file and the output file.
ifndef	IDE
ifndef	TC101
CLOSE_OUTPUT:	push	bx	;@095C9
	mov	bx, word ptr ds:[MAP_FILE_HANDLE]	;@095CA
	call	CLOSE_FILE	;@095CE
	mov	bx, word ptr ds:[OUTPUT_FILE_HANDLE]	;@095D1
	call	CLOSE_FILE	;@095D5
	pop	bx	;@095D8
	ret	;@095D9
endif
; TERMINATE frame: no frame in TERMINATE; its local subroutines @@2 and @@3 each have push bp / mov bp,sp and one argument.
TRM_DELETE_NAME	equ	4	; @@2 argument: far pointer to the file name to delete (int 21h 41h); pushed
TRM_EXIT_CODE	equ	4	; @@3 argument: exit code for int 21h 4Ch; pushed
ifndef	TC101
; TERMINATE: (from END_FAILED, the error exit) delete the output file if an output name was given,
; give back EMS and extended memory (SHUTDOWN) and end TLINK with exit code 2.
TERMINATE:	push	ds	;@095DA
	mov	dx, word ptr ds:[OUTPUT_NAME_LIST]	;@095DB
	cmp	dx, 0	;@095DF
	je	@@1	;@095E2
	lds	bx, dword ptr ds:[DATA_SEGMENT_PTR]	;@095E4
	mov	ds, word ptr [bx]	;@095E8
	add	dx, 2	;@095EA
	push	ds	;@095ED
	push	dx	;@095EE
	call	@@2	;@095EF
@@1:	mov	ax, 2	;@095F2
	push	ax	;@095F5
	call	@@3	;@095F6
	pop	ds	;@095F9
	ret	;@095FA
@@2:	push	bp	;@095FB
	mov	bp, sp	;@095FC
	push	ds	;@095FE
	push	dx	;@095FF
	lds	dx, dword ptr [bp+TRM_DELETE_NAME]	;@09600
	mov	ah, 41h	;@09603
	int	21h	;@09605
	pop	dx	;@09607
	pop	ds	;@09608
	pop	bp	;@09609
	ret	4	;@0960A
@@3:	push	bp	;@0960D
	mov	bp, sp	;@0960E
	call	SHUTDOWN	;@09610
	mov	ax, word ptr [bp+TRM_EXIT_CODE]	;@09613
	mov	ah, 4Ch	;@09616
	int	21h	;@09618
	pop	bp	;@0961A
	ret	2	;@0961B
endif
endif
ifndef	TC101
; LINKER_FAULT: "Internal linker error" with a number.
LINKER_FAULT:	push	ax	;@0961E
	mov	ax, 2	;@0961F
	push	ax	;@09622
	mov	ax, M_INTERNAL_ERROR	;@09623
	push	ax	;@09626
	call	FATAL	;@09627
; SET_OUTPUT_EXT: if the output name got the default extension (OUTPUT_EXT_DEFAULTED), put
; the letters AX, BL in place of its last three: com for /t and /T?c, dll for /T?d and the .DEF
; LIBRARY statement.
SET_OUTPUT_EXT:	cmp	byte ptr ds:[OUTPUT_EXT_DEFAULTED], 1	;@0962A
	jne	@@1	;@0962F
	push	di	;@09631
	push	ax	;@09632
	push	bx	;@09633
	les	bx, dword ptr ds:[DATA_SEGMENT_PTR]	;@09634
	mov	es, word ptr es:[bx]	;@09638
	mov	di, word ptr ds:[OUTPUT_NAME_LIST]	;@0963B
	add	di, 2	;@0963F
	xor	al, al	;@09642
	mov	cx, 64h	;@09644
	repne scasb	;@09647
	pop	bx	;@09649
	pop	ax	;@0964A
	mov	word ptr es:[di-4], ax	;@0964B
	mov	byte ptr es:[di-2], bl	;@0964F
	pop	di	;@09653
@@1:	ret	;@09654
endif
; LOOK_UP_ENV_STRING frame: push bp / mov bp,sp, no locals; ret 0Ah. Caller FETCH_STUB_EXE pushes 5, 'PATH=', then the environment segment and 0.
FES_ENVIRONMENT	equ	4	; argument: far pointer to the environment strings
FES_NAME	equ	8	; argument: far pointer to the name looked for, e.g. 'PATH='
FES_NAME_LENGTH	equ	0Ch	; argument: its length
ifndef	TC101
; LOOK_UP_ENV_STRING: find [bp+FES_NAME] (length [bp+FES_NAME_LENGTH]) among the strings at [bp+FES_ENVIRONMENT].
LOOK_UP_ENV_STRING:	push	bp	;@09655
	mov	bp, sp	;@09656
	push	ds	;@09658
	les	di, dword ptr [bp+FES_ENVIRONMENT]	;@09659
@@1:	cmp	byte ptr es:[di], 0	;@0965C
	je	@@2	;@09660
	lds	si, dword ptr [bp+FES_NAME]	;@09662
	mov	cx, word ptr [bp+FES_NAME_LENGTH]	;@09665
	repe cmpsb	;@09668
	je	@@3	;@0966A
	xor	ax, ax	;@0966C
	mov	cx, 0FFFFh	;@0966E
	repne scasb	;@09671
	je	@@1	;@09673
@@2:	xor	ax, ax	;@09675
	mov	dx, ax	;@09677
	jmp	short @@4	;@09679
@@3:	mov	dx, es	;@0967B
	mov	ax, di	;@0967D
@@4:	pop	ds	;@0967F
	mov	sp, bp	;@09680
	pop	bp	;@09682
	ret	0Ah	;@09683
endif
; FIND_PROGRAM_PATH: (DOS 3 and later) the path TLINK was run from, after the environment's
; strings, so that TLINK.CFG can be looked for in its directory.
ifndef	IDE
ifndef	TC101
FIND_PROGRAM_PATH:	push	es	;@09686
	push	cx	;@09687
	push	di	;@09688
endif
ifdef	TLINKX
	db	0BFh, 0A7h, 1	;=09394
else
ifndef	TC101
	db	0BFh	;@09689
	dw	DGROUP
endif
endif
ifndef	TC101
	mov es, di	;@0968C
	mov	di, word ptr es:[DGROUP_ENV_SEGMENT]	;@0968E
	mov	es, di	;@09693
	xor	di, di	;@09695
@@1:	xor	ax, ax	;@09697
	mov	cx, 0FFFFh	;@09699
	repne scasb	;@0969C
	je	@@2	;@0969E
	stc	;@096A0
	jmp	short @@3	;@096A1
@@2:	cmp	byte ptr es:[di], 0	;@096A3
	jne	@@1	;@096A7
	add	di, 3	;@096A9
	mov	dx, es	;@096AC
	mov	ax, di	;@096AE
	clc	;@096B0
@@3:	pop	di	;@096B1
	pop	cx	;@096B2
	pop	es	;@096B3
	ret	;@096B4
endif
endif
; SCAN_PATHS frame: push bp / mov bp,sp / sub sp,4; ret 0Eh. Callers push: path list (far), file name (far), buffer (far), buffer size. [bp-4] unused.
TP_END_OF_LIST	equ	-2	; byte: 1 when the path list's terminating 0 was reached; written only, never tested
TP_BUFFER_SIZE	equ	4	; argument: size of the buffer (80h)
TP_BUFFER	equ	6	; argument: far pointer to the buffer the full path is built in, pushed for LOCATE_FILE, returned in DX:AX
TP_BUFFER_SEG	equ	8	; argument: segment half of TP_BUFFER, pushed for LOCATE_FILE and returned in DX
TP_FILE_NAME	equ	0Ah	; argument: far pointer to the file name appended to each directory
TP_PATH_LIST	equ	0Eh	; argument: far pointer to the ';'-separated directory list; its offset is advanced past each directory tried
ifndef	TC101
; SCAN_PATHS: try each directory of a ';'-separated list in turn for a file.
; bug (read, not run): TP_END_OF_LIST is never tested, so when no directory has the file the search goes on with the
; strings behind the list: for PATH= the next variables of the environment, up to an empty string.
SCAN_PATHS:	push	bp	;@096B5
	mov	bp, sp	;@096B6
	sub	sp, 4	;@096B8
	push	ds	;@096BB
	push	si	;@096BC
	lds	si, dword ptr [bp+TP_PATH_LIST]	;@096BD
	mov	byte ptr [bp+TP_END_OF_LIST], 0	;@096C0
@@1:	mov	cx, word ptr [bp+TP_BUFFER_SIZE]	;@096C4
	dec	cx	;@096C7
	les	di, dword ptr [bp+TP_BUFFER]	;@096C8
	lodsb	;@096CB
	or	al, al	;@096CC
	jne	@@3	;@096CE
	jmp	short @@7	;@096D0
@@2:	lodsb	;@096D2
	or	al, al	;@096D3
	jne	@@3	;@096D5
	mov	byte ptr [bp+TP_END_OF_LIST], 1	;@096D7
	jmp	short @@4	;@096DB
@@3:	cmp	al, 3Bh	;@096DD
	je	@@4	;@096DF
	stosb	;@096E1
	loop	@@2	;@096E2
	jmp	short @@7	;@096E4
@@4:	mov	word ptr [bp+TP_PATH_LIST], si	;@096E6
	mov	al, 5Ch	;@096E9
	stosb	;@096EB
	lds	si, dword ptr [bp+TP_FILE_NAME]	;@096EC
@@5:	lodsb	;@096EF
	or	al, al	;@096F0
	je	@@6	;@096F2
	stosb	;@096F4
	loop	@@5	;@096F5
	jmp	short @@7	;@096F7
@@6:	xor	al, al	;@096F9
	stosb	;@096FB
	push	word ptr [bp+TP_BUFFER_SEG]	;@096FC
	push	word ptr [bp+TP_BUFFER]	;@096FF
	call	LOCATE_FILE	;@09702
	jae	@@8	;@09705
	lds	si, dword ptr [bp+TP_PATH_LIST]	;@09707
	jmp	@@1	;@0970A
@@7:	stc	;@0970C
@@8:	mov	dx, word ptr [bp+TP_BUFFER_SEG]	;@0970D
	mov	ax, word ptr [bp+TP_BUFFER]	;@09710
	pop	si	;@09713
	pop	ds	;@09714
	mov	sp, bp	;@09715
	pop	bp	;@09717
	ret	0Eh	;@09718
endif
; LOCATE_FILE frame: push bp / mov bp,sp / sub sp,2Fh; ret 4. Callers push the file name's far pointer.
SF_OLD_DTA_SEG	equ	-2	; segment of the DTA before the call (int 21h 2Fh), restored
SF_OLD_DTA_OFF	equ	-4	; offset of the old DTA
SF_DTA	equ	-2Fh	; 2Bh-byte DTA for find-first, on the stack
SF_FILE_NAME	equ	4	; argument: far pointer to the ASCIZ file name
ifndef	TC101
; LOCATE_FILE: find a file (int 21h find first, with a DTA of its own on the stack).
LOCATE_FILE:	push	bp	;@0971B
	mov	bp, sp	;@0971C
	sub	sp, 2Fh	;@0971E
	push	ds	;@09721
	mov	ah, 2Fh	;@09722
	int	21h	;@09724
	mov	word ptr [bp+SF_OLD_DTA_SEG], es	;@09726
	mov	word ptr [bp+SF_OLD_DTA_OFF], bx	;@09729
	mov	ah, 1Ah	;@0972C
	push	ss	;@0972E
	pop	ds	;@0972F
	lea	dx, [bp+SF_DTA]	;@09730
	int	21h	;@09733
	mov	ah, 4Eh	;@09735
	xor	cx, cx	;@09737
	lds	dx, dword ptr [bp+SF_FILE_NAME]	;@09739
	int	21h	;@0973C
	pushf	;@0973E
	mov	ds, word ptr [bp+SF_OLD_DTA_SEG]	;@0973F
	mov	dx, word ptr [bp+SF_OLD_DTA_OFF]	;@09742
	mov	ah, 1Ah	;@09745
	int	21h	;@09747
	popf	;@09749
	pop	ds	;@0974A
	mov	sp, bp	;@0974B
	pop	bp	;@0974D
	ret	4	;@0974E
; CHECK_ALIGN: the /A segment alignment factor: NE_ALIGNMENT_SHIFT and SEGMENT_ALIGN_MASK from it.
; bug (read, not run): for /A=1 the last loop starts with CX 0 and the mask comes out as FFFFh, a 64K alignment.
CHECK_ALIGN:	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@09751
	jne	@@2	;@09756
	mov	word ptr ds:[NE_ALIGNMENT_SHIFT], 4	;@09758
	mov	word ptr ds:[SEGMENT_ALIGN_MASK], 0Fh	;@0975E
	jmp	short @@5	;@09764
@@1:	xor	ax, ax	;@09766
	push	ax	;@09768
	mov	ax, M_BAD_ALIGN_SIZE	;@09769
	push	ax	;@0976C
	call	ERROR	;@0976D
	jmp	short @@5	;@09770
@@2:	mov	cx, word ptr ds:[NE_SEGMENT_ALIGNMENT]	;@09772
	jcxz	@@1	;@09776
	xor	bx, bx	;@09778
@@3:	inc	bx	;@0977A
	shr	cx, 1	;@0977B
	jne	@@3	;@0977D
	dec	bx	;@0977F
	mov	word ptr ds:[NE_ALIGNMENT_SHIFT], bx	;@09780
	mov	cx, bx	;@09784
	mov	ax, 1	;@09786
@@4:	shl	ax, 1	;@09789
	loop	@@4	;@0978B
	dec	ax	;@0978D
	mov	word ptr ds:[SEGMENT_ALIGN_MASK], ax	;@0978E
@@5:	ret	;@09791
; STORE_IMAGE_SIZE: DX:AX bytes as 512-byte pages and the bytes in the last page.
STORE_IMAGE_SIZE:	push	ax	;@09792
	push	bx	;@09793
	push	dx	;@09794
	mov	bx, 200h	;@09795
	div	bx	;@09798
	mov	word ptr ds:[EXE_LAST_PAGE_BYTES], dx	;@0979A
	neg	dx	;@0979E
	adc	ax, 0	;@097A0
	mov	word ptr ds:[EXE_PAGE_COUNT], ax	;@097A3
	pop	dx	;@097A6
	pop	bx	;@097A7
	pop	ax	;@097A8
	ret	;@097A9
endif
CODE_END
	end
