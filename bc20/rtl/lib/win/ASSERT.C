/* opts: -WE -O -Z */
/* rtldll30: -P -WDE -O1 */
/* library: CWIN */
/* ASSERT.C: __assertfail(), what the assert macro calls: a message box, and the end */
#ifdef BC30
#include <stdlib.h>
#endif
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <assert.h>
#include <_winrtl.h>

#define LINE_DIGITS 6

/* bug: without memory for it, the message is written over the short text, which has not the room */
void __assertfail(char *msg, char *cond, char *file, int line)
{
    char *text;

    text = (char *)malloc(strlen(msg) + strlen(cond) + strlen(file) + LINE_DIGITS);
    if (text == NULL)
        text = "Assertion failed";
    sprintf(text, msg, cond, file, line);
    _errorExitBox(text, 3);
}
