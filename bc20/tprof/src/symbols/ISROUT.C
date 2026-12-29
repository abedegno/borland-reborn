/* tprof: ovr095 */
/* opts: -mm -O -d -Y -Z */
/* ISROUT.C: which symbols are routines of the program */
#include "EXPR.H"
#include "ROUTINES.H"
#include "SYMBOLS.H"

/* is S the name of a routine: of a type for functions, or without a type in a segment that has symbols? */
int far pascal isRoutine(symbol far *s)
{
	int page;
	register int found = 0;

	if (classOf(s) == SC_STATIC) {
		page = holdPageOrMark();
		if (s->type) {
			char id = rawTypeAt(s->type)->id;

			found = isSubroutine(id);
		} else {
			unsigned segment = s->segment;
			unsigned offset = s->offset;
			segmentRecord far *r = codeSegmentNumber(1);
			register int i;

			for (i = 1; i <= (int)headerOfSymbols.segments; i++, r++)
				if (r->segment == segment && r->offset <= offset && r->offset + r->length > offset) {
					found = 1;
					break;
				}
		}
		switchToPage(page);
	}
	return found;
}

/* the same, and TO gets the address of S. What is not static is none */
int far pascal routineAddress(symbol far *s, register address *to)
{
	if (classOf(s) == SC_STATIC) {
		symbolPlace(s, to);
		return isRoutine(s);
	}
	return 0;
}
