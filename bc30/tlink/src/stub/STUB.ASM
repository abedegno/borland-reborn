; STUB.ASM: Borland's "BOSS stub" 3.2: the DOS program at the front of the programs that run under
; BOSS, the DOS extender of Borland C++ 3.0 (TLINK, BCC, CPP, MAKE, TASMX, BC). DOS starts this program.
; It finds or loads a DPMI server, runs DPMILOAD.EXE, which stays in memory, and has it load the
; new-EXE part of the same file. If protected mode cannot be used, it can run the program with
; DOSLOAD.EXE or run a real-mode EXE instead. STUBOPT.ASM holds what differs from program to program.
	.286
	locals
	include	STUB.INC
	extrn	REAL_MODE_NAME:word, SET_STUB_OPTIONS:near
	public	STUB_OPTIONS

STACK_AREA	segment	word stack 'STACK'
	db	200 dup (0)
STACK_AREA	ends

; LOAD_AND_CALL's variables, from BP.
HEADER_BYTES	equ	-2Ch	; The size of the EXE header.
LOAD_SEGMENT	equ	-28h	; "Load overlay" block: where to load it,
RELOCATE_BY	equ	-26h	; and the segment to add at the relocations.
HEADER		equ	-24h	; The file's EXE header (EXE_HEADER).
FILE_BYTES	equ	-8	; The file's size.
IMAGE_BYTES	equ	-4	; The size of the program in it, without the header.

CODE_BEGIN
	dw	0
; LOAD_SERVER: run the DPMI server's file SERVER_PATH so that it stays in memory. AX = the options
; (STUB_OPTIONS), ES = this program's PSP. Returns AX = 0, 1 (this loader failed: not a 286, no
; memory, a file error) or the server's own error code. Far.
LOAD_SERVER:	push	cx
	push	dx
	push	si
	push	di
	mov	si, ax
	push	sp
	pop	ax
	cmp	ax, sp
	je	@@1
	mov	ax, 1
	jmp	@@2
@@1:	call	LOAD_AND_CALL
@@2:	pop	di
	pop	si
	pop	dx
	pop	cx
	retf
; LOAD_AND_CALL: the file loaded with DOS's "load overlay" (4B03h) into a block of its own, which is
; cut to the size of the image, and its entry point called with AX = the options and the segment of
; the block on the stack. The block is freed again when the server reports an error.
LOAD_AND_CALL:	enter	2Ch, 0
	push	bx
	push	cx
	push	ds
	push	es
	push	di
	mov	ax, cs
	mov	ds, ax
	mov	dx, offset SERVER_PATH
	mov	ax, 3D00h
	int	21h
	jae	@@1
	mov	ax, 1
	jmp	@@done
@@1:	mov	bx, ax
	lea	dx, [bp+HEADER]
	push	ss
	pop	ds
	mov	cx, 1Ch
	mov	ah, 3Fh
	int	21h
	jae	@@2
	mov	ah, 3Eh
	int	21h
	mov	ax, 1
	jmp	@@done
@@2:	mov	al, 2
	xor	cx, cx
	xor	dx, dx
	mov	ah, 42h
	int	21h
	jae	@@3
	mov	ah, 3Eh
	int	21h
	mov	ax, 1
	jmp	@@done
@@3:	mov	[bp+FILE_BYTES], ax
	mov	[bp+FILE_BYTES+2], dx
	mov	ah, 3Eh
	int	21h
	mov	ax, [bp+HEADER]
	cmp	ax, 5A4Dh
	je	@@4
	mov	ax, 1
	jmp	@@done
@@4:	mov	ax, [bp+HEADER.EXE_HEADER_SIZE]
	mov	dx, ax
	shl	ax, 4
	shr	dx, 0Ch
	mov	[bp+HEADER_BYTES], ax
	mov	[bp+HEADER_BYTES+2], dx
	mov	di, [bp+HEADER.EXE_LAST_PAGE]
	mov	ax, [bp+HEADER.EXE_PAGES]
	cmp	di, 0
	je	@@5
	dec	ax
