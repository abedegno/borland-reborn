; SCANDATA.INC, a part of SCANNER.ASM: its variables and tables in DGROUP

		public	CHAR_CLASSES
CLASS_TABLE	dw	?			; the one of the next four tables that is in use

; the class of each character: a token, or C_... In the program itself:
CHAR_CLASSES	label	byte
		db	9 dup (C_ILLEGAL)				; 00h to 08h
		db	C_BLANK, C_LINE_END, C_BLANK, C_BLANK		; tab  LF  0Bh  0Ch
		db	C_LINE_END					; CR
		db	12 dup (C_ILLEGAL)				; 0Eh to 19h
		db	C_EOF						; end of file
		db	5 dup (C_ILLEGAL)				; 1Bh to 1Fh
		db	C_BLANK, C_NOT, C_QUOTE, C_ILLEGAL		; blank  !  "  #
		db	C_ILLEGAL, C_PERCENT, C_AMPERSAND, C_APOSTROPHE	; $  %  &  '
		db	TOK_LPAREN, TOK_RPAREN, C_STAR, C_PLUS		; (  )  *  +
		db	TOK_COMMA, C_MINUS, C_DOT, C_SLASH		; ,  -  .  /
		db	10 dup (C_DIGIT)				; 0 to 9
		db	C_COLON, TOK_SEMICOLON, C_LESS, C_ASSIGN	; :  ;  <  =
		db	C_GREATER, TOK_QUESTION, C_ILLEGAL		; >  ?  @
		db	26 dup (C_LETTER)				; A to Z
		db	TOK_LBRACKET, C_BACKSLASH, TOK_RBRACKET, C_XOR	; [  \  ]  ^
		db	C_LETTER, C_ILLEGAL				; _  `
		db	26 dup (C_LETTER)				; a to z
		db	TOK_LBRACE, C_OR, TOK_RBRACE, TOK_TILDE		; {  |  }  ~
		db	124 dup (C_ILLEGAL)				; 7Fh to FAh
		db	C_BLANK						; CHAR_SEPARATOR
		db	4 dup (C_ILLEGAL)				; FCh to FFh
; for the text of a macro with parameters, where # and ## count
DEFINE_CLASSES	label	byte
		db	9 dup (C_TEXT)					; 00h to 08h
		db	C_TEXT_BLANK, C_LINE_END, C_TEXT_BLANK, C_TEXT_BLANK	; tab  LF  0Bh  0Ch
		db	C_LINE_END					; CR
		db	12 dup (C_TEXT)					; 0Eh to 19h
		db	C_EOF						; end of file
		db	5 dup (C_TEXT)					; 1Bh to 1Fh
		db	C_TEXT_BLANK, C_TEXT, C_TEXT_QUOTE, C_TEXT_HASH	; blank  !  "  #
		db	3 dup (C_TEXT)					; $ to &
		db	C_TEXT_QUOTE					; '
		db	7 dup (C_TEXT)					; ( to .
		db	C_TEXT_SLASH					; /
		db	10 dup (C_DIGIT)				; 0 to 9
		db	7 dup (C_TEXT)					; : to @
		db	26 dup (C_LETTER)				; A to Z
		db	C_TEXT, C_TEXT_BSLASH, C_TEXT, C_TEXT		; [  \  ]  ^
		db	C_LETTER, C_TEXT				; _  `
		db	26 dup (C_LETTER)				; a to z
		db	133 dup (C_TEXT)				; { to FFh
; for the rest of a line, and for an argument after its macros are expanded
LINE_CLASSES	label	byte
		db	10 dup (C_TEXT)					; 00h to tab
		db	C_LINE_END, C_TEXT, C_TEXT, C_LINE_END		; LF  0Bh  0Ch  CR
		db	12 dup (C_TEXT)					; 0Eh to 19h
		db	TOK_COMMA					; end of file
		db	7 dup (C_TEXT)					; 1Bh to !
		db	C_LINE_QUOTE					; "
		db	4 dup (C_TEXT)					; # to &
		db	C_LINE_QUOTE					; '
		db	7 dup (C_TEXT)					; ( to .
		db	C_TEXT_SLASH					; /
		db	10 dup (C_DIGIT)				; 0 to 9
		db	7 dup (C_TEXT)					; : to @
		db	26 dup (C_LETTER)				; A to Z
		db	4 dup (C_TEXT)					; [ to ^
		db	C_LETTER, C_TEXT				; _  `
		db	26 dup (C_LETTER)				; a to z
		db	128 dup (C_TEXT)				; { to FAh
		db	C_BLANK						; CHAR_SEPARATOR
		db	4 dup (C_TEXT)					; FCh to FFh
; for the arguments in a call of a macro
ARGUMENT_CLASSES	label	byte
		db	10 dup (C_TEXT)					; 00h to tab
		db	C_ARG_LINE, C_TEXT, C_TEXT, C_ARG_LINE		; LF  0Bh  0Ch  CR
		db	12 dup (C_TEXT)					; 0Eh to 19h
		db	C_EOF						; end of file
		db	7 dup (C_TEXT)					; 1Bh to !
		db	C_LINE_QUOTE					; "
		db	4 dup (C_TEXT)					; # to &
		db	C_LINE_QUOTE, TOK_LPAREN, TOK_RPAREN, C_TEXT	; '  (  )  *
		db	C_TEXT, TOK_COMMA, C_TEXT, C_TEXT		; +  ,  -  .
		db	C_TEXT_SLASH					; /
		db	10 dup (C_DIGIT)				; 0 to 9
		db	7 dup (C_TEXT)					; : to @
		db	26 dup (C_LETTER)				; A to Z
		db	C_TEXT, C_ARG_BSLASH, C_TEXT, C_TEXT		; [  \  ]  ^
		db	C_LETTER, C_TEXT				; _  `
		db	26 dup (C_LETTER)				; a to z
		db	128 dup (C_TEXT)				; { to FAh
		db	C_BLANK						; CHAR_SEPARATOR
		db	4 dup (C_TEXT)					; FCh to FFh

ctrl_c_segment	dw	seg CTRL_C_PRESSED
ifndef BCC
blank_text	db	' ', 0
endif
char_text	db	0, 0			; for one character

; the directives. DIRECTIVE is their place here, from 1 on; C knows these numbers as DIR_...
if_name	db	'if', 0
elif_name	db	'elif', 0
else_name	db	'else', 0
line_name	db	'line', 0
endif_name	db	'endif', 0
error_name	db	'error', 0
ifdef_name	db	'ifdef', 0
undef_name	db	'undef', 0
ifndef_name	db	'ifndef', 0
define_name	db	'define', 0
pragma_name	db	'pragma', 0
include_name	db	'include', 0
directives	label	DirectiveEntry
		DirectiveEntry <define_name, 3, 1, do_define>	; 1
		DirectiveEntry <if_name, 1, 2, do_if>	; 2
		DirectiveEntry <ifdef_name, 3, 3, do_ifdef>	; 3
		DirectiveEntry <ifndef_name, 3, 4, do_ifndef>	; 4
		DirectiveEntry <endif_name, 3, 5, do_endif>	; 5
		DirectiveEntry <else_name, 2, 6, do_else>	; 6
		DirectiveEntry <elif_name, 2, 7, do_elif>	; 7
		DirectiveEntry <line_name, 2, 8, do_line>	; 8
		DirectiveEntry <pragma_name, 3, 9, do_pragma>	; 9
		DirectiveEntry <undef_name, 3, 10, do_undef>	; 10
		DirectiveEntry <include_name, 4, 11, do_include>	; 11
		DirectiveEntry <error_name, 3, 12, do_error>	; 12
DIRECTIVE_COUNT	equ	($-directives) / size DirectiveEntry

undef_word	db	'undef', 0		; for messages
ifdef_word	db	'ifdef', 0
ifndef_word	db	'ifndef', 0

macro_name	db	34 dup (0)		; the name after #define
define_word	db	'define', 0

predefined_names db	'STDCFILELINEDATETIME'	; between the underscores; their numbers go from 1 to 5
PREDEFINED	equ	($-predefined_names) / 4
cplusplus_word	db	'cplusplus'

; where collect_both_texts goes on for a character from " to /
raw_handlers	label	word
		dw	raw_quote	; "
		dw	raw_maybe_kept	; #
		dw	raw_maybe_kept	; $
		dw	raw_maybe_kept	; %
		dw	raw_maybe_kept	; &
		dw	raw_quote	; '
		dw	raw_open	; (
		dw	raw_close	; )
		dw	raw_maybe_kept	; *
		dw	raw_maybe_kept	; +
		dw	raw_comma	; ,
		dw	raw_maybe_kept	; -
		dw	raw_maybe_kept	; .
		dw	raw_slash	; /

file_end_text	db	LF, CHAR_EOF		; comes after the last character of a file
; where next_input_char goes on for the kinds of input from INPUT_TEXT on
input_handlers	dw	text_ended, macro_stopped, file_ended
; where it goes on for the marks from CHAR_LITERAL down to CHAR_SEPARATOR
mark_handlers	dw	mark_literal, mark_paste, mark_string, mark_no_expand, mark_done
quote_text	db	'"', 0
