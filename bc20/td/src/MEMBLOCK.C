/* target: ovr161 */
/* opts: -mm -O -d -Y -Z */
/* MEMBLOCK.C: blocks of the program's memory: fill, copy, and to and from a file. The names give the stub order */
#include "TD.H"
#include "E1.H"
#include "C2.H"

int _read(int file, void *to, unsigned n);
int _write(int file, void *from, unsigned n);

#define PART	128

/* bug: goes upwards always, so a block that is copied to a higher address inside itself is damaged when it is longer than
   PART */
void far pascal copyMemory(address to, address from, register int n)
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

void far pascal fillProgramMemory(address to, char c, register int n)
{
	register int part;
	char buffer[PART];

	memset(buffer, c, PART);
	while (n > 0) {
		part = n < PART ? n : PART;
		writeBlock(buffer, &to, part);
		to.offset += PART;
		n -= part;
	}
}

int far pascal loadMemory(register int file, address to, long n)
{
	register int part;
	char buffer[PART];

	while (n > 0) {
		part = n < PART ? n : PART;
		if (_read(file, buffer, part) != part)
			return -1;
		writeBlock(buffer, &to, part);
		to.offset += PART;
		n -= part;
	}
	return 1;
}

int far pascal storeMemory(register int file, address from, long n)
{
	register int part;
	char buffer[PART];

	while (n > 0) {
		part = n < PART ? n : PART;
		readBlock(buffer, &from, part);
		if (_write(file, buffer, part) != part)
			return -1;
		from.offset += PART;
		n -= part;
	}
	return 1;
}