@@5:	mov	dx, ax
	shl	ax, 9
	shr	dx, 7
	add	ax, di
	adc	dx, 0
	sub	ax, [bp+HEADER_BYTES]
	sbb	dx, [bp+HEADER_BYTES+2]
	mov	[bp+IMAGE_BYTES], ax
	mov	[bp+IMAGE_BYTES+2], dx
	mov	ax, [bp+FILE_BYTES]
	mov	dx, [bp+FILE_BYTES+2]
	sub	ax, [bp+HEADER_BYTES]
	sbb	dx, [bp+HEADER_BYTES+2]
	add	ax, 0Fh
	adc	dx, 0
	push	bx
	mov	bx, dx
	shr	ax, 4
	shr	dx, 4
	shl	bx, 0Ch
	or	ax, bx
	pop	bx
	inc	ax
	mov	bx, ax
	mov	ah, 48h
	int	21h
	jae	@@6
	mov	ax, 1
	jmp	@@done
@@6:	mov	[bp+LOAD_SEGMENT], ax
	mov	[bp+RELOCATE_BY], ax
	add	word ptr [bp+HEADER.EXE_START+2], ax
	mov	ax, cs
	mov	ds, ax
	mov	dx, offset SERVER_PATH
	mov	ax, ss
	mov	es, ax
	lea	bx, [bp+LOAD_SEGMENT]
	mov	ax, 4B03h
	int	21h
	jae	@@7
	mov	ax, 1
	jmp	@@done
@@7:	mov	ax, [bp+IMAGE_BYTES]
	mov	dx, [bp+IMAGE_BYTES+2]
	add	ax, 0Fh
	adc	dx, 0
	push	bx
	mov	bx, dx
	shr	ax, 4
	shr	dx, 4
	shl	bx, 0Ch
	or	ax, bx
	pop	bx
	inc	ax
	mov	bx, ax
	mov	es, [bp+LOAD_SEGMENT]
	mov	ah, 4Ah
	int	21h
	mov	ax, si
	push	es
	call	dword ptr [bp+HEADER.EXE_START]
	add	sp, 2
	cmp	ax, 0
	je	@@done
	push	ax
	mov	ah, 49h
	int	21h
	pop	ax
@@done:	pop	di
	pop	es
	pop	ds
	pop	cx
	pop	bx
	leave
	ret

; EXEC_BLOCK: the block for DOS's EXEC: environment, command line, two FCBs.
EXEC_BLOCK	dw	7 dup (0)
; EXEC_PATH: the loader or real-mode EXE to run. SERVER_PATH: the DPMI server's file.
EXEC_PATH	db	100 dup (0)
SERVER_PATH	db	100 dup (0)
; STUB_OPTIONS: the OPT_ bits. SET_STUB_OPTIONS adds the program's own ones.
STUB_OPTIONS	dw	OPT_DPMI16BI
SERVER_NEEDED	dw	0	; Not 0: SERVER_PATH must be loaded.
RUN_MODE	dw	RUN_DIRECT
LOADER_MODE	dw	0	; 1: protected mode (DPMILOAD), 0: real mode (DOSLOAD).
STUB_VERSION	dw	0	; For the loader: the main version number in the high byte.
M_SETBLOCK	db	13, 10, 'DOS SETBLOCK (4Ah) error '
M_SETBLOCK_CODE	db	0, 0, 0, 0, '$'
M_EXEC	db	13, 10, 'DOS EXEC (4Bh) error '
M_EXEC_CODE	db	0, 0, 0, 0, '$'
M_SERVER_READY	db	13, 10, 'DPMI server initialization complete$'
M_SERVER_ERROR	db	13, 10, 'DPMI server initialization error->$'
M_LOAD_ERROR	db	13, 10, 'Application load & execute error '
M_LOAD_ERROR_CODE	db	0, 0, 0, 0, '$'
; SERVER_ERRORS: the texts for the server's error codes 4001h to 4014h.
SERVER_ERRORS	dw	E_SETBLOCK, E_V86_NO_VCPI, E_NEEDS_386, E_UNKNOWN_MACHINE
	dw	E_BAD_ENVIRONMENT, E_PAGE_TABLES, E_A20_OFF, E_A20_ON
	dw	E_MODE_SWITCH, E_NO_MEMORY, E_NO_FRET, E_LINEAR_SPACE
	dw	E_SYSTEM_SPACE, E_KERNEL_HIGH, E_UNDEFINED, E_EXTENDER_HIGH
	dw	E_IDT_HIGH, E_CHAIN_TABLE, E_LOCKED_STACK, E_SWAPPING
