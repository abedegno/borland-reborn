/* target: ARGS */
/* opts: -mc -O -Z -k- */
/* opts30: -mc -O -k- */
/* ARGS.C: the source files named on the command line.
 *
 * IMPLIB reads its sources in two passes: first every .DEF file, as one long input to the
 * parser, then every DLL. A name without an extension is a .DEF file.
 * bug: the extension is looked for at the first dot of the path, so ..\X is taken for a DLL. */
#include <stdio.h>
#include <string.h>
#include "IMPLIB.H"

int argindex;				/* the next command-line name to look at */
char **arglist;				/* the command line */

/* gives the name with ".def" added if it has no extension */
static char *addext(char *name)
{
	static char path[80];
	char *dot;

	strcpy(path, name);
	dot = strchr(name, '.');
	if (dot == NULL)
		strcat(path, ".def");
	return path;
}

/* is this the name of a .DEF file? */
static int isdef(char *name)
{
	char *dot;

	dot = strchr(name, '.');
	if (dot == NULL)
		return 1;
	if (stricmp(dot + 1, "def") == 0)
		return 1;
	return 0;
}

/* opens the next .DEF file of the command line for the scanner; 0 when there are no more */
static int opennextdef(void)
{
	while (arglist[argindex] != NULL) {
		if (!isdef(arglist[argindex])) {
			argindex++;
			continue;
		}
		defpath = addext(arglist[argindex++]);
		yyin = fopen(defpath, "ra");
		if (yyin == NULL)
			ioerror(defpath);
		return 1;
	}
	return 0;
}

/* called by the scanner at the end of a file: goes on with the next .DEF file, if any.
 * bug: yylineno is not set back to 1, so line numbers in the second and later files are too high */
int yywrap(void)
{
	fclose(yyin);
	return !opennextdef();
}

/* reads the .DEF files of the command line, from name number first on */
void readdefs(int first, char **names)
{
	argindex = first;
	arglist = names;
	if (opennextdef())
		yyparse();
}

/* reads the DLLs of the command line, from name number first on */
void readdlls(int first, char **names)
{
	while (names[first] != NULL) {
		if (!isdef(names[first]))
			readdll(names[first]);
		first++;
	}
}
