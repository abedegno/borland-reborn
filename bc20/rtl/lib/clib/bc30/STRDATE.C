/* opts: -O1 */
/* STRDATE.C: _strdate() and _strtime() */
#include <time.h>
#include <dos.h>

/* writes three numbers of two digits in text, with separator between them; returns text */
static char *pascal near Format(char *text, int first, int second, int third, char separator)
{
    text[2] = text[5] = separator;
    text[8] = 0;
    text[0] = first / 10 % 10 + '0';
    text[1] = first % 10 + '0';
    text[3] = second / 10 % 10 + '0';
    text[4] = second % 10 + '0';
    text[6] = third / 10 % 10 + '0';
    text[7] = third % 10 + '0';
    return text;
}

char *_strdate(char *text)              /* today, as 12/31/91 */
{
    struct dosdate_t date;

    _dos_getdate(&date);
    return Format(text, date.month, date.day, date.year - 1900, '/');
}

char *_strtime(char *text)              /* now, as 23:59:59 */
{
    struct dostime_t time;

    _dos_gettime(&time);
    return Format(text, time.hour, time.minute, time.second, ':');
}