E_SETBLOCK	db	'dies trying to shrink memory$'
E_V86_NO_VCPI	db	'v86 task without vcpi$'
E_NEEDS_386	db	'this kernel requires 386 (386)$'
E_UNKNOWN_MACHINE	db	'machine not in database$'
E_BAD_ENVIRONMENT	db	'bad environment params$'
E_PAGE_TABLES	db	'unable to initialize page tables (386)$'
E_A20_OFF	db	'bad info in machine database - A20 off param$'
E_A20_ON	db	'bad info in machine database - A20 on param$'
E_MODE_SWITCH	db	'bad info in machine database - switch param$'
E_NO_MEMORY	db	'not enough memory for PM init$'
E_NO_FRET	db	'cannot create fret (386)$'
E_LINEAR_SPACE	db	'unable to create linear address space (386)$'
E_SYSTEM_SPACE	db	'unable to init sys linear space (386)$'
E_KERNEL_HIGH	db	'unable to copy kernel to high memory$'
E_UNDEFINED	db	'undefined error$'
E_EXTENDER_HIGH	db	'unable to copy DOSX to high memory$'
E_IDT_HIGH	db	'unable to copy IDT to high memory$'
E_CHAIN_TABLE	db	'unable to create int chain table$'
E_LOCKED_STACK	db	'unable to create PM locked stack$'
E_SWAPPING	db	'unable to init swapping (386+)$'

; RUN_PROGRAM: the part that stays in memory (START ends here). The memory behind it is given back,
; the server is loaded if none is there, and then the program is run in the way RUN_MODE says.
RUN_PROGRAM:	mov	cx, offset PATH_BUFFER
	add	cx, 0Fh
	shr	cx, 4
	mov	ax, es
	mov	bx, cs
	sub	bx, ax
	add	bx, cx
	mov	ax, 4A00h
	int	21h
	jae	@@shrunk
	jmp	@@setblock_failed
@@shrunk:	cmp	SERVER_NEEDED, 0
	je	@@no_server
	mov	ax, STUB_OPTIONS
	nosmart	; (match: a real far call; TASM would make it "push cs" and a near call)
	call	far ptr LOAD_SERVER
	smart
	cmp	ax, 0
	je	@@server_ready
	jmp	@@server_failed
@@server_ready:	mov	dx, offset M_SERVER_READY
	call	SHOW_NOTE
@@no_server:	cmp	RUN_MODE, RUN_REAL_EXE
	jne	@@exec_loader
	jmp	@@real_mode_exe
; The loader (DPMILOAD or DOSLOAD) stays resident: its exit code must be 3xxh.
@@exec_loader:	cmp	RUN_MODE, RUN_DIRECT
	je	@@run
	push	es
	mov	ax, ds
	mov	es, ax
	mov	bx, offset EXEC_BLOCK
	mov	dx, offset EXEC_PATH
	mov	ax, 4B00h
	int	21h
	jae	@@loader_back
	jmp	@@exec_failed
@@loader_back:	mov	ax, 4D00h
	int	21h
	cmp	ax, 300h
	je	@@loaded
	jmp	EXIT
@@loaded:	pop	es
; The loader, now resident, runs this same file: DX = the options, SI = the stub's version.
@@run:	mov	ax, BOSS_SERVICE
	mov	bx, BOSS_LOAD_AND_RUN
	mov	cx, LOADER_MODE
	mov	dx, STUB_OPTIONS
	mov	si, STUB_VERSION
	int	2Fh
	cmp	ax, 0
	jne	@@finish
	mov	ax, dx
	cmp	ax, 0FFDBh
	je	@@failed
	mov	bx, offset M_LOAD_ERROR_CODE
	mov	dx, offset M_LOAD_ERROR
	call	SHOW_ERROR_CODE
	jmp	@@finish
@@failed:	mov	ax, 0FFh
@@finish:	cmp	RUN_MODE, RUN_DIRECT
	je	EXIT
	push	ax
	mov	ax, BOSS_SERVICE
	mov	bx, BOSS_UNLOAD
	mov	cx, LOADER_MODE
	int	2Fh
	pop	ax
	push	cs
	pop	ds
; EXIT: end the program with exit code AL.
EXIT	label	near
	and	ax, 0FFh
	or	ah, 4Ch
	int	21h
	hlt
