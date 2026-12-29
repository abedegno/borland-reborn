/* UNMANGLE.H: C++ names in readable form (UNMANGLE.C, ovr072) */
#ifndef UNMANGLE_H
#define UNMANGLE_H

/* ---- what readableName() has found */
#define RN_PLAIN	0		/* not a mangled name */
#define RN_FUNCTION	1
#define RN_CONSTRUCTOR	2
#define RN_DESTRUCTOR	3
#define RN_OPERATOR	4
#define RN_CONVERSION	5
#define RN_DATA		6		/* a member without arguments */
int far pascal readableName(char *name, char *to, int size, char *className, char *member, int withArguments);

#endif
