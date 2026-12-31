; CONST.INC: the bits, codes and characters. All but the last lines are the same as in TASM 3.0.

; characters
TAB				equ	9
LF				equ	0Ah
CR				equ	0Dh
EOF_CHAR			equ	1Ah		; DOS's old end-of-file mark

; DOS functions (AH of INT 21h)
FN_PRINT			equ	9
FN_SET_DTA			equ	1Ah
FN_SET_VECTOR			equ	25h
FN_GET_DATE			equ	2Ah
FN_GET_TIME			equ	2Ch
FN_GET_DTA			equ	2Fh
FN_VERSION			equ	30h
FN_GET_VECTOR			equ	35h
FN_COUNTRY			equ	38h
FN_CREATE			equ	3Ch
FN_OPEN				equ	3Dh
FN_CLOSE			equ	3Eh
FN_READ				equ	3Fh
FN_WRITE			equ	40h
FN_DELETE			equ	41h
FN_SEEK				equ	42h
FN_ALLOC			equ	48h
FN_FREE				equ	49h
FN_SETBLOCK			equ	4Ah		; changes the size of a block of memory
FN_EXIT				equ	4Ch
FN_FIND_FIRST			equ	4Eh
FN_FIND_NEXT			equ	4Fh
FN_FILE_TIME			equ	57h

; MODE_FLAGS and START_MODE_FLAGS: how the source is assembled
MODEF_JUMPS			equ	1		; JUMPS: a jump out of range is turned round over a near one
MODEF_P186			equ	2		; 80186 instructions allowed
MODEF_P286			equ	4		; 80286
MODEF_P386			equ	8		; 80386
MODEF_P486			equ	10h		; 80486
MODEF_SMART			equ	20h		; SMART: smart code generation
MODEF_EMUL			equ	40h		; EMUL: coprocessor instructions for the emulator
MODEF_PRIVILEGED		equ	80h		; the privileged instructions too
MODEF_P8087			equ	100h		; 8087 instructions allowed
MODEF_MULTERRS			equ	200h		; MULTERRS: more than one error reported per line
MODEF_P287			equ	400h		; 80287
MODEF_P387			equ	800h		; 80387
MODEF_IDEAL			equ	1000h		; Ideal mode; else MASM mode
MODEF_NOQUIRKS			equ	2000h		; MASM's quirks are not followed
MODEF_NOMASM51			equ	4000h		; MASM 5.1's additions are off
MODEF_LOCALS			equ	8000h		; LOCALS: symbols with the local prefix belong to their procedure
MODEF_PROCESSORS		equ	0D9Eh		; every processor and coprocessor bit
MODEF_COPROCESSORS		equ	0D00h

; OPTION_FLAGS and OPTSET_FLAGS: the command line options
OPTF_CASE_GLOBALS		equ	1		; /mx: case counts in public and external names
OPTF_CASE_ALL			equ	2		; /ml: case counts in every name
OPTF_NO_DEBUG_COMENTS		equ	4		; /q: only the records needed for linking
OPTF_LINE_NUMBERS		equ	8		; /zd, /zi: line numbers in the object file
OPTF_ALPHABETIC			equ	10h		; /a: segments in alphabetic order
OPTF_CREF_IN_LISTING		equ	20h		; /c: cross-reference in the listing
OPTF_REAL_8087			equ	40h		; /r, /e: coprocessor instructions as they are
OPTF_NO_SYMBOL_TABLE		equ	80h		; /n: no symbol tables in the listing
OPTF_PHAR_LAP			equ	100h		; /op: 32-bit fixups for Phar Lap's linker
OPTF_EMULATE_8087		equ	200h		; /e: coprocessor instructions for the emulator
OPTF_QUIET			equ	400h		; /t: no messages when all went well
OPTF_OVERLAY_CODE		equ	800h		; /o: object file for overlays
OPTF_LIST_FALSE_CONDS		equ	1000h		; /x: false conditionals in the listing
OPTF_SHOW_LINES			equ	2000h		; /z: the source line with each error message
OPTF_SYMBOLS			equ	4000h		; /zi: symbols for the debugger
OPTF_EXPANDED_LISTING		equ	8000h		; /la: the listing shows the code TASM generates

