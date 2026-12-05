	.286
	locals
	include	DGROUP.INC
CODE0	segment byte public 'CODE'
CODE0	ends
DATA	segment byte public 'DATA'
DATA	ends
BSS	segment byte public 'BSS'
BSS	ends
DGROUP	group	DATA,BSS
	public	DATA_START
	public	STACK_AREA
	extrn	LIST_INIT:far
	extrn	SYMBOLS_INIT:far

; DATA: TASM's initialized data (DGROUP from offset 1). Each DGROUP.INC name heads the bytes from
; its offset up to the next name; text is written as strings. Data the code reaches only through
; immediate offsets (most messages and tables) has no name of its own yet.
DATA	segment byte public 'DATA'
DATA_START	db	0, 0, 0, '$*$*$*', 4, 12h, 5, 2, 'TURBOASSEMBLER', 0

; EXIT_CODE (DGROUP:1Dh): The worst error level so far, given to DOS when TASM exits.
	db	0	;@15F7D

; ASSEMBLY_FAILED (DGROUP:1Eh): Set when an assembly stops with a fatal error; the offset is also a source record link field.
	db	0	;@15F7E

; SOURCE_FILE_COUNT (DGROUP:1Fh): The number of source files still to assemble from the command line.
	db	0, 0	;@15F7F

; LISTING_FILE_COUNT (DGROUP:21h): The number of queued files that asked for a listing file.
	db	0, 0, '.ASM', 0, '.OBJ', 0, '.EXE', 0, 'NUL', 0	;@15F81

; READING_CONFIG_FILE (DGROUP:36h): Set while TASM.CFG is read, so a missing file is not an error.
	db	0, 2Ah, 0, '.OBJ', 0, '*.XRF', 0, 0, '.LST', 0, '.XRF', 0, 'NOWARN    ', 0, 0	;@15F96
	db	'ICGPRO*.LST', 0, 'Turbo Assembler  Version 2.51', 0, ' equ <', 0, 3Eh, 0, ' equ <>', 0

; CONSOLE_FLAGS (DGROUP:96h): Bit 1 when the banner is printed and bit 2 when the file names line is printed.
	db	0, 0	;@15FF6

; FILES_ASSEMBLED (DGROUP:98h): The count of files assembled for the final totals.
	db	0, 0	;@15FF8

; TOTAL_ERRORS (DGROUP:9Ah): The errors of all files added up for the final totals.
	db	0, 0	;@15FFA

; TOTAL_WARNINGS (DGROUP:9Ch): The warnings of all files added up for the final totals.
	db	0, 0	;@15FFC

; TOTAL_FATAL_ERRORS (DGROUP:9Eh): The count of fatal errors for the final totals.
	db	0, 0	;@15FFE

; SOURCE_NAME_PTR (DGROUP:0A0h): Points at the name of the file being assembled, or zero between files.
	db	0, 0, '  Copyright (c) 1988, 1991 Borland International', 0Dh, 0Ah, 0	;@16000
	db	'**Fatal** Error occurred in ', 0, 0Dh, 0Ah, 0, '  to  ', 0, 'Assembling file:   ', 0
	db	'Files assembled:  ', 0, '   Fatal errors:  ', 0, '   Errors:  ', 0, '   Warnings:  ', 0
	db	'Error messages:    ', 0, 0Dh, 0Ah, 'Warning messages:  ', 0, 0Dh, 0Ah
	db	'Passes:            ', 0, 0Dh, 0Ah, 'Remaining memory:  ', 0, ' bytes', 0Dh, 0Ah, 0, 6Bh
	db	0Dh, 0Ah, 0, 'None', 0, ':  ', 0

; FATAL_MESSAGE_TABLE (DGROUP:1BEh): The fatal error messages indexed by the fatal error number.
	db	0DAh, 1, 22h, 3, 0FFh, 1, 1Fh, 2, 20h, 2, 21h, 2, 64h, 2, 8Ah, 2	;@1611E
	db	0DAh, 1, 0AEh, 2, 0CFh, 2, 0D0h, 2, 0EEh, 2, 0F3h, 2, '**Fatal** Internal undefined error'
	db	0Dh, 0Ah, 0, '**Fatal** Out of string space', 0Dh, 0Ah, 0, 0, 0
	db	'**Fatal** File was changed or deleted while assembly in prog', 'ress', 0Dh, 0Ah, 0
	db	'**Fatal** Error writing object file', 0Dh, 0Ah, 0, '**Fatal** Error writing list file'
	db	0Dh, 0Ah, 0, '**Fatal** Too many errors found', 0Dh, 0Ah, 0, '**Fatal** Out of hash space'
	db	0Dh, 0Ah, 0, 5Eh, 43h, 0Dh, 0Ah, 0, '**Fatal** Error writing cross-reference file', 0Dh
	db	0Ah, 0, '**Fatal** Out of memory', 0Dh, 0Ah, 0, ' ,;=+/+;[]|<>=,', 0, 24h, 39h, 0, 1, 3Ch
	db	2, 38h, 39h, 0, 1, 60h, 0, 42h, 39h, 0, 1, 60h, 0, 2Eh, 39h, 0
	db	1, 50h, 2, 0FFh, 0FFh, 0F2h, 38h, 6, 0, 1, 1, 0FCh, 38h, 6, 0, 5
	db	1, 6, 39h, 8, 0

; LIST_OFFSET_FIELD_WIDTH (DGROUP:376h): Width of the listing's offset column, 4 or 8 digits for 32 bit code.
	db	0, 2, 10h, 39h, 0, 14h, 15h, 2, 1Ah, 39h, 80h, 2	;@162D6

; LIST_SOURCE_FIELD_WIDTH (DGROUP:382h): Width of the listing's source text column, made smaller with wide offsets.
	db	0, 0, 56h, 39h, 0, 1, 60h, 0, 0FFh, 0FFh, 10h, 39h, 0, 14h, 15h, 2	;@162E2
	db	1Ah, 39h, 80h, 2, 60h, 2, 4Ch, 39h, 0, 4, 0, 1, 0FFh, 0FFh, 1Ah, 39h
	db	80h, 2

; SYMTAB_NAME_FIELD_WIDTH (DGROUP:3A4h): Width of the name column in the listing's symbol table.
	db	60h, 2, 0FFh, 0FFh, 0, 1, 72h, 2, 73h, 6Fh, 2, 73h, 72h, 1, 73h, 1	;@16304
	db	72h, 1, 72h, 0, 0, 1, 65h, 2, 73h, 6Fh, 2, 73h, 65h, 1, 73h, 1
	db	65h, 1, 65h, 0, 1Ah, 39h, 4Ch, 2, 20h, 11h, 10h, 39h, 90h, 1, 28h, 1Eh
	db	4Ch, 39h, 0FFh, 0FFh, 5, 14h, 1Ah, 39h, 0FAh, 0, 20h, 14h, 10h, 39h, 0FFh, 0FFh
	db	4, 20h, 2, 0, 0BEh, 14h, 92h, 10h, 3, 0, 0C9h, 14h, 0AFh, 11h, 0Dh, 0
	db	0DDh, 14h, 0EAh, 11h, 6, 0, 0F1h, 14h, 95h, 10h, 76h, 4, 0AFh, 5, 0B7h, 5
	db	7Bh, 4, 83h, 4, 0BFh, 5, 93h, 4, 9Ch, 4, 0A5h, 4, 93h, 4, 93h, 4
	db	0AEh, 4, 0B7h, 4, 0, 0, 1Ch, 14h, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 59h, 14h, 49h, 14h, 0, 0, 0, 0, 7Ah, 14h, 0, 0
	db	0F0h, 13h, 0C7h, 13h, 0, 0, 0A7h, 5, 0AFh, 5, 0B7h, 5, 0BFh, 5, 0C7h, 5
	db	0CFh, 5, 0D7h, 5, 0DFh, 5, 0E7h, 5, 0EFh, 5, 0F7h, 5, 'Page ', 0, '(More Errors...)', 0
	db	'16  ', 0, '32  ', 0, '    ', 0, ' AT ', 0, 'Para   ', 0, 'Page   ', 0, 'Virt   ', 0
	db	'none    ', 0, 'Memory  ', 0, 'Public  ', 0, 'Stack   ', 0, 'Common  ', 0, 'Group', 0
	db	'Symbol Name', 0, 'Macro Name', 0, 'Groups & Segments', 0, 'Structure Name', 0
	db	'Record Name', 0, 'Type   Value', 0, 'Type  Offset', 0, 'Width Shift', 0
	db	'Bit Size Align  Combine Class', 0, 'Cref (defined at #)', 0, 'Symbol Table', 0
	db	'Error Summary', 0, '----', 0, '---- Extern ', 0, 'Text   ', 0, 'Alias  ', 0, 'Abs    ', 0
	db	'NoType ', 0, 'Byte   ', 0, 'Word   ', 0, 'Dword  ', 0, 'Qword  ', 0, 'Pword  ', 0
	db	'Tbyte  ', 0, 'Short  ', 0, 'Near   ', 0, 'Far    ', 0, 'Struct ', 0, 'Number ', 0, 0

; TYPE_SIZE_TABLE (DGROUP:608h): The size in bytes of each type code.
	db	0, 1, 2, 4, 8, 6, 0Ah, 1, 2, 4	;@16568

; DEBUG_TYPE_INDEXES (DGROUP:612h): The debug type index of each basic type code.
	db	1, 0, 8, 0, 0Ah, 0, 0Ch, 0, 16h, 0, 18h, 0, 17h, 0, 19h, 0	;@16572
	db	19h, 0, 1Ah, 0, 1, 0, 8, 0, 0Ah, 0, 0Ch, 0, 16h, 0, 18h, 0
	db	17h, 0, 1Bh, 0, 1Bh, 0, 1Ch, 0, 1, 0, 8, 0, 0Ah, 0, 0Ch, 0
	db	16h, 0, 18h, 0, 17h, 0, 1Dh, 0, 1Dh, 0, 1Eh, 0, 0, 0CAh, 9Ah, 3Bh
	db	0, 0E1h, 0F5h, 5, 80h, 96h, 98h, 0, 40h, 42h, 0Fh, 0, 0A0h, 86h, 1, 0
	db	10h, 27h, 0, 0, 0E8h, 3, 0, 0, 64h, 0, 0, 0, 0Ah, 0, 0, 0
	db	1, 0, 0, 0, 0, 0, 0, 10h, 0, 0, 0, 1, 0, 0, 10h, 0
	db	0, 0, 1, 0, 0, 10h, 0, 0, 0, 1, 0, 0, 10h, 0, 0, 0
	db	1, 0, 0, 0, 0, 0, 0, 40h, 0, 0, 0, 8, 0, 0, 0, 1
	db	0, 0, 20h, 0, 0, 0, 4, 0, 0, 80h, 0, 0, 0, 10h, 0, 0
	db	0, 2, 0, 0, 40h, 0, 0, 0, 8, 0, 0, 0, 1, 0, 0, 0
	db	0, 0, 0, 80h, 0, 0, 0, 40h, 0, 0, 0, 20h, 0, 0, 0, 10h
	db	0, 0, 0, 8, 0, 0, 0, 4, 0, 0, 0, 2, 0, 0, 0, 1
	db	0, 0, 80h, 0, 0, 0, 40h, 0, 0, 0, 20h, 0, 0, 0, 10h, 0
	db	0, 0, 8, 0, 0, 0, 4, 0, 0, 0, 2, 0, 0, 0, 1, 0
	db	0, 80h, 0, 0, 0, 40h, 0, 0, 0, 20h, 0, 0, 0, 10h, 0, 0
	db	0, 8, 0, 0, 0, 4, 0, 0, 0, 2, 0, 0, 0, 1, 0, 0
	db	80h, 0, 0, 0, 40h, 0, 0, 0, 20h, 0, 0, 0, 10h, 0, 0, 0
	db	8, 0, 0, 0, 4, 0, 0, 0, 2, 0, 0, 0, 1, 0, 0, 0
	db	2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 2, 2
	db	2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
	db	2, 8, 40h, 8, 80h, 80h, 80h, 40h, 8, 8, 8, 8, 8, 8, 4, 8
	db	10h, 10h, 10h, 10h, 10h, 10h, 10h, 10h, 10h, 10h, 8, 1, 8, 8, 8, 80h
	db	80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h
	db	80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 80h, 8, 0, 8, 8, 80h
	db	8, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h
	db	0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 0A0h, 8, 8, 8, 8
	db	8, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
	db	2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
	db	2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
	db	2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
	db	2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
	db	2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
	db	2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
	db	2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
	db	2

