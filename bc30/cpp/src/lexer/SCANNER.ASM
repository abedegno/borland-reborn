; segment: 21 at 0000
; in BCC: 20 at 2380
; in the IDE: 149 at 26C0
; opts: /ml /o
; SCANNER.ASM: the scanner, macros and directives, written in assembler for speed. C calls it through INPUT.H.
; The text of a macro has marks in it (CHAR_...). The reading stops at a mark as at the end of a buffer, and next_input_char does
; what the mark says. The parts:
;	SCANTOK.INC	lines, blanks and tokens
;	EXPAND.INC	names and macro calls
;	COMMENTS.INC	comments
;	NUMBERS.INC	numbers
;	DIRECTIV.INC	#define and the others
;	MACROS.INC	the texts of macros
;	INPUTS.INC	the stack of inputs

DGROUP		group	_DATA
_DATA		segment	para public 'DATA'
		include	SCANDEFS.INC
		extrn	BODY_LENGTH:word
		extrn	CURRENT_FILE:word
		extrn	CURRENT_LINE:word
		extrn	DIRECTIVE:word
		extrn	INPUT_LIMIT:word
		extrn	KEEP_END:word
		extrn	LITERAL_IN_LINE:word
		extrn	MESSAGE_LINE:word
		extrn	NAME_LENGTH:word
		extrn	NAME_LIMIT_WORD:word
		extrn	NAME_SUM:word
		extrn	TEXT_POINTER:word
		extrn	WIDE_CONSTANT:word
ifdef IDE
		extrn	LINES_DONE:word
		extrn	MESSAGE_COLUMN:word
		extrn	COMPILER_USE:byte
else
		extrn	ASSEMBLY_OUTPUT:byte
		extrn	ASSEMBLY_OUTPUT_TOO:byte
endif
		extrn	CHAR_TYPES:byte
		extrn	CPLUSPLUS:byte
		extrn	IN_DIRECTIVE:byte
		extrn	KEEP_NEXT_NAME:byte
		extrn	LANGUAGE:byte
		extrn	NAME_BUFFER:byte
		extrn	NAME_IS_PASTED:byte
		extrn	NAME_LIMIT:byte
		extrn	NAME_WAS_KEPT:byte
		extrn	NESTED_COMMENTS:byte
		extrn	NUMBER_TEXT:byte
ifndef BCC
		extrn	OPTION_S_C:byte
endif
		extrn	CONDITIONS:dword
		extrn	FILE_INPUT:dword
		extrn	FOUND_NAME:dword
		extrn	FREE_MACRO_INPUTS:dword
		extrn	INPUT:dword
		extrn	INPUT_POINTER:dword
		extrn	KEEP_NEXT:dword
ifdef BCC
		extrn	LINE_POSITION:dword
endif
		extrn	LITERAL_SOURCE:dword
		extrn	MARK_INPUT:dword
		extrn	MARK_POINTER:dword
		extrn	NEXT_TOKEN:dword
		extrn	TOKEN:TokenRecord
		include	SCANDATA.INC
_DATA		ends

		extrn	BEGIN_OUTPUT:far
		extrn	BEGIN_OUTPUT_IN_TOKEN:far
ifndef BCC
		extrn	BEGIN_OUTPUT_LINE:far
endif
		extrn	CONVERT_NUMBER:far
		extrn	COPY_LITERAL:far
		extrn	DIRECTIVE_ERROR:far
		extrn	DIRECTIVE_INCLUDE:far
		extrn	DIRECTIVE_LINE:far
		extrn	DIRECTIVE_PRAGMA:far
		extrn	EMIT_CHAR:far
ifdef IDE
		extrn	IDE_READ:far
		extrn	STOP_COMPILING:far
else
		extrn	EXIT_INTERRUPTED:far
		extrn	RTL_READ:far
endif
		extrn	EXPAND_PREDEFINED:far
		extrn	HEAP_LIST_ALLOC:far
		extrn	HEAP_LIST_DISPOSE:far
		extrn	NEW_KEEP_CHUNK:far
ifndef BCC
		extrn	OUTPUT_CHAR:far
endif
		extrn	POP_INPUT:far
		extrn	PUSH_CONDITION:far
		extrn	READ_CHAR_CONSTANT:far
		extrn	READ_CONDITION:far
		extrn	READ_TEXT:far
		extrn	REOPEN_INPUT:far
		extrn	SKIP_GROUP:far
		extrn	_REPORT_ERROR:far
		extrn	_REPORT_FATAL:far
		extrn	_REPORT_WARNING:far

CTRLC_DATA	segment	word public 'FAR_DATA'
		extrn	CTRL_C_PRESSED:word		; CTRLC.ASM sets it
CTRLC_DATA	ends

ifdef IDE
USE_EXPRESSION	equ	3			; COMPILER_USE: one expression for the debugger
endif

; the names: lists by the sum of their characters. NAME_SUM is the sum less the length.
NAME_LISTS	equ	1024
		extrn	NAME_TABLE:far		; in OPTIONS.C

ifdef BCC
SCANNER_TEXT	equ	<LEXER_TEXT>		; both files are in one segment
SCANNER_TEXT	segment	para public 'LATE_CODE'
else
SCANNER_TEXT	segment	byte public 'LATE_CODE'
endif
		assume	cs:SCANNER_TEXT, ds:DGROUP, es:DGROUP
		public	INIT_SCANNER
		public	_END_LINE
		public	_SKIP_BLANKS
		public	READ_TOKEN
		public	BEGIN_LINE
		public	EXPAND_NAME
		public	IS_DEFINED
		public	FIND_NAME
		public	SKIP_COMMENT
		public	SKIP_LINE_COMMENT
		public	_READ_DIRECTIVE
		public	TRIM_TEXT
		public	READ_WORD_AGAIN
		public	READ_LINE_TEXT
		public	DEFINE_MACRO
		public	REMOVE_MACRO
		public	PUSH_INPUT
		public	REFILL_INPUT
		public	ignore_char
		public	_SKIP_LINE
		public	_CHECK_LINE_END
ifdef IDE
		public	SET_MESSAGE_COLUMN
endif
		public	INPUT_POSITION
		include	SCANTOK.INC
		include	EXPAND.INC
		include	COMMENTS.INC
		include	NUMBERS.INC
		include	DIRECTIV.INC
		include	MACROS.INC
		include	INPUTS.INC
SCANNER_TEXT	ends
		end
