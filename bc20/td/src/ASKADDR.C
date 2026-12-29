/* target: ovr165 */
/* tdw: seg033_0000 */
/* opts: -mm -O -d -Y -Z */
/* ASKADDR.C: addresses and numbers that the user types */
#include "ASK.H"
#include "EXPR.H"

/* what parseRange() is to find */
#define A_NUMBER	0
#define AN_ADDRESS	1
#define A_RANGE		2		/* an address and, after a comma, a number of bytes; or a variable, whose size it takes */

int far pascal askAddress(address *to, unsigned segment, message far *title, register list **history)
{
	register char *text;

	text = askText(title, history);
	return evaluateAddress(text, to, segment);
}

/* the value of TEXT, which is disposed of; 0 when it is empty or wrong */
static int near pascal evaluate(register char *text, address *to, int kind, int *size)
{
	register int done = 0;

	if (text) {
		if (*text) {
			char *at = text;

			done = parseRange(&at, to, kind, size);
		}
		dispose(text);
	}
	return done;
}

int far pascal evaluateAddress(char *text, register address *to, register unsigned segment)
{
	to->segment = segment;
	return evaluate(text, to, AN_ADDRESS, 0);
}

int far pascal nextAddress(register char **text, register address *to, unsigned segment, int *where)
{
	int done = 0;

	to->segment = segment;
	if (*text && **text)
		done = parseRange(text, to, A_RANGE, where);
	return done;
}

int far pascal textToRange(char *text, register address *to, unsigned segment, register int *where)
{
	to->segment = segment;
	return evaluate(text, to, AN_ADDRESS, where);
}

int far pascal readNumber(register char *text, register unsigned long *to)
{
	return evaluate(text, (address *)to, A_NUMBER, 0);
}