; LEX_CHAR_HANDLERS (DGROUP:842h): The lexer's handler for each character, one word per character.
	db	0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h	;@167A2
	db	0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 18h, 27h, 0Dh, 27h, 0Dh, 27h
	db	0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h
	db	0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h
	db	0Dh, 27h, 28h, 27h, 0C8h, 27h, 28h, 27h, 0Ch, 2Dh, 0Ch, 2Dh, 0Ch, 2Dh, 0C8h, 27h
	db	28h, 27h, 28h, 27h, 28h, 27h, 28h, 27h, 28h, 27h, 28h, 27h, 4Fh, 27h, 28h, 27h
	db	0EFh, 27h, 0EFh, 27h, 0EFh, 27h, 0EFh, 27h, 0EFh, 27h, 0EFh, 27h, 0EFh, 27h, 0EFh, 27h
	db	0EFh, 27h, 0EFh, 27h, 28h, 27h, 18h, 27h, 28h, 27h, 28h, 27h, 28h, 27h, 0Ch, 2Dh
	db	0Ch, 2Dh, 71h, 29h, 0D7h, 29h, 3Eh, 2Ah, 0CFh, 2Ah, 0A2h, 2Bh, 0Ch, 2Dh, 0Ch, 2Dh
	db	0Ch, 2Dh, 0Ch, 2Dh, 0CAh, 2Bh, 0Ch, 2Dh, 0Ch, 2Dh, 0FDh, 2Bh, 0Ch, 2Dh, 0Ch, 2Dh
	db	36h, 2Ch, 0Ch, 2Dh, 0Ch, 2Dh, 9Fh, 2Ch, 0Ch, 2Dh, 0Ch, 2Dh, 0Ch, 2Dh, 0Ch, 2Dh
	db	0Ch, 2Dh, 0Ch, 2Dh, 0Ch, 2Dh, 28h, 27h, 3Ch, 27h, 28h, 27h, 28h, 27h, 0Ch, 2Dh
	db	28h, 27h, 69h, 29h, 0CFh, 29h, 36h, 2Ah, 0C7h, 2Ah, 9Ah, 2Bh, 0Ch, 2Dh, 0Ch, 2Dh
	db	0Ch, 2Dh, 0Ch, 2Dh, 0C2h, 2Bh, 0Ch, 2Dh, 0Ch, 2Dh, 0F5h, 2Bh, 0Ch, 2Dh, 0Ch, 2Dh
	db	2Eh, 2Ch, 0Ch, 2Dh, 0Ch, 2Dh, 97h, 2Ch, 0Ch, 2Dh, 0Ch, 2Dh, 0Ch, 2Dh, 0Ch, 2Dh
	db	0Ch, 2Dh, 0Ch, 2Dh, 0Ch, 2Dh, 28h, 27h, 28h, 27h, 28h, 27h, 28h, 27h, 28h, 27h
	db	0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h
	db	0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h
	db	0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h
	db	0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h
	db	0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h
	db	0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h
	db	0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h
	db	0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h
	db	0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h
	db	0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h
	db	0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h
	db	0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h
	db	0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h
	db	0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h
	db	0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h
	db	0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h, 0Dh, 27h
	db	'NUL', 0, 'Command line', 0, 0

; MESSAGE_FRAGMENTS (DGROUP:0A54h): The shared fragments that messages put in by number.
	db	0, 0, 0, 0, 0, 0, 0F1h, 19h, 0FCh, 19h, 0, 0, 0, 0, 7, 1Ah	;@169B4
	db	12h, 1Ah, 1Bh, 1Ah, 24h, 1Ah, 2Ah, 1Ah, 35h, 1Ah, 3Fh, 1Ah, 4Bh, 1Ah

; ERROR_KIND_PREFIXES (DGROUP:0A72h): The prefixes of error message lines by their kind.
	db	92h, 0Bh, 0A6h, 0Bh, 0BDh, 0Bh, 0C2h, 0Bh, 0CFh, 0Bh, 0D8h, 0Bh, 0EBh, 0Bh, 4, 0Ch	;@169D2
	db	20h, 0Ch, 25h, 0Ch, 3Bh, 0Ch, 4Ah, 0Ch, 52h, 0Ch, 6Ah, 0Ch, 81h, 0Ch, 47h, 14h
	db	8Bh, 0Ch, 9Ah, 0Ch, 0B4h, 0Ch, 0F1h, 0Ch, 5Dh, 14h, 0Ch, 0Dh, 1Ah, 0Dh, 98h, 0Fh
	db	47h, 0Dh, 71h, 0Dh, 7Ch, 0Dh, 95h, 0Dh, 0B2h, 0Dh, 0C4h, 0Dh, 0DAh, 0Dh, 0EDh, 0Dh
	db	0FAh, 0Dh, 17h, 0Eh, 27h, 0Eh, 40h, 0Eh, 15h, 0Fh, 27h, 0Fh, 42h, 0Fh, 70h, 14h
	db	65h, 0Fh, 82h, 0Fh, 53h, 0Dh, 0B9h, 0Fh, 0CAh, 0Fh, 0DEh, 0Fh, 0F2h, 0Fh, 1, 10h
	db	22h, 10h, 4Eh, 10h, 7Eh, 10h, 9Fh, 10h, 0BAh, 10h, 0E3h, 10h, 0F0h, 10h, 0FFh, 10h
	db	18h, 11h, 29h, 11h, 38h, 11h, 40h, 11h, 55h, 11h, 52h, 0Eh, 63h, 0Eh, 76h, 0Eh
	db	89h, 0Eh, 0A3h, 0Eh, 0BEh, 0Eh, 6Fh, 11h, 80h, 11h, 91h, 11h, 9Ch, 11h, 0B5h, 11h
	db	0C6h, 11h, 0D6h, 11h, 8, 12h, 1Fh, 12h, 0CDh, 0Eh, 39h, 12h, 5Dh, 12h, 78h, 12h
	db	0A7h, 12h, 0BFh, 12h, 0A1h, 14h, 0E8h, 0Eh, 0E6h, 12h, 0FFh, 12h, 15h, 13h, 31h, 13h
	db	0F9h, 0Eh, 48h, 13h, 6Ch, 13h, 85h, 13h, 98h, 13h, 0C0h, 13h, 0E4h, 13h, 0FEh, 13h
	db	29h, 14h, 0C5h, 0Ch, 0D7h, 0Ch, 0B9h, 14h, 0D2h, 14h, 0ECh, 14h, 0, 15h, 1Ah, 15h
	db	3Eh, 15h, 67h, 15h, 83h, 15h, 0A1h, 15h, 0CFh, 15h, 0E1h, 15h, 0FEh, 15h, 18h, 16h
	db	2Dh, 16h, 4Bh, 16h, 73h, 16h, 80h, 16h, 0E3h, 0Ch, 9Bh, 16h, 0B2h, 16h, 0BEh, 16h
	db	0D7h, 16h, 0FDh, 16h, 1Ah, 17h, 27h, 17h, 37h, 17h, 47h, 17h, 72h, 17h, 91h, 17h
	db	0B9h, 17h, 0E7h, 17h, 3, 18h, 14h, 18h, 24h, 18h, 43h, 18h, 67h, 18h, 89h, 18h
	db	9Bh, 18h, 0BDh, 18h, 0EEh, 18h, 14h, 19h, 4Bh, 19h, 71h, 19h, 0A6h, 19h, 0CFh, 19h
	db	2, 0Ah, 'right parenthesis', 0, 2, 0Ah, 'right square bracket', 0, 2, 0Ah, 2, 0Eh, 0, 2
	db	0Ah, 'pointer ', 2, 0Eh, 0, 2, 8, 'number', 0, 2, 0Ah, 'left parenthesis', 0
	db	'Extra characters on line', 0, 2, 9, 'or illegal type specifier', 0, 2, 8, 2, 0Dh, 0, 2
	db	0Ah, 'right angle bracket', 0, 2, 0Ah, 'address or', 2, 0Ch, 0, 2, 0Ah, 'colon', 0, 2, 0Ah
	db	'structure member name', 0, 'Too few operands to ', 2, 0Dh, 0, 2, 9, 'COMM ID', 0, 2, 9
	db	'term in list', 0, 2, 0Ah, 'file name after INCLUDE', 0, 2, 0Ah, 'stack argument', 0
	db	'Unknown character', 0, 2, 9, 'end quote', 0, 2, 9, 'module name', 0, 43h, 61h, 6Eh, 27h
	db	't make variable public', 0, 2, 0Bh, 'scalar type', 0, 'Argument to operation or ', 2, 0Dh
	db	' has illegal size', 0, 2, 8, 'immediate', 0, 'Symbol already different kind', 0, 2, 8
	db	'use of', 2, 0Ch, 0, 43h, 61h, 6Eh, 27h, 't convert to pointer', 0, 'Too many', 2, 0Ch
	db	' multipliers in ', 2, 0Eh, 0, 'Too many', 2, 0Ch, 's in ', 2, 0Eh, 0, 2, 8
	db	'register multiplier', 0, 2, 8, 'memory reference', 0, 2, 8, 'override', 2, 0Ch, 0
	db	'Argument needs type override', 0, 2, 8, 'indexing mode', 0, 'Invalid operand(s) to ', 2
	db	0Dh, 0, 2, 8, 'use of constant', 0, 2, 0Ah, 'register in ', 2, 0Eh, 0, 2, 8
	db	'use of segment', 2, 0Ch, 0, 'Constant too large', 0, 'Pointer ', 2, 0Eh
	db	' needs brackets', 0, 'Operand types do not match', 0, 2, 0Bh, 'pointer type', 0
	db	'ID not member of structure', 0, 2, 8, 'origin address', 0, 'Symbol has no width or mask'
	db	0, 43h, 61h, 6Eh, 27h, 't locate file', 0, 'Line too long - truncating', 0
	db	'Unexpected end of file encountered', 0, 43h, 61h, 6Eh, 27h, 't use this outside macro', 0
	db	2, 8, 'local symbol prefix', 0, 'Symbol already defined elsewhere', 0, 'Undefined symbol'
	db	0, 'Arithmetic overflow', 0, 2, 8, 'forward reference', 0, 'Unmatched ENDS', 0
	db	'Bad keyword in SEGMENT statement', 0, 'Code or data emission to undeclared segment', 0
	db	43h, 61h, 6Eh, 27h, 't address with currently ASSUMEd segment', 2, 0Ch, 73h, 0
	db	'Forward reference needs override', 0, 'Relative jump out of range', 0
	db	'Recursive definition not allowed for EQU', 0, 'Open segment', 0, 'Open procedure', 0
	db	'ELSE or ENDIF without IF', 0, 'Open conditional', 0, 'Unmatched ENDP', 0, 2, 8, 'radix'
	db	0, 'User generated error', 0, 43h, 61h, 6Eh, 27h, 't override ES segment', 0, 2, 8
	db	'macro argument', 0, 2, 8, 'local argument', 0, 2, 9, 'macro ID', 0
	db	'Duplicate dummy argument', 0, 2, 9, 'dummy argument', 0, 2, 9, 'argument list', 0
	db	'Directive not allowed inside structure definition', 0, 'Declaration needs name', 0
	db	'Open structure definition', 0, 2, 0Ah, 'angle brackets for structure fill', 0, 43h, 61h
	db	6Eh, 27h, 't use macro name in ', 2, 0Eh, 0
	db	'One non-null field allowed per union expansion', 0, 2, 8, 'override in structure', 0
	db	'Segment attributes illegally redefined', 0, 'CS not correctly assumed', 0, 43h, 61h, 6Eh
	db	27h, 't emulate 8087 ', 2, 0Dh, 0, 'Too many errors or warnings', 0
	db	'Record field too large', 0, 'Segment alignment not strict enough', 0, 2, 9
	db	'argument size variable', 0, 'Invalid model type', 0
	db	'Pass-dependent construction encountered', 0, 'CS unreachable from current segment', 0
	db	'Location counter overflow', 0, 'Instruction can be compacted with override', 0
	db	'CS override in protected mode', 0, 'Positive count needed', 0, 'Value out of range', 0
	db	'Symbol is not a segment or already part of group', 0, 'Too many initial values', 0
	db	'ASSUME must be segment', 2, 0Ch, 0, 'Register must be AL or AX', 0, 'Register must be DX'
	db	0, 'Rotate count out of range', 0, 'Rotate count must be constant or CL', 0, 2, 8, 2, 0Dh
	db	' for currently selected processor(s)', 0, 2, 0Bh, 'segment or group quantity', 0, 43h
	db	61h, 6Eh, 27h, 't add relative quantities', 0, 43h, 61h, 6Eh, 27h
	db	't subtract dissimilar relative quantities', 0, 2, 0Bh, 'offset quantity', 0, 2, 0Bh
	db	'offset or pointer quantity', 0, 'Relative quantity illegal', 0, 'Name must come first', 0
	db	'Model must be specified first', 0, 'Not expecting group or segment quantity', 0, 2, 8
	db	'warning ID', 0, 'Assuming segment is 32-bit', 0, 'Expression too complex', 0
	db	'Divide by 0', 0, 2, 9, 'or illegal language ID', 0
	db	'Maximum macro expansion size exceeded', 0, 'Reserved word used as symbol', 0, 2, 9
	db	'text macro', 0, 'String too long', 0, 2, 0Ah, 'quoted string', 0, 'Labels can', 27h
	db	't start with numeric characters', 0, 'USE32 not allowed without .386', 0
	db	'Directive ignored in Turbo Pascal model', 0
	db	'[Constant] assumed to mean immediate constant', 0, 'Segment name is superfluous', 0
	db	'Too many USES', 2, 0Ch, 73h, 0, 2, 9, 'argument or <', 0, 2, 9
	db	'operand - trailing ? assumed', 0, 'USES has no effect without language', 0
	db	'Only one startup sequence allowed', 0, 2, 8, 'segment address', 0
	db	'Near jump or call to different CS', 0, 'Text macro expansion exceeds maximum line length'
	db	0, 'Global type doesn', 27h, 't match symbol type', 0
	db	'Module is pass dependent - compatibility pass was done', 0
	db	'Smart code generation must be enabled', 0
	db	'Auxiliary processor incompatible with main processor', 0
	db	'Symbol redefined or moved between passes', 0, '32-bit value truncated to 16 bits', 0
	db	'**Error** ', 0, '*Warning* ', 0, '**Fatal** ', 0, 'Illegal ', 0, 'Missing ', 0, 'Need '
	db	0, 'Expecting ', 0, ' register', 0, 'instruction', 0, 'expression', 0, 2, 4, 0, 2, 3, 0, 2
	db	7, 0, 3Ah, 20h, 0, ' by ', 0, 'h bytes', 0, 0

