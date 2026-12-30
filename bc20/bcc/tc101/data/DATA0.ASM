; Turbo C++ 1.01 TCC.EXE: DGROUP 0000h-0B41h, the data linked before the overlays.
; Written once from the original by a tool, then kept as source. Far pointers are the
; functions they point at; a word that may be a near pointer to data is still a number.
DGROUP		group	_DATA,_BSS,_BSSEND,_STACK
		extrn	PROGRAM_END:byte
		public	ACTIVE_HEAP,LAST_RESERVED_NAME,ENVIRONMENT_SEG
		public	ERRNO,EXPR_FLAGS,EXPR_OP_FLAGS
		public	HANDLE_RING_NEWEST,HANDLE_RING_TAG_CURSOR,HANDLE_RING_UNTAG_CURSOR
		public	HEAP_CPU_TYPE,HEAP_DESCRIPTOR_SEGMENTS,HEAP_END_SEG
		public	HEAP_SAVED_TOP_KEY,HEAP_START_SEG,NO_SOURCE_LOCATION
		public	OVERLAY_DATA_SIZE,OWNER_TAG_BITMAP,POINTER_TEXT
		public	PROGRAM_PSP,REAL_MINUS_ONE,REAL_ONE
		public	REAL_ZERO,RESERVED_NAME_TOKENS,STR_ASM
		public	STR_AVAILABLE_MEMORY,STR_BORLAND_C_VERSION_2_0,STR_C_7
		public	STR_C_8,STR_DO_WHILE,STR_FOR
		public	STR_FRIEND,STR_GOTO,STR_IF
		public	STR_OBJ,STR_STATIC_VARIABLES,STR_SWITCH
		public	STR_SYNTAX_IS_BCC_OPTIONS,STR_VIRTUAL,STR_WHILE
		public	SWAP_EXCHANGE_ALLOWED,SWAP_GROW_FILE_ALLOWED,TYPE_FLAGS
		public	WARNING_SWITCH_TABLE,_PSP
_DATA		segment para public 'DATA'
ACTIVE_HEAP	label	byte
ERRNO		label	byte
		db	6 dup (0)
HEAP_START_SEG	label	byte
		dw	seg PROGRAM_END
		db	0,0
		dw	seg PROGRAM_END
		db	0,0
HEAP_END_SEG	label	byte
		db	14 dup (0)
PROGRAM_PSP	label	byte
		db	0,0
ENVIRONMENT_SEG	label	byte
		db	0,0
_PSP		label	byte
		db	0,0
STR_BORLAND_C_VERSION_2_0	label	byte
		db	'Turbo C++  Version 1.01 Copyright (c) 1990 Borland Internati'
		db	'onal'
		db	0Dh,0Ah,0
STR_AVAILABLE_MEMORY	label	byte
		db	0Dh,0Ah,9
		db	'Available memory %ld'
		db	0Dh,0Ah,0
