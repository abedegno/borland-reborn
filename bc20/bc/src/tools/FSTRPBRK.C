/* target: seg085 */
/* compiler: TC201 */
/* opts: -mm -p -O -Z */
/* in 3.0: 1 at 1AD2 */
/* FSTRPBRK.C: the run-time library's _fstrpbrk() as a pascal function */
#include "FILENAME.H"

/* the first character of TEXT that is one of CHARACTERS; 0 if there is none */
char far *findAnyOf(char far *text, char far *characters)
{
	char far *next;

	for (; *text; text++)
		for (next = characters; *next; next++)
			if (*text == *next) return text;
	return 0;
}
