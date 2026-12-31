/* target: ovr127 */
/* tprof: ovr103 */
/* tdw: seg005_0308 */
/* td286: seg025 */
/* td286 bc30: seg026 */
/* opts: -mm -O -d -Y -Z */
/* tprof bc30: ovr111 */
/* tdw bc30: seg006_07FA */
/* tprofw bc30: seg003_042E */
/* td bc30: ovr133 */
/* CONFFILE.C: reads and writes the records of a configuration file. CONFIG.H describes the file */
#include <io.h>
#include "CONFIG.H"

#define MARK_LENGTH	5
#define FORMAT		1		/* the byte behind the mark */
#define CTRL_Z		0x1A
#define LONGEST_TITLE	100		/* the Ctrl-Z at its end has to come before */

/* each program has its own, so that it does not take the file of another */
#ifdef PROFILER
#ifdef TDW
static char mark[] = "c&rjw";
#else
static char mark[] = "rw&cw";
#endif
#else
#if defined(TDW) || defined(TDWINST)
static char mark[] = "r&cjw";
#else
static char mark[] = "cw&rw";
#endif
#endif
#if defined(INSTALLER) && !defined(PROFILER) && !defined(TDWINST)
static char markForWindows[] = "r&cjw";
#define MARK		(forWindows ? markForWindows : mark)
#elif defined(PROFILER) && defined(INSTALLER) && defined(BC30)
static char markForWindows[] = "c&rjw";		/* the Windows profiler's */
#define MARK		(forWindows ? markForWindows : mark)
#else
#define MARK		mark
#endif

/* or -1 at the end of the file */
static int near pascal readOneByte(int file)
{
	unsigned char c;

	return read(file, &c, 1) == 1 ? c : -1;
}

/* pass over the text at the start, which ends with a Ctrl-Z, and look at the mark and the format */
int far pascal findMark(int file)
{
	char found[40];
	int length;
	int c;
	int left = LONGEST_TITLE;

	while ((c = readOneByte(file)) != CTRL_Z && --left)
		if (c == -1)
			return 0;
	if (left) {
		read(file, found, length = MARK_LENGTH);
		if (memcmp(found, MARK, length) == 0 && readOneByte(file) == FORMAT) {
			readOneByte(file);
			return 1;
		}
	}
	return 0;
}

int far pascal putStart(int file, char *title)
{
	char c;

	write(file, title, strlen(title));
	write(file, MARK, MARK_LENGTH);
	c = FORMAT;
	write(file, &c, 1);
	c = 1;
	return write(file, &c, 1) != 1 ? 0 : 1;
}

int far pascal readHeader(int file, int *length)
{
	int id = CR_END;

	read(file, &id, 2);
	read(file, length, 2);
	return id;
}

int far pascal readRecordFromFile(int file, int length, void *to)
{
	if (length && read(file, to, length) != length)
		return 0;
	return 1;
}

int far pascal skipRecord(int file, int length)
{
	return lseek(file, (long)length, SEEK_CUR) != -1L;
}

/* bug (read, not run): only the data is checked, so a full disk goes unnoticed when it ends within a header */
int far pascal writeRecordToFile(int file, int id, int length, void *from)
{
	write(file, &id, 2);
	write(file, &length, 2);
	if (length && write(file, from, length) != length)
		return 0;
	return 1;
}
