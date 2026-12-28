/* opts: -O -Z */
/* CSCANF: formatted input from the console */
#include <stdio.h>
#include <conio.h>
#include <_clib1.h>

/* scanf from the console */
int cscanf(const char *format, ...)
{
    return _scanner(_Ngetche, _Nungetch, NULL, format, &format + 1);
}