; DEBUG_STREAM_HANDLERS (DGROUP:1A70h): The writer of each kind of debug entry recorded by ?DEBUG.
	db	0FEh, 37h, 14h, '899d9!8', 87h, 38h, 0A4h, 38h, 0EFh, 38h, 18h, 39h, 0, 0, 0, 0	;@179D0
	db	0, 0, 0, 0, 0, 0, 1, 0, 2, 2

; COMPILE_PARAM_TEXTS (DGROUP:1A90h): Address and length pairs of the compile parameter texts.
	db	0ACh, 1Ah, 4, 0, 0B0h, 1Ah, 5, 0, 0B5h, 1Ah, 5, 0, 0BAh, 1Ah, 7, 0	;@179F0
	db	0C1h, 1Ah, 7, 0, 0C8h, 1Ah, 7, 0, 0CFh, 1Ah, 7, 0, 0, 6, 0, 2Ah
	db	0, 0, 0, 24h, 0, 0, 0, 0, 24h, 1, 0, 0, 0, 23h, 0, 0
	db	0, 0, 0, 0, 23h, 0, 4, 0, 0, 0, 0, 23h, 0, 1, 0, 0
	db	0, 0, 23h, 0, 5, 0

; FIXUP_LOCATION_TYPES (DGROUP:1AD6h): The fixup location type and frame codes by kind of fixup.
	db	0, 0, 44h, 0, 48h, 2, 4Ch, 0, 48h, 0, 40h, 0, 50h, 0, 0, 0	;@17A36
	db	0, 0, 4, 0, 8, 2, 0Ch, 0, 8, 0, 0, 0, 10h, 0, 0, 0
	db	0, 0, 54h, 0, 48h, 2, 4Ch, 0, 48h, 0, 40h, 0, 50h, 0, 0, 0
	db	0, 0, 4, 0, 8, 2, 0Ch, 0, 8, 0, 0, 0, 10h, 0, 0, 0
	db	0, 0, 45h, 0, 48h, 4, 4Dh, 0, 48h, 0, 40h, 0, 50h, 0, 0, 0
	db	0, 0, 5, 0, 8, 4, 0Dh, 0, 8, 0, 0, 0, 10h, 0, 0, 0
	db	0, 0, 55h, 0, 48h, 4, 4Dh, 0, 48h, 0, 40h, 0, 50h, 0, 0, 0
	db	0, 0, 5, 0, 8, 4, 0Dh, 0, 8, 0, 0, 0, 10h, 0, 0, 0
	db	0, 0, 54h, 0, 48h, 4, 58h, 0, 48h, 0, 40h, 0, 50h, 0, 0, 0
	db	0, 0, 14h, 0, 8, 4, 18h, 0, 8, 0, 0, 0, 10h, 0, 0, 0
	db	0, 0, 54h, 0, 48h, 4, 58h, 0, 48h, 0, 40h, 0, 50h, 0, 0, 0
	db	0, 0, 14h, 0, 8, 4, 18h, 0, 8, 0, 0, 0, 10h, 0, 0, 0
	db	0CDh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0FCh, 3Fh, 0Bh, 0D7h, 0A3h, 70h, 3Dh, 0Ah
	db	0D7h, 0A3h, 0FAh, 3Fh, 2Ch, 65h, 19h, 0E2h, 58h, 17h, 0B7h, 0D1h, 0F5h, 3Fh, 0FDh, 0CEh
	db	61h, 84h, 11h, 77h, 0CCh, 0ABh, 0ECh, 3Fh, 5Ch, 0E1h, 4Dh, 0C4h, 0BEh, 94h, 95h, 0E6h
	db	0D9h, 3Fh, 0BAh, 94h, 39h, 45h, 0ADh, 1Eh, 0B1h, 0CFh, 0B4h, 3Fh, 0A5h, 0E9h, 39h, 0A5h
	db	27h, 0EAh, 7Fh, 0A8h, 6Ah, 3Fh, 0A1h, 0E4h, 0BCh, 64h, 7Ch, 46h, 0D0h, 0DDh, 0D5h, 3Eh
	db	3Ah, 19h, 'zc%C1', 0C0h, 0ACh, 3Dh, 1Ch, 0D2h, 23h, 0DBh, 32h, 0EEh, 49h, 90h, 5Ah, 3Bh
	db	0BEh, 0C0h, 57h, 0DAh, 0A5h, 82h, 0A6h, 0A2h, 0B5h, 36h, 0E4h, '-64OS', 0AEh, 0CEh, 6Bh
	db	2Dh, 0DEh, 9Fh, 0CEh, 0D2h, 0C8h, 4, 0DDh, 0A6h, 0D8h, 1Ah, 0, 0, 0, 0, 0
	db	0, 0, 0A0h, 1, 40h, 0, 0, 0, 0, 0, 0, 0, 0C8h, 3, 40h, 0
	db	0, 0, 0, 0, 0, 40h, 9Ch, 8, 40h, 0, 0, 0, 0, 0, 20h, 0BCh
	db	0BEh, 11h, 40h, 0, 0, 0, 4, 0BFh, 0C9h, 1Bh, 8Eh, 24h, 40h, 9Eh, 0B5h, 70h
	db	2Bh, 0A8h, 0ADh, 0C5h, 9Dh, 49h, 40h, 0D5h, 0A6h, 0CFh, 0FFh, 49h, 1Fh, 78h, 0C2h, 93h
	db	40h, 0E0h, 8Ch, 0E9h, 80h, 0C9h, 47h, 0BAh, 93h, 28h, 41h, 8Eh, 0DEh, 0F9h, 9Dh, 0FBh
	db	0EBh, 7Eh, 0AAh, 51h, 42h, 0C7h, 91h, 0Eh, 0A6h, 0AEh, 0A0h, 19h, 0E3h, 0A3h, 44h, 17h
	db	0Ch, 75h, 81h, 86h, 75h, 76h, 0C9h, 48h, 49h, 0E5h, 5Dh, 3Dh, 0C5h, 5Dh, 3Bh, 8Bh
	db	9Eh, 92h, 52h, 9Bh, 97h, 20h, 8Ah, 2, 52h, 60h, 0C4h, 25h, 65h, 1Ah, 21h, 0AFh
	db	7Fh, 0D1h, 0A1h, 0A3h, 96h, 4Ch, 8Ah, 5, '.TYPE', 0

; SIZE_CODES_BY_TYPE (DGROUP:1CABh): The size code for each type.
	db	0, 1, 2, 0, 3, 0, 5, 0, 4, 0, 6	;@17C0B

; SIZE_CODES_SPECIAL (DGROUP:1CB6h): The size code for the special negative type values.
	db	8, 9	;@17C16

; REGISTER_VALUES (DGROUP:1CB8h): The value of each register symbol as a term.
	db	1, 0, 2, 0, 4, 0, 8, 0, 6, 0, 6, 0, 0Ah, 0, 0FFh, 0FFh	;@17C18
	db	0FEh, 0FFh, 0, 0

; MOV_SPECIAL_OPCODES (DGROUP:1CCCh): The 0F opcodes MOV uses for control, debug and test registers.
	db	0, 20h, 10h, 20h, 18h, 20h, 0, 21h, 8, 21h, 10h, 21h, 18h, '!0!8!', 18h, '$ $($0$8$&.6>de'	;@17C2C

; FPU_SEG_FIXUPS_1 (DGROUP:1CEEh): The first emulator fixup for each segment override of an FPU instruction.
	db	'VVTVXVRV', 0, 0, 0, 0	;@17C4E

; FPU_SEG_FIXUPS_2 (DGROUP:1CFAh): The second emulator fixup for each segment override of an FPU instruction.
	db	0, 0, '`VbV^V', 0, 0, 0, 0, 80h, 80h, 80h, 3, 80h, 2, 0, 1, 80h	;@17C5A
	db	80h, 6, 4, 80h, 80h, 7, 5, 6, 7, 80h, 80h, 4, 5, 80h, 80h

