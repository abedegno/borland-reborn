; SEGORDER.ASM: the loader's assembler segments, declared empty in the order of the image, behind MAIN.C's code.  TLINK puts them
; where it meets them first.
	.286p
SERVER_DATA	segment byte public 'CODE'
SERVER_DATA	ends
ifdef	TLINKX
SERVER_TEXT	segment para public 'CODE'
else
SERVER_TEXT	segment byte public 'CODE'
endif
SERVER_TEXT	ends
PROGRAM_TEXT	segment byte public 'CODE'
PROGRAM_TEXT	ends
PROGRAM_PREFIX	segment para public 'CODE'
PROGRAM_PREFIX	ends
SERVER_BLOCK	segment para public 'CODE'
SERVER_BLOCK	ends
KERNEL_TEXT	segment para public 'CODE'
KERNEL_TEXT	ends
MEMORY_TEXT	segment byte public 'CODE'
MEMORY_TEXT	ends
DEBUGGER_TEXT	segment para public 'CODE'
DEBUGGER_TEXT	ends
HOOKS_TEXT	segment byte public 'CODE'
HOOKS_TEXT	ends
TRAP_LIST	segment para public 'CODE'
TRAP_LIST	ends
SERVER_TABLES	segment para public 'CODE'
SERVER_TABLES	ends
MEMORY_DATA	segment para public 'CODE'
MEMORY_DATA	ends
VDISK_HEADER	segment para public 'CODE'
VDISK_HEADER	ends
	end
