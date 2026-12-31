/* ASK.H: asking the user: a line of text (ASKTEXT.C), an address or a number (ASKADDR.C), bytes (ASKBYTES.C), a line of a list
   (PICKLIST.C), a file (ASKFILE.C) */
#ifndef ASK_H
#define ASK_H

#include "LISTPANE.H"
#include "MENUS.H"
#include "MESSAGES.H"

/* ---- ASKTEXT.C: asks for a line of text. The answers are new blocks. 0 for Esc, and, but for askMaybeEmpty()
   and askTextDialog() with EMPTYTOO, for an empty line */
hint * far textHints(void);
char * far pascal askLine(message TEXT_FAR *title, char *initial);
char * far pascal askMaybeEmpty(message TEXT_FAR *title, char *initial);
char * far pascal askText(message TEXT_FAR *title, list **history);
#ifdef BC30
char * far pascal editWithHistory(message TEXT_FAR *title, list **history, char *initial, int pasteAs);
#else
char * far pascal editWithHistory(message TEXT_FAR *title, list **history, char *initial);
#endif
#ifdef BC30
char * far pascal askTextDialog(message TEXT_FAR *title, list **history, char *initial, char emptyToo, int pasteAs);	/* PASTE_, see
									   DIALOG.H */
#else
char * far pascal askTextDialog(message TEXT_FAR *title, list **history, char *initial, char emptyToo);
#endif

/* ---- ASKADDR.C: the value of a text that was typed. TEXT is a new block, or 0, and is disposed of. All but
   nextAddress() give back 0 when it is empty or wrong; an error has been shown then. SEGMENT is for an offset alone */
int far pascal evaluateAddress(char *text, address *to, unsigned segment);
int far pascal nextAddress(char **text, address *to, unsigned segment, int *where);	/* the same, also for a register; *TEXT goes on
									   behind it and a comma */
int far pascal placeAndSize(char *text, address *to, unsigned segment, int *where);	/* gives the size of what is there, or 0;
									   *WHERE gets an AT_ when it is not just memory */
int far pascal askAddress(address *to, unsigned segment, message TEXT_FAR *title, list **history);
int far pascal readNumber(char *text, unsigned long *to);

/* ---- PICKLIST.C: shows a list; the number of the line that was selected, from 1 on, or 0 */
#ifdef BC30
#define WITHOUT_VALUE				/* where 2.x has a function VALUE */
int far pascal pickFromList(message TEXT_FAR *title, lineText text, lineCounter count, int (far *key)(listPane *l, int key), void far *context,
	char flags);		/* FLAGS: FIND_ */
int far pascal pickToPaste(message TEXT_FAR *title, lineText text, lineCounter count, int (far *key)(listPane *l, int key), void far *context,
	char flags);		/* there is a button "Paste", too: the number is negative then */
#else
#define WITHOUT_VALUE	0,
int far pascal pickFromList(message TEXT_FAR *title, lineText text, lineValue value,
	lineCounter count, int (far *key)(listPane *l, int key), void far *context, char flags);	/* FLAGS: FIND_ */
#endif

/* ---- ASKFILE.C: asks for the name of a file, with a list of the files and one of the directories. The two
   functions are the same. The answer is a new block with drive and directory, or 0 */
#define FILE_ANY	0		/* any name will do */
#define FILE_EXISTS	1		/* there must be such a file */
#define FILE_NEW	2		/* the file is made; an old one only when the user agrees */
#if !defined(BC30) || !defined(PROFILER)	/* match: the order of the entries */
char * far pascal askFile(message TEXT_FAR *title, char *mask, char mode, list **history);
#endif
char * far pascal chooseFileName(message TEXT_FAR *title, char *mask, char mode, list **history);
int far pascal currentPathName(char **to);	/* put the current drive and directory in *TO; 0 when the drive fails */
#if defined(BC30) && defined(PROFILER)
char * far pascal askFile(message TEXT_FAR *title, char *mask, char mode, list **history);
#endif
int far pascal askBytes(char **to, message TEXT_FAR *title, list **history);	/* ASKBYTES.C: how many; *TO is a new block */
int far pascal textToBytes(char *text);

#endif
