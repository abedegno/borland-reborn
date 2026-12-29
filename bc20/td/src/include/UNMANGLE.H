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
};
int far pascal readableName(char *name, char *to, int size, char *className, char *member, int withArguments);

#endif
