/* opts: -ml -O -Z -N -d -v */
/* opts30: -ml -O -Z -d -v -Y */
/*
 * ASCII.C: -a, the file as text.
 */
#include <stdio.h>
#include "TDUMP.H"

/* 64 characters a line, with a space after each 16 */
void dumpAscii(FILE *f)
{
	long offset;
#ifdef BC30
	char c;
#else
	int c;
#endif
	int column;

	offset = 0;
	c = getc(f);
	while (!feof(f)) {
#ifdef BC30
		column = 63 & offset;
		if (column == 0)
#else
		if ((column = 63 & offset) == 0)
#endif
			fprintf(outputFile, "\n %06lX: ", offset);
		else if ((column & 15) == 0)
			outChar(' ');
		if (asciiMode == 2)
			c &= 0x7F;
		outChar(c >= ' ' && c <= '~' ? c : '.');
		c = getc(f);
		offset++;
	}
	outChar('\n');
	outChar('\n');
}
