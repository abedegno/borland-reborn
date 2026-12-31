/* PASUNITS.H: units, sets and files of Turbo Pascal (PASUNITS.C) */
#ifndef PASUNITS_H
#define PASUNITS_H

#include "SYMTAB.H"

int far pascal symbolNumberInUnit(int unit, unsigned *n);
#ifdef PROFILER
int far pascal moduleWithSymbolNumber(unsigned number);
#endif
symbol far * far pascal localSymbolInScope(int n, int scopeNumber);
scope far * far pascal unitScopeFor(segmentRecord far *s);
symbol far * far pascal symbolInUnit(address *at, scope far *s, char *to);
#ifdef PROFILER
symbol far * far pascal symbolInThisUnitAt(address *at, scope far *s);	/* only in the unit of S itself */
#endif
int far pascal lookInUnits(address *to, char *name, char class, int *flags);
void far pascal putValueAsSet(address *at, char *to, int type, int elementType);
void far pascal elementBrackets(typeRecord far *t, char *value, char *to, unsigned first, unsigned n);
int far pascal inspectObjectSymbol(symbol far *s);
void far freeUnitEms(void);
void far pascal fileVariableAsText(address *at, char *to);
int far mayBePointer(int type);
int far pascal whereError(address *to);

#endif