STR_SYNTAX_IS_BCC_OPTIONS	label	byte
		db	'Syntax is: TCC [ options ] file[s]     * = default; -x- = tu'
		db	'rn switch x off'
		db	0Dh,0Ah
		db	'  -1      80186/286 Instructions    -2      80286 Protected '
		db	'Mode Inst.'
		db	0Dh,0Ah
		db	'  -Ax     Disable extensions        -B      Compile via asse'
		db	'mbly'
		db	0Dh,0Ah
		db	'  -C      Allow nested comments     -Dxxx   Define macro'
		db	0Dh,0Ah
		db	'  -Exxx   Alternate Assembler name  -G      Generate for spe'
		db	'ed'
		db	0Dh,0Ah
		db	'  -Ixxx   Include files directory   -K      Default char is '
		db	'unsigned'
		db	0Dh,0Ah
		db	'  -Lxxx   Libraries directory       -M      Generate link ma'
		db	'p'
		db	0Dh,0Ah
		db	'  -N      Check stack overflow      -O      Optimize jumps'
		db	0Dh,0Ah
		db	'  -P      Force C++ compile         -Qxxx   Memory usage con'
		db	'trol'
		db	0Dh,0Ah
		db	'  -S      Produce assembly output   -Txxx   Set assembler op'
		db	'tion'
		db	0Dh,0Ah
		db	'  -Uxxx   Undefine macro            -Vx     Virtual table co'
		db	'ntrol'
		db	0Dh,0Ah
		db	'  -X      Suppress autodep. output  -Yx     Overlay control'
		db	0Dh,0Ah
		db	'  -Z      Optimize register usage   -a      Generate word al'
		db	'ignment'
		db	0Dh,0Ah
		db	'  -b    * Treat enums as integers   -c      Compile only'
		db	0Dh,0Ah
		db	'  -d      Merge duplicate strings   -exxx   Executable file '
		db	'name'
		db	0Dh,0Ah
		db	'  -fxx    Floating point options    -gN     Stop after N war'
		db	'nings'
		db	0Dh,0Ah
		db	'  -iN     Max. identifier length    -jN     Stop after N err'
		db	'ors'
		db	0Dh,0Ah
		db	'  -k      Standard stack frame      -lx     Set linker optio'
		db	'n'
		db	0Dh,0Ah
		db	'  -mx     Set Memory Model          -nxxx   Output file dire'
		db	'ctory'
		db	0Dh,0Ah
		db	'  -oxxx   Object file name          -p      Pascal calls'
		db	0Dh,0Ah
		db	'  -r    * Register variables        -u    * Underscores on e'
		db	'xterns'
		db	0Dh,0Ah
		db	'  -v      Source level debugging    -wxxx   Warning control'
		db	0Dh,0Ah
		db	'  -y      Produce line number info  -zxxx   Set segment name'
		db	's',0
STR_ASM		label	byte
		db	'.asm',0
STR_OBJ		label	byte
		db	'.obj',0
		db	0
		db	'$*$*$*',0
		db	7,9,0
		db	'YOM',0
HEAP_SAVED_TOP_KEY	label	byte
		db	0,0
HANDLE_RING_NEWEST	label	byte
		db	0,0
HANDLE_RING_TAG_CURSOR	label	byte
		db	50h,0
HANDLE_RING_UNTAG_CURSOR	label	byte
		db	0BFh,0
HEAP_DESCRIPTOR_SEGMENTS	label	byte
		db	16 dup (0)
OWNER_TAG_BITMAP	label	byte
		db	1
		db	31 dup (0)
HEAP_CPU_TYPE	label	byte
		db	0,0
SWAP_GROW_FILE_ALLOWED	label	byte
		db	1,0
SWAP_EXCHANGE_ALLOWED	label	byte
		db	0,0
OVERLAY_DATA_SIZE	label	byte
		db	0,0,0,0
		db	'friend',0
		db	'virtual',0
STR_C_7		label	byte
		db	'C++',0
STR_C_8		label	byte
		db	43h,0,0
NO_SOURCE_LOCATION	label	byte
		db	6 dup (0)
POINTER_TEXT	label	byte
		db	'pointer',0
STR_STATIC_VARIABLES	label	byte
		db	'static variables',0
STR_FRIEND	label	byte
		db	'friend',0
STR_VIRTUAL	label	byte
		db	'virtual',0
STR_GOTO	label	byte
		db	'Goto',0
STR_IF		label	byte
		db	49h,66h,0
STR_SWITCH	label	byte
		db	'Switch',0
STR_WHILE	label	byte
		db	'While',0
STR_DO_WHILE	label	byte
		db	'Do-while',0
STR_FOR		label	byte
		db	'For',0
EXPR_OP_FLAGS	label	byte
		db	4,4,4,4,4,4,4,4,2,0,2,0
		db	0,0,0,2,2,2,1,1,1,1,1,1
		db	1,1,1,1,1,8,8,8,8,8,8,0
		db	0,0,0,8,8
		db	7 dup (0)
		db	8,0,0,4,0,0,1,0,4,4
		db	5 dup (0)
		db	1,1,1,0,1,0,0,1,1,5,0,4
		db	0