; The real-mode EXE run in place of this file.
@@real_mode_exe:	push	es
	mov	ax, ds
	mov	es, ax
	mov	bx, offset EXEC_BLOCK
	mov	dx, offset EXEC_PATH
	mov	ax, 4B00h
	int	21h
	jae	EXIT
	jmp	@@exec_failed
; The server's error AX: codes above 4014h have no text.
@@server_failed:	push	ax
	mov	dx, offset M_SERVER_ERROR
	call	SHOW_ERROR
	pop	ax
	cmp	ax, 4014h
	jbe	@@known
	mov	dx, offset E_UNDEFINED
	jmp	@@show
@@known:	and	ax, 0FFFh
	dec	ax
	shl	ax, 1
	mov	si, offset SERVER_ERRORS
	add	si, ax
	mov	dx, [si]
@@show:	call	SHOW_ERROR
	mov	ax, 0FFEFh
	jmp	EXIT
@@setblock_failed:	mov	bx, offset M_SETBLOCK_CODE
	mov	dx, offset M_SETBLOCK
	call	SHOW_ERROR_CODE
	mov	ax, 0FFF0h
	jmp	EXIT
@@exec_failed:	mov	bx, offset M_EXEC_CODE
	mov	dx, offset M_EXEC
	call	SHOW_ERROR_CODE
	mov	ax, 0FFF1h
	jmp	EXIT
; SHOW_NOTE: print the text DX unless OPT_NO_NOTES is set.
SHOW_NOTE:	test	STUB_OPTIONS, OPT_NO_NOTES
	jne	@@1
	mov	ax, 900h
	int	21h
@@1:	ret
; SHOW_ERROR: print the text DX unless OPT_NO_ERRORS is set.
SHOW_ERROR:	test	STUB_OPTIONS, OPT_NO_ERRORS
	jne	@@1
	mov	ax, 900h
	int	21h
@@1:	ret
; SHOW_ERROR_CODE: print the text DX with AX put in as four hexadecimal digits at BX.
SHOW_ERROR_CODE:	push	bp
	pusha
	push	ax
	mov	bp, sp
	mov	di, bx
	mov	cx, 4
@@1:	mov	ax, [bp]
	and	ax, 0Fh
	add	ax, 30h
	cmp	ax, 39h
	jle	@@2
	add	ax, 7
@@2:	mov	dx, ax
	mov	[di+3], dl
	shr	word ptr [bp], 4
	dec	di
	loop	@@1
	pop	ax
	popa
	pop	bp
	call	SHOW_ERROR
	ret

; From here on the memory is given back before the program is run.
PATH_BUFFER	db	100 dup (0)
PATH_VARIABLE	db	'PATH='
PATH_START	dw	0	; The place of PATH's value in the environment (0: not looked for yet),
PATH_NEXT	dw	0	; and of the next directory in it.
PROGRAM_PATH_POS dw	0	; The place of the program's own path, or 0.
WANTED_NAME	dw	0	; The file name FIND_FILE looks for.
NE_FLAGS	dw	0	; The flags word of this file's new-EXE header.
DPMI16BI_NAME	db	'dpmi16bi.ovl', 0
DPMI32BI_NAME	db	'dpmi32bi.ovl', 0
DPMI32VM_NAME	db	'dpmi32vm.ovl', 0
DPMILOAD_NAME	db	'dpmiload.exe', 0
DOSLOAD_NAME	db	'dosload.exe', 0
CPU_KIND	dw	CPU_8086
OLD_INT6	dd	0
M_BANNER	db	13, 10, 'BOSS Stub Version 3.2  Copyright (c) 1990, 1991 Borland International(****)', 13, 10, '$'
; The stub's mark: its version and name. DPMIRES.EXE has the build number 30.
	db	' $*$*$*', 0
	db	33	; The build,
VERSION_MINOR	db	2	; and the version: 3.2.
	db	3
	db	'BOSS STUB', 0
