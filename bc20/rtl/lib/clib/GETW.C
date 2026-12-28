/* opts: -O -Z */
/* GETW.C: getw(), which reads a word from a stream */
#include <stdio.h>

/* reads two bytes, low one first; EOF if either is missing */
int getw(FILE *fp)
{
    int word, high;

    if ((word = getc(fp)) != EOF) {
        if ((high = getc(fp)) == EOF) word = EOF;
        else ((char *)&word)[1] = high;
    }
    return word;
}