; OPERAND_TEXT_HANDLERS (DGROUP:1D1Eh): The writer of an operand's listing text by its kind.
	db	18h, 54h, 18h, 54h, 0Ch, 54h, 0Ch, 54h, 72h, 54h, 18h, 54h, 18h, 54h	;@17C7E

; TERM_KIND_HANDLERS (DGROUP:1D2Ch): The term handler for each kind of symbol.
	db	81h, 'jYjYj', 8Eh, 6Bh, 0B9h, 6Bh, 0E2h, 6Bh, 0E2h, 6Bh, 59h, 6Ah, 1Ch, 'l4lol', 85h, 6Ch	;@17C8C
	db	12h, 'lPlYj', 0F0h, 69h, 4, 'lPROCBEGINPROCENDSTARTUPEND', 9, 'PUSH', 9, 42h, 50h, 0Dh, 9
	db	4Dh, 4Fh, 56h, 9, 'BP,SP', 0Dh, 9, 'PUSH', 9, 44h, 53h, 0Dh, 9, 50h, 4Fh, 50h
	db	9, 41h, 58h, 0Dh, 9, 'XCHG', 9, 'AX,AX', 0Dh, 9, 49h, 4Eh, 43h, 9, 42h, 50h
	db	0Dh, 9, 4Dh, 4Fh, 56h, 9, 'DS,AX', 0Dh, 9, 53h, 55h, 42h, 9, 'BP,2', 0Dh, 9
	db	50h, 4Fh, 50h, 9, 44h, 53h, 0Dh, 9, 44h, 45h, 43h, 9, 42h, 50h, 0Dh, 9
	db	53h, 55h, 42h, 9, 'SP,0000h', 0Dh, 9, 'ENTERW', 9, '0000h,0', 0Dh, 9, 'PUSH', 9, 0, 9
	db	50h, 4Fh, 50h, 9, 0, 9, 4Dh, 4Fh, 56h, 9, 'SP,BP', 0Dh, 9, 50h, 4Fh, 50h
	db	9, 42h, 50h, 0Dh, 9, 'LEAVEW', 0Dh, 9, 52h, 45h, 54h, 9, '0000h', 0Dh, 9, 4Fh
	db	52h, 47h, 9, '100h', 0Dh, 9, 'END @Startup', 0Dh, '@Startup:', 0Dh, 9, 4Dh, 4Fh, 56h, 9
	db	'DX,@data', 0Dh, 9, 4Dh, 4Fh, 56h, 9, 'DS,DX', 0Dh, 9, 4Dh, 4Fh, 56h, 9, 'BX,SS', 0Dh
	db	9, 53h, 55h, 42h, 9, 'BX,DX', 0Dh, 9, 53h, 48h, 4Ch, 9, 'BX,1', 0Dh, 9, 53h
	db	48h, 4Ch, 9, 'BX,4', 0Dh, 9, 43h, 4Ch, 49h, 0Dh, 9, 4Dh, 4Fh, 56h, 9, 'SS,DX'
	db	0Dh, 9, 41h, 44h, 44h, 9, 'SP,BX', 0Dh, 9, 53h, 54h, 49h, 0Dh, 68h, 1Dh, 71h
	db	1Dh, 0, 0, 7Ch, 1Dh, 85h, 1Dh, 8Dh, 1Dh, 99h, 1Dh, 68h, 1Dh, 71h, 1Dh, 7Ch
	db	1Dh, 0A1h, 1Dh, 0, 0, 99h, 1Dh, 68h, 1Dh, 71h, 1Dh, 0, 0, 0ACh, 1Dh, 0F1h
	db	1Dh, 0, 0, 0B6h, 1Dh, 0FCh, 1Dh, 0BEh, 1Dh, 0, 0, 17h, 1Eh, 2Fh, 1Eh, 0
	db	0, 2Fh, 1Eh, 39h, 1Eh, 47h, 1Eh, 0, 0, 52h, 1Eh, 5Dh, 1Eh, 68h, 1Eh, 68h
	db	1Eh, 68h, 1Eh, 68h, 1Eh, 7Ch, 1Eh, 81h, 1Eh, 8Ch, 1Eh, 97h, 1Eh, 0, 0, 52h
	db	1Eh, 5Dh, 1Eh, 72h, 1Eh, 81h, 1Eh, 8Ch, 1Eh, 0, 0

; PROLOG_HANDLERS (DGROUP:1EFAh): The entry code handler for each prolog type.
	db	'nrGrVr_r'	;@17E5A

; EPILOG_HANDLERS (DGROUP:1F02h): The exit code handler for each prolog type.
	db	97h, 'sPsnsws'	;@17E62

; MEMBER_CHAIN_HANDLERS (DGROUP:1F0Ah): The handlers for the member and index parts after a term.
	db	0A7h, 0AEh, 0D1h, 0AEh, 0F5h, 0AEh, 25h, 0AFh, 37h, 0AFh, 13h, 0AFh	;@17E6A

; UNARY_OP_HANDLERS (DGROUP:1F16h): The handler of each unary operator.
	db	0E0h, 0ADh, 0A9h, 0ADh, 0B4h, 0ADh, 0BFh, 0ADh, 0CAh, 0ADh, 0D5h, 0ADh	;@17E76

; TERM_OP_HANDLERS (DGROUP:1F22h): The handler of each keyword operator in a term.
	db	1, 0ACh, 0Ch, 0ACh, 6Bh, 0ACh, 7Ch, 0ACh, 0A0h, 0ACh, 29h, 0ACh, 17h, 0ACh, 47h, 0ACh	;@17E82
	db	59h, 0ACh

; MUL_OP_HANDLERS (DGROUP:1F34h): The handler of each multiplying operator.
	db	0, 0ABh, 0Fh, 0ABh, 1Fh, 0ABh, 3Dh, 0ABh, 2Eh, 0ABh	;@17E94

; RELATIONAL_OP_HANDLERS (DGROUP:1F3Eh): The handler of each relational operator.
	db	34h, 0AAh, 43h, 0AAh, 52h, 0AAh, 61h, 0AAh, 70h, 0AAh, 7Fh, 0AAh	;@17E9E

; TYPE_PREFIX_HANDLERS (DGROUP:1F4Ah): The handler of each type keyword before an operand.
	db	0D1h, 5Ah, 0D5h, 5Ah, 0E9h, 5Ah, 0EDh, 5Ah, 0F1h, 5Ah, 0F5h, 5Ah, 0F5h, 5Ah, 0F9h, 5Ah	;@17EAA
	db	0FDh, 5Ah, 8, 5Bh, 0Ch, 5Bh, 1, 5Bh, 0E2h, 5Ah, 0D9h, 5Ah, 0BFh, 77h, 1Ah, 78h
	db	59h, 78h, 0F3h, 78h, 36h, 79h, 0A9h, 79h, 8, 7Ah, 16h, 'z$z@z2zNzq', 0B7h, 0BFh, 77h, 1Ah
	db	78h, 71h, 0B7h, 59h, 78h, 71h, 0B7h, 36h, 79h, 71h, 0B7h, 0F3h, 78h, 71h, 0B7h, 0A9h
	db	79h

; DATA_VALUE_HANDLERS (DGROUP:1F94h): The handler of each kind of data definition value.
	db	0DEh, 0B2h, 0F0h, 0B2h, 0FAh, 0B2h, 4, 0B3h, 0Eh, 0B3h, 0Eh, 0B6h, 0B1h, 37h, 0AEh, 0B7h	;@17EF4
	db	0B5h, 0B7h, 5Ah, 0B5h, 0E6h, 0B6h, 47h, 0B7h, 47h, 0B7h, 96h, 0B7h, 58h, 0B5h, 0A9h, 0B6h
	db	0DCh, 0B6h, 0DCh, 0B6h, 0E5h, 0B6h, 58h, 0B5h, 9Eh, 0B7h, 0B1h, 37h, 0AEh, 0B7h, 0B5h
	db	0B7h, 58h, 0B5h, 0ECh, 0B7h, 0B1h, 37h, 0AEh, 0B7h, 0B5h, 0B7h, 0C2h, 0B7h, 13h, 0B8h, 13h
	db	0B8h, 13h, 0B8h, 96h, 0B7h, 58h, 0B5h, 8Bh, 0B8h, 89h, 0B8h, 89h, 0B8h, 89h, 0B8h, 21h
	db	0B8h, 0C9h, 0B8h, 0CFh, 0B8h, 0D1h, 0B8h, 0CFh, 0B8h, 0C9h, 0B8h, 20h, 0

; ALIGN_CHECK_HANDLERS (DGROUP:1FF0h): The alignment check for each segment alignment.
	db	0E9h, 0D1h, 0EDh, 0D1h, 0F2h, 0D1h, 0F7h, 0D1h, 0F7h, 0D1h	;@17F50

; FRAME_ITEM_HANDLERS (DGROUP:1FFAh): The handlers that define an ARG or LOCAL name by its kind.
	db	88h, 0EDh, 92h, 0EDh, 9Ch, 0EDh, 0A6h, 0EDh, 0B0h, 0EDh	;@17F5A

; WARNING_CLASS_BITS (DGROUP:2004h): The bit of each warning class name.
	db	1, 0, 4, 0, 8, 0, 10h, 0, 40h, 0, 0, 1, 0, 2, 0, 4	;@17F64
	db	0, 8, 0, 10h, 0, 20h, 0, 40h, 0, 80h, 2, 0, 20h, 0, 80h, 0

; SEGMENT_ATTR_HANDLERS (DGROUP:2024h): The handler of each SEGMENT attribute.
	db	38h, 0E8h, 3Ch, 0E8h, 40h, 0E8h, 44h, 0E8h, 48h, 0E8h, 65h, 0E8h, 76h, 0E8h, 81h, 0E8h	;@17F84
	db	8Ch, 0E8h, 6Bh, 0E8h, 97h, 0E8h, 0B8h, 0E8h, 0C3h, 0E8h, 0F3h, 0E8h, 4Ch, 0E8h, 0FFh, 0E8h
	db	3, 0E9h, 7, 0E9h, 0Bh, 0E9h

; QDEBUG_HANDLERS (DGROUP:204Ah): The handler of each ?DEBUG directive word.
	db	0CEh, 0D6h, 'C;];', 0F1h, 0D6h, 0FDh, 0D6h, 1Fh, 0D7h	;@17FAA

; MODEL_WORD_HANDLERS (DGROUP:2056h): The handler of each MODEL model and stack option.
	db	65h, 0C9h, 6Ch, 0C9h, 73h, 0C9h, 8Ah, 0C9h, 0A0h, 0C9h, 0B6h, 0C9h, 0CCh, 0C9h, 0E2h, 0C9h	;@17FB6
	db	0F8h, 0C9h, 13h, 0CBh

; MODEL_DGROUP_HANDLERS (DGROUP:206Ah): The DGROUP setup handlers chosen after MODEL.
	db	0B1h, 0CAh, 0AAh, 0CAh	;@17FCA

; LANGUAGE_CODES (DGROUP:206Eh): The language code bits for each language name.
	db	'P000', 0, 10h, 'CALLPROC', 9, 'CALL', 9, 0, 9, 'PUSH', 9, 0, 9, 41h, 44h, 44h	;@17FCE
	db	9, 'SP,0000h', 0Dh, 4Ch, 3
	dw	DGROUP
	db	7, 6
	dw	DGROUP
	dd	LIST_INIT
	dd	SYMBOLS_INIT
	db	68h, 25h
	dw	DGROUP
	db	0A2h, 36h
	dw	DGROUP
	db	'??date equ "'

