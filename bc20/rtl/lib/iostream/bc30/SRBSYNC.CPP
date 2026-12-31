/* opts: -O1 */
/* SRBSYNC: strstreambuf::sync(): there is nothing to write, so it always succeeds. */
#include <strstrea.h>

int strstreambuf::sync()
{
	return 0;
}