; LISTING_FLAGS and START_LIST_FLAGS: what the listing shows
LISTF_LIST			equ	1		; %LIST: lines are listed
LISTF_CONTROLS			equ	2		; %CTLS: the listing directives too
LISTF_INCLUDES			equ	4		; %INCL: the lines of include files
LISTF_MACROS			equ	8		; %MACS, .XALL: macro lines that give code
LISTF_FALSE_CONDS		equ	10h		; %CONDS: the lines of false conditionals
LISTF_ALL_MACRO_LINES		equ	20h		; .LALL: every macro line
LISTF_TRUNCATE			equ	40h		; %TRUNC: long fields cut off
LISTF_SYMBOLS			equ	80h		; %SYMS: the symbol tables
LISTF_ONLY_UNREFERENCED		equ	100h		; %CREFUREF: only symbols without a reference
LISTF_ONLY_REFERENCED		equ	200h		; %CREFREF: only symbols with a reference
LISTF_CREF			equ	400h		; %CREF: references are collected
LISTF_CREF_COLUMN		equ	800h		; /c, %CREF: the symbol tables have the cross-reference column
LISTF_TOC			equ	1000h		; %TOC: a table of contents

; PASS_FLAGS: the pass that runs
PASSF_LISTONLY			equ	1		; a pass only for the listing
PASSF_REPLAY			equ	2		; the lines kept by the last pass are assembled again
PASSF_MOVED			equ	4		; a pass made again because locations moved
PASSF_SECOND			equ	8		; a second full pass, as asked for by a pass dependent construct
PASSF_LISTING			equ	10h		; the pass that writes the listing

; RADIX_AND_STACK_FLAGS
RSF_FAR_PROC			equ	10h		; the procedure is far
RSF_IN_PROC			equ	20h		; inside a procedure
RSF_FARSTACK			equ	40h		; the stack is not in DGROUP
RSF_TPASCAL			equ	80h		; the Turbo Pascal model
RSF_RADIX			equ	3		; the default radix

; MODEL_AND_LANGUAGE and PARSED_LANGUAGE: the memory model and the language
MODELF_GIVEN			equ	1		; a model was given
MODELF_FAR_CODE			equ	2		; far code
MODELF_TINY			equ	4		; the tiny model
MODELF_FAR_DATA			equ	8		; far data
MODELF_LANGUAGE_GIVEN		equ	10h		; a language was given
MODELF_CALLEE_POPS		equ	20h		; the procedure removes its arguments (Pascal, Basic, Fortran)
MODELF_UNDERSCORE		equ	40h		; names get an underscore (C)
MODELF_TCHUGE			equ	80h		; Turbo C's huge model
MODELF_LANGUAGE			equ	70h		; the language bits

; PROC_LANGUAGE_FLAGS: the procedure's language and prolog; the low three bits are the prolog's type
PROCF_LANGUAGE_GIVEN		equ	10h		; as MODELF_LANGUAGE_GIVEN
PROCF_CALLEE_POPS		equ	20h		; as MODELF_CALLEE_POPS
PROCF_UNDERSCORE		equ	40h		; as MODELF_UNDERSCORE
PROCF_PROLOG_PENDING		equ	80h		; the prolog is still to be written
PROCF_PROLOG_TYPE		equ	3		; the prolog's type

; LEXER_FLAGS: how the next token is read
LEXF_DOTTED_NAME		equ	1		; a name goes on after a dot
LEXF_RAW			equ	2		; text macros are not expanded
LEXF_REAL			equ	4		; a number may be a real one
LEXF_BACKSLASH			equ	8		; a backslash is a token

