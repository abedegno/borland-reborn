/* target: LIBDICT */
/* opts: -mc -O -Z -k- -B */
/* opts30: -mc -O -k- -B */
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
#include <alloc.h>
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
#ifdef BC30
#define POOLSIZE	4096		/* symbols and names are allotted from pools of this size, */
#define POOLNEXT	(POOLSIZE - sizeof(char *))	/* which end in a pointer to the pool before */
#else
#define AVGNAME		10		/* the text space for each symbol, in bytes */
#endif
#define FIRSTROOM	128		/* the free space per block that writedict() begins with */

#ifdef BC30
static char *pools = NULL;		/* the newest pool */
static long symcount = 0;		/* the number of symbols */
static long textused = 0;		/* the size of all names, with their pages */
static unsigned poolleft = 0;		/* the free space at the start of the newest pool */
#endif

/* the library's first record, padded to a page; writedict() fills in the two unknown fields */
static struct {
	char type;
	int length;
	long dictpos;			/* the file position of the dictionary */
	int dictblocks;			/* its number of blocks */
	char rest[7];
} header = { LIBHDR, PAGESIZE - 3 };

#ifdef BC30
struct symbol *hashtab[NCHAINS];
unsigned blocks;			/* the number of dictionary blocks */
char *dictbuf;				/* the dictionary */
#else
unsigned blocks;
char *strings;				/* the text of the symbols, and how much of it is used */
struct symbol *symtab;
struct symbol *hashtab[NCHAINS];
unsigned maxnames;			/* the size of strings */
unsigned maxsyms;			/* the size of symtab */
unsigned textused;
char *dictbuf;				/* the dictionary */
unsigned symcount;			/* the number of symbols */
#endif

#ifdef BC30
/* gives size bytes, from the top of the newest pool down; NULL when there is not enough memory */
static void *allot(unsigned size)
{
	char *pool;

	if (poolleft < size || pools == NULL) {
		pool = calloc(POOLSIZE, 1);
		if (pool == NULL)
			return NULL;
		poolleft = POOLNEXT;
		*(char **)(pool + poolleft) = pools;
		pools = pool;
	}
	poolleft -= size;
	return pools + poolleft;
}

static struct symbol *newsymbol(void)
{
	symcount++;
	return allot(sizeof(struct symbol));
}

static char *newname(unsigned size)
{
	textused += size;
	return allot(size);
}

/* starts with no symbols, and frees the pools if there are any */
void freesymbols(void)
{
	char *next;

	while (pools != NULL) {
		next = *(char **)(pools + POOLNEXT);
		free(pools);
		pools = next;
	}
	memset(hashtab, 0, sizeof(hashtab));
}
#else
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
#endif

/* adds a name with the library page of its module. Gives 0, 1 when the name is there already,
 * or -1 when the table is full or, in 3.0, the memory. The hash value does not depend on upper or lower case; the
 * comparison does.
 * bug: before 3.0 the hash loop reads the name through DS, so the name must be in the data segment. (All
 * callers pass such a name.) */
int addsymbol(char *name, int page)
{
	struct symbol *sym;
	struct symbol *prev = NULL;
#ifdef BC30
	unsigned hash;
	int length;
#else
	int length;
	unsigned hash;
#endif

	length = *name;
	_CX = length + 1;
#ifdef BC30
	asm les bx, name
	asm xor ax, ax
#else
	_BX = (unsigned)name;
	_AX = 0;
#endif
next:
	asm push cx
	asm mov cl, 5
	asm rol ax, cl
#ifdef BC30
	asm mov dl, es:[bx]
#else
	asm mov dl, [bx]
#endif
	asm and dl, 0DFh
	asm xor al, dl
	asm inc bx
	asm pop cx
	asm loop next
	hash = _AX;

	for (sym = hashtab[hash & NCHAINS - 1]; sym != NULL; prev = sym, sym = sym->next)
		if (sym->hash == hash && *sym->name == length && pstrcmp(sym->name, name) == 0)
			return 1;

#ifdef BC30
	sym = newsymbol();
	if (sym == NULL)
		return -1;
	sym->name = newname(length + 4 & ~1);
	if (sym->name == NULL)
		return -1;
#else
	if (symcount >= maxsyms || textused + length + 4 >= maxnames)
		return -1;
	sym = &symtab[symcount++];
	sym->name = strings + textused;
#endif
	pstrcpy(sym->name, name);
	*(int *)(sym->name + length + 1) = page;
#ifndef BC30
	textused += length + 4 & ~1;
#endif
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
static int newdict(unsigned room)
{
	unsigned bysize;
#ifndef BC30
	unsigned count = 0;
	unsigned size = 0;
#endif
	unsigned bycount;

#ifdef BC30
	bycount = (symcount + NBUCKETS - 3) / (NBUCKETS - 2);
	bysize = (textused + (BLOCKSIZE - NBUCKETS - 1) - room - room - 1) / (BLOCKSIZE - NBUCKETS - 1 - room);
#else
	count = symcount;
	size = textused;
	bycount = (count + NBUCKETS - 3) / (NBUCKETS - 2);
	bysize = (size + (BLOCKSIZE - NBUCKETS - 1) - room - room - 1) / (BLOCKSIZE - NBUCKETS - 1 - room);
#endif
	blocks = max(bycount, bysize);
	blocks = max(blocks, 1);
#ifdef BC30
	if ((dictbuf = farcalloc(blocks, BLOCKSIZE)) == NULL)
#else
	if ((dictbuf = calloc(blocks, BLOCKSIZE)) == NULL)
#endif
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
#ifdef BC30
	int i;
	struct symbol *sym;

	for (i = 0; i < NCHAINS; i++)
		for (sym = hashtab[i]; sym != NULL; sym = sym->next)
			if (insert(sym->name))
				return -1;
#else
	unsigned i;

	if (symcount == 0)
		return 0;
	for (i = 0; i < symcount; i++)
		if (insert(symtab[i].name))
			return -1;
#endif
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