TYPE_FLAGS	label	byte
		db	0,2,50h,1Dh,0,18h,10h,1Ch,0,18h,0,7
		db	0,2,0,3,0,14h,40h,19h,0,0,0,1Ch
		db	0,1Ch,0,1Ch,0,1Ch,0,1Ch,0,1Ch,0,1Ch
		db	0,1Ch,0,1Ch,0,1Ch,0,1Ch,40h,1Dh,40h,1Dh
		db	50h,1Dh,0,1Ch,0,1Ch,50h,1Dh,0,1Ch,0,1Ch
		db	0,1Ch,0,1Ch,0,18h,0,1Bh,0,1Ch,0,1Ch
		db	0,1Ch,0,1Ch,0,1Ch,0,1Ch,0,1Ch,0,1Ch
		db	40h,1Dh,60h,1Dh,40h,19h,40h,1Dh,40h,1Dh,0,18h
		db	0,1Ch,58h,19h,40h,19h,40h,19h,40h,19h,9,12h
		db	9,12h,9,12h,9,12h,9,12h,0Eh,1Ah,0Eh,1Ah
		db	0Eh,1Ah,0Eh,1Ah,0Eh,1Ah,0Eh,1Ah,0Eh,1Ah,0Eh,1Ah
		db	0Ah,1Ah,0Ah,1Ah,0Ah,1Ah,0Eh,1Ah,10h,30h,10h,30h
		db	10h,30h,0,30h,0Ah,1Ah,0Ah,1Ah,10h,30h,10h,30h
		db	10h,30h,10h,30h,10h,30h,10h,30h,10h,30h,10h,30h
		db	10h,30h,10h,30h,10h,30h,80h,3,80h,3,0,3
		db	0,3,80h,3,80h,3,80h,3,80h,3,0,7
		db	0,3,0,3,0,3,0,1,0,0,40h,19h
		db	0,4,40h,19h,0Ah,1Ah,40h,1Dh,9,12h,9,12h
		db	40h,1Dh,50h,19h,9,12h,20h,0,20h,0,20h,0
		db	40h,19h,9,12h
		db	28 dup (0)
WARNING_SWITCH_TABLE	label	byte
		db	'att'
		db	1
		db	'bbf',0
		db	'bdf'
		db	1
		db	'bei'
		db	1
		db	'scp'
		db	1
		db	'lin'
		db	1
		db	'lvc'
		db	1
		db	'lvc'
		db	1
		db	'lvc'
		db	1
		db	'lvc'
		db	1
		db	'ret'
		db	1
		db	'nci'
		db	1
		db	'inl'
		db	1
		db	'obi'
		db	1
		db	'ofp'
		db	1
		db	'ovl'
		db	1
		db	'pin',0
		db	'omf'
		db	1
		db	'pad',0
		db	'dcl'
		db	1
		db	'amb',0
		db	'amp',0
		db	'par'
		db	1
		db	'asc'
		db	1
		db	'asm',0
		db	'bgt'
		db	1
		db	'pro',0
		db	'pro',0
		db	'cln',0
		db	'cpt'
		db	1
		db	'def',0
		db	'rng'
		db	1
		db	'dup'
		db	1
		db	'pia'
		db	1
		db	'rvl'
		db	1
		db	'sig',0
		db	'nod',0
		db	'eff'
		db	1
		db	'aus'
		db	1
		db	'ill'
		db	1
		db	'sus'
		db	1
		db	'rch'
		db	1
		db	'rpt'
		db	1
		db	'stv',0
		db	'vrt'
		db	1
		db	'big'
		db	1
		db	'ucp',0
		db	'use',0
		db	'zdi'
		db	1
		db	'bcs'
		db	1
		db	'stu'
		db	1
		db	'ext'
		db	1
		db	'bfs'
		db	1
		db	'dpu'
		db	1
		db	'fdt'
		db	1
		db	'eas'
		db	1
		db	'hid'
		db	1
		db	'ncf'
		db	1
		db	'ncf'
		db	1,0,0,0,0