; LINE_STATUS_FLAGS: the line being assembled
LINEF_FORWARD_REF		equ	1		; it has a forward reference or an undefined symbol
LINEF_KEEP_TEXT			equ	80h		; its text must be kept for the next pass
LINEF_ERROR_REPORTED		equ	2		; an error was reported
LINEF_HAS_CODE			equ	40h		; it gives code or moves the location

; OPND_FLAGS: an operand's contents
OPNDF_NUMBER_IS_TEXT		equ	1		; a number still in digits
OPNDF_NEGATIVE			equ	2		; with a minus sign
OPNDF_RELOCATABLE		equ	4		; an address the linker fixes up
OPNDF_INDEX			equ	10h		; an index register
OPNDF_SCALE			equ	20h		; a scaled index
OPNDF_REGISTER			equ	40h		; a register; with MEMORY a base register
OPNDF_MEMORY			equ	80h		; a memory operand

; OPND_STATE: an operand's form; as a word with OPND_FLAGS these are the high byte
OPSTF_ADDR16			equ	1		; a 16-bit address
OPSTF_ADDR32			equ	2		; a 32-bit address
OPSTF_OFFSET			equ	10h		; OFFSET was given
OPSTF_SEGMENT_PART		equ	20h		; SEG: the segment part
OPSTF_PTR_TYPE			equ	40h		; a type was given with PTR
OPSTF_BRACKETS			equ	80h		; written in brackets

; WARNING_FLAGS: the warning classes that are on (WARN, NOWARN, /w)
WARNF_BRK			equ	1		; brackets needed
WARNF_ALN			equ	2		; segment alignment
WARNF_PRO			equ	4		; CS override in protected mode
WARNF_ICG			equ	8		; inefficient code
WARNF_PDC			equ	10h		; pass dependent construction
WARNF_GTP			equ	20h		; global type mismatch
WARNF_ASS			equ	40h		; segment assumed 16 or 32 bit
WARNF_MCP			equ	80h		; MASM compatibility pass
WARNF_OPS			equ	100h		; open segment
WARNF_OPP			equ	200h		; open procedure
WARNF_OPI			equ	400h		; open IF
WARNF_LCO			equ	800h		; location counter overflow
WARNF_OVF			equ	1000h		; arithmetic overflow
WARNF_RES			equ	2000h		; reserved word used as a symbol
WARNF_TPI			equ	4000h		; ignored in the Turbo Pascal model
WARNF_PQK			equ	8000h		; constant assumed for [constant]

; SRC_KIND: a source
SRCF_TEXT_IN_MEMORY		equ	80h		; lines kept in memory, not a file
SRCF_END_READ			equ	40h		; the buffer holds the end of the file
SRCF_OPEN			equ	20h		; the file is open

; SEG_ATTR: a segment's attributes
SEGF_USE32			equ	1		; USE32
SEGF_VIRTUAL			equ	2		; VIRTUAL
SEGF_COMBINE			equ	1Ch		; the combine type
SEGC_COMMON			equ	18h
SEGF_ALIGN			equ	0E0h		; the alignment
SEGA_BYTE			equ	20h
SEGA_WORD			equ	40h
SEGA_PARA			equ	60h
SEGA_PAGE			equ	80h
SEGA_DWORD			equ	0A0h

; CONSOLE_FLAGS: what was shown already
CONF_BANNER_SHOWN		equ	1		; the banner
CONF_FILE_LINE_SHOWN		equ	2		; the "Assembling file" line

; type codes (OPND_SIZE, SYM_KIND of a label, DATA_TYPE_CODE)
TC_NONE				equ	0		; no type
TC_BYTE				equ	1
TC_WORD				equ	2
TC_DWORD			equ	3
TC_QWORD			equ	4
TC_PWORD			equ	5
TC_TBYTE			equ	6
TC_SHORT			equ	7
TC_NEAR				equ	8
TC_FAR				equ	9
TC_STRUC			equ	0Ah		; a structure or record
TC_MASK				equ	0Fh
TC_TYPED			equ	20h		; the type was given or is known

