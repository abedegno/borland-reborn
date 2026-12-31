; YOMCLNT.ASM: the program's side of YOM, Borland's heap library. The heap itself is in DPMIMEM.DLL (DOSMEM.DLL in
; real mode); a program calls it through the entries below, which YOM_LOAD_LIBRARY points at the library's functions.
; BCC, CPP and the IDE have the same module. The services of BOSS, the DOS extender, are INT 2Fh, AX = 0FB42h, BX = the
; function. The names of the entries are DPMIMEM.DLL's own.
		.286p
		locals

BOSS_SERVICE	equ	0FB42h

		public	INITHEAP, CLOSEHEAP, NEWBLOCK, NEWHANDLE
		public	DISPOSEBLOCK, DISPOSEHANDLE, GETBLOCKSIZE, SETBLOCKSIZE
		public	HEAPAVAIL, COLLAPSEHEAP, SHRINKHEAP, EXPANDHEAP
		public	YOMNEWJOB, GETCURJOB, SETCURJOB, YOMCHANGEJOB
		public	DISPOSEJOB, YOMFORGETJOB, YOMGETATTRIBUTE, YOMCHANGEHANDLE
		public	YOMDISPATCH, YOMNEWDISPATCH, YOMJOBDISPATCH, COMPACTHEAP
		public	YOMCOMPACTHIGH, YOMSETPURGEDSIZE, GETHANDLE, YOMSETCODEMIN
		public	YOMGETCODEMIN, YOMINITEMSHEAP, YOMINITEXTHEAP, YOMSTUNBLOCK
		public	YOMUNSTUNBLOCK, HEAPERROR, SWAPBLOCK, UNSWAPBLOCK
		public	MAKESWAPPED, LOADBLOCK, LOCKBLOCK, LOCKBLOCKHIGH
		public	LOCKBLOCKGROW, FREEBLOCK, ALLOCLOCKEDLOW, ALLOCLOCKEDHIGH
		public	LOADBLOCKLOCK, SETPURGEPROC, PURGEBLOCK, PURGESWAPBLOCK
		public	UNPURGEBLOCK, MAKEPURGED, SAVE_USER_EMS, RESTORE_USER_EMS
		public	_heapMasters, _checkMask, _yomError, CHECKHEAP
		public	DUMPHEAP, SETVALUE, YOMCONVERTTOCLASS, MESSAGE
		public	CHECKVALUE, YOMSHIFTLOW, YOMSHIFTHIGH, YOMGETSTATS
		public	YOMADDFILEHEAP, YOMALLOCSWAPPED, YOMCOPYCHUNK, YOMCOPYBLOCK
		public	YOMCONTROLFILE, YOMLOCKOVERLAY, YOMUNLOCKOVERLAY, YOMGETFRAGFREE
		public	YOMADDHEAP, YOMLOADMODULES, __INITEXT, __ExtStartAddress
		public	__INITEXTMEM, __ExtEndAddress, __INITEMS, __INITEMSPAGE
		public	__EmsHandle, YOMALLOCHEAP, YOMRESIZEHEAP, YOMALLOCREALHEAP
		public	YOMRESIZEREALHEAP, YOMDEALLOCHEAP, YOMDEALLOCREALHEAP, YOMSETEMSAMT
		public	__EXITEMS, __EXITEXT, _scrambleNum, _oldTop
		public	ISPURGEDBLOCK, COLLAPSEMAINHEAP, SHRINKMAINHEAP, EXPANDMAINHEAP
		public	YOMGETHEAPSIZE, YOMSWAPTHISBLOCK, YOMUNSWAPTHISBLOCK, GETERRORPROC
		public	SETERRORPROC, GETEMSHANDLE, GETEMSPAGEFRAME, GETBLOCKEMSPAGEOFFSET
		public	FREEALLDESCRIPTORS

YOM_DATA	segment para public 'FAR_DATA'
IN_PROTECTED_MODE	dw	0	; 0: real mode
DOS_LIBRARY	db	'DOSMEM.DLL', 0
DPMI_LIBRARY	db	'DPMIMEM.DLL', 0
LIBRARY_HANDLE	dw	0
FREE_AT_START	dd	0		; the memory that was free before YOM_STARTUP
EXT_HEAP	dd	0		; the extended heap
EXT_HEAP_SIZE	dd	0
EXT_HEAP_ROOM	dd	0		; what BLOCK_SIZE leaves of it
BLOCK_SIZE	dd	0		; the memory given to BOSS
REAL_HEAP	dd	0		; the heap in ordinary memory, protected mode only
REAL_HEAP_SIZE	dd	0
KEPT_REAL_SIZE	dd	0		; the sizes before YOM_SHRINK
KEPT_BLOCK_SIZE	dd	0
KEPT_EXT_SIZE	dd	0
MOVE_COUNT	dd	0
CLIENT_BUSY	dw	0		; nonzero: the INT 2Fh handler leaves the calls to BOSS
UNHOOKED	dw	0
STARTED		dw	0
TARGET_WINDOW	dw	1, 9 dup (0)	; two windows for MOVE_BLOCK: +0Ah the address, +12h the segment
SOURCE_WINDOW	dw	1, 9 dup (0)
EXTRA_PARAMETER	dw	2 dup (0)	; for YOMSETEMSAMT
YOM_DATA	ends

YOM_TEXT	segment para public 'FAR_DATA'
NOT_LOADED_TEXT	db	13, 10, 'YOM DLL not loaded or invalid YOM call$'
YOM_TEXT	ends

YOM_CODE	segment word public 'CODE'
		assume	cs:YOM_CODE, ds:nothing, es:nothing

; one entry: jmp far ptr YOM_NOT_LOADED until the library is loaded
ENTRY		macro
		db	0EAh			; jmp far ptr
		dd	YOM_NOT_LOADED
		endm

