/* opts: -ms -O -Z -k- -y -d */
/* EDIT.C: the field in which the user edits a text */
#include <string.h>
#include "INSTALL.H"
#include "WINMAN.H"

#define MAXLINE 256
#define BLANKS "                                              "

/* draw the text in the current window, scrolled so that the cursor is in view: position is the cursor's place
   in the text, left the first character that shows. When fresh, the text stands out: a key will replace it */
void drawline(char *text, int width, int *position, int *left, int fresh)
{
	int length;
	int attribute;
	char line[MAXLINE];

	/* match: BLANKS is in the original's data before the other strings of this function, and the " " below are
	   its end, so the compiler saw it first. How is not known; this statement gives no code */
	BLANKS;
	length = strlen(text) + 1;
	if (length >= width && *left > length - width)
		*left = length - width;
	length--;
	if (fresh)
		*position = length == MAXLINE ? length - 1 : length;
	if (*position < *left)
		*left = *position;
	if (*position >= *left + width - 1)
		*left = *position - width + 1;
	wsetcursor(wcursorshape(CURSOR_OFF));
	wputat(1, 1, *left ? "\x11" : " ");
	attribute = menucolor[palette];
	wsetattr(fresh ? barcolor[palette] : attribute, 0);
	strcpy(line, text);
	if ((width += *left) < MAXLINE)
		line[width] = 0;
	wputs(line + *left);
	wsetattr(attribute, 0);
	if (length < width) {
		strcpy(line, BLANKS);
		line[width - length] = 0;
		wputs(line);
	}
	wputs(length > width ? "\x10" : " ");
	wgoto(*position + 2 - *left, 1);
	wsetcursor(wcursorshape(CURSOR_LINE));
}

/* let the user edit text, of which width characters show; max is the size of its array. change is 0 when it
   can only be looked at. Returns the key that ended it; -1 is Esc, which brings the old text back */
int editline(char *text, int width, int max, register int *position, int *left, int *fresh, int change)
{
	int key;
	int length;
	unsigned oldsp;
	int done;
	unsigned letter;
	char *old;
	char *p;

	done = 0;
	/* what alloca() does: the copy of the text is on the stack */
	oldsp = _SP;
	length = strlen(text);
	_SP -= length + 1;
	old = (char *)_SP;
	strcpy(old, text);
	drawline(text, width, position, left, *fresh);
	while (!done) {
		if ((key = getkey()) == KEY_ESC)
			break;
		if ((key == KEY_RIGHT || key == KEY_RIGHT_CTRL) && *position < length && *position < max - 1)
			++*position;
		letter = key;
		if (change && letter >= ' ' && letter < 128) {
			if (*fresh) {
				*left = *position = length = 0;
				*text = 0;
			}
			if (max - 1 <= length)
				continue;
			p = text + *position;
			movmem(p, p + 1, ++length - (*position)++);
			*p = letter;
		}
		switch (key) {
		case KEY_HOME_CTRL:
		case KEY_HOME:
			*position = 0;
			break;
		case KEY_END_CTRL:
		case KEY_END:
			if ((*position = max - 1) > length)
				*position = length;
			break;
		case KEY_LEFT:
		case KEY_LEFT_CTRL:
			if (*position)
				--*position;
			break;
		case KEY_DELETE_CTRL:
		case KEY_DELETE:
			if (change && *position < length) {
				p = text + *position;
				strcpy(p, p + 1);
				length--;
			}
			break;
		case KEY_BACKSPACE:
			if (change && *position) {
				p = text + --*position;
				strcpy(p, p + 1);
				length--;
			}
			break;
		case KEY_CLEAR:
			if (change) {
				*text = 0;
				length = 0;
				*left = *position = 0;
			}
			break;
		case KEY_ESC:
			key = -1;
			done = 1;
		case KEY_RESTORE:
			strcpy(text, old);
			length = strlen(text);
			*left = *position = 0;
			break;
		case KEY_TAB:
		case KEY_ENTER:
		case KEY_BACKTAB:
		case KEY_UP:
		case KEY_DOWN:
			for (p = text + strlen(text) - 1; p > text && *p == ' '; p--)
				;
			*++p = 0;
			done = 1;
		}
		if (key >= -1 && !done)
			drawline(text, width, position, left, *fresh = 0);
	}
	_SP = oldsp;
	return key;
}
