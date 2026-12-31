; TABLES.ASM: the stack, and the room for the tables.
	include	LINKER.INC
STACK_AREA	segment para stack 'STACK'
	db	20h dup (0)
STACK_LIMIT	label	byte	; FATAL M_LINKER_STACK_OVERFLOW when BP comes below this
	db	9E0h dup (0)
STACK_AREA	ends
TABLES_TEXT	segment para public 'TABLES'
TABLES_START	db	1AEh dup (0)
	db	1
	db	TABLES_SIZE-1AFh dup (0)
TABLES_TEXT	ends
	end
