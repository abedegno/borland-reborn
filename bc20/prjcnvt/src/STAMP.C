/* opts: -ms */
/* opts101: -ml */
/* STAMP.C: the date and time of a file. */
#include <stdio.h>
#include <dir.h>
#include <dos.h>
#include "PRJFILE.H"
#include "PRJCNVT.H"

/* the file's date and time as DOS keeps them, or 0 when there is no such file */
long file_stamp(char *name)
{
	struct ffblk ff;

	if (findfirst(name, &ff, FA_RDONLY))
		return 0;
	return ((long)ff.ff_fdate << 16) | ff.ff_ftime;
}