CODE_ALIAS	dw	0		; a data segment for this code
INITHEAP	label	far
		ENTRY
CLOSEHEAP	label	far
		ENTRY
NEWBLOCK	label	far
		ENTRY
NEWHANDLE	label	far
		ENTRY
DISPOSEBLOCK	label	far
		ENTRY
DISPOSEHANDLE	label	far
		ENTRY
GETBLOCKSIZE	label	far
		ENTRY
SETBLOCKSIZE	label	far
		ENTRY
HEAPAVAIL	label	far
		ENTRY
COLLAPSEHEAP	label	far
		ENTRY
SHRINKHEAP	label	far
		ENTRY
EXPANDHEAP	label	far
		ENTRY
YOMNEWJOB	label	far
		ENTRY
GETCURJOB	label	far
		ENTRY
SETCURJOB	label	far
		ENTRY
YOMCHANGEJOB	label	far
		ENTRY
DISPOSEJOB	label	far
		ENTRY
YOMFORGETJOB	label	far
		ENTRY
YOMGETATTRIBUTE	label	far
		ENTRY
YOMCHANGEHANDLE	label	far
		ENTRY
YOMDISPATCH	label	far
		ENTRY
YOMNEWDISPATCH	label	far
		ENTRY
YOMJOBDISPATCH	label	far
		ENTRY
COMPACTHEAP	label	far
		ENTRY
YOMCOMPACTHIGH	label	far
		ENTRY
YOMSETPURGEDSIZE	label	far
		ENTRY
GETHANDLE	label	far
		ENTRY
YOMSETCODEMIN	label	far
		ENTRY
YOMGETCODEMIN	label	far
		ENTRY
YOMINITEMSHEAP	label	far
		ENTRY
YOMINITEXTHEAP	label	far
		ENTRY
YOMSTUNBLOCK	label	far
		ENTRY
YOMUNSTUNBLOCK	label	far
		ENTRY
HEAPERROR	label	far
		ENTRY
SWAPBLOCK	label	far
		ENTRY
UNSWAPBLOCK	label	far
		ENTRY
MAKESWAPPED	label	far
		ENTRY
LOADBLOCK	label	far
		ENTRY
LOCKBLOCK	label	far
		ENTRY
LOCKBLOCKHIGH	label	far
		ENTRY
LOCKBLOCKGROW	label	far
		ENTRY
FREEBLOCK	label	far
		ENTRY
ALLOCLOCKEDLOW	label	far
		ENTRY
ALLOCLOCKEDHIGH	label	far
		ENTRY
LOADBLOCKLOCK	label	far
		ENTRY
SETPURGEPROC	label	far
		ENTRY
PURGEBLOCK	label	far
		ENTRY
PURGESWAPBLOCK	label	far
		ENTRY
UNPURGEBLOCK	label	far
		ENTRY
MAKEPURGED	label	far
		ENTRY
SAVE_USER_EMS	label	far
		ENTRY
RESTORE_USER_EMS	label	far
		ENTRY
_heapMasters	db	0FFh
		dd	0
_checkMask	db	0FFh
		dd	0
_yomError	db	0FFh
		dd	0
CHECKHEAP	label	far
		ENTRY
DUMPHEAP	label	far
		ENTRY
SETVALUE	label	far
		ENTRY
YOMCONVERTTOCLASS	label	far
		ENTRY
MESSAGE	label	far
		ENTRY
CHECKVALUE	label	far
		ENTRY
YOMSHIFTLOW	label	far
		ENTRY
YOMSHIFTHIGH	label	far
		ENTRY
YOMGETSTATS	label	far
		ENTRY
YOMADDFILEHEAP	label	far
		ENTRY
YOMALLOCSWAPPED	label	far
		ENTRY
YOMCOPYCHUNK	label	far
		ENTRY
YOMCOPYBLOCK	label	far
		ENTRY
YOMCONTROLFILE	label	far
		ENTRY
YOMLOCKOVERLAY	label	far
		ENTRY
YOMUNLOCKOVERLAY	label	far
		ENTRY
YOMGETFRAGFREE	label	far
		ENTRY
YOMADDHEAP	label	far
		ENTRY
YOMLOADMODULES	label	far
		ENTRY
__INITEXT	label	far
		ENTRY
__ExtStartAddress	db	0FFh
		dd	0
__INITEXTMEM	label	far
		ENTRY
__ExtEndAddress	db	0FFh
		dd	0
__INITEMS	label	far
		ENTRY
__INITEMSPAGE	label	far
		ENTRY
__EmsHandle	db	0FFh
		dd	0
YOMALLOCHEAP	label	far
		ENTRY
YOMRESIZEHEAP	label	far
		ENTRY
YOMALLOCREALHEAP	label	far
		ENTRY
YOMRESIZEREALHEAP	label	far
		ENTRY
YOMDEALLOCHEAP	label	far
		ENTRY
YOMDEALLOCREALHEAP	label	far
		ENTRY
YOMSETEMSAMT	label	far
		ENTRY
__EXITEMS	label	far
		ENTRY
__EXITEXT	label	far
		ENTRY
_scrambleNum	db	0FFh
		dd	0
_oldTop	db	0FFh
		dd	0
ISPURGEDBLOCK	label	far
		ENTRY
COLLAPSEMAINHEAP	label	far
		ENTRY
SHRINKMAINHEAP	label	far
		ENTRY
EXPANDMAINHEAP	label	far
		ENTRY
YOMGETHEAPSIZE	label	far
		ENTRY
YOMSWAPTHISBLOCK	label	far
		ENTRY
YOMUNSWAPTHISBLOCK	label	far
		ENTRY
GETERRORPROC	label	far
		ENTRY
SETERRORPROC	label	far
		ENTRY
GETEMSHANDLE	label	far
		ENTRY
GETEMSPAGEFRAME	label	far
		ENTRY
