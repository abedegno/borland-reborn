/* opts: -O -Z */
/* TELL.C: tell(). */
#include <io.h>

long tell(int fd)	/* the file's position */
{
	return lseek(fd, 0L, SEEK_CUR);
}
