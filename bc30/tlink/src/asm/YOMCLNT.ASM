; /* in 3.0: 64 at 01A9, with tables in the code */
; /* opts in 3.0: /ml */
; /* next segment in 3.0: 64 at 0E02 */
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
		public	EXT_HEAP		; CPP.EXE uses it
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

YOM_CODE	segment byte public 'CODE'
		assume	cs:YOM_CODE, ds:nothing, es:nothing

; one entry: jmp far ptr YOM_NOT_LOADED until the library is loaded
ENTRY		macro
		db	0EAh			; jmp far ptr
		dd	YOM_NOT_LOADED
		endm

		public	CODE_ALIAS		; BOSSDATA.ASM in the IDE uses it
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
		jne	@@1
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
@@1:
		mov	ax,6
		int	31h
		mov	ax,dx
		mov	dx,cx
		ret

; Parameters of YOM_STARTUP, doublewords except the last:
YS_EXT_SIZE	equ	1Ah		; bytes for the extended heap
YS_REAL_SIZE	equ	16h		; bytes for the heap in ordinary memory (protected mode only), 0: none
YS_KEEP_FREE	equ	12h		; bytes that BOSS shall keep free
YS_INITHEAP	equ	6		; the five words that INITHEAP takes behind the heaps' segments

; int far pascal YOM_STARTUP(ext size, real size, keep free, five words): loads the heap library and gives it its heaps.
; Returns 0, or an error: 1000h no memory, 5000h no library.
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
		je	@@1
		push	ax
		mov	cx,word ptr ds:[FREE_AT_START+2]
		mov	dx,word ptr ds:[FREE_AT_START]
		mov	ax,BOSS_SERVICE
		mov	bx,17h
		int	2Fh		; keep CX:DX bytes free
		pop	ax
		jmp	@@19
@@1:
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
		push	word ptr [bp+YS_EXT_SIZE+2]
		push	word ptr [bp+YS_EXT_SIZE]
		call	YOMALLOCHEAP
		mov	word ptr ds:[EXT_HEAP],ax
		mov	word ptr ds:[EXT_HEAP+2],dx
		or	dx,dx
		jne	@@2
		mov	ax,0FFFFh
		push	ax
		push	ax
		call	YOMALLOCHEAP
		mov	word ptr ds:[EXT_HEAP],ax
		mov	word ptr ds:[EXT_HEAP+2],dx
		or	dx,dx
		jne	@@2
		jmp	@@3
@@2:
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
		jb	@@6
		ja	@@3
		cmp	bx,ax
		jbe	@@6
@@3:
		cmp	word ptr ds:[REAL_HEAP+2],0
		je	@@4
		push	word ptr ds:[REAL_HEAP+2]
		push	word ptr ds:[REAL_HEAP]
		call	YOMDEALLOCREALHEAP
@@4:
		cmp	word ptr ds:[EXT_HEAP+2],0
		je	@@5
		push	word ptr ds:[EXT_HEAP+2]
		push	word ptr ds:[EXT_HEAP]
		call	YOMDEALLOCHEAP
@@5:
		call	far ptr YOM_FREE_LIBRARY
		mov	dx,word ptr ds:[FREE_AT_START]
		mov	cx,word ptr ds:[FREE_AT_START+2]
		mov	ax,BOSS_SERVICE
		mov	bx,17h
		int	2Fh		; keep CX:DX bytes free
		mov	ax,1000h
		jmp	@@19
@@6:
		mov	bx,word ptr ds:[FREE_AT_START]
		mov	cx,word ptr ds:[FREE_AT_START+2]
		cmp	[bp+YS_KEEP_FREE+2],cx
		ja	@@8
		jb	@@7
		cmp	[bp+YS_KEEP_FREE],bx
		jae	@@8
@@7:
		mov	[bp+YS_KEEP_FREE],bx
		mov	[bp+YS_KEEP_FREE+2],cx
@@8:
		mov	bx,word ptr ds:[EXT_HEAP_ROOM]
		mov	cx,word ptr ds:[EXT_HEAP_ROOM+2]
		dec	cx
		add	bx,word ptr ds:[FREE_AT_START]
		adc	cx,word ptr ds:[FREE_AT_START+2]
		shr	cx,1
		rcr	bx,1
		cmp	[bp+YS_KEEP_FREE+2],cx
		jb	@@10
		ja	@@9
		cmp	[bp+YS_KEEP_FREE],bx
		jbe	@@10