GETBLOCKEMSPAGEOFFSET	label	far
		ENTRY
FREEALLDESCRIPTORS	label	far
		ENTRY


; The linear address of segment BX in DX:AX. In protected mode DPMI knows it.
SEGMENT_ADDRESS:
		cmp	word ptr ds:[IN_PROTECTED_MODE],0
		jne	L_022B
		mov	ax,bx
		xor	dx,dx
		shl	ax,1
		rcl	dx,1
		shl	ax,1
		rcl	dx,1
		shl	ax,1
		rcl	dx,1
		shl	ax,1
		rcl	dx,1
		ret
L_022B:
		mov	ax,6
		int	31h
		mov	ax,dx
		mov	dx,cx
		ret

; int far pascal YOM_STARTUP(real heap (2 words), lowest and highest room (2 words each), the five words of INITHEAP)
; Loads the heap library and gives it its heaps. Parameters: [bp+1Ch] the extended heap's size, [bp+18h] the ordinary
; heap's size, [bp+14h] the bytes to keep free, [bp+0Eh]..[bp+6] what INITHEAP takes. Returns 0, or an error: 1000h no
; memory, 5000h no library.
		public	YOM_STARTUP
YOM_STARTUP	proc	far
		push	bp
		mov	bp,sp
		push	ds
		push	si
		push	di
		mov	ax,YOM_DATA
		mov	ds,ax
		mov	ax,BOSS_SERVICE
		mov	bx,1Dh
		int	2Fh		; free memory: CX:DX
		mov	word ptr ds:[FREE_AT_START+2],cx
		mov	word ptr ds:[FREE_AT_START],dx
		xor	cx,cx
		xor	dx,dx
		mov	ax,BOSS_SERVICE
		mov	bx,17h
		int	2Fh		; keep CX:DX bytes free
		call	far ptr YOM_LOAD_LIBRARY
		or	ax,ax
		je	L_027A
		push	ax
		mov	cx,word ptr ds:[FREE_AT_START+2]
		mov	dx,word ptr ds:[FREE_AT_START]
		mov	ax,BOSS_SERVICE
		mov	bx,17h
		int	2Fh		; keep CX:DX bytes free
		pop	ax
		jmp	L_0459
L_027A:
		xor	cx,cx
		xor	dx,dx
		mov	ax,BOSS_SERVICE
		mov	bx,17h
		int	2Fh		; keep CX:DX bytes free
		mov	ax,word ptr ds:[EXTRA_PARAMETER]
		push	ax
		mov	ax,word ptr ds:[EXTRA_PARAMETER+2]
		push	ax
		call	YOMSETEMSAMT
		push	word ptr [bp+1Ch]
		push	word ptr [bp+1Ah]
		call	YOMALLOCHEAP
		mov	word ptr ds:[EXT_HEAP],ax
		mov	word ptr ds:[EXT_HEAP+2],dx
		or	dx,dx
		jne	L_02BE
		mov	ax,0FFFFh
		push	ax
		push	ax
		call	YOMALLOCHEAP
		mov	word ptr ds:[EXT_HEAP],ax
		mov	word ptr ds:[EXT_HEAP+2],dx
		or	dx,dx
		jne	L_02BE
		jmp	L_02E5
L_02BE:
		push	dx
		push	ax
		call	YOMGETHEAPSIZE
		mov	word ptr ds:[EXT_HEAP_SIZE],ax
		mov	word ptr ds:[EXT_HEAP_SIZE+2],dx
		mov	word ptr ds:[EXT_HEAP_ROOM],ax
		mov	word ptr ds:[EXT_HEAP_ROOM+2],dx
		mov	bx,word ptr ds:[FREE_AT_START]
		mov	cx,word ptr ds:[FREE_AT_START+2]
		inc	cx
		cmp	cx,dx
		jb	L_0326
		ja	L_02E5
		cmp	bx,ax
		jbe	L_0326
L_02E5:
		cmp	word ptr ds:[REAL_HEAP+2],0
		je	L_02F8
		push	word ptr ds:[REAL_HEAP+2]
		push	word ptr ds:[REAL_HEAP]
		call	YOMDEALLOCREALHEAP
L_02F8:
		cmp	word ptr ds:[EXT_HEAP+2],0
		je	L_030B
		push	word ptr ds:[EXT_HEAP+2]
		push	word ptr ds:[EXT_HEAP]
		call	YOMDEALLOCHEAP
L_030B:
		call	far ptr YOM_FREE_LIBRARY
		mov	dx,word ptr ds:[FREE_AT_START]
		mov	cx,word ptr ds:[FREE_AT_START+2]
		mov	ax,BOSS_SERVICE
		mov	bx,17h
		int	2Fh		; keep CX:DX bytes free
		mov	ax,1000h
		jmp	L_0459
L_0326:
		mov	bx,word ptr ds:[FREE_AT_START]
		mov	cx,word ptr ds:[FREE_AT_START+2]
		cmp	[bp+14h],cx
		ja	L_0340
		jb	L_033A
		cmp	[bp+12h],bx
		jae	L_0340
L_033A:
		mov	[bp+12h],bx
		mov	[bp+14h],cx
L_0340:
		mov	bx,word ptr ds:[EXT_HEAP_ROOM]
		mov	cx,word ptr ds:[EXT_HEAP_ROOM+2]
		dec	cx
		add	bx,word ptr ds:[FREE_AT_START]
		adc	cx,word ptr ds:[FREE_AT_START+2]
		shr	cx,1
		rcr	bx,1
		cmp	[bp+14h],cx
		jb	L_0367
		ja	L_0361
		cmp	[bp+12h],bx
		jbe	L_0367
L_0361:
		mov	[bp+12h],bx
		mov	[bp+14h],cx
L_0367:
		cmp	word ptr ds:[IN_PROTECTED_MODE],0
		jne	L_0371
		jmp	L_03CA
