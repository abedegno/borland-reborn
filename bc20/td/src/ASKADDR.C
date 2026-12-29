/* target: ovr165 */
/* tdw: seg033_0000 */
/* opts: -mm -O -d -Y -Z */
/* ASKADDR.C: addresses and numbers that the user types. All of them are expressions: parseRange() of EVALUATE.C works them out */
#include "ASK.H"
#include "EXPR.H"

/* what parseRange() is to find */
#define A_NUMBER	0
#define AN_ADDRESS	1
#define A_PLACE		2		/* an address, or a place that is not in the program's memory, such as a register */

/* ask with TITLE for an address, and put it into *TO. SEGMENT is for an offset alone. 0 when there is none */
int far pascal askAddress(address *to, unsigned segment, message far *title, register list **history)
{
	register char *text;

	text = askText(title, history);
	return evaluateAddress(text, to, segment);
}

/* put the value of TEXT, which is disposed of, into *TO; *WHERE gets an AT_ then. The size of what is there, or 0 when the text is empty
   or wrong */
static int near pascal evaluate(register char *text, address *to, int kind, int *where)
{
	register int done = 0;

	if (text) {
		if (*text) {
			char *at = text;

			done = parseRange(&at, to, kind, where);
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

/* the next one of several addresses with commas between them: *TEXT goes on behind it */
int far pascal nextAddress(register char **text, register address *to, unsigned segment, int *where)
{
	int done = 0;

	to->segment = segment;
	if (*text && **text)
		done = parseRange(text, to, A_PLACE, where);
	return done;
}

int far pascal placeAndSize(char *text, register address *to, unsigned segment, register int *where)
{
	to->segment = segment;
	return evaluate(text, to, AN_ADDRESS, where);
}

int far pascal readNumber(register char *text, register unsigned long *to)
{
	return evaluate(text, (address *)to, A_NUMBER, 0);
}
