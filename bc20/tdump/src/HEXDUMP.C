/* opts: -ml -O -Z -N -d -v */
/* opts30: -ml -O -Z -d -v -Y */
/*
 * HEXDUMP.C: -h, and files of no known kind.
 */
#include <fcntl.h>
#include <io.h>
#include <stdio.h>
#include <string.h>
#include "TDUMP.H"

char hexDigits[] = "0123456789ABCDEF";
char emptyLine[] =
	"000000: 00 00 00 00 00 00 00 00  00 00 00 00 00 00 00 00 ................\r\n";

int hexPairs[256];		/* the two digits of each byte, the first one in the low half */
char lineText[76];

/* the two digits of each byte, as one word */
void makeHexPairs(void)
{
	int i;

	for (i = 0; i < 256; i++)
		hexPairs[i] = hexDigits[i & 15] << 8 | hexDigits[i >> 4];
}

/* writes the lines itself, not through out(): that is faster */
void dumpHex(FILE *f, FILE *to)
{
#ifdef BC30
	unsigned long offset;
	unsigned char c;
	unsigned column;
#else
	long offset;
	int c;
	int column;
#endif

	offset = 0;
	fflush(to);
	setmode(fileno(to), O_BINARY);
	makeHexPairs();
	c = getc(f);
	strcpy(lineText, emptyLine);
	outChar('\r');
	outChar('\n');
	while (!feof(f)) {
#ifdef BC30
		column = 15 & offset;
		if (column == 0 && offset) {
#else
		if ((column = 15 & offset) == 0 && offset) {
#endif
			fputs(lineText, to);
			strcpy(lineText, emptyLine);
			*(int *)&lineText[0] = hexPairs[(int)(offset >> 16) & 0xFF];
			*(int *)&lineText[2] = hexPairs[(int)(offset >> 8) & 0xFF];
			*(int *)&lineText[4] = hexPairs[(int)offset & 0xFF];
		}
		*(int *)&lineText[8 + column * 3 + (column > 7)] = hexPairs[c];
		lineText[column + 57] = c >= ' ' && c <= '~' ? c : '.';
		c = getc(f);
		offset++;
	}
	fputs(lineText, to);
}
