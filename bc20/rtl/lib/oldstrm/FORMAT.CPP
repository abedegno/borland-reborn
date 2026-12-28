/* opts: -O -Z -Vs */
/* library: OLDSTRM */
/* FORMAT.CPP: the old stream library's functions that make text from a value and return a pointer to
   it. The texts share one static buffer, used round and round. */
#include <stream.h>
#include <string.h>
#include <stdarg.h>

static char buffer[512];
static char *next = buffer;     // where the next text goes

/* formats a long, right justified in width characters, or as wide as it is when width is 0.
   Returns an empty text when it needs memory (width over 11) and there is none. */
static char *longtext(char *format, long value, int width)
{
    char *result;
    char digits[12];

    if (next + (width ? width : 12) >= buffer + sizeof(buffer) - 1)
        next = buffer;
    result = next;
    *next = 0;
    if (width == 0)
        next += sprintf(next, format, value);
    else if (width > 11) {
        char *wide = new char[width + 1];
        if (wide) {
            sprintf(wide, format, value);
            next += sprintf(next, "%*.*s", width, width, wide);
            delete wide;
        }
    }
    else {
        sprintf(digits, format, value);
        next += sprintf(next, "%*.*s", width, width, digits);
    }
    next++;
    return result;
}

/* decimal */
char *dec(long value, int width)
{
    return longtext("%ld", value, width);
}

/* hexadecimal */
char *hex(long value, int width)
{
    return longtext("%lx", value, width);
}

/* octal */
char *oct(long value, int width)
{
    return longtext("%lo", value, width);
}

/* one character, right justified */
char *chr(int c, int width)
{
    char *result;

    if (width == 0)
        width = 1;
    if (next + width >= buffer + sizeof(buffer) - 1)
        next = buffer;
    result = next;
    while (--width > 0)
        *next++ = ' ';
    *next++ = c;
    *next++ = 0;
    return result;
}

/* a string, right justified and cut to width */
char *str(const char *s, int width)
{
    char *result;

    if (width == 0)
        width = strlen(s);
    if (next + width >= buffer + sizeof(buffer) - 1)
        next = buffer;
    result = next;
    *next = 0;
    next += sprintf(next, "%*.*s", width, width, s) + 1;
    return result;
}

/* printf's formatting. bug: a text over 256 characters can run past the end of the buffer. */
char *form(char *format ...)
{
    va_list args;
    char *result;

    if (next >= buffer + sizeof(buffer) / 2)
        next = buffer;
    result = next;
    *next = 0;
    va_start(args, format);
    next += vsprintf(next, format, args) + 1;
    return result;
}
