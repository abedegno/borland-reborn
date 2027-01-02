/* in 3.0: 5 at 0000 */
/* cc in 3.0: BC20 */
/* opts in 3.0: -mm -p -O -Z */
/* GETENV.C: getenv() of the library as a pascal function, written anew with the IDE's text functions */
#include <dos.h>

extern unsigned ENVIRONMENT_SEGMENT;		/* C0.ASM */
extern unsigned far STRING_LENGTH(char far *text);
extern int far COMPARELETTERS(char far *a, char far *b, unsigned n);

/* The value of the variable NAME, or NULL. bug (read, not run): a variable whose name only begins with NAME is taken, too. */
char far *far RTL_GETENV(char far *name)
{
	char far *variable;
	int length;

	length = STRING_LENGTH(name);
	variable = MK_FP(ENVIRONMENT_SEGMENT, 0);
	while (*variable) {
		if (!COMPARELETTERS(variable, name, length)) return variable + length + 1;
		variable += STRING_LENGTH(variable) + 1;
	}
	return 0;
}