M_NO_DOSLOAD	db	13, 10, 'Failed to locate real mode loader (DOSLOAD.EXE)$'
M_NO_DPMILOAD	db	13, 10, 'Failed to locate protected mode loader (DPMILOAD.EXE)$'
M_READ_ERROR	db	13, 10, 'EXE file read error$'
M_DPMI_RESIDENT	db	13, 10, 'DPMI services resident$'
M_NO_DPMI16BI	db	13, 10, 'Failed to locate DPMI server (DPMI16BI.OVL)$'
M_NO_DPMI32BI	db	13, 10, 'Failed to locate DPMI server (DPMI32BI.OVL)$'
M_NO_DPMI32VM	db	13, 10, 'Failed to locate DPMI server (DPMI32VM.OVL)$'
M_NO_PROTMODE_CPU	db	13, 10, 'Hardware does not support protected mode$'
M_PROTMODE_ONLY	db	13, 10, 'EXE runs in protected mode only$'
M_REAL_MODE_EXE	db	13, 10, 'Running real mode EXE$'
M_NO_REAL_MODE_EXE	db	13, 10, 'Failed to locate real mode EXE$'

; START: the program's entry. Find out what can run it: a DPMI server that is there already, or
; DPMI32VM, DPMI32BI or DPMI16BI (the first one allowed and found), with DPMILOAD; otherwise the
; real-mode loader DOSLOAD or a real-mode EXE.
START:	mov	ax, STACK_AREA
	mov	ss, ax
	mov	ax, 0C8h
	mov	sp, ax
	mov	ax, ds
	mov	es, ax
	push	cs
	pop	ds
	mov	ax, word ptr VERSION_MINOR
	and	ax, 0FF00h
	mov	STUB_VERSION, ax
	call	SET_STUB_OPTIONS
	mov	dx, offset M_BANNER
	call	SHOW_NOTE
	call	FIND_CPU_KIND
	call	CAN_USE_PROTMODE
	jae	@@protmode
	jmp	@@no_protmode
@@protmode:	call	IS_DPMI_RESIDENT
	jae	@@server_known
	call	FIND_SERVER
	jae	@@server_found
	jmp	@@no_protmode
@@server_found:	inc	SERVER_NEEDED
	mov	di, offset SERVER_PATH
	call	COPY_FOUND_PATH
@@server_known:	mov	LOADER_MODE, 1
	call	IS_LOADER_RESIDENT
	jae	@@found
	mov	si, offset DPMILOAD_NAME
	call	FIND_FILE
	jae	@@dpmiload_found
	mov	RUN_MODE, RUN_NO_LOADER
	mov	SERVER_NEEDED, 0
	jmp	@@no_protmode
@@dpmiload_found:	mov	di, offset EXEC_PATH
	call	COPY_FOUND_PATH
	mov	RUN_MODE, RUN_LOADER
@@found:	jmp	@@go
@@no_protmode:	call	CAN_RUN_IN_REAL_MODE
	jae	@@real_mode
	cmp	RUN_MODE, RUN_NO_LOADER
	jne	@@no_server_file
	mov	dx, offset M_NO_DPMILOAD
	call	SHOW_ERROR
	jmp	EXIT
@@no_server_file:	mov	dx, offset M_NO_DPMI16BI
	call	SHOW_ERROR
	jmp	EXIT
@@real_mode:	cmp	RUN_MODE, RUN_REAL_EXE
	je	@@go
	mov	LOADER_MODE, 0
	call	IS_LOADER_RESIDENT
	jae	@@go
	mov	si, offset DOSLOAD_NAME
	call	FIND_FILE
	jae	@@dosload_found
	mov	dx, offset M_NO_DOSLOAD
	call	SHOW_ERROR
	jmp	EXIT
@@dosload_found:	mov	di, offset EXEC_PATH
	call	COPY_FOUND_PATH
	mov	RUN_MODE, RUN_LOADER
@@go:	call	FILL_EXEC_BLOCK
	jmp	RUN_PROGRAM
; FIND_CPU_KIND: CPU_KIND = CPU_8086 (push sp stores the new SP), CPU_286 or CPU_386 (an instruction
; of the 386 does not cause interrupt 6).
FIND_CPU_KIND:	push	sp
	pop	ax
	cmp	ax, sp
	je	@@1
	mov	CPU_KIND, CPU_8086
	jmp	@@3
@@1:	mov	CPU_KIND, CPU_386
	call	HOOK_INVALID_OPCODE
	.386
	xor	eax, eax
	.286
	jmp	@@2
; INVALID_OPCODE: interrupt 6 while CPU_KIND is found: a 286. The return address is dropped.
INVALID_OPCODE	label	near
	mov	CPU_KIND, CPU_286
	add	sp, 6
