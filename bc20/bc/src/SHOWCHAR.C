/* target: ovr202 */
/* opts: -mm -p -Y -Z -d -y */
/* the debugger shows a character or a string: escape sequences, or blanks for control characters */
#include "EVALUATE.H"
#include "DEBUGTAB.H"

char escapeLetters[] = "abtnvfr";		/* for the characters 7 to 13 */

static void near putEscaped(unsigned char c, unsigned char quote)
{
    if (showFlags & 1) {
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
