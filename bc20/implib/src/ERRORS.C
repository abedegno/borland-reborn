/* target: ERRORS */
/* opts: -mc -O -Z -k- */
/* opts30: -mc -O -k- */
/* ERRORS.C: IMPLIB's messages.
 *
 * They have the form of the compiler's: a message about a line of a .DEF file is
 * "Error NAME LINE: text", one about a file as a whole "Error: NAME - text". */
#include <stdio.h>
#include <stdlib.h>
#include <io.h>
#include <errno.h>
#include "IMPLIB.H"

/* prints a message; line is 0 when it is not about a line */
static void message(char *kind, char *name, char *text, int line)
{
	if (line == 0)
		printf("%s: %s - %s\n", kind, name, text);
	else
		printf("%s %s %d: %s\n", kind, name, line, text);
}

/* prints a warning, unless the option /w turned warnings off */
void warning(char *name, char *text, int line)
{
	if (nowarningsflag)
		return;
	message("Warning", name, text, line);
}

/* prints an error, deletes the unfinished library and ends IMPLIB with exit code 1 */
void error(char *name, char *text, int line)
{
	message("Error", name, text, line);
	if (libfile != -1) {
		close(libfile);
		unlink(libpath);
	}
	exit(1);
}

/* reports the last DOS error on a file, as error() does */
void ioerror(char *name)
{
	char *text;

	if (errno < sys_nerr && errno >= 0)
		text = sys_errlist[errno];
	else
		text = "Unknown error";
	error(name, text, 0);
}
