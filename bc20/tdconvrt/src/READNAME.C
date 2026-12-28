/* opts: -mm -O -d */
#include "TDCONVRT.H"

/* the string of LENGTH characters at OFFSET in the input, in memory from farAllocate() */
char far *readName(register int length, long offset)
{
	register char *from;
	char far *name;
	char far *to;
	char *buffer;

	name = farAllocate(length + 1);
	to = name;
	buffer = from = allocate(length + 1);
	cachedRead(inFile, offset, buffer, length);
	while (length--)
		*to++ = *from++;
	*to = 0;
	release(buffer);
	return name;
}
