/* target: ovr127 */
/* opts: -mm -O -d -Y -Z */
/* CONFFILE.C: reads and writes the records of a configuration file. C5.H describes the file */
#include <io.h>
#include "B5.H"
#include "C5.H"

#define MARK_LENGTH	5
#define FORMAT		1
#define CTRL_Z		0x1A
#define LONGEST_TITLE	100

int memcmp(void *a, void *b, unsigned n);
#define FROM_HERE	1		/* for lseek() */

static char mark[] = "cw&rw";

static int near pascal readOneByte(register int file)
{
	unsigned char c;

	return _read(file, &c, 1) == 1 ? c : -1;
}

int far pascal findMark(register int file)
{
	int length;
	int c;
	char found[40];
	int left = LONGEST_TITLE;

	while ((c = readOneByte(file)) != CTRL_Z && --left)
		if (c == -1)
			return 0;
	if (left) {
		_read(file, found, length = MARK_LENGTH);
		if (memcmp(found, mark, length) == 0 && readOneByte(file) == FORMAT) {
			readOneByte(file);
			return 1;
		}
	}
	return 0;
}

int far pascal putStart(register int file, register char *title)
{
	char c;

	_write(file, title, strlen(title));
	_write(file, mark, MARK_LENGTH);
	c = FORMAT;
	_write(file, &c, 1);
	c = 1;
	return _write(file, &c, 1) != 1 ? 0 : 1;
}

unsigned far pascal readHeader(register int file, register int *length)
{
	unsigned id = CR_END;

	_read(file, &id, 2);
	_read(file, length, 2);
	return id;
}

int far pascal readRecordFromFile(int file, register int length, register void *to)
{
	if (length && _read(file, to, length) != length)
		return 0;
	return 1;
}

int far pascal skipRecord(register int file, register int length)
{
	return lseek(file, (long)length, FROM_HERE) != -1L;
}

/* bug: only the data is checked, so a full disk goes unnoticed when it ends within a header */
int far pascal writeRecordToFile(register int file, int id, int length, register void *from)
{
	_write(file, &id, 2);
	_write(file, &length, 2);
	if (length && _write(file, from, length) != length)
		return 0;
	return 1;
}
