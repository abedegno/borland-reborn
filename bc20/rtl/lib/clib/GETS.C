/* opts: -O -Z */
/* rtldll30: -WDE -O1 */
/* GETS.C: gets(), which reads a line from stdin */
#include <stdio.h>

/* reads through a line feed, which it drops; NULL at the end of the file */
char *gets(char *s)
{
    int c;
    char *p;

    p = s;
    while ((c = getchar()) != EOF && c != '\n') *p++ = c;
    if (c == EOF && p == s) return NULL;
    *p = '\0';
    return ferror(stdin) ? NULL : s;
}
