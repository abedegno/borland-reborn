; /* in 3.0: 103 at 0000 */
; /* opts: /ml */
; only data
; LIBMSGS.ASM: the messages of the librarian by number, for the message window (MSGWIN.C): first the table of their offsets. TLIB has the texts
; where it uses them

LIBMSGS_TEXT	segment	para public 'CODE'
	public	LIBRARIANMESSAGES
LIBRARIANMESSAGES	label	word
	dw	libText0
	dw	libText1
	dw	libText2
	dw	libText3
	dw	libText4
	dw	libText5
	dw	libText6
	dw	libText7
	dw	libText8
	dw	libText9
	dw	libText10
	dw	libText11
	dw	libText12
	dw	libText13
	dw	libText14
	dw	libText15
	dw	libText16
	dw	libText17
	dw	libText18
	dw	libText19
	dw	libText20
	dw	libText21
	dw	libText22
	dw	libText23
	dw	libText24
	dw	libText25
	dw	libText26
	dw	libText27
	dw	libText28
	dw	libText29
	dw	libText30
	dw	libText31
	dw	libText32
	dw	libText33
	dw	libText34
	dw	libText35

; errors: up to LAST_LIBRARIAN_ERROR of MSGWIN.C
libText0	db	"ignored '%s', path is too long", 0
libText1	db	'Out of memory', 0
libText2	db	"the combinations '+*' or '*+' are not allowed", 0
libText3	db	"unexpected char '%c' in command line", 0
libText4	db	"opening '%s'", 0
libText5	db	'changing file buffer size', 0
libText6	db	"opening '%s' for output", 0
libText7	db	"renaming '%s' to '%s'", 0
libText8	db	'Could not write output.', 0
libText9	db	'Output device is full.', 0
libText10	db	'bad OMF record type 0x%X encountered in module %s', 0
libText11	db	'record length %u exceeds available buffer in module %s', 0
libText12	db	"object module '%s' is invalid", 0
libText13	db	"public '%s' in module '%s' clashes with prior module", 0
libText14	db	'Out of space allocating per module debug struct', 0
libText15	db	"can't grow LE/LIDATA record buffer", 0
libText16	db	"couldn't get LE/LIDATA record buffer", 0
libText17	db	'could not allocate memory for per module data', 0
libText18	db	'Bad header in input LIB', 0
libText19	db	'could not create list file %s', 0
libText20	db	"'%s' file not found", 0
libText21	db	'User break, library aborted', 0
libText22	db	'library too large, please restart with /P%d', 0

; warnings
libText23	db	"'%s' already in LIB, not changed!", 0
libText24	db	"'%s' not found in library", 0
libText25	db	'use /e with TLINK to obtain debug information from library', 0
libText26	db	"results are safe in file '%s'", 0
libText27	db	'%s - extended dictionary not created.', 0
libText28	db	"'%s' couldn't be created, original won't be changed", 0
libText29	db	"added file '%s' does not begin correctly, ignored", 0
libText30	db	13, 10, 'Memory full listing truncated!', 13, 10, 0
libText31	db	'librarian used %d selectors', 0
libText32	db	'memalloc called %d times', 0
libText33	db	'cannot write GRPDEF list, extended dictionary aborted', 0
libText34	db	'out of memory creating extended dictionary', 0
libText35	db	'bad GCD type byte in GRPDEF, extended dictionary aborted', 0
LIBMSGS_TEXT	ends
	end
