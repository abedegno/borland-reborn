/* opts: -B -O1 */
/* CGETS.C: cgets(), which reads a line from the console */
#include <conio.h>
#define LEFTARROW 75            /* its scan code */

/* s[0] is the size of the buffer after the first two bytes; s[1] gets the length and s + 2
   the string. Backspace and the left arrow rub out the last character. */
char *cgets(char *s)
{
    register char *p;
    int c;
    int length;
    int size;

    p = s + 2;
    length = 0;
    size = s[0] & 0xFF;
    for (;;) {
        switch (c = getch()) {
        case 0:                 /* a function key: its scan code follows */
            if (getch() != LEFTARROW) break;
        case '\b':
            if (length) {
                putch('\b');
                putch(' ');
                putch('\b');
                length--;
                p--;
            }
            break;
        case '\r':
            *p = '\0';
            s[1] = length;
            return s + 2;
        default:
            if (length < size - 1) {
                putch(c);
                *p++ = c;
                length++;
            }
            break;
        }
    }
}
