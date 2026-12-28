/* CHKPRJ.C: is it a project file? */
/* opts: -ml -d */
#include <stdio.h>
#include <string.h>
#include "PRJCFG.H"

/* Reads the header of a project file, and leaves f after it. Returns 1 if it is one of
 * version 7. */
int checkProject(FILE *f)
{
	int version;
	char head[81];

	memset(head, 0, sizeof(head));
	fread(head, 1, PRJ_SIG_LEN, f);
	if (strncmp(head, "Turbo C Project File \x1a", PRJ_SIG_LEN) == 0) {
		fread(head, 1, PRJ_MARK_LEN, f);
		if (strcmp(head, "\x01\r\x12\x17\x01\x1a") == 0) {
			fread(&version, 1, sizeof(version), f);
			if ((version & 0xFF00) == 0x700)
				return 1;
		}
	}
	return 0;
}
