/* target: ovr165 */
/* tdw: seg033_0000 */
/* td286: seg002 */
/* td286 bc30: seg002 */
/* opts: -mm -O -d -Y -Z */
/* tdw bc30: seg042_0000 */
/* td bc30: ovr172 */
/* ASKADDR.C: addresses and numbers that the user types. All of them are expressions:
   parseTypedAddressOrValue() of EVALUATE.C works them out */
#include "ASK.H"
#include "EXPR.H"

/* ask with TITLE for an address, and put it into *TO. SEGMENT is for an offset alone. 0 when there is none */
int far pascal askAddress(address *to, unsigned segment, message TEXT_FAR *title, list **history)
{
	char *text;

	text = askText(title, history);
	return evaluateAddress(text, to, segment);
}

/* put the value of TEXT, which is disposed of, into *TO; *WHERE gets an AT_ then. The size of what is there, or 0 when the
   text is empty or wrong */
static int near pascal evaluate(char *text, address *to, int kind, int *where)
{
	int done = 0;

	if (text) {
		if (*text) {
			char *at = text;

			done = parseTypedAddressOrValue(&at, to, kind, where);
		}
		dispose(text);
	}
	return done;
}

int far pascal evaluateAddress(char *text, address *to, unsigned segment)
{
	to->segment = segment;
	return evaluate(text, to, AN_ADDRESS, 0);
}

/* the next one of several addresses with commas between them: *TEXT goes on behind it */
int far pascal nextAddress(char **text, address *to, unsigned segment, int *where)
{
	int done = 0;

	to->segment = segment;
	if (*text && **text)
		done = parseTypedAddressOrValue(text, to, A_PLACE, where);
	return done;
}

int far pascal placeAndSize(char *text, address *to, unsigned segment, int *where)
{
	to->segment = segment;
	return evaluate(text, to, AN_ADDRESS, where);
}

int far pascal readNumber(char *text, unsigned long *to)
{
	return evaluate(text, (address *)to, A_NUMBER, 0);
}
