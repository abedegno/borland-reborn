/* target: ovr135 */
/* opts: -mm -p -Y -O -Z -d -y */
/* in 3.0: 14 at 0780 */
/* PARSENUM.C: reads a decimal number, as the input fields of the dialogs need it */
#include "PARSENUM.H"

#ifdef BC30
#include "RTL.H"
#include "FILENAME.H"
#include "COMPILER.H"

static char digits[] = "FEDCBAfedcba9876543210";	/* with the highest digit of a base begin those that it has */

/* the number after blanks, with 0x in front hexadecimal, with 0 octal. *OK becomes 0, and the number too, when something else follows
   it in the text or the number does not fit; else 1.
   bug (read, not run): a digit that does not make the number larger ends it, so 00 and 0x0 are not taken */
unsigned long parseLong(char *s, int *ok)
{
	unsigned long value, next;
	char far *mayFollow;
	register int highest;

	*ok = 1;
	highest = '9';
	value = next = 0;
	while (IS_BLANK(*s)) s++;
	if (*s == '0') {
		s++;
		if (TOLOWER(*s) == 'x') {
			s++;
			highest = 'F';
		} else highest = '6';
	}
	mayFollow = findCharacter(digits, highest);
	while (*s && findCharacter(mayFollow, *s)) {
		switch (highest) {
			case 'F':
				next *= 16;
				if (*s <= '9') next += *s - '0';
				else next += (int)TOLOWER(*s) - ('a' - 10);
				break;
			case '9': next = next * 10 + *s - '0'; break;
			case '6': next = next * 8 + *s - '0'; break;
		}
		if (next > value) value = next;
		else break;
		s++;
	}
	if (*s) {
		*ok = 0;
		return 0;
	}
	return value;
}

/* the same for a number of 16 bits */
unsigned parseWord(char *s, int *ok)
{
	unsigned long value;

	if ((value = parseLong(s, ok)) > 0xFFFFL) {
		*ok = 0;
		return 0;
	}
	return value;
}
#else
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
#endif
