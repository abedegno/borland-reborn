/* PASUNITS.H: units, sets and files of Turbo Pascal (UNITS.C, ovr158) */
#ifndef PASUNITS_H
#define PASUNITS_H

#include "SYMTAB.H"

scope far * far pascal unitScopeFor(segmentRecord far *s);		/* ovr158_0388 */
symbol far * far pascal symbolInUnit(address *at, scope far *s, char *to);	/* ovr158_026E */
#ifdef PROFILER
symbol far * far pascal symbolInThisUnitAt(address *at, scope far *s);	/* only in the unit of S itself */
int far pascal moduleWithSymbolNumber(unsigned number);
#endif
void far freeUnitEms(void);
int far pascal symbolNumberInUnit(int unit, unsigned *n);
void far pascal fileVariableAsText(address *at, char *to);
int far pascal lookInUnits(address *to, char *name, char class, int *flags);
int far pascal whereError(address *to);
int far pascal inspectObjectSymbol(symbol far *s);
symbol far * far pascal localSymbolInScope(int n, int scopeNumber);
int far mayBePointer(int type);
void far pascal elementBrackets(typeRecord far *t, char *value, char *to, unsigned first, unsigned n);
void far pascal putValueAsSet(address *at, char *to, int type, int elementType);

#endif