@@9:
		mov	[bp+YS_KEEP_FREE],bx
		mov	[bp+YS_KEEP_FREE+2],cx
@@10:
		cmp	word ptr ds:[IN_PROTECTED_MODE],0
		jne	@@11
		jmp	@@15
@@11:
		mov	ax,[bp+YS_REAL_SIZE]
		mov	dx,[bp+YS_REAL_SIZE+2]
		or	ax,ax
		jne	@@12
		or	dx,dx
		je	@@14
@@12:
		push	dx
		push	ax
		call	YOMALLOCREALHEAP
		mov	word ptr ds:[REAL_HEAP],ax
		mov	word ptr ds:[REAL_HEAP+2],dx
		or	dx,dx
		jne	@@13
		xor	ax,ax
		push	ax
		push	ax
		call	YOMALLOCREALHEAP
		mov	word ptr ds:[REAL_HEAP],ax
		mov	word ptr ds:[REAL_HEAP+2],dx
@@13:
		push	dx
		push	ax
		call	YOMGETHEAPSIZE
		mov	word ptr ds:[REAL_HEAP_SIZE],ax
		mov	word ptr ds:[REAL_HEAP_SIZE+2],dx
@@14:
		mov	ax,word ptr ds:[EXT_HEAP+2]
		push	ax
		mov	ax,word ptr ds:[REAL_HEAP+2]
		push	ax
		push	word ptr [bp+YS_INITHEAP+8]
		push	word ptr [bp+YS_INITHEAP+6]
		push	word ptr [bp+YS_INITHEAP+4]
		push	word ptr [bp+YS_INITHEAP+2]
		push	word ptr [bp+YS_INITHEAP]
		call	INITHEAP
		jmp	@@16
@@15:
		mov	ax,word ptr ds:[EXT_HEAP+2]
		mov	bx,ax
		dec	bx
		mov	es,bx
		mov	bx,es:[3]
		push	ax
		add	ax,bx
		push	ax
		push	word ptr [bp+YS_INITHEAP+8]
		push	word ptr [bp+YS_INITHEAP+6]
		push	word ptr [bp+YS_INITHEAP+4]
		push	word ptr [bp+YS_INITHEAP+2]
		push	word ptr [bp+YS_INITHEAP]
		call	INITHEAP
@@16:
		cmp	ax,0
		je	@@17
		jmp	@@3
@@17:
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
		mov	cx,[bp+YS_KEEP_FREE+2]
		mov	dx,[bp+YS_KEEP_FREE]
		mov	ax,BOSS_SERVICE
		mov	bx,17h
		int	2Fh		; keep CX:DX bytes free
		or	dx,dx
		je	@@18
		push	ds
		mov	ds,word ptr cs:OLD_INT_2F+2
		mov	dx,word ptr cs:OLD_INT_2F
		mov	ax,252Fh
		int	21h
		call	CLOSEHEAP
		call	FREEALLDESCRIPTORS
		pop	ds
		jmp	@@3
@@18:
		mov	word ptr ds:[STARTED],1
		xor	ax,ax
@@19:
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
		jne	@@1
		mov	dx,offset DOS_LIBRARY
		jmp	@@2
@@1:
		mov	dx,offset DPMI_LIBRARY
@@2:
		mov	bx,4
		mov	ax,BOSS_SERVICE
		int	2Fh		; load a library: DS:DX its name
		or	dx,dx
		je	@@3
		mov	ax,5000h
		jmp	@@6
@@3:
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
@@4:
		push	ax
		push	bx
		push	dx
		int	2Fh		; an entry: DX its number in library CX
		or	dx,dx
		jne	@@5
		mov	es:[di+1],bx
		mov	es:[di+3],ax
@@5:
		pop	dx
		pop	bx
		pop	ax
		add	di,5
		inc	dx
		cmp	dx,6Ah
		jne	@@4
		xor	ax,ax
@@6:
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
		je	@@2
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
		je	@@1
		mov	ax,252Fh
		int	21h
@@1:
		pop	ds
		mov	cx,word ptr ds:[LIBRARY_HANDLE]
		jcxz	@@2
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
@@2:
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
		jcxz	@@1
		mov	bx,7
		mov	ax,BOSS_SERVICE
		int	2Fh		; free library CX
		or	dx,dx
		je	@@1
		jmp	@@2
