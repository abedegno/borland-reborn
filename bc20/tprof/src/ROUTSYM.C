/* tprof: ovr096 */
/* opts: -mm -O -d -Y -Z */
/* ROUTSYM.C: symbols of a module or a unit by number, and the routine that is nearest to an address, looked for among the
   global symbols, in a module, in a unit and among the scopes. The searches leave in lastProbe the last symbol that they
   compared, also when they give 0: ROUTINES.C goes on from there */
#include "P4.H"

/* symbol NUMBER of MODULE, in the order of addresses */
symbol far * far pascal symbolInModule(register int number, register int module)
{
	return symbolByAddress(number, module);
}

/* symbol NUMBER of a unit of Turbo Pascal, in the order of its symbols */
symbol far * far pascal localSymbolInUnit(register int number, register int unit)
{
	scope s;

	s = *scopeRecordAt(unit);
	return symbolEntryAt(s.symbols + number - 1);
}

/* the global symbol at AT, or before it, if it is a routine */
symbol far * far pascal globalRoutineAt(register address *at)
{
	symbol far *s;

	if (symbolTable->globalCount) {
		s = globalSymbolAtAddress(at);
		if (s && isRoutine(s))
			return lastProbe = s;
	}
	return 0;
}

/* the routine whose scope AT is in. With NEXT, the one of the scope behind that */
symbol far * far pascal procedureAt(register address *at, int next)
{
	segmentRecord far *segment;
	unsigned end;
	scope s;
	register unsigned n;

	segment = segmentHoldingAddress(at);
	if (segment) {
		n = segment->scopes;
		end = n + segment->scopeCount;
		for (; n < end; n++) {
			s = *scopeRecordAt(n);
			if (!isNotFunction(&s) && isInScope(at->offset, &s)) {
				s = *scopeRecordAt(n);
				if (s.function && !isNotFunction(&s)) {
					if (next) {
						if (n == end - 1)
							return 0;
						s = *scopeRecordAt(++n);
					}
					return symbolEntryAt(s.function);
				}
			}
		}
	}
	return 0;
}

symbol far * far pascal routineInModuleAt(register address *at)
{
	segmentRecord far *segment;

	segment = segmentHoldingAddress(at);
	lastProbe = 0;
	if (!segment)
		return 0;
	return findSymbolAt(at, segment->module);
}

symbol far * far pascal routineInUnitAt(register address *at)
{
	segmentRecord far *segment;

	segment = segmentHoldingAddress(at);
	lastProbe = 0;
	if (segment)
		return symbolInUnitAt(at, unitScopeFor(segment));
	return 0;
}
