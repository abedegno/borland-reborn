; SCANDEFS.INC, a part of SCANNER.ASM: equates, structures and macros

TAB			equ	9
LF			equ	10
CR			equ	13
CHAR_EOF		equ	1Ah		; the end of a file, and of the text of an argument
; marks in the text of a macro. 80h and more: the place of a parameter; a character from 80h on has CHAR_LITERAL before it.
CHAR_SEPARATOR		equ	0FBh		; the end: no token goes over it
CHAR_NO_EXPAND		equ	0FCh		; the next name is no macro
CHAR_STRING		equ	0FDh		; #: the next parameter becomes a string
CHAR_PASTE		equ	0FEh		; ##
CHAR_LITERAL		equ	0FFh		; the next character is not a mark
FIRST_PARAMETER		equ	80h

; CHAR_TYPES
CT_WORD_START		equ	8Ch		; letters and _
CT_WORD			equ	0Eh		; letters and digits

LANG_ANSI		equ	1		; LANGUAGE
DIR_ENDIF		equ	5		; DIRECTIVE
DIR_ELSE		equ	6
DIR_ELIF		equ	7

TEXT_SIZE		equ	1000h		; of NUMBER_TEXT
TEXT_LAST		equ	NUMBER_TEXT+TEXT_SIZE-1
FILE_BUFFER_SIZE	equ	1000h

; what the program is read from: a file, the text of a macro or the text of an argument. INPUT.H has the one for C.
InputRecord			struc
in_kind			dw	?		; INPUT_... or the handle of a file
in_length		dw	?
in_position		dw	?		; where reading goes on, when this is not the innermost input
in_buffer		dd	?
in_outer		dd	?
in_arguments		dd	?		; of a macro: these three are 0 for the text of an argument
in_definition		dd	?		; goes back to nm_macro at the end
in_macro		dd	?		; the record of its name
InputRecord			ends
in_file_position	equ	dword ptr 16h	; of a file: where the buffer is in it
INPUT_CLOSED		equ	-1
INPUT_TEXT		equ	0C8h
INPUT_MACRO		equ	0C9h		; text with marks
INPUT_EXPRESSION	equ	0CAh		; only in the IDE: an expression for the debugger
INPUT_LAST_TEXT		equ	0CBh		; what the IDE compares with; there is no such kind

; a word in the table of names
NameRecord			struc
nm_next			dd	?
nm_symbol		dd	?
nm_macro		dd	?		; MACRO_PLAIN or the number of parameters, and the text; -1: no macro
nm_token		db	?		; TOK_... of a word of the language
nm_length		db	?
nm_text			db	?
NameRecord			ends
; the compiler writes a byte before each name and each text that it keeps
KEEP_NAME		equ	0FAh
KEEP_MACRO		equ	0FBh
MACRO_PLAIN		equ	-1
MACRO_NONE		equ	-1
MACRO_HAS_MARKS		equ	80h		; with the number of parameters: there is # or ## in the text

Parameter		struc			; of a macro that is being defined
par_next		dd	?
par_sum			dw	?
par_words		dw	?
par_name		db	?
Parameter		ends

Argument		struc			; in a call of a macro
arg_next		dd	?
arg_raw			dd	?		; the text as it was written, or 0
arg_text		db	?		; the text with its macros expanded
Argument		ends

Condition		struc			; an open #if
cond_outer		dd	?
cond_line		dw	?
cond_state		db	?
Condition		ends
COND_TAKEN		equ	1
COND_ELSE		equ	2

DirectiveEntry		struc
dir_name		dw	?
dir_words		dw	?		; half the length of the name, without the odd character
dir_token		dw	?
dir_handler		dw	?
DirectiveEntry		ends

TokenRecord		struc			; struct Token
tok_kind		dw	?
tok_type		db	?
tok_file		dw	?
tok_line		dw	?
tok_column		dw	?			; only in the IDE
tok_name		dd	?
TokenRecord		ends

; while the input is read: DS:SI the next character, DX the end of the buffer, ES = DGROUP. Otherwise DS = DGROUP.
reload_input		macro
			push	ds
			pop	es
			mov	dx, INPUT_LIMIT
			lds	si, INPUT_POINTER
			endm
leave_reading		macro
			push	es
			pop	ds
			mov	word ptr INPUT_POINTER, si
			endm
; AL = the next character; when the buffer is used up, refilled has to call refill
next_char		macro	refilled
			cmp	si, dx
			jae	refilled
			mov	al, [si]
			inc	si
			endm

