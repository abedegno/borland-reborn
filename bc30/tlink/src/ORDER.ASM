; ORDER.ASM: linked first; the segments, empty, in their order.
CODE0		segment para public 'CODE'
CODE0		ends
MESSAGES	segment para public 'MESSAGES'
MESSAGES	ends
STACK_AREA	segment para stack 'STACK'
STACK_AREA	ends
ONE_BYTE	segment para public 'ONE_BYTE'
		db	0
ONE_BYTE	ends
BUILTIN_TEXT	segment para public 'BUILTIN'
BUILTIN_TEXT	ends
DGROUP		group	_DATA, _BSS
_DATA		segment para public 'DATA'
_DATA		ends
_BSS		segment word public 'BSS'
_BSS		ends
TABLES_TEXT	segment para public 'TABLES'
TABLES_TEXT	ends
		end
