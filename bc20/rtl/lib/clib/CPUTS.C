/* opts: -O -Z */
/* CPUTS: write a string to the console */
#include <stdio.h>
#include <string.h>
#include <conio.h>
#include <_clib1.h>

/* writes the string in the text window; gives the last character */
int cputs(const char *s)
{
    return __cputn(s, strlen(s), NULL);
}
