/* target: LIBDICT */
/* opts: -mc -O -Z -k- -B */
/* LIBDICT.C: the library's symbols and its dictionary.
 *
 * The dictionary is a number of 512-byte blocks. A block starts with 37 bytes, one for each
 * hash bucket: half the offset in the block of the bucket's entry, or 0 when it is empty.
 * Byte 38 is half the offset of the block's free space, or 0FFh when the block is full. An
 * entry is a symbol as a length byte and characters, then a word with the library page of its
 * module, padded to an even length. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <io.h>
#include "OMF.H"
#include "IMPLIB.H"
#include "PSTRING.H"

/* a symbol of the library */
struct symbol {
	struct symbol *next;		/* the next with the same low byte of the hash value */
	unsigned hash;			/* the hash value of the name */
	char *name;			/* length byte, characters, and the word of its library page */
};

#define NCHAINS		256
#define AVGNAME		10		/* the text space for each symbol, in bytes */
#define FIRSTROOM	128		/* the free space per block that writedict() begins with */

/* the library's first record, padded to a page; writedict() fills in the two unknown fields */
static struct {
	char type;
	int length;
	long dictpos;			/* the file position of the dictionary */
	int dictblocks;			/* its number of blocks */
	char rest[7];
} header = { LIBHDR, PAGESIZE - 3 };

unsigned blocks;			/* the number of dictionary blocks */
char *strings;				/* the text of the symbols, and how much of it is used */
struct symbol *symtab;
struct symbol *hashtab[NCHAINS];
unsigned maxnames;			/* the size of strings */
unsigned maxsyms;			/* the size of symtab */
unsigned textused;
char *dictbuf;				/* the dictionary */
unsigned symcount;			/* the number of symbols */

/* makes room for max symbols; -1 when there is not enough memory */
int initsymbols(int max)
{
	symtab = calloc(max, sizeof(struct symbol));
	strings = calloc(max, AVGNAME);
	if (symtab == NULL || strings == NULL)
		return -1;
	maxsyms = max;
	maxnames = max * AVGNAME;
	return 0;
}

/* adds a name with the library page of its module. Gives 0, 1 when the name is there already,
 * or -1 when the table is full. The hash value does not depend on upper or lower case; the
 * comparison does.
 * bug: the hash loop reads the name through DS, so the name must be in the data segment. (All
 * callers pass such a name.) */
int addsymbol(char *name, int page)
{
	struct symbol *sym;
	struct symbol *prev = NULL;
	int length;
	unsigned hash;

	length = *name;
	_CX = length + 1;
	_BX = (unsigned)name;
	_AX = 0;
next:
	asm push cx
	asm mov cl, 5
	asm rol ax, cl
	asm mov dl, [bx]
	asm and dl, 0DFh
	asm xor al, dl
	asm inc bx
	asm pop cx
	asm loop next
	hash = _AX;

	for (sym = hashtab[hash & NCHAINS - 1]; sym != NULL; prev = sym, sym = sym->next)
		if (sym->hash == hash && *sym->name == length && pstrcmp(sym->name, name) == 0)
			return 1;

	if (symcount >= maxsyms || textused + length + 4 >= maxnames)
		return -1;
	sym = &symtab[symcount++];
	sym->name = strings + textused;
	pstrcpy(sym->name, name);
	*(int *)(sym->name + length + 1) = page;
	textused += length + 4 & ~1;
	sym->hash = hash;
	if (prev != NULL) {
		sym->next = prev->next;
		prev->next = sym;
	} else
		hashtab[hash & NCHAINS - 1] = sym;
	return 0;
}

/* makes an empty dictionary with enough blocks for all symbols: room is the number of bytes
 * to leave free in each block. -1 when there is not enough memory. */
static int newdict(int room)
{
	unsigned bysize;
	unsigned count = 0;
	unsigned size = 0;
	unsigned bycount;

	count = symcount;
	size = textused;
	bycount = (count + NBUCKETS - 3) / (NBUCKETS - 2);
	bysize = (size + (BLOCKSIZE - NBUCKETS - 1) - room - room - 1) / (BLOCKSIZE - NBUCKETS - 1 - room);
	blocks = max(bycount, bysize);
	blocks = max(blocks, 1);
	if ((dictbuf = calloc(blocks, BLOCKSIZE)) == NULL)
		return -1;
	bycount = blocks;
	while (bycount--)
		dictbuf[bycount * BLOCKSIZE + NBUCKETS] = (NBUCKETS + 1) / 2;
	return 0;
}

/* puts a symbol (length byte, characters, page) in the dictionary; 1 when there is no room.
 * The two characters taken in each step, one from each end of the name, give the first block
 * and bucket to try and the steps to the next ones. */
static int insert(unsigned char *name)
{
	unsigned bucketx = 0;
	unsigned bucketd = 0;
	unsigned blockx = 0;
	unsigned blockd = 0;
	unsigned block;
	unsigned used;
	unsigned char *p;
	unsigned char *q;
	unsigned bucket;
	unsigned n;

	q = name + (n = *(p = name));
	while (n--) {
		asm mov cl, 2
		asm ror bucketx, cl
		bucketx ^= *q | ' ';
		asm mov cl, 2
		asm rol blockd, cl
		blockd ^= *q | ' ';
		q--;
		asm mov cl, 2
		asm rol blockx, cl
		blockx ^= *p | ' ';
		asm mov cl, 2
		asm ror bucketd, cl
		bucketd ^= *p | ' ';
		p++;
	}
	bucket = bucketx %= NBUCKETS;
	if ((bucketd %= NBUCKETS) == 0)
		bucketd = 1;
	block = blockx %= blocks;
	if ((blockd %= blocks) == 0)
		blockd = 1;

	do {
		p = dictbuf + block * BLOCKSIZE;
		do {
			if (p[bucket] == 0) {
				used = p[NBUCKETS] * 2;
				n = *name + 4 & ~1;
				if (BLOCKSIZE - used < n)
					p[NBUCKETS] = BLOCKFULL;
				else {
					p[bucket] = used / 2;
					memcpy(p + used, name, n);
					p[NBUCKETS] += n / 2;
					return 0;
				}
			}
		} while ((bucket = (bucket + bucketd) % NBUCKETS) != bucketx);
	} while ((block = (block + blockd) % blocks) != blockx);
	return 1;
}

/* puts every symbol in the dictionary; -1 when one does not fit */
static int filldict(void)
{
	unsigned i;

	if (symcount == 0)
		return 0;
	for (i = 0; i < symcount; i++)
		if (insert(symtab[i].name))
			return -1;
	return 0;
}

/* writes the dictionary at the end of the library file and the header record at its start;
 * -1 when there is not enough memory. When a symbol does not fit, it starts again with more
 * free space in each block. */
int writedict(int file)
{
	int room;

	header.dictpos = lib_size;
	room = FIRSTROOM;
	for (;;) {
		if (newdict(room))
			return -1;
		if (filldict() == 0)
			break;
		free(dictbuf);
		room += 16;
	}
	header.dictblocks = blocks;
	write(file, dictbuf, blocks * BLOCKSIZE);
	free(dictbuf);
	lseek(file, 0L, SEEK_SET);
	write(file, &header, sizeof(header));
	return 0;
}
