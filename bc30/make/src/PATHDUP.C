/* target: PATHDUP */
/* opts: -mc -O -Z -d -a -y */
/* PATHDUP.C: pathdup(), a file of its own: the protected-mode MAKE.EXE has it in the segment before TABLES.C's */
#include <string.h>
#include "MAKE.H"

/* a copy of a directory name, with a / added when it does not end in / \ or : */
char *pascal pathdup(char *s)
{
	char *p;
	register int slash;

	p = s + strlen(s);
	if (p == s || p[-1] == '/' || p[-1] == '\\' || p[-1] == ':')
		slash = 0;
	else
		slash = 1;
	p = alloc(strlen(s) + slash + 1);
	strcpy(p, s);
	if (slash)
		strcat(p, "/");
	return p;
}