@@2:	call	UNHOOK_INVALID_OPCODE
@@3:	ret
; HOOK_INVALID_OPCODE: interrupt 6 set to INVALID_OPCODE, the old vector kept in OLD_INT6.
HOOK_INVALID_OPCODE:	push	es
	mov	ax, 3500h
	or	ax, 6
	int	21h
	mov	word ptr OLD_INT6+2, es
	mov	word ptr OLD_INT6, bx
	pop	es
	mov	ax, 2500h
	or	ax, 6
	mov	dx, offset INVALID_OPCODE
	push	ds
	push	cs
	pop	ds
	int	21h
	pop	ds
	ret
; UNHOOK_INVALID_OPCODE: the old vector of interrupt 6 set again.
UNHOOK_INVALID_OPCODE:	mov	ax, 2500h
	or	ax, 6
	mov	dx, word ptr OLD_INT6
	push	ds
	mov	ds, word ptr OLD_INT6+2
	int	21h
	pop	ds
	ret
; CAN_USE_PROTMODE: carry set if the CPU is an 8086, if interrupt 2Fh with AX = 0FB43h, BX = 100h
; changes AX (a program that wants no protected mode), or with OPT_NO_PROTMODE.
CAN_USE_PROTMODE:	cmp	CPU_KIND, CPU_8086
	jne	@@2
	mov	dx, offset M_NO_PROTMODE_CPU
	call	SHOW_NOTE
@@1:	stc
	ret
@@2:	mov	ax, BOSS_ENVIRONMENT
	mov	bx, 100h
	int	2Fh
	cmp	ax, BOSS_ENVIRONMENT
	je	@@3
	jmp	@@1
@@3:	test	STUB_OPTIONS, OPT_NO_PROTMODE
	je	@@4
	jmp	@@1
@@4:	clc
	ret
; IS_DPMI_RESIDENT: carry clear if a DPMI host answers (interrupt 2Fh, AX = 1687h).
IS_DPMI_RESIDENT:	push	es
	mov	ax, 1687h
	int	2Fh
	cmp	ax, 0
	pop	es
	jne	@@1
	mov	dx, offset M_DPMI_RESIDENT
	call	SHOW_NOTE
	clc
	ret
@@1:	stc
	ret
; FIND_SERVER: look for the servers the options and the CPU allow. Carry set if none is found.
FIND_SERVER:	cmp	CPU_KIND, CPU_286
	je	@@4
	test	STUB_OPTIONS, OPT_DPMI32VM
	jne	@@1
	jmp	@@2
@@1:	mov	si, offset DPMI32VM_NAME
	call	FIND_FILE
	jae	@@6
	mov	dx, offset M_NO_DPMI32VM
	call	SHOW_NOTE
	stc
@@2:	test	STUB_OPTIONS, OPT_DPMI32BI
	jne	@@3
	jmp	@@4
@@3:	mov	si, offset DPMI32BI_NAME
	call	FIND_FILE
	jae	@@6
	mov	dx, offset M_NO_DPMI32BI
	call	SHOW_NOTE
	stc
@@4:	test	STUB_OPTIONS, OPT_DPMI16BI
	jne	@@5
	stc
	jmp	@@6
@@5:	mov	si, offset DPMI16BI_NAME
	call	FIND_FILE
	jae	@@6
	mov	dx, offset M_NO_DPMI16BI
	call	SHOW_NOTE
	stc
@@6:	ret
; FIND_FILE: look for the file name SI beside the program, in the current directory and in the
; directories of PATH. Carry clear: found, its path is in PATH_BUFFER.
FIND_FILE:	mov	WANTED_NAME, si
	cmp	PROGRAM_PATH_POS, 0
	jne	@@1
	call	FIND_PROGRAM_PATH
@@1:	call	COPY_PROGRAM_DIRECTORY
	call	APPEND_WANTED_NAME
	mov	ax, 3D00h
	mov	dx, offset PATH_BUFFER
	int	21h
	jb	@@2
	jmp	@@6
@@2:	mov	di, offset PATH_BUFFER
	call	APPEND_WANTED_NAME
	mov	ax, 3D00h
	mov	dx, offset PATH_BUFFER
	int	21h
	jb	@@3
	jmp	@@6
@@3:	cmp	PATH_START, 0
	jne	@@4
	call	FIND_PATH_VARIABLE