REAL_ZERO	label	byte
		db	10 dup (0)
REAL_ONE	label	byte
		db	7 dup (0)
		db	80h,0FFh,3Fh
REAL_MINUS_ONE	label	byte
		db	7 dup (0)
		db	80h,0FFh
EXPR_FLAGS	label	byte
		db	0BFh,1,21h,1,21h,1,21h,1,21h,2,2,2
		db	0,0Ch,18h,0Ch,0Ch,0,0,'@@',1
ifndef	IDE
		db	0
endif
RESERVED_NAME_TOKENS	label	byte
		db	0,0,81h,0,0,0,1,0,0,0,2,0
		db	0,0,3,0,0,0,4,0,0,0,5,0
		db	0,0,6,0,0,0,7,0,0,0,8,0
		db	0,0,9,0,0,0,0Bh,0,0,0,0Ch,0
		db	0,0,0Dh,0,0,0,0Eh,0,0,0,0Fh,0
		db	0,0,10h,0,0,0,11h,0,0,0,12h,0
		db	0,0,13h,0,0,0,14h,0,0,0,15h,0
		db	0,0,16h,0,0,0,17h,0,0,0,18h,0
		db	0,0,19h,0,0,0,1Ah,0,0,0,1Bh,0
		db	0,0,1Ch,0,0,0,1Dh,0,0,0,1Eh,0
		db	0,0,1Fh,0,0,0,20h,0,0,0,21h,0
		db	0,0,22h,0,0,0,23h,0,0,0,24h,0
		db	0,0,25h,0,0,0,26h,0,0,0,27h,0
		db	0,0,28h,0,0,0,29h,0,0,0,2Ah,0
		db	0,0,2Bh,0,0,0,2Ch,0,0,0,2Dh,0
		db	0,0,2Eh,0,0,0,2Fh,0,0,0,30h,0
		db	0,0,35h,0,0,0,36h,0,0,0,37h,0
		db	0,0,38h,0,0,0,39h,0,0,0,3Ah,0
		db	0,0,3Bh,0,0,0,3Ch,0,0,0,3Dh,0
		db	0,0,3Eh,0,0,0,3Fh,0,0,0,40h,0
		db	0,0,41h,0,0,0,42h,0,0,0,43h,0
		db	0,0,44h,0,0,0,45h,0,0,0,46h,0
		db	0,0,47h,0,0,0,48h,0,0,0,49h,0
		db	0,0,4Ah,0,0,0,4Bh,0,0,0,4Ch,0
		db	0,0,4Dh,0,0,0,4Eh,0,0,0,4Fh,0
		db	0,0,50h,0,0,0,51h,0,0,0,52h,0
		db	0,0,53h,0,0,0,54h,0,0,0,55h,0
		db	0,0,56h,0,0,0,58h,0,0,0,59h,0
		db	0,0,5Ah,0,0,0,5Bh,0,0,0,5Ch,0
		db	0,0,5Dh,0,0,0,5Eh,0,0,0,5Fh,0
		db	0,0,60h,0,0,0,61h,0,0,0,62h,0
		db	0,0,63h,0,0,0,64h,0,0,0,65h,0
		db	0,0,66h,0,0,0,67h,0,0,0,68h,0
		db	0,0,69h,0,0,0,6Ah,0,0,0,6Bh,0
		db	0,0,6Ch,0,0,0,6Dh,0,0,0,6Eh,0
		db	0,0,6Fh,0,0,0,70h,0,0,0,71h,0
		db	0,0,72h,0
LAST_RESERVED_NAME	label	byte
		db	0,0,73h,0
_DATA		ends
_BSS		segment word public 'BSS'
_BSS		ends
_BSSEND		segment byte public 'BSSEND'
_BSSEND		ends
_STACK		segment para stack 'STACK'
_STACK		ends
		end