; DATE_TEXT (DGROUP:20BCh): The text of ??date, its month digits written first.
	db	6Dh, 6Dh	;@1801C

; DATE_EQU_SEPARATOR1 (DGROUP:20BEh): First date separator character in the ??date equate text, from the country settings.
	db	2Fh	;@1801E

; DATE_EQU_FIELD2 (DGROUP:20BFh): Second two digit field of the ??date equate text, in the country's date order.
	db	64h, 64h	;@1801F

; DATE_EQU_SEPARATOR2 (DGROUP:20C1h): Second date separator character in the ??date equate text.
	db	2Fh	;@18021

; DATE_EQU_FIELD3 (DGROUP:20C2h): Third two digit field of the ??date equate text, in the country's date order.
	db	79h, 79h, 22h, 0Dh, '??time equ "'	;@18022

; TIME_EQU_HOURS (DGROUP:20D2h): Hours digits of the ??time equate text.
	db	68h, 68h	;@18032

; TIME_EQU_SEPARATOR1 (DGROUP:20D4h): First time separator character in the ??time equate text.
	db	3Ah	;@18034

; TIME_EQU_MINUTES (DGROUP:20D5h): Minutes digits of the ??time equate text.
	db	6Dh, 6Dh	;@18035

; TIME_EQU_SEPARATOR2 (DGROUP:20D7h): Second time separator character in the ??time equate text.
	db	3Ah	;@18037

; TIME_EQU_SECONDS (DGROUP:20D8h): Seconds digits of the ??time equate text.
	db	73h, 73h, 22h, 0Dh, '??filename equ "nnnnnnnn"', 0Dh, '??version equ '	;@18038

; VERSION_EQU_MAJOR (DGROUP:2104h): Major version digits (the xx of xx*256+yy) in the ??version equate text.
	db	'xx*256+'	;@18064

; VERSION_EQU_MINOR (DGROUP:210Bh): Minor version digits (the yy of xx*256+yy) in the ??version equate text.
	db	79h, 79h, 0Dh, '0101H', 0	;@1806B

; NAMED_STATEMENT_TABLE (DGROUP:2114h): Jump table of handlers for statements whose name comes first, such as name EQU and name SIZESTR.
	db	0D0h, 0E4h, 0FBh, 0E4h, 67h, 0E5h, 2, 0E6h, 58h, 0E3h, 0AEh, 0E4h, 37h, 0B0h, 3Dh, 0B0h	;@18074
	db	43h, 0B0h, 10h, 0E4h, 49h, 0B0h, 4Fh, 0B0h, 4Fh, 0B0h, 55h, 0B0h, 3Ah, 0E1h, 74h, 0E2h
	db	0D0h, 0E6h, 60h, 0E7h, 90h, 0E9h, 0BDh, 0E2h, 2Ah, 0DFh, 0E5h, 0EAh, 0F5h, 0E9h, 0E9h
	db	0EAh

