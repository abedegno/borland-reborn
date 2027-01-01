/* target: ovr135 */
/* opts: -mm -p -Y -O -Z -d -y */
/* in 3.0: 14 at 08F3 */
/* PARSENUM.C: reads a decimal number, as the input fields of the dialogs need it */
#include "PARSENUM.H"

/* the number after blanks. *OK becomes 0 when something else follows it in the text, or the number does not fit; else 1 */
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

/* the same for a number of 16 bits */
unsigned parseWord(char *s, int *ok)
{
	unsigned long value;

	if ((value = parseLong(s, ok)) > 0xFFFFL) *ok = 0;
	return value;
}
