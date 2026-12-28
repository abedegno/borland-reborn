/* opts: -O -Z */
/* FGETS.C: fgets(), which reads a line from a stream */
#include <stdio.h>

/* reads up to n-1 characters or through a line feed; NULL at the end of the file */
char *fgets(char *s, int n, FILE *fp)
{
    int c;
    register char *p;

    c = 0;
    p = s;
    while (c != '\n' && --n > 0 && (c = getc(fp)) != EOF) *p++ = c;
    if (c == EOF && p == s) return NULL;
    *p = '\0';
    return ferror(fp) ? NULL : s;
}
