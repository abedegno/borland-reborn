/* UNMANGLE.H: C++ names in readable form (UNMANGLE.C) */
#ifndef UNMANGLE_H
#define UNMANGLE_H

/* ---- what readableName() has found. It is an enum: Turbo C 2.01 keeps a variable of such a type out of the registers, and
   TD286.EXE has readableName()'s there */
enum nameKind {
	RN_PLAIN,			/* not a mangled name */
	RN_FUNCTION,
	RN_CONSTRUCTOR,
	RN_DESTRUCTOR,
	RN_OPERATOR,
	RN_CONVERSION,
	RN_DATA				/* a member without arguments */
#ifdef BC30
	, RN_THUNK			/* the code that a pointer to a virtual member function points to */
#endif
};
#ifdef BC30
#define NAME_OF_CLASS	2		/* as WITHARGUMENTS: NAME is that of a template class */
#endif
#ifdef BC30
char * far skipTemplate(char *p);	/* P is at the % where the arguments of a template begin: gives what comes behind them */
#endif
int far pascal readableName(char *name, char *to, int size, char *className, char *member, int withArguments);

#endif
