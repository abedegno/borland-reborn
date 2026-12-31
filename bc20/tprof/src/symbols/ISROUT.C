/* tprof: ovr095 */
/* opts: -mm -O -d -Y -Z */
/* tprof bc30: ovr103 */
/* ISROUT.C: which symbols are routines of the program */
#include "EXPR.H"
#include "ROUTINES.H"
#include "SYMBOLS.H"

#ifdef BC30
#define HOW_MANY			/* the number of the segments is unsigned */
#else
#define HOW_MANY	(int)
#endif

/* is S the name of a routine: of a type for functions, or without a type in a segment that has symbols? */
int far pascal isRoutine(symbol far *s)
{
	int page;
	int found = 0;

#ifdef BC30
	if (classOf(s) == SC_STATIC && !isImports(s)) {
#else
	if (classOf(s) == SC_STATIC) {
#endif
		page = holdPageOrMark();
		if (s->type) {
			char id = rawTypeAt(s->type)->id;

			found = isSubroutine(id);
		} else {
			unsigned segment = s->segment;
			unsigned offset = s->offset;
			segmentRecord far *r = codeSegmentNumber(1);
#ifdef BC30
			unsigned i;
#else
			int i;
#endif

			for (i = 1; i <= HOW_MANY headerOfSymbols.segments; i++, r++)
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
int far pascal routineAddress(symbol far *s, address *to)
{
	if (classOf(s) == SC_STATIC) {
		symbolPlace(s, to);
		return isRoutine(s);
	}
	return 0;
}