; SYM_KIND: a symbol's kind
KIND_UNDEFINED			equ	0		; used but not defined
KIND_TEXT_MACRO			equ	1		; EQU text
KIND_MACRO			equ	2
KIND_STRUCTURE			equ	3		; or a union
KIND_MEMBER			equ	4		; a structure's member
KIND_SEGMENT			equ	5
KIND_GROUP			equ	6
KIND_REGISTER			equ	7
KIND_EQUATE			equ	8		; a symbol given with =
KIND_EXTERNAL			equ	9		; an external value (ABS)
KIND_RECORD_FIELD		equ	0Ah
KIND_DIGIT_NAME			equ	0Bh		; a name that begins with a digit, for the scan
KIND_NUMERIC_EQU		equ	0Ch		; a number given with EQU
KIND_RECORD			equ	0Dh
KIND_ALIAS			equ	0Eh		; EQU to another symbol
KIND_PLACE_LABEL		equ	0Fh		; a label with one value per source place
KIND_NEW_SEGMENT		equ	10h		; a segment so far only named in a GROUP
KIND_LABEL_TYPE			equ	0Fh		; of a label: its type code
KIND_LABEL_EXTERNAL		equ	10h		; of a label: an external one
KIND_LABEL			equ	20h		; a label
KIND_MASK			equ	3Fh
SYMF_RESERVED			equ	10h		; a reserved word (a keyword: LOAD_KEYWORDS, FIND_KEYWORDS)
SYMF_PUBLIC			equ	80h
; SYM_DEBUG_TYPE: the symbol's debug type index and the bits above it
SYMN_DEBUG_TYPE			equ	0FFFh		; the index (SET_SYMBOL_DEBUG_TYPE)
SYMN_REFERENCED			equ	2000h		; a fixup refers to it (MARK_REFERENCED)
SYMN_PUBLICDLL			equ	4000h		; PUBLICDLL (MARK_PUBLICDLL)
SYMN_UNDERSCORE			equ	8000h		; the stored name has an underscore before it (DECORATE_PUBLIC_NAME)

; OBJ_KIND: the items of the object module, and the entries of a segment's stream
OBJK_SEGMENT			equ	0
OBJK_DATA_LIST			equ	1		; a list of data entries
OBJK_DUP			equ	2		; a DUP block
OBJK_BYTES			equ	3		; data bytes
OBJK_LINES			equ	4		; line numbers
OBJK_DEBUG_STREAM		equ	5		; debug entries
OBJK_FIXUPS			equ	6
OBJK_ROOM			equ	7		; reserved room
OBJK_DEPENDENCY			equ	8
OBJK_MODULE			equ	9
OBJK_GROUP			equ	0Ah
OBJK_PUBLIC			equ	0Bh
OBJK_EXTERN			equ	0Ch
OBJK_COMM			equ	0Dh
OBJK_MODEND			equ	0Eh
OBJK_ORG			equ	0Fh		; the location changed
OBJK_DOSSEG			equ	10h
OBJK_INCLUDELIB			equ	11h
OBJK_PUBLICDLL			equ	12h
OBJK_PUBLIC_REF			equ	13h		; a public only a fixup needs
OBJK_STATIC_SYMBOL		equ	14h
OBJK_STACK_SYMBOL		equ	15h
OBJK_TYPE_NAME			equ	16h
OBJK_STRUC_MEMBER		equ	17h
OBJK_RECORD_FIELD		equ	18h
OBJK_STRUC_TYPE			equ	19h
OBJK_UNION_TYPE			equ	1Ah
OBJK_NEAR_PTR_TYPE		equ	1Bh
OBJK_FAR_PTR_TYPE		equ	1Ch
OBJK_NEAR32_PTR_TYPE		equ	1Dh
OBJK_FAR32_PTR_TYPE		equ	1Eh
OBJK_ARRAY_TYPE			equ	1Fh

