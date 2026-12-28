/* opts: -ms -O -Z -k- -y -d */
/* MAKEPATH.C: make the directories of a path */
#include <string.h>
#include <dir.h>
#include "INSTALL.H"
#include "DOSIO.H"

char extension[MAXEXT];
char partdir[MAXDIR];
char partname[MAXFILE];
char partpath[MAXPATH];
char partdrive[MAXDRIVE];

/* make every directory on the way to the file path; it does not matter when one is there already */
int makepath(char *path)
{
	register char *part;

	fnsplit(path, partdrive, partdir, partname, extension);
	strcpy(partpath, partdrive);
	for (part = strtok(partdir, "\\"); part; part = strtok(0, "\\")) {
		strcat(partpath, "\\");
		strcat(partpath, part);
		if (!guarded()) {
			makedir(partpath);
			unguard();
		}
	}
	return 1;
}