; STATEMENT_HANDLER_TABLE (DGROUP:2144h): Jump table of directive and instruction handlers indexed by keyword number.
	db	58h, 0D1h, 0EEh, 0D2h, 0FCh, 0D2h, 9, 0D3h, 16h, 0D3h, 25h, 0D3h, 0B2h, 0D3h, 50h, 0D3h	;@180A4
	db	71h, 0D3h, 81h, 0D3h, 0C2h, 0D3h, 62h, 0D3h, 92h, 0D3h, 0A2h, 0D3h, 0D1h, 0D0h, 17h, 0C6h
	db	66h, 0C6h, 0Ah, 0DEh, 0D2h, 0D3h, 0DEh, 0D3h, 0EAh, 0D3h, 0FBh, 0D3h, 89h, 0D4h, 0Ch, 0D4h
	db	59h, 0D4h, 65h, 0D4h, 95h, 0D4h, 4Dh, 0D4h, 71h, 0D4h, 7Dh, 0D4h, 70h, 0D5h, 75h, 0D5h
	db	7Ah, 0D5h, 7Fh, 0D5h, 0A2h, 0D5h, 84h, 0D5h, 8Eh, 0D5h, 93h, 0D5h, 0A7h, 0D5h, 89h, 0D5h
	db	98h, 0D5h, 9Dh, 0D5h, 22h, 0D6h, 4Ah, 0D6h, 93h, 0D2h, 4Ch, 0DBh, 0, 0DDh, 0B4h, 0DBh
	db	32h, 0DCh, 26h, 0DDh, 35h, 0B0h, 3Bh, 0B0h, 41h, 0B0h, 47h, 0B0h, 4Dh, 0B0h, 4Dh, 0B0h
	db	53h, 0B0h, 46h, 0C1h, 4Ah, 0C1h, 4Eh, 0C1h, 52h, 0C1h, 56h, 0C1h, 5Ah, 0C1h, 5Eh, 0C1h
	db	62h, 0C1h, 2Ah, 0C1h, 38h, 0C1h, 8Eh, 0C5h, 87h, 0C1h, 0E8h, 0C4h, 59h, 0D7h, 79h, 0C1h
	db	95h, 0C1h, 99h, 0C1h, 0B0h, 0C1h, 0C3h, 0C1h, 0D9h, 0C1h, 0DDh, 0C1h, 0FEh, 0C1h, 0Eh
	db	0C2h, 22h, 0C2h, 30h, 0C2h, 34h, 0C2h, 9Ch, 0C2h, 0A0h, 0C2h, 0A4h, 0C2h, 4Bh, 0C2h, 0A8h
	db	0C2h, 0ACh, 0C2h, 0C3h, 0C2h, 0C7h, 0C2h, 0CBh, 0C2h, 0CBh, 0C2h, 0CFh, 0C2h, 0D3h, 0C2h
	db	0D7h, 0C2h, 0DBh, 0C2h, 6Ah, 0C3h, 6Eh, 0C3h, 0E1h, 0C3h, 72h, 0C3h, 76h, 0C3h, 7Ah, 0C3h
	db	7Eh, 0C3h, 82h, 0C3h, 0E5h, 0C3h, 0E9h, 0C3h, 86h, 0C3h, 8Ah, 0C3h, 8Eh, 0C3h, 92h, 0C3h
	db	0FDh, 0C3h, 96h, 0C3h, 9Ah, 0C3h, 0EDh, 0C3h, 9Eh, 0C3h, 0F1h, 0C3h, 0CDh, 0C3h, 0F5h
	db	0C3h, 0F9h, 0C3h, 0A2h, 0C3h, 0A6h, 0C3h, 1, 0C4h, 0AAh, 0C3h, 0AEh, 0C3h, 0B2h, 0C3h
	db	0B6h, 0C3h, 9, 0C4h, 0BAh, 0C3h, 0BEh, 0C3h, 0F2h, 0C2h, 0F6h, 0C2h, 1, 0C3h, 19h, 0C3h
	db	31h, 0C3h, 4Ah, 0C3h, 20h, 0C4h, 24h, 0C4h, 24h, 0C4h, 24h, 0C4h, 28h, 0C4h, 28h, 0C4h
	db	42h, 0C4h, 46h, 0C4h, 4Ah, 0C4h, 4Eh, 0C4h, 52h, 0C4h, 56h, 0C4h, 70h, 0C4h, 0BEh, 0C4h
	db	0C2h, 0C4h, 0B7h, 0C4h, 0F6h, 0C4h, 0F6h, 0C4h, 2, 0C5h, 2, 0C5h, 2, 0C5h, 0FEh, 0C4h
	db	0FEh, 0C4h, 0FEh, 0C4h, 0FAh, 0C4h, 0FAh, 0C4h, 6Bh, 0C5h, 6, 0C5h, 6, 0C5h, 0Eh, 0C5h
	db	0Eh, 0C5h, 1Ah, 0C5h, 1Ah, 0C5h, 16h, 0C5h, 16h, 0C5h, 12h, 0C5h, 12h, 0C5h, 0Ah, 0C5h
	db	0Ah, 0C5h, 22h, 0C5h, 2Ah, 0C5h, 2Eh, 0C5h, 2Eh, 0C5h, 1Eh, 0C5h, 32h, 0C5h, 32h, 0C5h
	db	26h, 0C5h, 49h, 0C5h, 4Dh, 0C5h, 4Dh, 0C5h, 51h, 0C5h, 51h, 0C5h, 6Fh, 0C5h, 73h, 0C5h
	db	73h, 0C5h, 77h, 0C5h, 77h, 0C5h, 3Eh, 0C0h, 48h, 0C0h, 4Dh, 0C0h, 43h, 0C0h, 52h, 0C0h
	db	57h, 0C0h, 0D1h, 0C0h, 0D6h, 0C0h, 0CCh, 0C0h, 2Eh, 0BEh, 34h, 0BEh, 3Ah, 0BEh, 3Fh, 0BEh
	db	44h, 0BEh, 49h, 0BEh, 4Eh, 0BEh, 53h, 0BEh, 58h, 0BEh, 5Dh, 0BEh, 62h, 0BEh, 67h, 0BEh
	db	6Ch, 0BEh, 71h, 0BEh, 76h, 0BEh, 7Bh, 0BEh, 80h, 0BEh, 85h, 0BEh, 8Ah, 0BEh, 8Fh, 0BEh
	db	94h, 0BEh, 99h, 0BEh, 9Eh, 0BEh, 0A3h, 0BEh, 0A8h, 0BEh, 0ADh, 0BEh, 0B2h, 0BEh, 0B7h
	db	0BEh, 14h, 0BFh, 19h, 0BFh, 1Eh, 0BFh, 23h, 0BFh, 40h, 0BFh, 44h, 0BFh, 48h, 0BFh, 4Ch
	db	0BFh, 50h, 0BFh, 54h, 0BFh, 0C1h, 0BFh, 58h, 0BFh, 0BCh, 0BFh, 0F6h, 0BFh, 0FBh, 0BFh, 0
	db	0C0h, 5, 0C0h, 0Ah, 0C0h, 0Fh, 0C0h, 14h, 0C0h, 19h, 0C0h, 1Eh, 0C0h, 0CAh, 0BDh, 0CFh
	db	0BDh, 0B1h, 0BDh, 8, 0BEh, 0EFh, 0BDh, 5Dh, 0BDh, 62h, 0BDh, 67h, 0BDh, 6Ch, 0BDh, 8Ch
	db	0BDh, 91h, 0BDh, 0DDh, 0BCh, 0E2h, 0BCh, 32h, 0BDh, 37h, 0BDh, 9Fh, 0BCh, 0A3h, 0BCh, 0CAh
	db	0BCh, 0FBh, 0BEh, 0A4h, 0BFh, 0A9h, 0BFh, 0E8h, 0BEh, 0D4h, 0BEh, 0D9h, 0BEh, 0DEh, 0BEh
	db	0E3h, 0BEh, 77h, 0BCh, 7Bh, 0BCh, 5Bh, 0BCh, 53h, 0BCh, 7Fh, 0BCh, 57h, 0BCh, 83h, 0BCh
	db	19h, 0BCh, 37h, 0BCh, 0C7h, 0BBh, 0DFh, 0BBh, 0AEh, 0BAh, 0CAh, 0BAh, 36h, 0BBh, 3Ah, 0BBh
	db	3Eh, 0BBh, 42h, 0BBh, 46h, 0BBh, 4Ah, 0BBh, 4Eh, 0BBh, 52h, 0BBh, 9, 0BBh, 0Dh, 0BBh
	db	11h, 0BBh, 15h, 0BBh, 0E6h, 0BAh, 0EAh, 0BAh, 77h, 0BBh, 7Bh, 0BBh, 0A3h, 0BBh, 55h, 0B9h
	db	59h, 0B9h, 5Dh, 0B9h, 61h, 0B9h, 80h, 0B9h, 84h, 0B9h, 0A3h, 0B9h, 0A7h, 0B9h, 0C6h, 0B9h
	db	0CAh, 0B9h, 0EFh, 0B9h, 0F3h, 0B9h, 0F7h, 0B9h, 0FBh, 0B9h, 0F7h, 0B9h, 0FFh, 0B9h, 3
	db	0BAh, 7, 0BAh, 0Bh, 0BAh, 0Fh, 0BAh, 0FBh, 0B9h, 0F7h, 0B9h, 0F3h, 0B9h, 0EFh, 0B9h, 0F3h
	db	0B9h, 13h, 0BAh, 0Fh, 0BAh, 0Bh, 0BAh, 7, 0BAh, 3, 0BAh, 17h, 0BAh, 1Bh, 0BAh, 1Fh
	db	0BAh, 13h, 0BAh, 23h, 0BAh, 27h, 0BAh, 27h, 0BAh, 1Bh, 0BAh, 2Bh, 0BAh, 0FFh, 0B9h, 0D4h
	db	0B8h, 0D8h, 0B8h, 0DCh, 0B8h, 0E0h, 0B8h, 0E4h, 0B8h, 0E8h, 0B8h, 0ECh, 0B8h, 0F0h, 0B8h
	db	0F4h, 0B8h, 0F8h, 0B8h, 0FCh, 0B8h, 0, 0B9h, 4, 0B9h, 0Ch, 0B9h, 2Eh, 0B9h, 32h, 0B9h
	db	36h, 0B9h, 4Eh, 0BAh, 52h, 0BAh, 52h, 0BAh, 56h, 0BAh, 56h, 0BAh, 4Ah, 0BAh, 0F5h, 0BBh
	db	3, 0BCh, 5, 0C4h, 8, 0B9h, 75h, 0BAh, 8Bh, 0BAh, 8Fh, 0BAh, 9Fh, 0D6h, 0B6h, 0D8h
	db	0A1h, 0D9h, 0EAh, 0DAh, 4Ch, 0DDh, 7Dh, 0D1h, 0DFh, 0D0h, 0F4h, 0C8h, 1Fh, 0C9h, 91h, 0CBh
	db	0ADh, 0CBh, 5Eh, 0CCh, 26h, 0CCh, 42h, 0CCh, 0DFh, 0CBh, 0Ah, 0CCh, 0FFh, 0C8h, 46h, 0D2h
	db	51h, 0D2h, 76h, 0D2h, 85h, 0D2h, 0EEh, 0D2h, 0FCh, 0D2h, 9, 0D3h, 16h, 0D3h, 25h, 0D3h
	db	0B2h, 0D3h, 50h, 0D3h, 71h, 0D3h, 81h, 0D3h, 0C2h, 0D3h, 62h, 0D3h, 92h, 0D3h, 0A2h, 0D3h
	db	0CDh, 0D5h, 0F9h, 0D5h, 0C6h, 0D2h, 20h, 0D1h, 5Bh, 0CFh, 60h, 0CFh, 65h, 0CFh, 6Ah, 0CFh
	db	6Fh, 0CFh, 75h, 0CFh, 7Bh, 0CFh, 81h, 0CFh, 87h, 0CFh, 8Bh, 0CFh, 90h, 0CFh, 99h, 0CFh
	db	0E4h, 0CFh, 0F2h, 0CFh, 0A2h, 0CFh, 0B1h, 0CFh, 0C2h, 0CFh, 0D3h, 0CFh, 0, 0D0h, 0Dh, 0D0h
	db	1Ah, 0D0h, 2Eh, 0D0h, 45h, 0D0h, 59h, 0D0h, 66h, 0D0h, 73h, 0D0h, 80h, 0D0h, 8Dh, 0D0h
	db	0C3h, 0D0h, 39h, 0DFh, 28h, 0DEh, 76h, 0DEh, 0D0h, 0DEh, 0BEh, 0DDh, 0F8h, 0EAh, 0FCh
	db	0EAh, 0CDh, 0E9h, 2Eh, 0E7h, 78h, 0E9h, 17h, 0E1h, 5Eh, 0E2h, 0B0h, 0E6h, 0A0h, 0E2h, 0EEh
	db	0E0h, 15h, 0C7h, 9Bh, 0C7h, 0DAh, 0C8h, 0A9h, 0C7h, 0E7h, 0C8h, 62h, 0C8h, 96h, 0C8h, 6Fh
	db	0C8h, 0A3h, 0C8h, 0BDh, 0C8h, 0CAh, 0C8h, 62h, 0C7h, 70h, 0C7h, 84h, 0C7h, 0EFh, 0C7h
	db	0FDh, 0C7h, 46h, 0C7h, 54h, 0C7h, 7Ch, 0C8h, 89h, 0C8h, 2Ch, 0C7h, 39h, 0C7h, 0Bh, 0C8h
	db	2Eh, 0C8h, 9Ch, 0C5h, 0DFh, 0C5h, 28h, 0C6h, 77h, 0C6h, 9Fh, 0C6h, 0B6h, 0C6h, 0CDh, 0C6h
	db	0E4h, 0C6h, 0FEh, 0C6h, 5Bh, 0CFh, 60h, 0CFh, 65h, 0CFh, 6Ah, 0CFh, 65h, 0CFh, 6Fh, 0CFh
	db	75h, 0CFh, 6Fh, 0CFh, 7Bh, 0CFh, 81h, 0CFh, 7Bh, 0CFh, 8Bh, 0CFh, 90h, 0CFh, 99h, 0CFh
	db	0ABh, 0C5h, 0DAh, 0C8h, 0E7h, 0C8h, 9Bh, 0C7h, 0A9h, 0C7h, 62h, 0C8h, 50h, 0C8h, 6Fh, 0C8h
	db	96h, 0C8h, 0A3h, 0C8h, 0B0h, 0C8h, 20h, 0D1h, 1Fh, 0C9h, 0ADh, 0CBh, 91h, 0CBh, 26h, 0CCh
	db	42h, 0CCh, 0DFh, 0CBh, 0Ah, 0CCh, 0FFh, 0C8h, 5Eh, 0CCh, 85h, 0D6h, 92h, 0D6h, 7
	db	'COMMENT', 4, '.ERR', 6, '.ERRNZ', 5, '.ERRE', 5, '.ERR1', 5, '.ERR2', 5, '.ERRB', 7
	db	'.ERRDEF', 7, '.ERRDIF', 7, '.ERRIDN', 6, '.ERRNB', 8, '.ERRNDEF', 8, '.ERRDIFI', 8
	db	'.ERRIDNI', 4, '%OUT', 5, 'TITLE', 6, 'SUBTTL', 1, 25h, 2, 49h, 46h, 3, 49h, 46h, 45h
	db	3, 49h, 46h, 31h, 3, 49h, 46h, 32h, 3, 49h, 46h, 42h, 5, 'IFDEF', 5, 'IFDIF'
	db	5, 'IFIDN', 4, 'IFNB', 6, 'IFNDEF', 6, 'IFDIFI', 6, 'IFIDNI', 6, 'ELSEIF', 7, 'ELSEIFE', 7
	db	'ELSEIF1', 7, 'ELSEIF2', 7, 'ELSEIFB', 9, 'ELSEIFDEF', 9, 'ELSEIFDIF', 9, 'ELSEIFIDN', 8
	db	'ELSEIFNB', 0Ah, 'ELSEIFNDEF', 0Ah, 'ELSEIFDIFI', 0Ah, 'ELSEIFIDNI', 7, 'INCLUDE', 0Ah
	db	'INCLUDELIB', 4, 'NAME', 5, 'EXTRN', 6, 'PUBLIC', 4, 'COMM', 6, 'GLOBAL', 9, 'PUBLICDLL'
	db	2, 44h, 42h, 2, 44h, 57h, 2, 44h, 44h, 2, 44h, 51h, 2, 44h, 50h, 2
	db	44h, 46h, 2, 44h, 54h, 3, 41h, 44h, 44h, 2, 4Fh, 52h, 3, 41h, 44h, 43h
	db	3, 53h, 42h, 42h, 3, 41h, 4Eh, 44h, 3, 53h, 55h, 42h, 3, 58h, 4Fh, 52h
	db	3, 43h, 4Dh, 50h, 4, 'XCHG', 4, 'TEST', 3, 4Dh, 4Fh, 56h, 3, 45h, 53h, 43h
	db	3, 4Ah, 4Dh, 50h, 4, 'CALL', 3, 49h, 4Eh, 54h, 3, 49h, 4Eh, 43h, 3, 44h
	db	45h, 43h, 4, 'PUSH', 3, 50h, 4Fh, 50h, 3, 41h, 41h, 44h, 3, 41h, 41h, 4Dh
	db	2, 49h, 4Eh, 3, 4Fh, 55h, 54h, 3, 4Ch, 45h, 41h, 3, 4Ch, 44h, 53h, 3
	db	4Ch, 45h, 53h, 3, 44h, 49h, 56h, 3, 4Dh, 55h, 4Ch, 4, 'IDIV', 4, 'IMUL', 3
	db	4Eh, 45h, 47h, 3, 4Eh, 4Fh, 54h, 3, 52h, 4Fh, 4Ch, 3, 52h, 4Fh, 52h, 3
	db	53h, 41h, 4Ch, 3, 53h, 48h, 4Ch, 3, 53h, 41h, 52h, 3, 53h, 48h, 52h, 3
	db	52h, 43h, 4Ch, 3, 52h, 43h, 52h, 3, 41h, 41h, 41h, 3, 41h, 41h, 53h, 3
	db	43h, 42h, 57h, 3, 43h, 4Ch, 43h, 3, 43h, 4Ch, 44h, 3, 43h, 4Ch, 49h, 3
	db	43h, 4Dh, 43h, 5, 'CMPSB', 5, 'CMPSW', 3, 43h, 57h, 44h, 3, 44h, 41h, 41h, 3
	db	44h, 41h, 53h, 3, 48h, 4Ch, 54h, 4, 'INTO', 4, 'IRET', 4, 'LAHF', 5, 'LODSB', 5
	db	'LODSW', 5, 'MOVSB', 5, 'MOVSW', 3, 4Eh, 4Fh, 50h, 4, 'POPF', 5, 'PUSHF', 4, 'SAHF', 5
	db	'SCASB', 5, 'SCASW', 3, 53h, 54h, 43h, 3, 53h, 54h, 44h, 3, 53h, 54h, 49h, 5
	db	'STOSB', 5, 'STOSW', 4, 'WAIT', 5, 'XLATB', 4, 'STOS', 4, 'SCAS', 4, 'LODS', 4, 'XLAT', 4
	db	'MOVS', 4, 'CMPS', 4, 'LOCK', 3, 52h, 45h, 50h, 4, 'REPE', 4, 'REPZ', 5, 'REPNE', 5
	db	'REPNZ', 5, 'SEGCS', 5, 'SEGDS', 5, 'SEGSS', 5, 'SEGES', 5, 'SEGFS', 5, 'SEGGS', 3, 52h
	db	45h, 54h, 4, 'RETN', 4, 'RETF', 7, 'RETCODE', 2, 4Ah, 41h, 4, 'JNBE', 3, 4Ah, 41h
	db	45h, 3, 4Ah, 4Eh, 42h, 3, 4Ah, 4Eh, 43h, 2, 4Ah, 42h, 4, 'JNAE', 2, 4Ah
	db	43h, 3, 4Ah, 42h, 45h, 3, 4Ah, 4Eh, 41h, 4, 'JCXZ', 2, 4Ah, 45h, 2, 4Ah
	db	5Ah, 2, 4Ah, 47h, 4, 'JNLE', 3, 4Ah, 47h, 45h, 3, 4Ah, 4Eh, 4Ch, 2, 4Ah
	db	4Ch, 4, 'JNGE', 3, 4Ah, 4Ch, 45h, 3, 4Ah, 4Eh, 47h, 3, 4Ah, 4Eh, 45h, 3
	db	4Ah, 4Eh, 5Ah, 3, 4Ah, 4Eh, 4Fh, 3, 4Ah, 4Eh, 53h, 3, 4Ah, 4Eh, 50h, 3
	db	4Ah, 50h, 4Fh, 2, 4Ah, 4Fh, 2, 4Ah, 50h, 3, 4Ah, 50h, 45h, 2, 4Ah, 53h
	db	4, 'LOOP', 5, 'LOOPE', 5, 'LOOPZ', 6, 'LOOPNE', 6, 'LOOPNZ', 5, 'LOOPW', 6, 'LOOPWE', 6
	db	'LOOPWZ', 7, 'LOOPWNE', 7, 'LOOPWNZ', 4, 'FADD', 4, 'FDIV', 5, 'FDIVR', 4, 'FMUL', 4
	db	'FSUB', 5, 'FSUBR', 4, 'FCOM', 5, 'FCOMP', 3, 46h, 53h, 54h, 5, 'F2XM1', 4, 'FABS', 4
	db	'FCHS', 5, 'FCLEX', 7, 'FDECSTP', 5, 'FDISI', 4, 'FENI', 7, 'FINCSTP', 5, 'FINIT', 4
	db	'FLD1', 6, 'FLDL2E', 6, 'FLDL2T', 6, 'FLDLG2', 6, 'FLDLN2', 5, 'FLDPI', 4, 'FLDZ', 4
	db	'FNOP', 6, 'FPATAN', 5, 'FPREM', 5, 'FPTAN', 7, 'FRNDINT', 6, 'FSCALE', 5, 'FSQRT', 4
	db	'FTST', 4, 'FXAM', 7, 'FXTRACT', 5, 'FYL2X', 7, 'FYL2XP1', 6, 'FNCLEX', 6, 'FNDISI', 5
	db	'FNENI', 6, 'FNINIT', 5, 'FADDP', 5, 'FDIVP', 6, 'FDIVRP', 5, 'FMULP', 5, 'FSUBP', 6
	db	'FSUBRP', 4, 'FXCH', 6, 'FCOMPP', 5, 'FFREE', 5, 'FIADD', 5, 'FICOM', 6, 'FICOMP', 5
	db	'FIDIV', 6, 'FIDIVR', 5, 'FIMUL', 4, 'FIST', 5, 'FISUB', 6, 'FISUBR', 5, 'FLDCW', 5
	db	'FSTCW', 5, 'FSTSW', 6, 'FNSTCW', 6, 'FNSTSW', 6, 'FLDENV', 6, 'FRSTOR', 5, 'FSAVE', 6
	db	'FSTENV', 6, 'FNSAVE', 7, 'FNSTENV', 3, 46h, 4Ch, 44h, 4, 'FSTP', 4, 'FILD', 5, 'FISTP', 4
	db	'FBLD', 5, 'FBSTP', 5, 'FWAIT', 6, 'FSETPM', 5, 'FUCOM', 6, 'FUCOMP', 7, 'FUCOMPP', 6
	db	'FPREM1', 4, 'FCOS', 4, 'FSIN', 7, 'FSINCOS', 5, 'PUSHA', 4, 'POPA', 5, 'LEAVE', 4, 'INSB'
	db	4, 'INSW', 5, 'OUTSB', 5, 'OUTSW', 3, 49h, 4Eh, 53h, 4, 'OUTS', 5, 'BOUND', 5, 'ENTER'
	db	4, 'ARPL', 4, 'CLTS', 4, 'LLDT', 4, 'LMSW', 3, 4Ch, 54h, 52h, 4, 'SLDT', 4, 'SMSW'
	db	3, 53h, 54h, 52h, 4, 'VERR', 4, 'VERW', 4, 'LGDT', 4, 'LIDT', 4, 'SGDT', 4, 'SIDT'
	db	3, 4Ch, 41h, 52h, 3, 4Ch, 53h, 4Ch, 4, 'INVD', 6, 'WBINVD', 6, 'INVLPG', 2, 42h
	db	54h, 3, 42h, 54h, 43h, 3, 42h, 54h, 52h, 3, 42h, 54h, 53h, 3, 42h, 53h
	db	46h, 3, 42h, 53h, 52h, 5, 'MOVSX', 5, 'MOVZX', 4, 'SHLD', 4, 'SHRD', 4, 'SETA', 5
	db	'SETAE', 4, 'SETB', 5, 'SETBE', 4, 'SETC', 4, 'SETE', 4, 'SETG', 5, 'SETGE', 4, 'SETL', 5
	db	'SETLE', 5, 'SETNA', 6, 'SETNAE', 5, 'SETNB', 6, 'SETNBE', 5, 'SETNC', 5, 'SETNE', 5
	db	'SETNG', 6, 'SETNGE', 5, 'SETNL', 6, 'SETNLE', 5, 'SETNO', 5, 'SETNP', 5, 'SETNS', 5
	db	'SETNZ', 4, 'SETO', 4, 'SETP', 5, 'SETPE', 5, 'SETPO', 4, 'SETS', 4, 'SETZ', 4, 'CWDE', 5
	db	'CMPSD', 3, 43h, 44h, 51h, 4, 'INSD', 5, 'IRETD', 5, 'LODSD', 5, 'MOVSD', 5, 'OUTSD', 5
	db	'POPAD', 5, 'POPFD', 6, 'PUSHAD', 6, 'PUSHFD', 5, 'SCASD', 5, 'STOSD', 3, 4Ch, 53h, 53h, 3
	db	4Ch, 46h, 53h, 3, 4Ch, 47h, 53h, 5, 'LOOPD', 6, 'LOOPDE', 6, 'LOOPDZ', 7, 'LOOPDNE', 7
	db	'LOOPDNZ', 5, 'JECXZ', 6, 'ENTERW', 6, 'ENTERD', 6, 'LEAVEW', 6, 'LEAVED', 5, 'BSWAP', 4
	db	'XADD', 7, 'CMPXCHG', 6, '?DEBUG', 5, 'LOCAL', 3, 41h, 52h, 47h, 4, 'USES', 6, 'ASSUME', 5
	db	'ALIGN', 7, 'DISPLAY', 6, 'DOSSEG', 5, 'MODEL', 7, 'CODESEG', 5, 'STACK', 5, 'CONST', 7
	db	'DATASEG', 8, 'UDATASEG', 7, 'FARDATA', 8, 'UFARDATA', 0Bh, 'STARTUPCODE', 4, 'EVEN', 8
	db	'EVENDATA', 5, 'EXITM', 4, 'ENDM', 3, 45h, 52h, 52h, 5, 'ERRIF', 6, 'ERRIFE', 6, 'ERRIF1'
	db	6, 'ERRIF2', 6, 'ERRIFB', 8, 'ERRIFDEF', 8, 'ERRIFDIF', 8, 'ERRIFIDN', 7, 'ERRIFNB', 9
	db	'ERRIFNDEF', 9, 'ERRIFDIFI', 9, 'ERRIFIDNI', 4, 'ELSE', 5, 'ENDIF', 3, 4Fh, 52h, 47h, 5
	db	'RADIX', 5, 'P8086', 4, 'P186', 5, 'P286N', 4, 'P286', 5, 'P386N', 4, 'P386', 5, 'P486N'
	db	4, 'P486', 5, 'PNO87', 5, 'P8087', 4, 'P287', 4, 'P387', 8, 'MULTERRS', 0Ah, 'NOMULTERRS'
	db	4, 'WARN', 6, 'NOWARN', 6, 'MASM51', 8, 'NOMASM51', 4, 'EMUL', 6, 'NOEMUL', 5, 'IDEAL', 4
	db	'MASM', 6, 'QUIRKS', 5, 'JUMPS', 7, 'NOJUMPS', 5, 'SMART', 7, 'NOSMART', 6, 'LOCALS', 8
	db	'NOLOCALS', 5, 'MACRO', 4, 'REPT', 3, 49h, 52h, 50h, 4, 'IRPC', 5, 'PURGE', 5, 'STRUC', 5
	db	'UNION', 6, 'RECORD', 7, 'SEGMENT', 4, 'ENDS', 4, 'PROC', 4, 'ENDP', 5, 'LABEL', 5
	db	'GROUP', 3, 45h, 4Eh, 44h, 8, '%TABSIZE', 5, '%CREF', 5, '%LIST', 7, '%NOCREF', 7
	db	'%NOLIST', 5, '%MACS', 6, '%CONDS', 7, '%NOMACS', 8, '%NOCONDS', 5, '%INCL', 7, '%NOINCL'
	db	8, '%CREFALL', 8, '%CREFREF', 9, '%CREFUREF', 4, '%TOC', 6, '%NOTOC', 5, '%SYMS', 7
	db	'%NOSYMS', 5, '%CTLS', 7, '%NOCTLS', 6, '%TRUNC', 8, '%NOTRUNC', 9, '%PUSHLCTL', 8
	db	'%POPLCTL', 8, '%NEWPAGE', 9, '%PAGESIZE', 6, '%TITLE', 7, '%SUBTTL', 6, '%DEPTH', 6
	db	'%LINUM', 5, '%PCNT', 4, '%BIN', 5, '%TEXT', 5, '.8086', 4, '.186', 4, '.286', 5, '.286P'
	db	5, '.286C', 4, '.386', 5, '.386P', 5, '.386C', 4, '.486', 5, '.486P', 5, '.486C', 5
	db	'.8087', 4, '.287', 4, '.387', 4, 'PAGE', 5, '.LIST', 6, '.XLIST', 5, '.CREF', 6, '.XCREF'
	db	5, '.LALL', 5, '.XALL', 5, '.SALL', 7, '.LFCOND', 7, '.SFCOND', 7, '.TFCOND', 6, '.RADIX'
	db	6, '.MODEL', 6, '.STACK', 5, '.CODE', 5, '.DATA', 6, '.DATA?', 8, '.FARDATA', 9
	db	'.FARDATA?', 8, '.STARTUP', 6, '.CONST', 6, '.ALPHA', 4, '.SEQ', 81h, 3Ch, 81h, 3Eh, 1
	db	3Fh, 5, 'MACRO', 4, 'REPT', 3, 49h, 52h, 50h, 4, 'IRPC', 1, 25h, 4, 'ENDM', 5
	db	'LOCAL', 7, 'RETURNS', 2, 40h, 40h, 2, 40h, 42h, 2, 40h, 46h, 9, '@CodeSize', 9
	db	'@DataSize', 9, '@FileName', 4, '@Cpu', 9, '@WordSize', 6, '@Model', 7, '@curseg', 5
	db	'@code', 5, '@data', 8, '@fardata', 9, '@fardata?', 4, 'CODE', 4, 'DATA', 5, 'CONST', 3
	db	42h, 53h, 53h, 5, 'STACK', 8, 'FAR_DATA', 7, 'FAR_BSS', 5, '_TEXT', 5, '_DATA', 4, '_BSS'
	db	6, 'DGROUP', 4, 'BYTE', 4, 'WORD', 5, 'DWORD', 4, 'PARA', 4, 'PAGE', 7, 'PRIVATE', 6
	db	'PUBLIC', 5, 'STACK', 6, 'COMMON', 6, 'MEMORY', 2, 41h, 54h, 5, 'USE16', 5, 'USE32', 7
	db	'VIRTUAL', 7, 'MEMPAGE', 8, 'READONLY', 8, 'EXECONLY', 8, 'EXECREAD', 9, 'READWRITE', 8
	db	'FARSTACK', 9, 'NEARSTACK', 4, 'TINY', 5, 'SMALL', 6, 'MEDIUM', 7, 'COMPACT', 5, 'LARGE'
	db	4, 'HUGE', 6, 'TCHUGE', 7, 'TPASCAL', 1, 43h, 1, 42h, 1, 45h, 1, 4Ch, 1, 53h
	db	1, 46h, 3, 42h, 52h, 4Bh, 3, 50h, 52h, 4Fh, 3, 49h, 43h, 47h, 3, 50h
	db	44h, 43h, 3, 41h, 53h, 53h, 3, 4Fh, 50h, 53h, 3, 4Fh, 50h, 50h, 3, 4Fh
	db	50h, 49h, 3, 4Ch, 43h, 4Fh, 3, 4Fh, 56h, 46h, 3, 52h, 45h, 53h, 3, 54h
	db	50h, 49h, 3, 50h, 51h, 4Bh, 3, 41h, 4Ch, 4Eh, 3, 47h, 54h, 50h, 3, 4Dh
	db	43h, 50h, 1, 43h, 5, 'BASIC', 7, 'FORTRAN', 6, 'PASCAL', 0Ah, 'NOLANGUAGE', 6, 'PROLOG', 6
	db	'NORMAL', 7, 'WINDOWS', 7, 'ODDNEAR', 6, 'ODDFAR', 7, 'SIZESTR', 6, 'CATSTR', 6, 'SUBSTR'
	db	5, 'INSTR', 81h, 3Ah, 81h, 3Dh, 2, 44h, 42h, 2, 44h, 57h, 2, 44h, 44h, 3
	db	45h, 51h, 55h, 2, 44h, 51h, 2, 44h, 50h, 2, 44h, 46h, 2, 44h, 54h, 4
	db	'PROC', 4, 'ENDP', 5, 'LABEL', 7, 'SEGMENT', 4, 'ENDS', 5, 'GROUP', 5, 'MACRO', 5, 'STRUC'
	db	6, 'RECORD', 5, 'UNION', 81h, 5Dh, 3, 44h, 55h, 50h, 1, 2Eh, 81h, 29h, 81h, 2Ch
	db	1, 24h, 3, 41h, 42h, 53h, 4, 'USES', 2, 53h, 54h, 7, 'NOTHING', 3, 50h, 54h
	db	52h, 7, 'UNKNOWN', 4, 'BYTE', 4, 'WORD', 5, 'DWORD', 5, 'QWORD', 5, 'PWORD', 5, 'FWORD', 5
	db	'TBYTE', 5, 'SHORT', 4, 'NEAR', 3, 46h, 41h, 52h, 4, 'PROC', 7, 'DATAPTR', 7, 'CODEPTR', 5
	db	'.TYPE', 5, 'SHORT', 5, 'SMALL', 5, 'LARGE', 7, 'SYMTYPE', 2, 4Fh, 52h, 3, 58h, 4Fh, 52h
	db	3, 41h, 4Eh, 44h, 3, 4Eh, 4Fh, 54h, 2, 45h, 51h, 2, 4Eh, 45h, 2, 4Ch
	db	54h, 2, 4Ch, 45h, 2, 47h, 54h, 2, 47h, 45h, 81h, 2Bh, 81h, 2Dh, 81h, 2Ah
	db	81h, 2Fh, 3, 4Dh, 4Fh, 44h, 3, 53h, 48h, 4Ch, 3, 53h, 48h, 52h, 4, 'TYPE'
	db	4, 'HIGH', 3, 4Ch, 4Fh, 57h, 6, 'OFFSET', 3, 53h, 45h, 47h, 4, 'THIS', 81h, 5Bh
	db	81h, 28h, 6, 'LENGTH', 4, 'SIZE', 4, 'MASK', 5, 'WIDTH', 2, 41h, 4Ch, 2, 43h, 4Ch
	db	2, 44h, 4Ch, 2, 42h, 4Ch, 2, 41h, 48h, 2, 43h, 48h, 2, 44h, 48h, 2
	db	42h, 48h, 3, 45h, 41h, 58h, 3, 45h, 43h, 58h, 3, 45h, 44h, 58h, 3, 45h
	db	42h, 58h, 3, 45h, 53h, 50h, 3, 45h, 42h, 50h, 3, 45h, 53h, 49h, 3, 45h
	db	44h, 49h, 3, 43h, 52h, 30h, 3, 43h, 52h, 32h, 3, 43h, 52h, 33h, 3, 44h
	db	52h, 30h, 3, 44h, 52h, 31h, 3, 44h, 52h, 32h, 3, 44h, 52h, 33h, 3, 44h
	db	52h, 36h, 3, 44h, 52h, 37h, 3, 54h, 52h, 33h, 3, 54h, 52h, 34h, 3, 54h
	db	52h, 35h, 3, 54h, 52h, 36h, 3, 54h, 52h, 37h, 2, 41h, 58h, 2, 43h, 58h
	db	2, 44h, 58h, 2, 42h, 58h, 2, 53h, 50h, 2, 42h, 50h, 2, 53h, 49h, 2
	db	44h, 49h, 2, 45h, 53h, 2, 43h, 53h, 2, 53h, 53h, 2, 44h, 53h, 2, 46h
	db	53h, 2, 47h, 53h, 4, 'BYTE', 4, 'WORD', 5, 'DWORD', 5, 'QWORD', 5, 'PWORD', 5, 'FWORD'
	db	5, 'TBYTE', 4, 'NEAR', 3, 46h, 41h, 52h, 1, 3Fh, 2, 44h, 53h, 2, 53h, 53h
	db	2, 45h, 53h, 2, 43h, 53h, 2, 46h, 53h, 2, 47h, 53h, 6, 'FIWRQQ', 6, 'FIDRQQ'
	db	6, 'FIARQQ', 6, 'FICRQQ', 6, 'FIERQQ', 6, 'FISRQQ', 6, 'FIFRQQ', 6, 'FIGRQQ', 6, 'FJARQQ'
	db	6, 'FJCRQQ', 6, 'FJSRQQ', 6, 'FJFRQQ', 6, 'FJGRQQ', 3, 41h, 44h, 44h, 3, 53h, 55h, 42h
	db	3, 43h, 4Dh, 50h, 3, 4Dh, 4Fh, 56h, 3, 4Ah, 4Dh, 50h, 4, 'CALL', 4, 'PUSH'
	db	3, 'POP'

