/* target: ovr202 */
/* opts: -mm -p -Y -Z -d -y */
/* in 3.0: 183 at 147B */
/* cc in 3.0: BC30 */
/* SHOWCHAR.C: the debugger shows a character or a string: escape sequences, or with the format C the characters as they are */
#include "EVALUATE.H"
#include "DEBUGTAB.H"
#include "SHOWVAL.H"

char escapeLetters[] = "abtnvfr";		/* for the characters 7 to 13 */

/* C as it stands in a literal between QUOTE: with an escape sequence where it needs one. With the format C the character itself, and a
   blank for 0 */
static void near putEscaped(unsigned char c, unsigned char quote)
{
	if (showFlags & SHOW_CHARS) {
		if (c == 0) c = ' ';
		putChar(c);
	} else if (c < ' ') {
		putChar('\\');
		if ((unsigned)c - 7 < 7) putChar(escapeLetters[c - 7]);
		else {
			putChar('x');
			showDigits(c, 1);
		}
	} else {
		if (c == quote || c == '\\') putChar('\\');
		putChar(c);
	}
}

/* LENGTH characters of the program at AT as a string literal */
void literalString(char far *at, int length)
{
	putChar('"');
	while (length) {
		putEscaped(loadByte(at), '"');
		at++;
		length--;
	}
	putChar('"');
}

void literalChar(char c)
{
	putChar('\'');
	putEscaped(c, '\'');
	putChar('\'');
}