; object records (OMF)
OMF_THEADR			equ	80h
OMF_COMENT			equ	88h
OMF_EXTDEF			equ	8Ch
OMF_LNAMES			equ	96h
OMF_GRPDEF			equ	9Ah
OMF_COMDEF			equ	0B0h
OMF_LPUBDEF			equ	0B6h

; the statement keywords (STATEMENT_KEYWORDS, STATEMENT_HANDLER_TABLE). A keyword's symbol takes 2
; paragraphs, so its segment less the first keyword's is twice its number (STATEMENT_MASM,
; STATEMENT_IDEAL)
STATEMENT_KEYWORD_COUNT		equ	226h		; all of them (LOAD_KEYWORDS, STATEMENT_MASM)
IDEAL_SKIPPED_KEYWORDS		equ	17		; the first ones, which STATEMENT_IDEAL does not take
IDEAL_KEYWORD_COUNT		equ	476		; the ones after those that STATEMENT_IDEAL takes

; what 3.0 added
; SYM_KIND: the kinds of the statements TABLE, ENUM and TYPEDEF
KIND_TABLE			equ	11h		; a method table (TABLE)
KIND_ENUM			equ	12h
KIND_TYPEDEF			equ	13h
; MPARAM_FLAGS: how a macro's dummy argument is given a value (EXPAND_MACRO_CALL)
MPARF_REST			equ	1		; it takes the rest of the line (:REST, :VARARG)
MPARF_VARARG			equ	2		; with MPARF_REST: argument by argument, joined with commas
MPARF_REQUIRED			equ	4		; an empty argument is an error (:REQ)
MPARF_LOCAL			equ	8		; a LOCAL name: no argument is read
OPSTF_MEM_ADDR16		equ	4		; OPND_STATE of a memory operand: 16-bit addressing
OPSTF_MEM_ADDR32		equ	8		; OPND_STATE of a memory operand: 32-bit addressing
RSF_USE32			equ	8		; segments are 32-bit by default (MODEL under .386)
SEGC_PUBLIC			equ	8		; SEGF_COMBINE: public
SEGC_STACK			equ	14h		; SEGF_COMBINE: stack
SEGC_MEMORY			equ	4		; SEGF_COMBINE: memory
SEGA_MEMPAGE			equ	0C0h
OBJF_OBJECT			equ	1		; OBJECT_FLAGS: the open structure is an object
OBJF_GLOBAL			equ	2		; its STRUC line has GLOBAL
OBJF_FAR			equ	4		; the pointer to its method table is far
OBJF_CURRENT			equ	8		; an object is defined, for TBLINST and TBLINIT
PTRF_FAR			equ	1		; the byte after PARSED_PROLOG_TYPE: a far pointer
PTRF_32BIT			equ	2		; a pointer with a 32-bit offset
; SRC_KIND of a text source: its low bits say how the text is repeated (TEXT_START_ROUTINES,
; TEXT_REPEAT_ROUTINES, TEXT_END_ROUTINES, TEXT_FREE_ROUTINES)
SRCF_TEXT_MACROS		equ	40h		; a text source: text macros, not parameters, are replaced in it
SRCF_REPEAT_KIND		equ	3Fh		; mask of the repeat kind
SRCR_COUNT			equ	0		; a number of times: a macro (once), REPT
SRCR_ITEMS			equ	1		; once for each item: IRP, IRPC
SRCR_WHILE			equ	2		; while an expression is not 0: WHILE
; object item kinds of TASM 3.0
OBJK_QDEBUG_VERSION		equ	20h		; ?DEBUG V's debug information version
OBJK_TYPEDEF_NAME		equ	21h		; a TYPEDEF's name

; Interrupt 2Fh with AX = BOSS_SERVICE: the DOS extender's services, by the function in BX.
BOSS_SERVICE			equ	0FB42h
BOSS_GET_FAULT_HANDLER		equ	21h		; AX:BX = the handler of the fault CX
BOSS_SET_FAULT_HANDLER		equ	22h		; SI:DX becomes the handler of the fault CX
GP_FAULT			equ	0Dh		; the general protection fault