L_0371:
		mov	ax,[bp+16h]
		mov	dx,[bp+18h]
		or	ax,ax
		jne	L_037F
		or	dx,dx
		je	L_03AC
L_037F:
		push	dx
		push	ax
		call	YOMALLOCREALHEAP
		mov	word ptr ds:[REAL_HEAP],ax
		mov	word ptr ds:[REAL_HEAP+2],dx
		or	dx,dx
		jne	L_039F
		xor	ax,ax
		push	ax
		push	ax
		call	YOMALLOCREALHEAP
		mov	word ptr ds:[REAL_HEAP],ax
		mov	word ptr ds:[REAL_HEAP+2],dx
L_039F:
		push	dx
		push	ax
		call	YOMGETHEAPSIZE
		mov	word ptr ds:[REAL_HEAP_SIZE],ax
		mov	word ptr ds:[REAL_HEAP_SIZE+2],dx
L_03AC:
		mov	ax,word ptr ds:[EXT_HEAP+2]
		push	ax
		mov	ax,word ptr ds:[REAL_HEAP+2]
		push	ax
		push	word ptr [bp+0Eh]
		push	word ptr [bp+0Ch]
		push	word ptr [bp+0Ah]
		push	word ptr [bp+8]
		push	word ptr [bp+6]
		call	INITHEAP
		jmp	L_03EE
L_03CA:
		mov	ax,word ptr ds:[EXT_HEAP+2]
		mov	bx,ax
		dec	bx
		mov	es,bx
		mov	bx,es:[3]
		push	ax
		add	ax,bx
		push	ax
		push	word ptr [bp+0Eh]
		push	word ptr [bp+0Ch]
		push	word ptr [bp+0Ah]
		push	word ptr [bp+8]
		push	word ptr [bp+6]
		call	INITHEAP
L_03EE:
		cmp	ax,0
		je	L_03F6
		jmp	L_02E5
L_03F6:
		mov	ax,352Fh
		int	21h
		mov	cx,es
		mov	es,cs:CODE_ALIAS
		mov	word ptr es:OLD_INT_2F,bx
		mov	word ptr es:OLD_INT_2F+2,cx
		mov	ax,cs
		mov	ds,ax
		mov	dx,offset INT_2F
		mov	ax,252Fh
		int	21h
		mov	ax,YOM_DATA
		mov	ds,ax
		mov	word ptr ds:[CLIENT_BUSY],1
		mov	cx,[bp+14h]
		mov	dx,[bp+12h]
		mov	ax,BOSS_SERVICE
		mov	bx,17h
		int	2Fh		; keep CX:DX bytes free
		or	dx,dx
		je	L_0451
		push	ds
		mov	ds,word ptr cs:OLD_INT_2F+2
		mov	dx,word ptr cs:OLD_INT_2F
		mov	ax,252Fh
		int	21h
		call	CLOSEHEAP
		call	FREEALLDESCRIPTORS
		pop	ds
		jmp	L_02E5
L_0451:
		mov	word ptr ds:[STARTED],1
		xor	ax,ax
L_0459:
		mov	word ptr ds:[CLIENT_BUSY],0
		pop	di
		pop	si
		pop	ds
		pop	bp
		ret	18h
YOM_STARTUP	endp

; Loads DPMIMEM.DLL (DOSMEM.DLL in real mode) and points the entries above at its functions. Returns 0 or 5000h.
		public	YOM_LOAD_LIBRARY
YOM_LOAD_LIBRARY	proc	far
		push	bp
		mov	bp,sp
		push	ds
		push	si
		push	di
		mov	ax,YOM_DATA
		mov	ds,ax
		mov	ax,BOSS_SERVICE
		mov	bx,1
		int	2Fh		; the mode: AX = 0 real, else protected
		mov	word ptr ds:[IN_PROTECTED_MODE],ax
		or	ax,ax
		jne	L_0486
		mov	dx,offset DOS_LIBRARY
		jmp	L_0489
L_0486:
		mov	dx,offset DPMI_LIBRARY
L_0489:
		mov	bx,4
		mov	ax,BOSS_SERVICE
		int	2Fh		; load a library: DS:DX its name
		or	dx,dx
		je	L_049B
		mov	ax,5000h
		jmp	L_04DF
L_049B:
		mov	word ptr ds:[LIBRARY_HANDLE],cx
		mov	cx,cs
		mov	ax,BOSS_SERVICE
		mov	bx,12h
		int	2Fh		; a writable alias of segment CX
		mov	es,cx
		mov	es:CODE_ALIAS,cx
		mov	di,offset INITHEAP
		mov	dx,1
		mov	ax,BOSS_SERVICE
		mov	bx,6
		mov	cx,word ptr ds:[LIBRARY_HANDLE]
L_04C0:
		push	ax
		push	bx
		push	dx
		int	2Fh		; an entry: DX its number in library CX
		or	dx,dx
		jne	L_04D1
		mov	es:[di+1],bx
		mov	es:[di+3],ax
L_04D1:
		pop	dx
		pop	bx
		pop	ax
		add	di,5
		inc	dx
		cmp	dx,6Ah
		jne	L_04C0
		xor	ax,ax
L_04DF:
		pop	di
		pop	si
		pop	ds
		pop	bp
		ret
YOM_LOAD_LIBRARY	endp

; Closes the heaps and frees the library.
		public	YOM_SHUTDOWN
