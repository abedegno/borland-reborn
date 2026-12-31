/* target: ovr161 */
/* tdw: seg039_0CF8 */
/* td286: seg047 */
/* td286 bc30: seg049 */
/* opts: -mm -O -d -Y -Z */
/* td bc30: ovr168 */
/* tdw bc30: seg051_0CC6 */
/* MEMBLOCK.C: blocks of the program's memory: fill, copy, and to and from a file. */
#include <io.h>
#include "PROGRAM.H"

#define PART	128

/* bug (read, not run): goes upwards always, so a block that is copied to a higher address inside itself is damaged when it
   is longer than PART */
void far pascal copyMemory(address to, address from, int n)
{
	int part;
	char buffer[PART];

	while (n > 0) {
		part = n < PART ? n : PART;
		readBlock(buffer, &from, part);
		writeBlock(buffer, &to, part);
		to.offset += PART;
		from.offset += PART;
		n -= part;
	}
}

void far pascal fillProgramMemory(address to, char c, int n)
{
	char buffer[PART];

	memset(buffer, c, PART);
	while (n > 0) {
		int part;		/* match: declared here, Turbo C 2.01 gives it SI */

		part = n < PART ? n : PART;
		writeBlock(buffer, &to, part);
		to.offset += PART;
		n -= part;
	}
}

int far pascal loadMemory(int file, address to, long n)
{
	int part;
	char buffer[PART];

	while (n > 0) {
		part = n < PART ? n : PART;
		if (read(file, buffer, part) != part)
			return -1;
		writeBlock(buffer, &to, part);
#ifdef BC30					/* a block may be longer than its segment now */
		*(char huge **)&to += PART;
#else
		to.offset += PART;
#endif
		n -= part;
	}
	return 1;
}

int far pascal storeMemory(int file, address from, long n)
{
	int part;
	char buffer[PART];

	while (n > 0) {
		part = n < PART ? n : PART;
		readBlock(buffer, &from, part);
		if (write(file, buffer, part) != part)
			return -1;
#ifdef BC30
		*(char huge **)&from += PART;
#else
		from.offset += PART;
#endif
		n -= part;
	}
	return 1;
}