@@1:
		mov	word ptr ds:[LIBRARY_HANDLE],cx
@@2:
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
		je	@@1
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
		jmp	@@2
@@1:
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
@@2:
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
		je	@@1
		push	word ptr ds:[REAL_HEAP+2]
		push	word ptr ds:[REAL_HEAP]
		push	word ptr ds:[REAL_HEAP_SIZE+2]
		push	word ptr ds:[REAL_HEAP_SIZE]
		call	YOMRESIZEREALHEAP
		xor	ax,ax
		push	ax
		call	EXPANDHEAP
		jmp	@@2
@@1:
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
@@2:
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
		jne	@@1
		inc	word ptr ds:[UNHOOKED]
		push	ds
		mov	ds,word ptr cs:OLD_INT_2F+2
		mov	dx,word ptr cs:OLD_INT_2F
		mov	ax,252Fh
		int	21h
		pop	ds
@@1:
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
		je	@@1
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
@@1:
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
		je	BOSS_REQUEST
		cmp	ax,0FB43h
		je	INT_2F_OLD

INT_2F_OLD:
		db	0EAh			; jmp far ptr: the old handler
OLD_INT_2F	dd	0
BOSS_REQUEST:
		push	ds
		push	ax
		mov	ax,YOM_DATA
		mov	ds,ax
		cmp	word ptr ds:[CLIENT_BUSY],0
		pop	ax
		pop	ds
		jne	@@1
		jmp	@@4
@@1:
		cmp	bx,2
		jne	@@2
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
@@2:
		cmp	bx,8
		jne	@@3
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
@@3:
		cmp	bx,9
		jne	@@4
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
@@4:
		cmp	bx,17h
		jne	NOT_RESERVE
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
NOT_RESERVE:
		cmp	bx,80h
		jne	@@1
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
		mov	word ptr es:[si+6],5357h	; 'WS'
		mov	si,ax
		call	SETERRORPROC
		call	SETCURJOB
		mov	ax,si
		pop	si
		pop	es
		iret
@@1:
		cmp	bx,81h
		jne	@@2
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
@@2:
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
		ja	@@2
		jb	@@1
		cmp	ax,word ptr ds:[TARGET_WINDOW+10]
		ja	@@2
		jb	@@1
		jmp	@@12
@@1:
		jmp	@@7
@@2:
		cld
		mov	cx,word ptr ds:[MOVE_COUNT+2]
		jcxz	@@4
@@3:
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
		loop	@@3
@@4:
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
		jcxz	@@5
		rep	movsw
@@5:
		jae	@@6
		movsb
@@6:
		mov	ax,YOM_DATA
		mov	ds,ax
		mov	es,ax
		jmp	@@12
@@7:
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
		jcxz	@@8
		rep	movsw
@@8:
		jae	@@9
		movsb
@@9:
		mov	ax,YOM_DATA
		mov	ds,ax
		mov	es,ax
		mov	cx,word ptr ds:[MOVE_COUNT+2]
		jcxz	@@11
@@10:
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
		loop	@@10
@@11:
		cld
@@12:
		pop	si
		pop	es
		ret

; Makes room for the block that BOSS wants (ES:SI: 1 word, then its size): grows or shrinks the extended heap.
RESIZE_BLOCK:
		mov	dx,word ptr ds:[BLOCK_SIZE+2]
		mov	ax,word ptr ds:[BLOCK_SIZE]
		cmp	dx,es:[si+4]
		jb	@@2
		ja	@@1
		cmp	ax,es:[si+2]
		jb	@@2
		ja	@@1
		ret
@@1:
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
		jmp	@@5
@@2:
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
		je	@@3
		add	ax,4000h
		adc	dx,0
@@3:
		cmp	dx,word ptr ds:[EXT_HEAP_SIZE+2]
		ja	@@4
		jb	@@5
		cmp	ax,word ptr ds:[EXT_HEAP_SIZE]
		jbe	@@5
@@4:
		xor	ax,ax
		push	es
		push	ax
		push	ax
		call	EXPANDMAINHEAP
		pop	es
		mov	word ptr es:[si+0Eh],1
		ret
@@5:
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
		mov	word ptr es:[si+8],4D59h	; 'YM'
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
