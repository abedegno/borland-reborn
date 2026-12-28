/* opts: -B -O -Z */
/* CGETS.C: cgets(), which reads a line from the console */
#include <conio.h>
#define LEFTARROW 75            /* its scan code */

/* s[0] is the size of the buffer after the first two bytes; s[1] gets the length and s + 2
   the string. Backspace and the left arrow rub out the last character.
   bug: s[0] is a signed char, so with a size of 128 or more no key is taken.
   match: the length is counted with s[1] = s[1] + 1; ++ gives one INC instruction. */
char *cgets(char *s)
{
    int c;
    char *p;

    p = s + 2;
    s[1] = 0;
    for (;;) {
        switch (c = getch()) {
        case 0:                 /* a function key: its scan code follows */
            if (getch() != LEFTARROW) break;
        case '\b':
            if (s[1]) {
                putch('\b');
                putch(' ');
                putch('\b');
                s[1] = s[1] - 1;
                p--;
            }
            break;
        case '\r':
            *p = '\0';
            return s + 2;
        default:
            if (s[1] < s[0] - 1) {
                putch(c);
                *p++ = c;
                s[1] = s[1] + 1;
            }
            break;
        }
    }
}