YOM_SHUTDOWN	proc	far
		push	bp
		mov	bp,sp
		push	ds
		push	si
		push	di
		mov	ax,YOM_DATA
		mov	ds,ax
		mov	es,ax
		cmp	word ptr ds:[STARTED],0
		je	L_056A
		mov	word ptr ds:[CLIENT_BUSY],1
		xor	cx,cx
		xor	dx,dx
		mov	ax,BOSS_SERVICE
		mov	bx,17h
		int	2Fh		; keep CX:DX bytes free
		mov	word ptr ds:[CLIENT_BUSY],0
		mov	si,offset TARGET_WINDOW
		mov	ax,BOSS_SERVICE
		mov	bx,0Ch
		int	2Fh		; free the window DS:SI
		mov	si,offset SOURCE_WINDOW
		mov	ax,BOSS_SERVICE
		mov	bx,0Ch
		int	2Fh		; free the window DS:SI
		call	CLOSEHEAP
		call	FREEALLDESCRIPTORS
		push	ds
		mov	ds,word ptr cs:OLD_INT_2F+2
		mov	dx,word ptr cs:OLD_INT_2F
		mov	ax,ds
		or	ax,dx
		je	L_0544
		mov	ax,252Fh
		int	21h
L_0544:
		pop	ds
		mov	cx,word ptr ds:[LIBRARY_HANDLE]
		jcxz	L_056A
		mov	dx,word ptr ds:[EXT_HEAP+2]
		mov	ax,word ptr ds:[EXT_HEAP]
		push	dx
		push	ax
		call	YOMDEALLOCHEAP
		mov	dx,word ptr ds:[REAL_HEAP+2]
		mov	ax,word ptr ds:[REAL_HEAP]
		push	dx
		push	ax
		call	YOMDEALLOCREALHEAP
		call	far ptr YOM_FREE_LIBRARY
L_056A:
		mov	cx,word ptr ds:[FREE_AT_START+2]
		mov	dx,word ptr ds:[FREE_AT_START]
		mov	ax,BOSS_SERVICE
		mov	bx,17h
		int	2Fh		; keep CX:DX bytes free
		pop	di
		pop	si
		pop	ds
		pop	bp
		ret
YOM_SHUTDOWN	endp

; Frees the library.
		public	YOM_FREE_LIBRARY
YOM_FREE_LIBRARY	proc	far
		push	bp
		mov	bp,sp
		push	ds
		push	si
		push	di
		mov	ax,YOM_DATA
		mov	ds,ax
		mov	es,ax
		mov	cx,word ptr ds:[LIBRARY_HANDLE]
		jcxz	L_05A1
		mov	bx,7
		mov	ax,BOSS_SERVICE
		int	2Fh		; free library CX
		or	dx,dx
		je	L_05A1
		jmp	L_05A5
L_05A1:
		mov	word ptr ds:[LIBRARY_HANDLE],cx
L_05A5:
		pop	di
		pop	si
		pop	ds
		pop	bp
		ret
YOM_FREE_LIBRARY	endp

; Gives memory back before another program runs: the heaps shrink to what they use.
		public	YOM_SHRINK
YOM_SHRINK	proc	far
		push	bp
		mov	bp,sp
		push	ds
		push	es
		push	si
		push	di
		mov	ax,YOM_DATA
		mov	ds,ax
		cmp	word ptr ds:[IN_PROTECTED_MODE],0
		je	L_0601
		mov	ax,word ptr ds:[REAL_HEAP_SIZE]
		mov	dx,word ptr ds:[REAL_HEAP_SIZE+2]
		mov	word ptr ds:[KEPT_REAL_SIZE],ax
		mov	word ptr ds:[KEPT_REAL_SIZE+2],dx
		call	COLLAPSEHEAP
		xor	dx,dx
		shl	ax,1
		rcl	dx,1
		shl	ax,1
		rcl	dx,1
		shl	ax,1
		rcl	dx,1
		shl	ax,1
		rcl	dx,1
		push	dx
		push	ax
		mov	bx,word ptr ds:[REAL_HEAP+2]
		call	SEGMENT_ADDRESS
		pop	cx
		pop	bx
		sub	cx,ax
		sbb	bx,dx
		push	word ptr ds:[REAL_HEAP+2]
		push	word ptr ds:[REAL_HEAP]
		push	bx
		push	cx
		call	YOMRESIZEREALHEAP
		jmp	L_0651
L_0601:
		mov	ax,word ptr ds:[EXT_HEAP_SIZE]
		mov	dx,word ptr ds:[EXT_HEAP_SIZE+2]
		mov	word ptr ds:[KEPT_EXT_SIZE],ax
		mov	word ptr ds:[KEPT_EXT_SIZE+2],dx
		mov	ax,word ptr ds:[BLOCK_SIZE]
		mov	dx,word ptr ds:[BLOCK_SIZE+2]
		mov	word ptr ds:[KEPT_BLOCK_SIZE],ax
		mov	word ptr ds:[KEPT_BLOCK_SIZE+2],dx
		call	COLLAPSEHEAP
		sub	ax,word ptr ds:[EXT_HEAP+2]
		xor	dx,dx
		shl	ax,1
		rcl	dx,1
		shl	ax,1
		rcl	dx,1
		shl	ax,1
		rcl	dx,1
		shl	ax,1
		rcl	dx,1
		push	word ptr ds:[EXT_HEAP+2]
		push	word ptr ds:[EXT_HEAP]
		push	dx
		push	ax
		call	YOMRESIZEHEAP
		xor	cx,cx
		xor	dx,dx
		mov	ax,BOSS_SERVICE
		mov	bx,17h
		int	2Fh		; keep CX:DX bytes free
L_0651:
		pop	di
		pop	si
		pop	es
		pop	ds
		pop	bp
		ret
YOM_SHRINK	endp

; Takes the memory back that YOM_SHRINK gave.
		public	YOM_GROW
