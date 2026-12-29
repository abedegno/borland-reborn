/* INPUTLIN.H: one line of input in a page of the screen library, and numbers in input fields (INPUTLIN.C, ovr176) */
#ifndef INPUTLIN_H
#define INPUTLIN_H

typedef struct {
	char far *text;
	int width;			/* columns */
	int size;			/* bytes for the text, with the 0 */
	int cursor;			/* this and the next ones count characters from the start of the text */
	int shift;			/* the first one that shows */
	int markedFrom, markedTo;	/* the marked text ends before markedTo; 0 there: none */
	int flags;			/* IF_, DIALOG.H */
} inputEdit;

extern int wordFromEditor;			/* DS:95A8, in EDBUFFER.C: the right arrow takes characters from the editor window */
extern void displayInput(inputEdit *line);
extern int editInput(inputEdit *line);		/* gives the key that ended it */
/* for the function that checks an input field: the number in TEXT goes into the variable, and 1 comes back. When it is not from LEAST
   to MOST the user gets a message, TEXT shows the old value, and the answer is 0 */
extern int checkByteInField(unsigned char *variable, char *text, unsigned least, unsigned most);
extern int checkWordInField(unsigned *variable, char *text, unsigned least, unsigned most);

#endif