; COMMAND_TAIL_PTR (DGROUP:36A2h): Offset of the DOS command tail in the PSP, where argument reading starts.
	db	0, 0	;@19602

; PSP_SEGMENT (DGROUP:36A4h): Segment of the program segment prefix, also the command tail's segment.
	db	0, 0	;@19604

; PROGRAM_PATH_OFFSET (DGROUP:36A6h): Offset of TASM's own path in the environment block, used to find TASM.CFG.
	db	0, 0	;@19606

; ENVIRONMENT_SEGMENT (DGROUP:36A8h): Segment of the DOS environment block, zero before DOS 3.
	db	0, 0	;@19608

; SAVED_INT18_VECTOR (DGROUP:36AAh): Original INT 18h vector saved by HOOK_INT18 and restored at exit.
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	;@1960A
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0

; SWITCH_CHAR (DGROUP:36D9h): The switch character last seen on the command line, a slash or a hyphen.
	db	0	;@19639

; ASSEMBLY_FATAL (DGROUP:36DAh): Set when the assembly of the current file ended in a fatal error.
	db	0	;@1963A

; ASSEMBLY_ACTIVE (DGROUP:36DBh): Set while a file is being assembled, so Ctrl C can finish the assembly.
	db	0	;@1963B

; DELETE_OBJECT_FILE (DGROUP:36DCh): Set when an error was reported, so the object file is deleted afterwards.
	db	0, 0	;@1963C