YOM_GROW	proc	far
		push	bp
		mov	bp,sp
		push	ds
		push	es
		push	si
		push	di
		mov	ax,YOM_DATA
		mov	ds,ax
		cmp	word ptr ds:[IN_PROTECTED_MODE],0
		je	L_0688
		push	word ptr ds:[REAL_HEAP+2]
		push	word ptr ds:[REAL_HEAP]
		push	word ptr ds:[REAL_HEAP_SIZE+2]
		push	word ptr ds:[REAL_HEAP_SIZE]
		call	YOMRESIZEREALHEAP
		xor	ax,ax
		push	ax
		call	EXPANDHEAP
		jmp	L_06B3
L_0688:
		push	word ptr ds:[EXT_HEAP+2]
		push	word ptr ds:[EXT_HEAP]
		push	word ptr ds:[EXT_HEAP_SIZE+2]
		push	word ptr ds:[EXT_HEAP_SIZE]
		call	YOMRESIZEHEAP
		xor	ax,ax
		push	ax
		call	EXPANDHEAP
		mov	cx,word ptr ds:[KEPT_BLOCK_SIZE+2]
		mov	dx,word ptr ds:[KEPT_BLOCK_SIZE]
		mov	ax,BOSS_SERVICE
		mov	bx,17h
		int	2Fh		; keep CX:DX bytes free
L_06B3:
		pop	di
		pop	si
		pop	es
		pop	ds
		pop	bp
		ret
YOM_GROW	endp

; Puts the old INT 2Fh handler back, until YOM_HOOK.
		public	YOM_UNHOOK
YOM_UNHOOK	proc	far
		push	bp
		mov	bp,sp
		push	ds
		push	es
		push	si
		push	di
		mov	ax,YOM_DATA
		mov	ds,ax
		cmp	word ptr ds:[UNHOOKED],0
		jne	L_06E1
		inc	word ptr ds:[UNHOOKED]
		push	ds
		mov	ds,word ptr cs:OLD_INT_2F+2
		mov	dx,word ptr cs:OLD_INT_2F
		mov	ax,252Fh
		int	21h
		pop	ds
L_06E1:
		pop	di
		pop	si
		pop	es
		pop	ds
		pop	bp
		ret
YOM_UNHOOK	endp

; Hooks INT 2Fh again after YOM_UNHOOK.
		public	YOM_HOOK
YOM_HOOK	proc	far
		push	bp
		mov	bp,sp
		push	ds
		push	es
		push	si
		push	di
		mov	ax,YOM_DATA
		mov	ds,ax
		cmp	word ptr ds:[UNHOOKED],0
		je	L_0727
		mov	word ptr ds:[UNHOOKED],0
		mov	ax,352Fh
		int	21h
		mov	cx,es
		mov	es,cs:CODE_ALIAS
		mov	word ptr es:OLD_INT_2F,bx
		mov	word ptr es:OLD_INT_2F+2,cx
		mov	ax,cs
		mov	ds,ax
		mov	dx,offset INT_2F
		mov	ax,252Fh
		int	21h
		mov	ax,YOM_DATA
		mov	ds,ax
L_0727:
		pop	di
		pop	si
		pop	es
		pop	ds
		pop	bp
		ret
YOM_HOOK	endp

; The INT 2Fh handler: the memory services of BOSS (AX = 0FB42h), so that the heap makes room when BOSS needs memory.
; BX = 2 a block, 8 and 9 a block of another kind, 17h memory to keep free, 80h and 81h heaps for others.
INT_2F:
		cmp	ax,BOSS_SERVICE
		je	L_073C
		cmp	ax,0FB43h
		je	INT_2F_OLD

INT_2F_OLD:
		db	0EAh			; jmp far ptr: the old handler
OLD_INT_2F	dd	0
L_073C:
		push	ds
		push	ax
		mov	ax,YOM_DATA
		mov	ds,ax
		cmp	word ptr ds:[CLIENT_BUSY],0
		pop	ax
		pop	ds
		jne	L_074F
		jmp	L_07A1
L_074F:
		cmp	bx,2
		jne	L_0765
		push	bp
		mov	bp,sp
		push	ds
		push	ax
		mov	ax,YOM_DATA
		mov	ds,ax
		call	RESIZE_BLOCK
		pop	ax
		pop	ds
		pop	bp
		iret
L_0765:
		cmp	bx,8
		jne	L_078B
		push	bp
		mov	bp,sp
		push	ds
		push	ax
		mov	ax,YOM_DATA
		mov	ds,ax
		call	RESIZE_BLOCK
		and	word ptr es:[si],0FFFDh
		mov	word ptr es:[si+6],0
		mov	word ptr es:[si+8],0
		pop	ax
		pop	ds
		pop	bp
		iret
L_078B:
		cmp	bx,9
		jne	L_07A1
		push	bp
		mov	bp,sp
		push	ds
		push	ax
		mov	ax,YOM_DATA
		mov	ds,ax
		call	RESIZE_BLOCK
		pop	ax
		pop	ds
		pop	bp
		iret
L_07A1:
		cmp	bx,17h
		jne	L_07D8
		push	bp
		mov	bp,sp
		push	ds
		push	ax
		mov	ax,YOM_DATA
		mov	ds,ax
		mov	word ptr ds:[CLIENT_BUSY],1
		pop	ax
		pop	ds
		pushf
		push	cs
		push	ax
		push	bp
		mov	bp,sp
		mov	word ptr [bp+2],offset RESERVED_SET
		pop	bp
		jmp	INT_2F_OLD
RESERVED_SET:
		push	ds
		push	ax
		mov	ax,YOM_DATA
		mov	ds,ax
		mov	word ptr ds:[CLIENT_BUSY],0
		pop	ax
		pop	ds
		pop	bp
		iret