@@4:	mov	ax, es
	mov	ax, es:[PSP_ENVIRONMENT]
	mov	ax, PATH_START
	mov	PATH_NEXT, ax
@@5:	call	NEXT_PATH_DIRECTORY
	jb	@@7
	call	APPEND_WANTED_NAME
	mov	ax, 3D00h
	mov	dx, offset PATH_BUFFER
	int	21h
	jae	@@6
	jmp	@@5
@@6:	mov	bx, ax
	mov	ax, 3E00h
	int	21h
	clc
	ret
@@7:	stc
	ret
; FIND_PROGRAM_PATH: PROGRAM_PATH_POS = the place of the program's path behind the environment.
FIND_PROGRAM_PATH:	push	es
	mov	dx, es:[PSP_ENVIRONMENT]
	mov	es, dx
	sub	si, si
@@1:	mov	ax, es:[si]
	cmp	ax, 0
	je	@@2
	inc	si
	jmp	@@1
@@2:	inc	si
	inc	si
	inc	si
	inc	si
	mov	PROGRAM_PATH_POS, si
	pop	es
	ret
; COPY_PROGRAM_DIRECTORY: the program's directory to PATH_BUFFER; DI = its end.
COPY_PROGRAM_DIRECTORY:	push	es
	mov	dx, es:[PSP_ENVIRONMENT]
	mov	es, dx
	mov	si, PROGRAM_PATH_POS
	mov	di, offset PATH_BUFFER
	mov	cx, 1
@@1:	mov	al, es:[si]
	cmp	al, 0
	je	@@2
	mov	[di], al
	inc	si
	inc	di
	inc	cx
	jmp	@@1
@@2:	dec	di
	mov	al, [di]
	cmp	al, 5Ch
	je	@@3
	cmp	al, 2Fh
	je	@@3
	loop	@@2
@@3:	inc	di
	pop	es
	ret
; FIND_PATH_VARIABLE: PATH_START = the place of PATH's value. Carry set if there is no PATH.
FIND_PATH_VARIABLE:	push	es
	mov	ax, es
	mov	dx, es:[PSP_ENVIRONMENT]
	mov	es, dx
	sub	di, di
@@1:	mov	si, offset PATH_VARIABLE
	mov	cx, 5
	repe	cmpsb
	je	@@4
@@2:	cmp	byte ptr es:[di], 0
	je	@@3
	inc	di
	jmp	@@2
@@3:	inc	di
	cmp	byte ptr es:[di], 0
	jne	@@1
	pop	es
	stc
	ret
@@4:	mov	PATH_START, di
	pop	es
	clc
	ret
; NEXT_PATH_DIRECTORY: the next directory of PATH to PATH_BUFFER; DI = its end. Carry set at the end.
NEXT_PATH_DIRECTORY:	push	es
	mov	dx, es:[PSP_ENVIRONMENT]
	mov	es, dx
	mov	si, PATH_NEXT
	mov	di, offset PATH_BUFFER
	cmp	byte ptr es:[si], 0
	je	@@5
@@1:	mov	al, es:[si]
	cmp	al, 3Bh
	je	@@2
	cmp	al, 0
	je	@@3
	mov	[di], al
	inc	si
	inc	di
	jmp	@@1
@@2:	inc	si
@@3:	cmp	byte ptr [di-1], 5Ch
	je	@@4
	mov	byte ptr [di], 5Ch
	inc	di
@@4:	mov	PATH_NEXT, si
	pop	es
	clc
	ret
@@5:	pop	es
	stc
	ret
; APPEND_WANTED_NAME: the name WANTED_NAME put at DI.
APPEND_WANTED_NAME:	mov	si, WANTED_NAME
@@1:	mov	al, [si]
	cmp	al, 0
	je	@@2
	mov	[di], al
	inc	si
	inc	di
	jmp	@@1
@@2:	mov	byte ptr [di], 0
	ret
; COPY_FOUND_PATH: PATH_BUFFER copied to DI.
COPY_FOUND_PATH:	mov	si, offset PATH_BUFFER
	xor	ax, ax
@@1:	mov	al, [si]
	mov	[di], al
	cmp	ax, 0
	je	@@2
	inc	di
	inc	si
	jmp	@@1
