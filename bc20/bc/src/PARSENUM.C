/* target: ovr135 */
/* opts: -mm -p -Y -O -Z -d -y */
/* reads a decimal number, as the input fields of the dialogs need it */
#include "PARSENUM.H"

static unsigned long parseLong(char *s, int *ok)
{
    unsigned long value;

    *ok = 1;
    while (*s == ' ' || *s == '\t') s++;
    value = 0;
    while (*s >= '0' && *s <= '9') {
        if (value > 429496729L || value == 429496729L && *s > '5') break;
        value = value * 10 + *s - '0';
        s++;
    }
    if (*s) *ok = 0;
    return value;
}

unsigned parseWord(char *s, int *ok)
{
    unsigned long value;

    if ((value = parseLong(s, ok)) > 0xFFFFL) *ok = 0;
    return value;
}