; OPTION_BLOCK_LIMIT (DGROUP:36DEh): Size in bytes of the memory block holding the option sets.
	db	0, 0	;@1963E

; FIRST_OPTION_SET (DGROUP:36E0h): Far pointer to the first option set of the command line.
	db	0, 0, 0, 0	;@19640

; CURRENT_OPTION_SET (DGROUP:36E4h): Far pointer to the option set the options now being parsed go into.
	db	0, 0, 0, 0	;@19644

; OPTION_BLOCK_END (DGROUP:36E8h): Offset of the first free byte in the option sets block.
	db	0, 0	;@19648

; FREE_MEMORY_SEGMENT (DGROUP:36EAh): First free paragraph above DGROUP and the stack, given to the heap.
	db	0, 0	;@1964A

; FREE_MEMORY_PARAS (DGROUP:36ECh): Number of free paragraphs from the free memory segment to the top of memory.
	db	0, 0	;@1964C

; STARTUP_CODE_SEGMENT (DGROUP:36EEh): Segment of the startup code area given back to the heap once assembly starts.
	db	0, 0	;@1964E

; STARTUP_CODE_PARAS (DGROUP:36F0h): Size in paragraphs of the startup code area given back to the heap.
	db	0, 0	;@19650

; ARG_POINTER (DGROUP:36F2h): Far pointer to the next character of the arguments, in the command tail or a response file buffer.
	db	0, 0, 0, 0	;@19652

; RESPONSE_HANDLE (DGROUP:36F6h): DOS handle of the response file being read, zero for the command line.
	db	0, 0	;@19656

; RESPONSE_STACK_TOP (DGROUP:36F8h): Top of the stack of suspended argument sources for nested response files.
	db	0, 0	;@19658

; RESPONSE_BUFFER_END (DGROUP:36FAh): End of the data read into the response file buffer.
	db	0, 0	;@1965A

; PEEKED_ARG_CHAR (DGROUP:36FCh): Argument character read ahead by PEEK_ARG_CHAR, zero when none.
	db	0	;@1965C

; ARG_DELIMITER (DGROUP:36FDh): The character that ended the last file name argument, such as a comma or semicolon.
	db	0	;@1965D

; ARG_TEXT_DEST (DGROUP:36FEh): Where COPY_ARG_TEXT puts the text of the current argument.
	db	0, 0	;@1965E

; FILE_ERROR_COUNT (DGROUP:3700h): Errors reported for the file being assembled, shown as Error messages.
	db	0, 0	;@19660

; FILE_WARNING_COUNT (DGROUP:3702h): Warnings reported for the file being assembled, shown as Warning messages.
	db	0, 0	;@19662

; MAX_PASSES (DGROUP:3704h): Number of passes allowed by the /m option, used to show the passes made.
	db	0, 0	;@19664

; ARG_DEFAULT_NAME (DGROUP:3706h): Default file name used when a listing or cross reference field is left empty after a comma.
	db	0, 0	;@19666

; OPTION_SWITCH_TEXT (DGROUP:3708h): Text of the option being handled, switch character first, for error messages.
	db	0, 0, 0, 0, 0	;@19668

; SOURCE_FILE_NAME (DGROUP:370Dh): Name of the source file, also used for response file names.
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	;@1966D
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0

; OBJECT_FILE_NAME (DGROUP:375Dh): Name of the object file, with .OBJ by default.
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	;@196BD
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0

; LIST_FILE_NAME (DGROUP:37ADh): Name of the listing file, also used as a scratch text buffer.
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	;@1970D
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0

; XREF_FILE_NAME (DGROUP:37FDh): Name of the cross reference file, with .XRF by default.
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	;@1975D
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
DATA	ends

BSS	segment byte public 'BSS'
	db	1FF7h dup (?)	;@19819
BSS	ends

STK	segment para stack 'STACK'
; STACK_AREA: the program's stack.
STACK_AREA	db	40Ah dup (?)	;@1B810
STK	ends
	end
