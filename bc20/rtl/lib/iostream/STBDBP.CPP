/* opts: -O -Z -Vs */
/* streambuf::dbp: shows a streambuf's fields, for debugging. */
#include <iostream.h>
#include <stdio.h>
#include <string.h>
#include <io.h>

/* Writes the fields to the standard output's handle. */
void cdecl streambuf::dbp()
{
    char line[80];

    sprintf(line, "alloc_ = %d, unbuf_ = %d\n", alloc_, unbuf_);
    write(1, line, strlen(line));
    sprintf(line, "base_ = %p, ebuf_ = %p\n", base_, ebuf_);
    write(1, line, strlen(line));
    sprintf(line, "pbase_ = %p, pptr_ = %p, epptr_ = %p\n", pbase_, pptr_, epptr_);
    write(1, line, strlen(line));
    sprintf(line, "gptr_ = %p, egptr_ = %p, eback_ = %p\n", gptr_, egptr_, eback_);
    write(1, line, strlen(line));
}