; the classes of characters for READ_TOKEN, which are below 1
C_NOT			equ	0
C_PERCENT		equ	-2
C_AMPERSAND		equ	-4
C_STAR			equ	-6
C_PLUS			equ	-8
C_SLASH			equ	-10
C_XOR			equ	-12
C_OR			equ	-14
C_ASSIGN		equ	-16
C_BLANK			equ	-18
C_LETTER		equ	-20
C_DIGIT			equ	-22
C_QUOTE			equ	-24
C_APOSTROPHE		equ	-28
C_MINUS			equ	-30
C_DOT			equ	-32
C_LESS			equ	-34
C_ILLEGAL		equ	-36
C_GREATER		equ	-38
C_LINE_END		equ	-40
C_BACKSLASH		equ	-44
C_EOF			equ	-50
C_TEXT			equ	-52		; all others: copied
C_LINE_QUOTE		equ	-54		; the same, and a missing end is an error
C_TEXT_BSLASH		equ	-56		; the same where a macro is defined
C_TEXT_HASH		equ	-58
C_TEXT_SLASH		equ	-60
C_TEXT_QUOTE		equ	-62
C_ARG_BSLASH		equ	-64		; one that may join two lines
C_TEXT_BLANK		equ	-66		; copied as one blank
C_COLON			equ	-68
C_ARG_LINE		equ	-70		; the end of a line between the arguments of a macro

; the classes for read_body
B_TEXT			equ	0
B_MARK			equ	2
B_BLANK			equ	4
B_LINE_END		equ	6
B_EOF			equ	8
B_QUOTE			equ	10
B_HASH			equ	12
B_SLASH			equ	14
B_BACKSLASH		equ	16

; tokens, as in TOKEN.H
TOK_EOF			equ	0
TOK_LPAREN		equ	1
TOK_RPAREN		equ	2
TOK_LBRACKET		equ	3
TOK_RBRACKET		equ	4
TOK_LBRACE		equ	5
TOK_RBRACE		equ	6
TOK_SEMICOLON		equ	7
TOK_COMMA		equ	8
TOK_ELLIPSIS		equ	9
TOK_END_OF_LINE		equ	0Ah
TOK_ASSIGN		equ	0Bh
TOK_ADD_ASSIGN		equ	0Ch
TOK_SUB_ASSIGN		equ	0Dh
TOK_MUL_ASSIGN		equ	0Eh
TOK_DIV_ASSIGN		equ	0Fh
TOK_MOD_ASSIGN		equ	10h
TOK_AND_ASSIGN		equ	11h
TOK_OR_ASSIGN		equ	12h
TOK_XOR_ASSIGN		equ	13h
TOK_SHL_ASSIGN		equ	14h
TOK_SHR_ASSIGN		equ	15h
TOK_PLUS		equ	16h
TOK_MINUS		equ	17h
TOK_STAR		equ	18h
TOK_DIVIDE		equ	19h
TOK_MODULO		equ	1Ah
TOK_AMPERSAND		equ	1Bh
TOK_OR			equ	1Ch
TOK_XOR			equ	1Dh
TOK_SHL			equ	1Eh
TOK_SHR			equ	1Fh
TOK_QUESTION		equ	20h
TOK_COLON		equ	21h
TOK_OROR		equ	22h
TOK_ANDAND		equ	23h
TOK_DOT_STAR		equ	24h
TOK_ARROW_STAR		equ	25h
TOK_EQ			equ	26h
TOK_NE			equ	27h
TOK_LT			equ	28h
TOK_GT			equ	29h
TOK_LE			equ	2Ah
TOK_GE			equ	2Bh
TOK_NOT			equ	2Ch
TOK_TILDE		equ	2Dh
TOK_INC			equ	2Fh
TOK_DEC			equ	30h
TOK_DOT			equ	31h
TOK_ARROW		equ	32h
TOK_IDENT		equ	33h
TOK_STRING		equ	38h
TOK_SCOPE		equ	68h

; the types of numbers, as in KIND.H
TK_INT			equ	5
TK_UINT			equ	6
TK_LONG			equ	7
TK_ULONG		equ	8
TK_FLOAT		equ	9
TK_DOUBLE		equ	0Ah
TK_LDOUBLE		equ	0Bh

; messages, as in MSG.H
MSG_NO_ERROR		equ	0
MSG_MISPLACED_POINT	equ	29h
MSG_UNKNOWN_DIRECTIVE	equ	2Eh
MSG_BAD_DIRECTIVE	equ	30h
MSG_MISPLACED_ELIF	equ	32h
MSG_MISPLACED_ELSE	equ	34h
MSG_MISPLACED_ENDIF	equ	35h
MSG_DEFINE_NEEDS_NAME	equ	7Ah
MSG_EOF_IN_COMMENT	equ	93h
MSG_EXPRESSION_SYNTAX	equ	95h
MSG_ILLEGAL_CHARACTER	equ	0A2h
MSG_ARGUMENT_COUNT	equ	0ADh
MSG_ARGUMENT_SEPARATOR	equ	0AEh
MSG_ARGUMENT_SYNTAX	equ	0AFh
MSG_EXPANSION_TOO_LONG	equ	0B0h
MSG_TOO_MANY_POINTS	equ	0B1h
MSG_TOO_MANY_EXPONENTS	equ	0B2h
MSG_MULTIPLE_DECLARATION	equ	0BCh
MSG_BAD_NUMBER		equ	0F7h
MSG_BAD_OCTAL_DIGIT	equ	0F9h
MSG_TWO_DOTS		equ	12Dh
MSG_REDEFINED		equ	159h
