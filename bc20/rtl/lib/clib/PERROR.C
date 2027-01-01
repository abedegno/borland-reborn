/* opts: -O -Z */
/* PERROR.C: perror() and the messages for errno */
#include <stdio.h>
#include <errno.h>
#include <stdlib.h>
#include <_rtldll.h>

#ifdef _RTLDLL
#undef sys_errlist			/* a program asks the DLL for these; here they are */
#undef sys_nerr
#endif

char *sys_errlist[] = {
	"Error 0",
	"Invalid function number",
	"No such file or directory",
	"Path not found",
	"Too many open files",
	"Permission denied",
	"Bad file number",
	"Memory arena trashed",
	"Not enough memory",
	"Invalid memory block address",
	"Invalid environment",
	"Invalid format",
	"Invalid access code",
	"Invalid data",
	NULL,
	"No such device",
	"Attempted to remove current directory",
	"Not same device",
	"No more files",
	"Invalid argument",
	"Arg list too big",
	"Exec format error",
	"Cross-device link",
	NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL,
	"Math argument",
	"Result too large",
#ifdef BC30
	"File already exists" "File already exists",	/* sic: twice in one */
	"Possible deadlock"
#else
	"File already exists"
#endif
};

int sys_nerr = sizeof(sys_errlist) / sizeof(sys_errlist[0]);

void _FARFUNC perror(const char *s)	/* writes s and the message for errno to stderr */
{
	char *msg;

	if (errno < sys_nerr && errno >= 0)
		msg = sys_errlist[errno];
	else
		msg = "Unknown error";
	fprintf(stderr, "%s: %s\n", s, msg);
}