@@2:	ret
; IS_LOADER_RESIDENT: carry clear if the loader for LOADER_MODE is in memory.
IS_LOADER_RESIDENT:	mov	ax, BOSS_SERVICE
	mov	bx, BOSS_IS_RESIDENT
	mov	cx, LOADER_MODE
	int	2Fh
	or	bx, bx
	je	@@1
	stc
	ret
@@1:	clc
	ret
; CAN_RUN_IN_REAL_MODE: carry clear if this file can run in real mode (NEF_PROTMODE_ONLY is not set in
; its header and OPT_PROTMODE_ONLY is off), or if OPT_REAL_MODE_EXE is set and that EXE is found;
; RUN_MODE is then RUN_REAL_EXE.
CAN_RUN_IN_REAL_MODE:	test	STUB_OPTIONS, OPT_PROTMODE_ONLY
	je	@@1
	jmp	@@2
@@1:	call	COPY_PROGRAM_PATH
	call	READ_NE_FLAGS
	jb	@@5
	mov	ax, NE_FLAGS
	test	ax, 8
	jne	@@2
	clc
	ret
@@2:	test	STUB_OPTIONS, OPT_REAL_MODE_EXE
	je	@@4
	mov	si, REAL_MODE_NAME
	call	FIND_FILE
	jae	@@3
	mov	dx, offset M_PROTMODE_ONLY
	call	SHOW_ERROR
	mov	dx, offset M_NO_REAL_MODE_EXE
	call	SHOW_ERROR
	jmp	@@4
@@3:	mov	di, offset EXEC_PATH
	call	COPY_FOUND_PATH
	mov	RUN_MODE, RUN_REAL_EXE
	mov	dx, offset M_REAL_MODE_EXE
	call	SHOW_NOTE
	clc
	ret
@@4:	stc
	ret
; (carry is still set from READ_NE_FLAGS)
@@5:	mov	ax, 0FFFFh
	ret
; COPY_PROGRAM_PATH: the program's own path to PATH_BUFFER.
COPY_PROGRAM_PATH:	push	es
	mov	dx, es:[PSP_ENVIRONMENT]
	mov	es, dx
	sub	si, si
@@1:	mov	ax, es:[si]
	cmp	ax, 0
	je	@@2
	inc	si
	jmp	@@1
@@2:	inc	si
	inc	si
	inc	si
	inc	si
	mov	di, offset PATH_BUFFER
@@3:	mov	al, es:[si]
	cmp	al, 0
	je	@@4
	mov	[di], al
	inc	si
	inc	di
	inc	cl
	jmp	@@3
@@4:	mov	byte ptr [di], 0
	pop	es
	ret
; READ_NE_FLAGS: NE_FLAGS and AX = the flags word of this file's new-EXE header. Carry set after a
; message if the file cannot be read.
READ_NE_FLAGS:	mov	dx, offset PATH_BUFFER
	mov	ax, 3D00h
	int	21h
	jb	@@2
	mov	bx, ax
	mov	cx, 40h
	mov	dx, offset PATH_BUFFER
	mov	ax, 3F00h
	int	21h
	jb	@@1
	mov	cx, word ptr PATH_BUFFER+EXE_NEW_HEADER+2
	mov	dx, word ptr PATH_BUFFER+EXE_NEW_HEADER
	add	dx, 0Ch
	adc	cx, 0
	mov	ax, 4200h
	int	21h
	jb	@@1
	mov	cx, 2
	mov	dx, offset NE_FLAGS
	mov	ax, 3F00h
	int	21h
	jb	@@1
	mov	ax, 3E00h
	int	21h
	mov	ax, NE_FLAGS
	clc
	ret
@@1:	mov	ax, 3E00h
	int	21h
@@2:	mov	dx, offset M_READ_ERROR
	call	SHOW_ERROR
	stc
	ret
; FILL_EXEC_BLOCK: the block for DOS's EXEC: this program's environment, command line and FCBs.
FILL_EXEC_BLOCK:	mov	ax, es:[PSP_ENVIRONMENT]
	mov	word ptr EXEC_BLOCK, ax
	mov	word ptr EXEC_BLOCK+4, es
	mov	word ptr EXEC_BLOCK+2, 80h
	mov	word ptr EXEC_BLOCK+8, es
	mov	word ptr EXEC_BLOCK+6, 5Ch
	mov	word ptr EXEC_BLOCK+12, es
	mov	word ptr EXEC_BLOCK+10, 6Ch
	ret
CODE_END
	end	START