L_07D8:
		cmp	bx,80h
		jne	L_083E
		push	es
		push	si
		push	es
		call	GETCURJOB
		pop	es
		push	ax
		push	es
		push	ax
		push	bp
		mov	bp,sp
		mov	word ptr [bp+2],0
		pop	bp
		call	SETCURJOB
		pop	es
		push	es
		call	GETERRORPROC
		pop	es
		push	dx
		push	ax
		push	es
		push	cs
		push	ax
		push	bp
		mov	bp,sp
		mov	word ptr [bp+2],offset SET_YOM_ERROR
		pop	bp
		call	SETERRORPROC
		pop	es
		push	es
		push	es
		mov	ax,si
		add	ax,8
		push	ax
		push	word ptr es:[si+0Ch]
		push	word ptr es:[si+0Ah]
		push	word ptr es:[si+2]
		call	YOMSWAPTHISBLOCK
		pop	es
		mov	word ptr es:[si+6],5357h
		mov	si,ax
		call	SETERRORPROC
		call	SETCURJOB
		mov	ax,si
		pop	si
		pop	es
		iret
L_083E:
		cmp	bx,81h
		jne	L_087F
		push	es
		push	si
		push	es
		call	GETERRORPROC
		pop	es
		push	dx
		push	ax
		push	es
		push	cs
		push	ax
		push	bp
		mov	bp,sp
		mov	word ptr [bp+2],offset SET_YOM_ERROR
		pop	bp
		call	SETERRORPROC
		pop	es
		push	es
		push	es
		mov	ax,si
		add	ax,8
		push	ax
		push	word ptr es:[si+0Ch]
		push	word ptr es:[si+0Ah]
		call	YOMUNSWAPTHISBLOCK
		pop	es
		mov	si,ax
		call	SETERRORPROC
		mov	ax,si
		pop	si
		pop	es
		iret
L_087F:
		jmp	INT_2F_OLD

; The heap library's error procedure while another program's request is served: the error goes in yomError.
SET_YOM_ERROR:
		push	bp
		mov	bp,sp
		mov	ax,[bp+6]
		mov	bx,word ptr cs:_yomError+1
		mov	es,word ptr cs:_yomError+3
		mov	es:[bx],ax
		pop	bp
		retf	4

; Moves the extended heap (BLOCK_SIZE bytes) to its new place through two windows, 64K at a time, in the order that
; keeps overlapping memory whole.
MOVE_BLOCK:
		push	es
		push	si
		mov	word ptr ds:[TARGET_WINDOW+2],0FFFFh
		mov	word ptr ds:[TARGET_WINDOW+4],0
		mov	word ptr ds:[SOURCE_WINDOW+2],0FFFFh
		mov	word ptr ds:[SOURCE_WINDOW+4],0
		mov	bx,word ptr ds:[EXT_HEAP+2]
		call	SEGMENT_ADDRESS
		add	ax,word ptr ds:[EXT_HEAP_SIZE]
		adc	dx,word ptr ds:[EXT_HEAP_SIZE+2]
		sub	ax,es:[si+2]
		sbb	dx,es:[si+4]
		mov	word ptr ds:[TARGET_WINDOW+10],ax
		mov	word ptr ds:[TARGET_WINDOW+12],dx
		mov	ax,es:[si+0Ah]
		mov	dx,es:[si+0Ch]
		mov	word ptr ds:[SOURCE_WINDOW+10],ax
		mov	word ptr ds:[SOURCE_WINDOW+12],dx
		push	ds
		pop	es
		cmp	dx,word ptr ds:[TARGET_WINDOW+12]
		ja	L_08F8
		jb	L_08F5
		cmp	ax,word ptr ds:[TARGET_WINDOW+10]
		ja	L_08F8
		jb	L_08F5
		jmp	L_09FE
L_08F5:
		jmp	L_0972
L_08F8:
		cld
		mov	cx,word ptr ds:[MOVE_COUNT+2]
		jcxz	L_0939
L_08FF:
		mov	si,offset TARGET_WINDOW
		mov	ax,BOSS_SERVICE
		mov	bx,0Fh
		int	2Fh		; show memory in the window DS:SI
		mov	si,offset SOURCE_WINDOW
		mov	ax,BOSS_SERVICE
		mov	bx,0Fh
		int	2Fh		; show memory in the window DS:SI
		mov	es,word ptr ds:[TARGET_WINDOW+18]
		mov	ds,word ptr ds:[SOURCE_WINDOW+18]
		xor	si,si
		xor	di,di
		push	cx
		mov	cx,8000h
		rep	movsw
		pop	cx
		mov	ax,YOM_DATA
		mov	ds,ax
		mov	es,ax
		inc	word ptr ds:[TARGET_WINDOW+12]
		inc	word ptr ds:[SOURCE_WINDOW+12]
		loop	L_08FF
L_0939:
		mov	si,offset TARGET_WINDOW
		mov	ax,BOSS_SERVICE
		mov	bx,0Fh
		int	2Fh		; show memory in the window DS:SI
		mov	si,offset SOURCE_WINDOW
		mov	ax,BOSS_SERVICE
		mov	bx,0Fh
		int	2Fh		; show memory in the window DS:SI
		mov	cx,word ptr ds:[MOVE_COUNT]
		mov	es,word ptr ds:[TARGET_WINDOW+18]
		mov	ds,word ptr ds:[SOURCE_WINDOW+18]
		xor	si,si
		xor	di,di
		shr	cx,1
		jcxz	L_0965
		rep	movsw
L_0965:
		jae	L_0968
		movsb
L_0968:
		mov	ax,YOM_DATA
		mov	ds,ax
		mov	es,ax
		jmp	L_09FE
L_0972:
		std
		mov	cx,word ptr ds:[MOVE_COUNT+2]
		add	word ptr ds:[TARGET_WINDOW+12],cx
		add	word ptr ds:[SOURCE_WINDOW+12],cx
		mov	si,offset TARGET_WINDOW
		mov	ax,BOSS_SERVICE
		mov	bx,0Fh
		int	2Fh		; show memory in the window DS:SI
		mov	si,offset SOURCE_WINDOW
		mov	ax,BOSS_SERVICE
		mov	bx,0Fh
		int	2Fh		; show memory in the window DS:SI
		mov	cx,word ptr ds:[MOVE_COUNT]
		mov	es,word ptr ds:[TARGET_WINDOW+18]
		mov	ds,word ptr ds:[SOURCE_WINDOW+18]
		mov	si,cx
		mov	di,cx
		sub	si,2
		sub	di,2
		shr	cx,1
		jcxz	L_09B1
		rep	movsw
