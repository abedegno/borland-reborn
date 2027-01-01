/* opts: -O -Z */
/* STRERROR.C: strerror() and _strerror() */
#include <stdio.h>
#include <stdlib.h>
#include <errno.h>
#include <_rtldll.h>

static char *pascal near makemsg(int err, const char *s)	/* the message for err in a static buffer, after s and a colon if there is an s */
{
#ifdef _RTLDLL
#define buf	_QRTLInstanceData(strbuf)
#else
	static char buf[161];
#endif
	char *msg;
	_QRTLDataAccess

	if (err < sys_nerr && err >= 0)
		msg = sys_errlist[err];
	else
		msg = "Unknown error";
	if (s && *s)
		sprintf(buf, "%s: %s\n", s, msg);
	else
		sprintf(buf, "%s\n", msg);
	return buf;
}

char *_strerror(const char *s)	/* the message for errno, after s: as perror() would print it */
{
	return makemsg(errno, s);
}

char *strerror(int err)	/* the message for err, and a newline */
{
	return makemsg(err, NULL);
}
