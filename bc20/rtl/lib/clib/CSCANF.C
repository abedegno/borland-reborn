/* opts: -O -Z */
/* CSCANF.C: cscanf(), formatted input from the console */
#include <stdio.h>
#include <conio.h>
#include <_io.h>
#include <_video.h>

/* scanf from the console */
int cscanf(const char *format, ...)
{
    return _scanner((getfunc)_Ngetche, (ungetfunc)_Nungetch, NULL, format, _va_ptr);
}
