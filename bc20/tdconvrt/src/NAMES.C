/* opts: -mm -O -d */
/*
 * The names of the converted file. Each is written once, and is known by its number.
 */
#include "TDCONVRT.H"

struct NAME {
	char far *name;
	unsigned number;		/* counts from 0; in the file, names count from 1 */
	struct NAME far *next;		/* with the same hash */
};

struct NAME far * huge *hashTable;
unsigned hashSize;			/* a power of 2 */

#define LARGEST_HASH	0x8000		/* the largest power of 2 in a word */
#define PIECE		0x8000		/* bytes that are cleared at a time */

/* SIZE is how many bytes of names to expect */
void initNames(long size)
{
	register unsigned n;
	long left;
	char huge *p;

	size >>= 4;
	hashSize = 1;
	while (size > 1) {
		size >>= 1;
		hashSize <<= 1;
	}
	if (hashSize == 0)
		hashSize = LARGEST_HASH;
	p = (char huge *)(hashTable = farAllocate(left = (long)hashSize << 2));
	while (left) {
		n = left > (long)PIECE ? PIECE : left;
		farMemset(p, n, 0);
		left -= n;
		p = p + n;
	}
}

/* the sum of the words of the name */
unsigned hash(char far *name)
{
	register unsigned sum;
	register unsigned n;

	sum = 0;
	for (n = farStrlen(name); n > 1; n -= 2)
		sum += ((unsigned far *)&name[n])[-1];
	if (n == 1)
		sum += *name;
	return sum & (hashSize - 1);
}

/* the number of a name plus 1, or 0 when it was not added */
unsigned nameNumber(char far *name)
{
	register unsigned h;
	struct NAME far *entry;

	h = hash(name);
	for (entry = hashTable[h]; entry; entry = entry->next)
		if (farStrcmp(name, entry->name) == 0)
			return entry->number + 1;
	return 0;
}

/* NAME is from farAllocate() and is given up */
void addName(char far *name)
{
	register unsigned h;
	struct NAME far *new;
	struct NAME far *entry;

	if (!nameNumber(name)) {
		h = hash(name);
		new = farAllocate(sizeof *new);
		entry = hashTable[h];
		if (entry == 0)
			hashTable[h] = new;
		else {
			while (entry->next)
				entry = entry->next;
			entry->next = new;
		}
		header.nameBytes += farStrlen(new->name = name) + 1;
	} else
		farRelease(name);
}

/* gives the names their numbers; returns how many there are */
unsigned numberNames(void)
{
	register unsigned h;
	register unsigned n;
	struct NAME far *entry;

	n = 0;
	for (h = 0; h < hashSize; h++)
		for (entry = hashTable[h]; entry; entry = entry->next)
			entry->number = n++;
	return n;
}

/* 1, or -1 when not all could be written */
int writeNames(register int file)
{
	register unsigned h;
	struct NAME far *entry;

	for (h = 0; h < hashSize; h++)
		for (entry = hashTable[h]; entry; entry = entry->next)
			if (farWrite(file, entry->name, farStrlen(entry->name) + 1) == -1)
				return -1;
	return 1;
}