L_09B1:
		jae	L_09B4
		movsb
L_09B4:
		mov	ax,YOM_DATA
		mov	ds,ax
		mov	es,ax
		mov	cx,word ptr ds:[MOVE_COUNT+2]
		jcxz	L_09FD
L_09C1:
		dec	word ptr ds:[TARGET_WINDOW+12]
		dec	word ptr ds:[SOURCE_WINDOW+12]
		mov	si,offset TARGET_WINDOW
		mov	ax,BOSS_SERVICE
		mov	bx,0Fh
		int	2Fh		; show memory in the window DS:SI
		mov	si,offset SOURCE_WINDOW
		mov	ax,BOSS_SERVICE
		mov	bx,0Fh
		int	2Fh		; show memory in the window DS:SI
		mov	es,word ptr ds:[TARGET_WINDOW+18]
		mov	ds,word ptr ds:[SOURCE_WINDOW+18]
		mov	si,0FFFEh
		mov	di,0FFFEh
		push	cx
		mov	cx,8000h
		rep	movsw
		pop	cx
		mov	ax,YOM_DATA
		mov	ds,ax
		mov	es,ax
		loop	L_09C1
L_09FD:
		cld
L_09FE:
		pop	si
		pop	es
		ret

; Makes room for the block that BOSS wants (ES:SI: 1 word, then its size): grows or shrinks the extended heap.
RESIZE_BLOCK:
		mov	dx,word ptr ds:[BLOCK_SIZE+2]
		mov	ax,word ptr ds:[BLOCK_SIZE]
		cmp	dx,es:[si+4]
		jb	L_0A3C
		ja	L_0A19
		cmp	ax,es:[si+2]
		jb	L_0A3C
		ja	L_0A19
		ret
L_0A19:
		sub	ax,es:[si+2]
		sbb	dx,es:[si+4]
		push	es
		push	dx
		push	ax
		call	EXPANDMAINHEAP
		pop	es
		mov	cx,es:[si+2]
		mov	word ptr ds:[MOVE_COUNT],cx
		mov	cx,es:[si+4]
		mov	word ptr ds:[MOVE_COUNT+2],cx
		jmp	L_0A98
L_0A3C:
		mov	ax,es:[si+2]
		mov	dx,es:[si+4]
		sub	ax,word ptr ds:[BLOCK_SIZE]
		sbb	dx,word ptr ds:[BLOCK_SIZE+2]
		push	es
		push	dx
		push	ax
		call	SHRINKMAINHEAP
		pop	es
		mov	cx,word ptr ds:[BLOCK_SIZE]
		mov	word ptr ds:[MOVE_COUNT],cx
		mov	cx,word ptr ds:[BLOCK_SIZE+2]
		mov	word ptr ds:[MOVE_COUNT+2],cx
		add	ax,es:[si+2]
		adc	dx,es:[si+4]
		cmp	word ptr ds:[IN_PROTECTED_MODE],0
		je	L_0A79
		add	ax,4000h
		adc	dx,0
L_0A79:
		cmp	dx,word ptr ds:[EXT_HEAP_SIZE+2]
		ja	L_0A87
		jb	L_0A98
		cmp	ax,word ptr ds:[EXT_HEAP_SIZE]
		jbe	L_0A98
L_0A87:
		xor	ax,ax
		push	es
		push	ax
		push	ax
		call	EXPANDMAINHEAP
		pop	es
		mov	word ptr es:[si+0Eh],1
		ret
L_0A98:
		call	MOVE_BLOCK
		mov	ax,es:[si+2]
		mov	dx,es:[si+4]
		mov	word ptr ds:[BLOCK_SIZE],ax
		mov	word ptr ds:[BLOCK_SIZE+2],dx
		mov	ax,word ptr ds:[EXT_HEAP_SIZE]
		mov	dx,word ptr ds:[EXT_HEAP_SIZE+2]
		sub	ax,word ptr ds:[BLOCK_SIZE]
		sbb	dx,word ptr ds:[BLOCK_SIZE+2]
		mov	word ptr ds:[EXT_HEAP_ROOM],ax
		mov	word ptr ds:[EXT_HEAP_ROOM+2],dx
		mov	bx,word ptr ds:[EXT_HEAP+2]
		call	SEGMENT_ADDRESS
		add	ax,word ptr ds:[EXT_HEAP_ROOM]
		adc	dx,word ptr ds:[EXT_HEAP_ROOM+2]
		mov	es:[si+0Ah],ax
		mov	es:[si+0Ch],dx
		or	word ptr es:[si],2
		mov	word ptr es:[si+0Eh],0
		mov	word ptr es:[si+8],4D59h
		ret
YOM_CODE	ends

YOM_ERROR_CODE	segment word public 'CODE'
		assume	cs:YOM_ERROR_CODE

; Every entry points here until the library is loaded: says so and stops in the debugger.
		public	YOM_NOT_LOADED
YOM_NOT_LOADED	proc	far
		push	ds
		mov	ax,YOM_DATA
		mov	ds,ax
		push	ds
		push	dx
		push	ax
		mov	dx,YOM_TEXT
		mov	ds,dx
		mov	dx,offset NOT_LOADED_TEXT
		mov	ax,900h
		int	21h
		pop	ax
		pop	dx
		pop	ds
		int	3
		int	0
		pop	ds
		ret
YOM_NOT_LOADED	endp
YOM_ERROR_CODE	ends
		end
