/* CLIPBRD.H: the clipboard (CLIPBRD.C) and its window (CLIPWIN.C). A pane copies the line at its cursor to it, or each selected line, as
   a "clip" that knows what it is: so an address is given with its name now, and a value is read anew each time it shows, until the user
   freezes it. Input lines and panes paste a clip as text, as an address or as bytes */
#ifndef CLIPBRD_H
#define CLIPBRD_H

#include "TD.H"
#include "WINDOWS.H"

typedef struct {
	int kind;			/* CK_ */
	union {
		char *text;			/* CK_STRING; CK_EXPRESSION, a watch with its language (WATCHES.H) */
		struct {
			char *text;		/* the line of the source */
			address at;		/* its code */
			int nameKind;		/* NAME_ANY, and then what symbolicAddress() found */
		} module;
		struct {
			char *name;
			long position;
			char *bytes;		/* COUNT of them */
			int count;
		} file;
		struct {			/* of all the kinds for memory */
			address at;
			int count;		/* bytes that were selected */
			int nameKind;
		} memory;
		struct {			/* CK_ADDRESS */
			address at;
			int nameKind;
		} place;
		struct {			/* CK_REGISTER, CK_FLAG and those of the coprocessor: a line of the pane, from 1 on */
			int number;
			char wide;		/* CK_REGISTER: 32 bits */
		} line;
		struct {			/* CK_VALUE and more */
			char where;		/* AT_ */
			address at;
			int type;
			unsigned mask;		/* of a bit field, or 0 */
			char *name;
		} value;
	} of;
	char *frozen;			/* the text that it had when the user froze it, or 0 */
} clip;

#define CK_STRING	0
#define CK_MODULE	1		/* a line of a source */
#define CK_FILE		2		/* bytes of a file */
#define CK_CODE		3		/* of the CPU window's panes */
#define CK_DATA		4
#define CK_STACK	5
#define CK_REGISTER	6
#define CK_FLAG		7
#define CK_VALUE	8		/* of an Inspector window: in the program's memory, */
#define CK_OWN_VALUE	9		/* or a block of the debugger's, which belongs to the clip */
#define CK_REGISTER_VALUE 10		/* in a register of the program */
#define CK_BITS		11		/* a bit field */
#define CK_ADDRESS	12
#define CK_EXPRESSION	13
#define CK_COPROCESSOR	14		/* a register, */
#define CK_CONTROL	15		/* a field of the control word, */
#define CK_STATUS	16		/* or of the status word */

/* ---- CLIPBRD.C */
extern char copyToLog;				/* addToClipboard() writes the text into the log instead */
#ifndef TD286				/* match: the order of the entries */
void far addToClipboard(clip *c);		/* C belongs to the clipboard now; one that is there already is given up */
void far removeClip(int n);
void far emptyClipboard(void);
void far describeClip(char *to, clip *c);	/* the kind and the text, with a * when it is frozen */
void far clipText(char *to, clip *c);
int far disposeClip(clip *c);			/* always 1, for forEach() */
list * far clipboardList(void);
char * far anyClipToPaste(int *enters, char *prompt);	/* clipToPaste() with PASTE_ANY */
int far bytesToPaste(char **to, int *enters, char *prompt);	/* the user chooses a clip: a new block with its contents, and
								   its size, or 0 */
char * far clipToPaste(int pasteAs, int *enters, char *prompt);	/* lets the user choose a piece, and gives it as a new text for an input
								   line, or 0. PASTEAS: PASTE_ (DIALOG.H). *ENTERS: 1 when the line is
								   to be entered at once */
void far inspectClip(int n);			/* shows the clip where it came from */
int far canPaste(void);						/* how many pieces the clipboard has */
#else
int far disposeClip(clip *c);			/* always 1, for forEach() */
void far addToClipboard(clip *c);		/* C belongs to the clipboard now; one that is there already is given up */
void far removeClip(int n);
void far emptyClipboard(void);
void far describeClip(char *to, clip *c);	/* the kind and the text, with a * when it is frozen */
void far clipText(char *to, clip *c);
list * far clipboardList(void);
int far canPaste(void);						/* how many pieces the clipboard has */
void far addressOfClip(clip *c, address *to);	/* leaves TO as it is when there is none */
int far bytesOfClip(char **to, clip *c);	/* a new block with the contents, and its size, or 0 */
void far inspectClip(int n);			/* shows the clip where it came from */
int far bytesToPaste(char **to, int *enters, char *prompt);	/* the user chooses a clip: as bytesOfClip() */
char * far clipToPaste(int pasteAs, int *enters, char *prompt);	/* lets the user choose a piece, and gives it as a new text for an input
								   line, or 0. PASTEAS: PASTE_ (DIALOG.H). *ENTERS: 1 when the line is
								   to be entered at once */
char * far anyClipToPaste(int *enters, char *prompt);	/* the same with PASTE_ANY */
#endif

/* ---- CLIPWIN.C */
int far pascal openClipboard(place *size);	/* SIZE 0: the usual one. 0 when there is no memory */
void far logClip(window *w);			/* writes the selected line of the Clipboard window into the log */

#endif
