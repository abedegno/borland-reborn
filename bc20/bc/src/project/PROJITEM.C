/* target: ovr174 */
/* opts: -mm -p -Y -O -Z -d -y */
/* in 3.0: 44 at 0000 */
/* opts in 3.0: -y */
/* PROJITEM.C: the files of the project, what they depend on, and the walk through them when the project is made.

   projectItems is the handle of an array of struct projectItem that ends with a record with the flag ITEM_LAST. A file is known by its number
   there; the project window counts only the files that are not hidden.

   What has no fixed length is in pools: the options, translators and outputs in itemTexts, the states of the windows in itemWindows, and
   the files that were read in knownFiles. A pool is one block. An array of ints grows up from its start, the data grow down from its end:

	[0]	the number of places
	[1]	0, which ends every search down through the places
	[2..]	a place: the offset of its data, or FREE
	[last]	the lowest offset that is in use

   So the number of a place stays when the data move, and it is what the other records keep; 0 is no place. Each new place is made by
   putting its offset under the lowest one again. knownFiles has two kinds of data: for each file on the disk its time and name (A_FILE), and for each
   file of the project a struct dependencies, which has the places of those files. */
#include <dir.h>
#include <dos.h>
#include <stddef.h>
#include <stdio.h>
#include "VERSION.H"
#include "NAMES30.H"
#include "RTL.H"
#include "HEAP.H"
#include "OVL.H"
#include "IDEMEM.H"
#include "HEAPPOOL.H"
#include "HANDLES.H"
#include "FILENAME.H"
#include "FILES.H"
#include "NOTICE.H"
#include "SHORTNAM.H"
#include "TEXTS.H"
#include "IDETEXT.H"
#include "PROJDATE.H"
#include "PROJECT.H"
#include "SAVEDWIN.H"
#include "EDBUFFER.H"
#include "BUILD.H"

#ifdef TC101
#define LEAST_ROOM	4		/* bytes that stay free between the places and the data */
#else
#define LEAST_ROOM	6
#endif
#define FREE		0xFFFF
#define FIRST_SIZE	1024		/* bytes of a new pool */
#define MORE_ROOM	256
#ifdef BC30
#define IS_LISTED()	isListed()
#else
#define IS_LISTED()	(currentItem >= 0)
#endif
#define NO_OFFSET	0x7F00		/* above every offset */
#define FILLER		0xFF
#define AT(p, offset)		ADDRESS(FP_SEG(p), (unsigned)(offset))		/* the pool is locked at p */
#define IN_POOL(pool, offset)	ADDRESS(FP_SEG(handleAddress(pool)), (unsigned)(offset))

/* the first byte of the data in knownFiles */
#define A_LIST		0		/* struct dependencies */
#define USED		1		/* a file that forgetUnusedRecords() has found in a list */
#define A_FILE		(-1)

/* a file on the disk: this kind, the time of the file as DOS has it or UNKNOWN, and the name */
#define FILE_TIME_AT	1
#define FILE_NAME_AT	5

/* places, numbers and sizes: 3.0 has them without a sign */
#ifdef BC30
typedef unsigned number;
#else
typedef int number;
#endif

struct dependency { number file; long time; };	/* place of the file, -1: the last; and its time when it was read */
#define MORE_FILES	4
struct dependencies {
	int kind;			/* A_LIST */
	number room;
	struct dependency files[MORE_FILES];
};
#define LIST_SIZE(room)	(((room) - MORE_FILES) * sizeof(struct dependency) + sizeof(struct dependencies))

/* records of an object file. The compiler leaves one comment for each file that it has read, and an empty one behind the last */
#define THEADR		0x80
#define COMENT		0x88
#define DEPENDENCY	0xE9
#define EMPTY_COMMENT	3		/* length of one: attributes, kind and check sum */
#define RECORD_ROOM	128
#define RECORD_HEAD	3
struct comment {
	unsigned char type;
	int length;
	unsigned char attributes, kind;
	long time;
	unsigned char nameLength;
	char name[RECORD_ROOM - 10];
};

/* the address of the item or window holds only until the next call that takes memory */
#define ITEM(n)	(((struct projectItem far *)handleAddress(projectItems))[n])
#define WINDOW	((struct editorWindow far *)window)

unsigned itemTexts = 0;
unsigned itemWindows = 0;
unsigned desktopWindows = 0;
int currentItem = NO_CURRENT_ITEM;
unsigned knownFiles;
char mustSaveProject;
#ifdef BC30
unsigned newDependencies;
#else
int newDependencies;
#endif
unsigned projectItems;
#ifdef BC30
unsigned projectCount;			/* nothing uses it (the name is inferred) */
int dependenciesLost;			/* there was no room for what the file depends on: none of it is kept */
#endif

#ifndef BC30		/* there they are in POOLS.C */
/* ---- pools */

/* adds a place at the end and returns the offset */
int pushPlace(unsigned pool, REGISTER_20 int offset)
{
	int far *p = (int far *)handleAddress(pool);

	++p[0];
	p[p[0]] = offset;
	return offset;
}

/* takes the last int away and returns it: the lowest offset. Were that one FREE, those before it would go too, until one is not; nothing
   is seen to leave a free one last. The caller pushes the new lowest offset */
int popLowestOffset(unsigned pool)
{
	int offset;
	int far *p = (int far *)handleAddress(pool);

	offset = p[p[0]];
	p[0]--;
	while (offset == FREE) {
		offset = p[p[0]];
		p[0]--;
	}
	return offset;
}

/* the data up to `from` have moved */
void shiftAllPlaces(unsigned pool, unsigned from, int distance)
{
	unsigned far *p = (unsigned far *)handleAddress(pool);
	int i;

	for (i = p[0]; p[i] != 0; i--)
		if (p[i] > 0 && p[i] <= from) p[i] += distance;
}

/* a free place, or a new one, for an offset */
int findEmptySlot(unsigned pool, int offset)
{
	int i;
	int far *p = (int far *)handleAddress(pool);

	for (i = p[0]; p[i] != 0; i--)
		if (p[i] == FREE) {
			p[i] = offset;
			return i;
		}
	pushPlace(pool, offset);
	return *(int far *)handleAddress(pool);
}

/* copies the data into a pool and returns their place; makes the pool when there is none, and enlarges it when places and data meet */
int putIntoData(unsigned *pool, void far *data, int size)
{
	int oldSize, lowest;
	char far *base;
	int far *p;
	unsigned handle;
	char owner;

	if (*pool == 0) {
		owner = GET_DEFAULT_OWNER_TAG();
		SET_DEFAULT_OWNER_TAG(ideOwner);
		handle = *pool = allocHandle(FIRST_SIZE);
		unlockHandle(handle);
		SET_DEFAULT_OWNER_TAG(owner);
		*(int far *)handleAddress(handle) = 0;
		pushPlace(handle, 0);
		pushPlace(handle, FIRST_SIZE);
	}
	else handle = *pool;
	lowest = popLowestOffset(handle);
	p = (int far *)(base = handleAddress(handle));
	if (p[0] * 2 + LEAST_ROOM >= lowest - size) {
		oldSize = blockSize(handle);
		resizeHandle(handle, oldSize + MORE_ROOM);
		p = (int far *)(base = handleAddress(handle));
		RTL_MEMMOVE(AT(p, lowest + MORE_ROOM), AT(p, lowest), oldSize - lowest);
		pushPlace(handle, lowest);
		shiftAllPlaces(handle, oldSize + MORE_ROOM, MORE_ROOM);
		return putIntoData(pool, data, size);
	}
	RTL_MEMMOVE(base + (lowest - size), data, size);
	oldSize = findEmptySlot(handle, lowest - size);		/* the place: the variable is free here */
	pushPlace(handle, lowest - size);
	return oldSize;
}

/* gives back what is free between the places and the data */
void reducePoolRoom(register unsigned pool)
{
	int lowest;
	int far *p;

	if (pool == 0) return;
	lowest = popLowestOffset(pool);
	p = (int far *)handleAddress(pool);
	RTL_MEMMOVE(AT(p, p[0] * 2 + 4), AT(p, lowest), blockSize(pool) - lowest);
	shiftAllPlaces(pool, blockSize(pool), p[0] * 2 + 4 - lowest);
	pushPlace(pool, *(int far *)handleAddress(pool) * 2 + 4);
	resizeHandle(pool, blockSize(pool) - (lowest - (p[0] * 2 + 2)));
}

/* frees the data of a place, and moves the lower data over its own */
void releaseData(unsigned pool, int place)
{
	unsigned far *p;
	int next, i;
	int offset;

	if (place == 0 || pool == 0) return;
	p = (unsigned far *)handleAddress(pool);
#ifdef TC101
	offset = p[place];
#else
	if ((offset = p[place]) == FREE) return;
#endif
	for (i = p[0] - 1, next = NO_OFFSET; p[i] != 0; i--)
		if ((int)p[i] > offset && (int)p[i] < next && p[i] != FREE) next = p[i];
	if (next == NO_OFFSET) next = blockSize(pool);
	next -= offset;
	RTL_MEMMOVE(AT(p, p[p[0]] + next), AT(p, p[p[0]]), p[place] - p[p[0]]);
	shiftAllPlaces(pool, p[place], next);
	((int far *)handleAddress(pool))[place] = FREE;
}

/* gives a place a larger copy of its data: takes a new place, exchanges the offsets and frees the new one. What it puts into the new
   data first does not matter: the bytes behind filler on the stack */
void growInPool(unsigned pool, int place, REGISTER_20 int size, int oldSize)
{
	char filler = FILLER;
	unsigned far *p;
	int new;

	new = putIntoData(&pool, &filler, size);
	p = (unsigned far *)handleAddress(pool);
	RTL_MEMMOVE(AT(p, p[new]), AT(p, p[place]), oldSize > size ? size : oldSize);
	size = p[new];
	p[new] = p[place];
	p[place] = size;
	releaseData(pool, new);
}

/* the place *number from the end, or the next one that is used; -1 when there is none */
int nextUsedInPool(unsigned pool, register int *number)
{
	int far *p;

	if (pool == 0) return -1;
	++*number;
	p = (int far *)handleAddress(pool);
	if (p[0] - *number > 0) {
		if (p[p[0] - *number] == 0) return -1;
		if (p[p[0] - *number] == FREE) return nextUsedInPool(pool, number);
	}
	return p[0] - *number;
}

/* where the data of a place are */
int offsetInPool(unsigned pool, int place)
{
	int far *p = (int far *)handleAddress(pool);

	return p[place];
}

#endif

/* ---- the lists of files */

/* takes files out of knownFiles that no list has */
void forgetUnusedRecords(void)
{
	number i, n;
	struct dependencies far *list;
	number far *p;
	char far *base;

	if (knownFiles == 0) return;
	p = (number far *)(base = handleAddress(knownFiles));
	for (i = p[0] - 1; p = (number far *)(base = handleAddress(knownFiles)), p[i] != 0; i--)
		if (p[i] != FREE && base[p[i]] == A_LIST) {
			list = AT(p, p[i]);
			for (n = 0; list->files[n].file != -1; n++)
				*(char far *)AT(p, p[list->files[n].file]) = USED;
		}
	p = (number far *)(base = handleAddress(knownFiles));
	for (i = p[0] - 1; p = (number far *)(base = handleAddress(knownFiles)), p[i] != 0; i--)
		if (p[i] != FREE) {
			if (base[p[i]] == A_FILE) releaseData(knownFiles, i);
			else if (base[p[i]] == USED) base[p[i]] = A_FILE;
		}
}

/* ---- the files of the project */

/* copies a text or another part of a file; size 0: a text, up to its end */
void getTheTextOfItem(REGISTER_20 unsigned pool, int item, int which, char far *to, REGISTER_20 int size)
{
	REGISTER_101 number offset;
	number place;

	if (pool == 0) ITEM(item).places[which] = 0;
	if ((place = ITEM(item).places[which]) == 0) {
		*to = 0;
		return;
	}
	offset = offsetInPool(pool, place);
	if (size == 0) size = STRING_LENGTH(IN_POOL(pool, offset)) + 1;
	RTL_MEMMOVE(to, IN_POOL(pool, offset), size);
}

/* gives a file this state of its window: over the one that it has, or in a new place */
void replaceWindowOfItem(REGISTER_20 int item, struct windowState far *state)
{
	int offset, new;
	register int place = ITEM(item).places[ITEM_WINDOW];

	if (place == 0) {
		new = putIntoData(&itemWindows, state, sizeof(struct windowState));
		ITEM(item).places[ITEM_WINDOW] = new;
	}
	else {
		offset = offsetInPool(itemWindows, place);
		RTL_MEMMOVE(IN_POOL(itemWindows, offset), state, sizeof(struct windowState));
	}
}

/* a file with all its texts */
void readProjectFile(register int item, struct projectFile far *to)
{
	RTL_MEMMOVE(to, &ITEM(item), offsetof(struct projectItem, places));
	getTheTextOfItem(itemTexts, item, ITEM_OPTIONS, to->options, 0);
	getTheTextOfItem(itemTexts, item, ITEM_TRANSLATOR, to->translator, 0);
	getTheTextOfItem(itemTexts, item, ITEM_OUTPUT, to->output, 0);
	getTheTextOfItem(itemWindows, item, ITEM_WINDOW, (char far *)&to->window, sizeof(struct windowState));
}

/* frees one text of a file, or its window, and puts the new one into the pool */
void renewItemText(REGISTER_20 unsigned *pool, int item, int which, void far *text, int size)
{
	int place;

	releaseData(*pool, ITEM(item).places[which]);
	place = putIntoData(pool, text, size);
	ITEM(item).places[which] = place;
}

/* writes a file with all its texts over record `item` */
void fillItemRecord(struct projectFile far *from, register int item)
{
	RTL_MEMMOVE(&ITEM(item), from, offsetof(struct projectItem, places));
	renewItemText(&itemTexts, item, ITEM_OPTIONS, from->options, STRING_LENGTH(from->options) + 1);
	renewItemText(&itemTexts, item, ITEM_TRANSLATOR, from->translator, STRING_LENGTH(from->translator) + 1);
	renewItemText(&itemTexts, item, ITEM_OUTPUT, from->output, STRING_LENGTH(from->output) + 1);
	renewItemText(&itemWindows, item, ITEM_WINDOW, &from->window, sizeof(struct windowState));
}

/* the same for a new record, which has no places yet */
void setNewEntry(struct projectFile far *from, int item)
{
	number i;

	for (i = 0; i < ITEM_PLACES; i++) ITEM(item).places[i] = 0;
	fillItemRecord(from, item);
}

/* ---- files and their lists */

/* the place of a file in knownFiles, or -1 */
int searchFile(char *name)
{
	char wanted[PATH_SIZE];
	number far *p;
	char far *base;
	number i;

#ifdef BC30
	if (knownFiles == 0) return -1;
#endif

	STRING_COPY(wanted, name);
	makeRelative(wanted);
	p = (number far *)(base = handleAddress(knownFiles));
	for (i = p[0] - 1; p[i] != 0; i--)
		if (p[i] != FREE && base[p[i]] != A_LIST)
			if (STRING_COMPARE(wanted, &base[p[i] + FILE_NAME_AT]) == 0) return i;
	return -1;
}

/* the times of all files are read again when they are needed */
void dropTimesOfFiles(void)
{
	number far *p;
	char far *base;
	long far *time;
	number i;

	if (knownFiles == 0) return;
	p = (number far *)(base = handleAddress(knownFiles));
	for (i = p[0] - 1; p[i] != 0; i--)
		if (p[i] != FREE && base[p[i]] != A_LIST) {
			time = (long far *)&base[p[i] + FILE_TIME_AT];
			*time = UNKNOWN;
		}
}

/* 1 when a file of the list is newer than `made`, or has another time than when it was read */
int isListChangedSince(int place, long made)
{
	struct dependencies far *list;
	number far *p;
	long far *time;
	long now;
	char name[PATH_SIZE];
	register number n;

	if (knownFiles != 0) {
		p = (number far *)handleAddress(knownFiles);
		list = AT(p, p[place]);
		for (n = 0; list->files[n].file != -1; n++) {
			time = AT(p, p[list->files[n].file] + FILE_TIME_AT);
			if ((now = *time) == UNKNOWN) {
				STRING_COPY(name, AT(p, p[list->files[n].file] + FILE_NAME_AT));
				now = FILE_TIME(name);
				p = (number far *)handleAddress(knownFiles);
				list = AT(p, p[place]);
				time = AT(p, p[list->files[n].file] + FILE_TIME_AT);
				*time = now;
			}
			if (now > made || list->files[n].time != now) return 1;
		}
	}
	return 0;
}

/* puts a file at the end of a list; a full list grows by MORE_FILES. In 3.0 1: there is no room */
#ifdef BC30
int appendToFileList(unsigned place, unsigned file, long time)
{
	struct dependencies far *list;
	unsigned far *p;
	unsigned n;

	p = (unsigned far *)handleAddress(knownFiles);
	list = AT(p, p[place]);
	for (n = 0; list->files[n].file != -1; n++) ;
	list->files[n].file = file;
	list->files[n].time = time;
	if (list->room > n + 1) list->files[n + 1].file = -1;
	else {
		n = growInPool(knownFiles, place, list->room * sizeof(struct dependency) + sizeof(struct dependencies), LIST_SIZE(list->room));
		if (n) return 1;
		p = (unsigned far *)handleAddress(knownFiles);
		list = AT(p, p[place]);
		list->files[list->room].file = -1;
		list->room += MORE_FILES;
	}
	return 0;
}
#else
void appendToFileList(int place, int file, long time)
{
	struct dependencies far *list;
	int far *p;
	int n;

	p = (int far *)handleAddress(knownFiles);
	list = AT(p, p[place]);
	for (n = 0; list->files[n].file != -1; n++) ;
	list->files[n].file = file;
	list->files[n].time = time;
	if (list->room > n + 1) list->files[n + 1].file = -1;
	else {
		list->room += MORE_FILES;
		growInPool(knownFiles, place, LIST_SIZE(list->room), LIST_SIZE(list->room - MORE_FILES));
		p = (int far *)handleAddress(knownFiles);
		list = AT(p, p[place]);
		list->files[list->room - MORE_FILES].file = -1;
	}
}
#endif

/* the number of a file in a list, or -1 */
int whereInList(int place, char *name)
{
	struct dependencies far *list;
	number far *p;
	char wanted[PATH_SIZE];
	number n;

	STRING_COPY(wanted, name);
	makeRelative(wanted);
	p = (number far *)handleAddress(knownFiles);
	list = AT(p, p[place]);
	for (n = 0; list->files[n].file != -1; n++)
		if (STRING_COMPARE(wanted, AT(p, p[list->files[n].file] + FILE_NAME_AT)) == 0) return n;
	return -1;
}

/* how many files a list has */
int countListFiles(int place)
{
	struct dependencies far *list;
	number far *p;
	number n;
	int count = 0;

	if (knownFiles != 0) {
		p = (number far *)handleAddress(knownFiles);
		list = AT(p, p[place]);
		for (n = 0; list->files[n].file != -1; n++) count++;
	}
	return count;
}

/* adds a file to a list, and makes the list when *place is 0. now: the time of the file on the disk; time: when it was read */
#ifdef BC30
int noteDependency(unsigned *place, char *name, long now, long time)
{
	char empty = FILLER;
	struct dependencies far *list;
	unsigned far *p;
	unsigned file, offset;
	char record[FILE_NAME_AT + 79];

	if (*name == 0) return 0;
	STRING_COPY(record + FILE_NAME_AT, name);
	makeRelative(record + FILE_NAME_AT);
	name = record;
	*name++ = A_FILE;
	*(long *)name = now;
	name = record;
	if (*place == 0) {
		*place = putIntoData(&knownFiles, &empty, sizeof(struct dependencies));
		if (*place == 0) {
			dependenciesLost = 1;
			return dependenciesLost;
		}
		p = (unsigned far *)handleAddress(knownFiles);
		offset = p[*place];
		list = AT(p, offset);
		list->kind = A_LIST;
		list->room = MORE_FILES;
		list->files[0].file = -1;
	}
	if ((file = searchFile(name + FILE_NAME_AT)) == -1) {
		file = putIntoData(&knownFiles, name, STRING_LENGTH(name + FILE_NAME_AT) + FILE_NAME_AT + 1);
		if (file == 0) {
			dependenciesLost = 1;
			return dependenciesLost;
		}
	}
	else if (whereInList(*place, name + FILE_NAME_AT) != -1) return 0;
	if (appendToFileList(*place, file, time)) {
		dependenciesLost = 1;
		return dependenciesLost;
	}
	return 0;
}
#else
void noteDependency(register int *place, register char *name, long now, long time)
{
	char empty = FILLER;
	struct dependencies far *list;
	int far *p;
	int file, offset;
	char record[FILE_NAME_AT + 79];

	if (*name == 0) return;
	STRING_COPY(record + FILE_NAME_AT, name);
	makeRelative(record + FILE_NAME_AT);
	name = record;
	*name++ = A_FILE;
	*(long *)name = now;
	name = record;
	if (*place == 0) {
		*place = putIntoData(&knownFiles, &empty, sizeof(struct dependencies));
		p = (int far *)handleAddress(knownFiles);
		offset = p[*place];
		list = AT(p, offset);
		list->kind = A_LIST;
		list->room = MORE_FILES;
		list->files[0].file = -1;
	}
	if ((file = searchFile(name + FILE_NAME_AT)) == -1)
		file = putIntoData(&knownFiles, name, STRING_LENGTH(name + FILE_NAME_AT) + FILE_NAME_AT + 1);
	else if (whereInList(*place, name + FILE_NAME_AT) != -1) return;
	appendToFileList(*place, file, time);
}
#endif

/* file N of a list, from 0 on: its name goes to TO. 0 and an empty text when there is none */
int nthFileOfList(int place, register number n, register char *to)
{
	struct dependencies far *list;
	number far *p;

	*to = 0;
	if (place == 0 || knownFiles == 0) return 0;
	p = (number far *)handleAddress(knownFiles);
	list = AT(p, p[place]);
	if (list->room < n) return 0;
	if (list->files[n].file != -1) {
		p = AT(p, p[list->files[n].file] + FILE_NAME_AT);
		STRING_COPY(to, (char far *)p);
		return 1;
	}
	return 0;
}

/* ---- finding a file */

/* the files, the hidden ones too */
int fileListSize(void)
{
	int i;

	if (projectItems == 0) return 0;
	for (i = 0; ITEM(i).flags != ITEM_LAST; i++) ;
	return i;
}

/* the number of a file, or -1; output may be 0 */
#ifdef TC101
int seekItem(char far *name)
{
	char wanted[PATH_SIZE];
	int i;

	STRING_COPY(wanted, name);
	makeRelative(wanted);
	if (projectItems != 0)
		for (i = 0; ITEM(i).flags != ITEM_LAST; i++)
			if (STRING_COMPARE(wanted, ITEM(i).name) == 0) return i;
	return -1;
}
#else
#ifdef BC30
unsigned seekItem(char far *name, char far *output)
#else
int seekItem(char far *name, char far *output)
#endif
{
	char wanted[PATH_SIZE];
	struct projectFile file;
	int i;

	STRING_COPY(wanted, name);
	makeRelative(wanted);
	if (projectItems != 0)
		for (i = 0; ITEM(i).flags != ITEM_LAST; i++)
			if (STRING_COMPARE(wanted, ITEM(i).name) == 0) {
				if (output != 0) {
					readProjectFile(i, &file);
					STRING_COPY(output, file.output);
				}
				return i;
			}
	if (output != 0) *output = 0;
	return -1;
}
#endif

#ifndef TC101
/* the first file with this extension, or -1. name and output may be 0 */
int locateItemWithEnding(char *suffix, char far *name, char far *output)
{
	struct projectFile file;
	int i;

	if (projectItems != 0)
		for (i = 0; ITEM(i).flags != ITEM_LAST; i++) {
			splitName(ITEM(i).name);
			if (STRING_COMPARE(suffix, pathSuffix) == 0) {
				if (name != 0) joinName(name);
				if (output != 0) {
					readProjectFile(i, &file);
					STRING_COPY(output, file.output);
				}
				return i;
			}
		}
	if (name != 0) *name = 0;
	if (output != 0) *output = 0;
	return -1;
}

/* the file of the project that has the same extension as NAME, or -1 */
static int near findSameKind(char far *name)
{
	char suffix[6];

	splitName(name);
	STRING_COPY(suffix, pathSuffix);
	return locateItemWithEnding(suffix, 0L, 0L);
}

#ifdef BC30
#define FIND_RESOURCES	findResourceItem
#else
#define FIND_RESOURCES	findResources
#endif
/* a project has one file with resources, .RES or .RC */
#ifdef BC30
int findResourceItem(void)
#else
static int near findResources(void)
#endif
{
	int i;

	if (projectItems != 0)
		for (i = 0; ITEM(i).flags != ITEM_LAST; i++) {
			splitName(ITEM(i).name);
			if (STRING_COMPARE(pathSuffix, compiledResourceExtension) == 0 || STRING_COMPARE(pathSuffix, resourceExtension) == 0) return i;
		}
	return -1;
}
#endif

/* the next file that is not hidden, or -1 */
#ifdef BC30
int findNextItem(int *item)
{
	struct projectItem far *p;

	if (projectItems != 0) {
		p = (struct projectItem far *)handleAddress(projectItems);
		for (++*item; p[*item].flags != ITEM_LAST; ++*item)
			if (!(p[*item].flags & ITEM_HIDDEN)) return *item;
	}
	return -1;
}
#else
int findNextItem(register int *item)
{
	if (projectItems != 0)
		for (++*item; ITEM(*item).flags != ITEM_LAST; ++*item)
			if (!(ITEM(*item).flags & ITEM_HIDDEN)) return *item;
	return -1;
}
#endif

/* the files that are not hidden */
#ifdef BC30
int countOfFiles(void)
{
	struct projectItem far *p;
	int i, count;

	count = i = 0;
	if (projectItems != 0) {
		p = (struct projectItem far *)handleAddress(projectItems);
		for (; p[i].flags != ITEM_LAST; i++)
			if (!(p[i].flags & ITEM_HIDDEN)) count++;
	}
	return count;
}
#else
int countOfFiles(void)
{
	int i, count;

	count = i = 0;
	if (projectItems != 0)
		for (; ITEM(i).flags != ITEM_LAST; i++)
			if (!(ITEM(i).flags & ITEM_HIDDEN)) count++;
	return count;
}
#endif

/* after the records are read from the project file, which does not have the pool of the windows: their places there mean nothing */
void dropAllWindows(void)
{
	struct projectItem far *p;

	if (projectItems != 0)
		for (p = (struct projectItem far *)handleAddress(projectItems); p->flags != ITEM_LAST; p++) p->places[ITEM_WINDOW] = 0;
}

/* makes a short record from the long one, in its place: a byte with the length of the name and its 0, the name, and the state of the window. Returns its size.
   Nothing in the IDE calls it; packWindows() makes its record itself, without the byte of the length */
int condenseWindowState(struct projectFile far *file)
{
	char far *to;
	struct windowState window;

	RTL_MEMMOVE(&window, &file->window, sizeof(struct windowState));
	to = (char far *)file;
	*to++ = STRING_LENGTH(file->name) + 1;
	STRING_COPY(to, file->name);
	to += STRING_LENGTH(to) + 1;
	RTL_MEMMOVE(to, &window, sizeof(struct windowState));
	return (int)to + sizeof(struct windowState) - (int)file;
}

/* ---- changing the project */

#ifdef TC101
/* adds a file before `item`, or changes what the file has that is there. Returns the number of the file.
   bug (read, not run): for the first file of a project, when the list is made here, `found` is never set and the result is what its register had */
#else
/* adds a file before `item`, or changes what the file has that is there. A project has only one .DEF file, and one with resources; the user is told so.
   Returns the number of the file.
   bug (read, not run): for the first file of a project, when the list is made here, `found` is never set and the result is what its register had */
#endif
int updateItem(struct projectFile far *file, int item, int what)
{
#ifdef TC101
	int size = 0;
#else
	int size = 0, sameKind = 0, otherResource = 0;
#endif
	char name[PATH_SIZE];
	register int found;

	STRING_COPY(name, file->name);
	makeRelative(name);
	STRING_COPY(file->name, name);
	mustSaveProject = 1;
	if (projectItems == 0) {
		char owner = GET_DEFAULT_OWNER_TAG();
		SET_DEFAULT_OWNER_TAG(ideOwner);
#ifdef BC30
		projectItems = allocHandle(2 * sizeof(struct projectItem));
#else
		projectItems = allocHandle(sizeof(struct projectItem) + sizeof(int));
#endif
		unlockHandle(projectItems);
		SET_DEFAULT_OWNER_TAG(owner);
		setNewEntry(file, 0);
		ITEM(1).flags = ITEM_LAST;
	}
	else {
#ifdef TC101
		if ((found = ITEM_NUMBER(file->name)) == -1) {
#else
		found = ITEM_NUMBER(name);
		if (found == -1 && what & SET_DEPENDENCIES) {
			splitName(name);
			if (STRING_COMPARE(pathSuffix, definitionExtension) == 0) {
				found = findSameKind(name);
				sameKind = 1;
			}
			else if (STRING_COMPARE(pathSuffix, resourceExtension) == 0 || STRING_COMPARE(pathSuffix, compiledResourceExtension) == 0) {
				found = findSameKind(name);
				sameKind = 1;
				if (found == -1) {
					found = FIND_RESOURCES();
					otherResource = 1;
				}
			}
		}
		if (found == -1) {
#endif
			size = blockSize(projectItems);
			resizeHandle(projectItems, size + sizeof(struct projectItem));
			RTL_MEMMOVE(&ITEM(item + 1), &ITEM(item), size - (unsigned)&ITEM(item));
			setNewEntry(file, item);
			found = item;
		}
#ifndef TC101
		else if (otherResource) showFatal(notBothRcAndRes, 0L);
		else if (sameKind) showFatal(onlyOneDefinitionFile, 0L);
#endif
		else {
			if (what & SET_WINDOW) replaceWindowOfItem(found, &file->window);
			if (what & SET_TEXTS) {
				renewItemText(&itemTexts, found, ITEM_OPTIONS, file->options, STRING_LENGTH(file->options) + 1);
				renewItemText(&itemTexts, found, ITEM_TRANSLATOR, file->translator, STRING_LENGTH(file->translator) + 1);
				renewItemText(&itemTexts, found, ITEM_OUTPUT, file->output, STRING_LENGTH(file->output) + 1);
			}
			if (what & SET_FLAGS) {
				int flags = file->flags;
				ITEM(found).flags = flags;
			}
			if (what & SET_DEPENDENCIES) {
				int dependencies = file->dependencies;
				ITEM(found).dependencies = dependencies;
			}
		}
	}
	return found;
}

/* takes a file out of the project, with what it has in the pools; for one that the window shows the date of the list is set */
void takeOutAFile(register int item)
{
	int size = 0;
	long now;

	if (ITEM(item).flags == ITEM_LAST) return;
	mustSaveProject = 1;
	releaseData(itemTexts, ITEM(item).places[ITEM_OPTIONS]);
	releaseData(itemTexts, ITEM(item).places[ITEM_TRANSLATOR]);
	releaseData(itemTexts, ITEM(item).places[ITEM_OUTPUT]);
	releaseData(itemWindows, ITEM(item).places[ITEM_WINDOW]);
#ifndef TC101
	deleteListOfItem(item);
#endif
	if (!(ITEM(item).flags & ITEM_HIDDEN)) {
		now = timeNow();
		((projectDate far *)farAddress(&projectChanged))->when = now;
	}
	size = blockSize(projectItems);
	RTL_MEMMOVE(&ITEM(item), &ITEM(item + 1), size - (unsigned)&ITEM(item + 1));
	resizeHandle(projectItems, size - sizeof(struct projectItem));
}

#ifdef TC101
/* gives a file the state of its window from a record as condenseWindowState() makes it. A file that the project does not have comes into it, hidden */
void restoreWindowState(char far *record)
{
	struct projectFile file;
	int item;

	record++;
	if ((item = seekItem(record)) != -1) {
		record += STRING_LENGTH(record) + 1;
		replaceWindowOfItem(item, (struct windowState far *)record);
	}
	else {
		RTL_MEMMOVE(file.name, record, STRING_LENGTH(record) + 1);
		file.options[0] = 0;
		file.output[0] = 0;
		file.translator[0] = 0;
		file.dependencies = 0;
		file.codeSize = UNKNOWN;
		file.dataSize = UNKNOWN;
		file.lines = 0;
		record += STRING_LENGTH(record) + 1;
		RTL_MEMMOVE(&file.window, record, sizeof(struct windowState));
		file.flags = ITEM_HIDDEN;
		updateItem(&file, fileListSize(), SET_WINDOW);
	}
}
#endif

/* a file with all its texts; 0 when the project has no such one */
int loadItemByNumber(struct projectFile far *to, REGISTER_20 int item)
{
	if (projectItems == 0) return 0;
	if (ITEM(item).flags == ITEM_LAST) return 0;
	readProjectFile(item, to);
	return 1;
}

/* reads the file on line n of the project window and returns its number, or -1 */
#ifdef BC30
int nthShownItem(struct projectFile far *to, unsigned n)
{
	struct projectItem far *p;
	unsigned i, seen;

	if (projectItems == 0 || countOfFiles() < n) return -1;
	seen = i = 0;
	p = (struct projectItem far *)handleAddress(projectItems);
	for (; p[i].flags != ITEM_LAST; i++)
		if (!(p[i].flags & ITEM_HIDDEN)) {
			if (seen == n) {
				readProjectFile(i, to);
				return i;
			}
			seen++;
		}
	return -1;
}
#else
int nthShownItem(struct projectFile far *to, int n)
{
	int i, seen;

	if (projectItems == 0 || countOfFiles() < n) return -1;
	for (seen = i = 0; ITEM(i).flags != ITEM_LAST; i++)
		if (!(ITEM(i).flags & ITEM_HIDDEN)) {
			if (seen == n) {
				readProjectFile(i, to);
				return i;
			}
			seen++;
		}
	return -1;
}
#endif

/* ---- windows */

/* a window at the start of its text */
void newWindowState(struct windowState far *state)
{
	state = (struct windowState far *)farAddress(state);
	state->cursor.line = state->cursor.column = state->corner.line = state->corner.column =
		state->marks[0].column = state->marks[0].line = state->marks[1].column = state->marks[1].line =
		state->marks[2].column = state->marks[2].line = state->marks[3].column = state->marks[3].line =
		state->blockStart.line = state->blockStart.column = state->blockEnd.line = state->blockEnd.column = 1;
	state->blockHidden = 0;
}

/* the segment of state is a handle */
void copyStateOfWindow(windowHandle window, struct windowState far *state)
{
	struct windowState far *to;

	to = ADDRESS(FP_SEG(fixHandle(FP_SEG(state))), FP_OFF(state));
	window = farAddress(window);
	to->cursor.line = WINDOW->cursor.line;
	to->cursor.column = WINDOW->cursor.column;
	to->corner.line = WINDOW->corner.line;
	to->corner.column = WINDOW->corner.column;
	to->marks[0].column = WINDOW->marks[0].column;
	to->marks[0].line = WINDOW->marks[0].line;
	to->marks[1].column = WINDOW->marks[1].column;
	to->marks[1].line = WINDOW->marks[1].line;
	to->marks[2].column = WINDOW->marks[2].column;
	to->marks[2].line = WINDOW->marks[2].line;
	to->marks[3].column = WINDOW->marks[3].column;
	to->marks[3].line = WINDOW->marks[3].line;
	to->blockStart.line = WINDOW->blockStart.line;
	to->blockStart.column = WINDOW->blockStart.column;
	to->blockEnd.line = WINDOW->blockEnd.line;
	to->blockEnd.column = WINDOW->blockEnd.column;
	to->blockHidden = WINDOW->flags & BLOCK_HIDDEN;
	unfixHandle(FP_SEG(state));
}

/* keeps the state of an editor window with its file */
void saveWindow(windowHandle window)
{
	int place, offset, new;
	struct windowState state;
	int item;

	if ((item = ITEM_NUMBER(whichFile(window))) == -1) return;
	place = ITEM(item).places[ITEM_WINDOW];
	if (place == 0) {
		new = putIntoData(&itemWindows, &state, sizeof(struct windowState));
		ITEM(item).places[ITEM_WINDOW] = new;
	}
	offset = offsetInPool(itemWindows, ITEM(item).places[ITEM_WINDOW]);
	copyStateOfWindow(window, ADDRESS(itemWindows, (unsigned)offset));
}

/* puts a window at the place that it had; from 0: at the start of the text */
void applyToWindow(windowHandle window, struct windowState far *from)
{
	struct windowState state;

	if (from != 0) RTL_MEMMOVE(&state, farAddress(from), sizeof(struct windowState));
	else newWindowState(&state);
	takeState(&state);
#ifdef BC30
	if (editorState != 0) {
		RTL_MEMMOVE(from, farAddress(editorState), sizeof(struct windowState));
		editorState = 0;
	}
	window = farAddress(window);
	WINDOW->cursor.column = state.cursor.column;
	WINDOW->cursor.line = state.cursor.line;
#elif defined(TC101)
	window = farAddress(window);
	WINDOW->cursor.line = state.cursor.line;
	WINDOW->cursor.column = state.cursor.column;
#else
	CallEditor(window, ED_GOTO_POSITION, state.cursor.line, state.cursor.column);
	window = farAddress(window);
#endif
	WINDOW->corner.line = state.corner.line;
	WINDOW->corner.column = state.corner.column;
	WINDOW->marks[0].column = state.marks[0].column;
	WINDOW->marks[0].line = state.marks[0].line;
	WINDOW->marks[1].column = state.marks[1].column;
	WINDOW->marks[1].line = state.marks[1].line;
	WINDOW->marks[2].column = state.marks[2].column;
	WINDOW->marks[2].line = state.marks[2].line;
	WINDOW->marks[3].column = state.marks[3].column;
	WINDOW->marks[3].line = state.marks[3].line;
	WINDOW->blockStart.line = state.blockStart.line;
	WINDOW->blockStart.column = state.blockStart.column;
	WINDOW->blockEnd.line = state.blockEnd.line;
	WINDOW->blockEnd.column = state.blockEnd.column;
	WINDOW->flags &= ~BLOCK_HIDDEN;
	WINDOW->flags |= state.blockHidden;
}

/* puts an editor window where the project has kept it for its file, or at the start of the text */
void showKeptState(windowHandle window)
{
	int item;

	if ((item = ITEM_NUMBER(whichFile(window))) != -1 && ITEM(item).places[ITEM_WINDOW] != 0) {
		int offset = offsetInPool(itemWindows, ITEM(item).places[ITEM_WINDOW]);
		applyToWindow(window, ADDRESS(itemWindows, (unsigned)offset));
	}
	else applyToWindow(window, 0L);
}

/* the file of this name, when the project has it, gets this state of its window. Nothing in the IDE calls it */
void setNamedWindow(char *name, struct windowState *state)
{
	int item;

	if ((item = ITEM_NUMBER(name)) != -1) replaceWindowOfItem(item, state);
}

/* ---- making the project */

/* begins the walk through the files that are made; without files it is the one in the editor on top */
void beginItemList(void)
{
	currentItem = NOT_BEGUN;
	dropTimesOfFiles();
	if (findNextItem(&currentItem) == -1) {
		if (*whichFile(findTopmost()) != 0) currentItem = EDITED_FILE;
		else currentItem = NO_CURRENT_ITEM;
	}
	else currentItem = NOT_BEGUN;
}

/* puts the name of the next file to make into NAME; 0 when there are no more */
#ifdef BC30
unsigned nextItemToMake(char *name)
#else
int nextItemToMake(register char *name)
#endif
{
#ifdef BC30
	newDependencies = dependenciesLost = 0;
#else
	newDependencies = 0;
#endif
	if (currentItem == NO_CURRENT_ITEM) return 0;
	if (currentItem == EDITED_FILE) {
		STRING_COPY(name, whichFile(findTopmost()));
		currentItem = NO_CURRENT_ITEM;
		return 1;
	}
	if (findNextItem(&currentItem) != -1) {
		ITEM(currentItem).unknown = 0;
		STRING_COPY(name, ITEM(currentItem).name);
		return 1;
	}
	*name = 0;
	currentItem = NO_CURRENT_ITEM;
	return 0;
}

#ifndef TC101
#ifdef BC30
#define LAST_NUMBER	0xFFF0		/* above it are NOT_BEGUN and so on */
#endif
/* is a file of the project being made? */
int isListed(void)
{
#ifdef BC30
	return currentItem < LAST_NUMBER ? 1 : 0;
#else
	return currentItem >= 0 ? 1 : 0;
#endif
}

/* the walk is over: no file is being made */
void stopMaking(void)
{
	currentItem = NO_CURRENT_ITEM;
}
#endif

/* the name of the file that is being made, or an empty text */
void getCurrentFileName(register char *name)
{
	if (currentItem == NO_CURRENT_ITEM) *name = 0;
	else if (currentItem == EDITED_FILE) STRING_COPY(name, whichFile(findTopmost()));
	else {
		ITEM(currentItem).unknown = 0;
		STRING_COPY(name, ITEM(currentItem).name);
	}
}

/* frees the list of what a file depends on, but leaves its place in the record */
void deleteListOfItem(REGISTER_20 int item)
{
	mustSaveProject = 1;
	if (ITEM(item).dependencies != 0) releaseData(knownFiles, ITEM(item).dependencies);
}

/* the file that is being made loses the list of what it depends on, and with sizesToo its sizes and lines */
void dropResults(int sizesToo)
{
	if (IS_LISTED() && ITEM(currentItem).dependencies != 0) {
		releaseData(knownFiles, ITEM(currentItem).dependencies);
		ITEM(currentItem).dependencies = 0;
	}
	if (IS_LISTED() && sizesToo) {
		ITEM(currentItem).codeSize = UNKNOWN;
		ITEM(currentItem).dataSize = UNKNOWN;
		ITEM(currentItem).lines = 0;
	}
}

/* ---- dependencies from an object file */

/* the first part of a record of an object file, as much as there is room for, and its type; 0 when it cannot be read */
#ifdef BC30
static int near readRecord(int file, char *record)
#else
static int readRecord(int file, char *record)
#endif
{
	number length;

	if (readFile(file, record, RECORD_HEAD) != RECORD_HEAD) return 0;
	length = *(int *)(record + 1);
	if (length > RECORD_ROOM - RECORD_HEAD) {
		if (readFile(file, record + RECORD_HEAD, RECORD_ROOM - RECORD_HEAD) != RECORD_ROOM - RECORD_HEAD) return 0;
		if (seekFile(file, (long)(length - (RECORD_ROOM - RECORD_HEAD)), SEEK_CUR) < 0) return 0;
		return (unsigned char)*record;
	}
	if (readFile(file, record + RECORD_HEAD, length) != length) return 0;
	return (unsigned char)*record;
}

/* adds the files that are noted in an object file to a list. An empty comment ends it; when that is the first one, it is
   left out with what follows up to the next (why is not known) */
#ifdef BC30
void readObjectFile(char *object, unsigned *list)
#else
void readObjectFile(char *object, int *list)
#endif
{
	int first = 1;
	long now;
	struct comment record;
	char name[PATH_SIZE];
	register int file;
	int type;

	splitName(object);
#ifdef BC30
	if (STRING_COMPARE(libraryExtension, pathSuffix) == 0) {	/* it depends on itself */
		now = FILE_TIME(object);
		noteDependency(list, object, now, now);
		return;
	}
#endif
	if (STRING_COMPARE(objectExtension, pathSuffix) != 0) return;
	file = OPEN_FILE(object, 0);
	if (file < 0) return;
	type = readRecord(file, (char *)&record);
#ifdef BC30
	if (type != THEADR) {
		CLOSE_FILE(file);
		return;
	}
	dependenciesLost = 0;
	while ((type = readRecord(file, (char *)&record)) == COMENT && !dependenciesLost) {
#else
	if (type != THEADR) goto close;
	while ((type = readRecord(file, (char *)&record)) == COMENT) {
#endif
		if (record.kind != DEPENDENCY) continue;
		if (record.length == EMPTY_COMMENT) {
			if (!first) break;
			while ((type = readRecord(file, (char *)&record)) != 0 && (type != COMENT || record.kind != DEPENDENCY)) ;
			if (type == 0 || record.length == EMPTY_COMMENT) break;
		}
		first = 0;
		RTL_MEMMOVE(name, record.name, record.nameLength);
		name[record.nameLength] = 0;
		now = FILE_TIME(name);
		noteDependency(list, name, now, record.time);
	}
#ifndef BC30
close:
#endif
	CLOSE_FILE(file);
#ifdef BC30
	if (dependenciesLost && *list != 0) {
		releaseData(knownFiles, *list);
		*list = 0;
	}
#endif
}

/* must an object file be made again? made: the time it has on the disk.
   bug, not in 3.0 (read, not run): the test for currentItem > 0 leaves out the first file, 0, so its list is read from the object file each time and not kept */
#ifdef BC30
#define HAS_LIST()	isListed()
#else
#define HAS_LIST()	(currentItem > 0)
#endif
int isItOutdated(char *object, long made)
{
	number list;
	char name[PATH_SIZE];

	if (HAS_LIST() && (list = ITEM(currentItem).dependencies) != 0 && ITEM(currentItem).made >= made)
		return isListChangedSince(list, made);
	STRING_COPY(name, object);
	makeRelative(name);
	list = 0;
	readObjectFile(name, &list);
	if (list == 0) return 0;
	if (HAS_LIST()) {
		int old;

		mustSaveProject = 1;
		if ((old = ITEM(currentItem).dependencies) != 0) releaseData(knownFiles, old);
		ITEM(currentItem).dependencies = list;
		ITEM(currentItem).made = made;
		return isItOutdated(name, made);
	}
	else {
		int changed = isListChangedSince(list, made);
		releaseData(knownFiles, list);
		return changed;
	}
}

/* the compiler calls this for each file that it reads */
#ifdef BC30
void ADD_PROJECT_DEPENDENCY(char far *path, long time)
{
	char name[PATH_SIZE];

	if (!dependenciesLost && isListed()) {
		STRING_COPY(name, path);
		if (noteDependency(&newDependencies, name, time, time)) {
			if (newDependencies) {
				releaseData(knownFiles, newDependencies);
				newDependencies = 0;
			}
			dropResults(0);
			mustSaveProject = 1;
		}
	}
}
#else
void ADD_PROJECT_DEPENDENCY(char far *path, long time)
{
	char name[PATH_SIZE];

	if (currentItem >= 0) {
		STRING_COPY(name, path);
		noteDependency(&newDependencies, name, time, time);
	}
}
#endif

/* after a file is made: keeps the time and what it depends on. A program from Tools leaves only its object or resource file, so that is read */
void closeCompilation(int ok)
{
	number list;
	long now;
	char output[PATH_SIZE], translator[40];

	if (!ok) {
		if (newDependencies) {
			mustSaveProject = 1;
			releaseData(knownFiles, newDependencies);
			newDependencies = 0;
		}
	}
	else {
		if (IS_LISTED()) {
			now = timeNow();
			ITEM(currentItem).made = now;
			getTheTextOfItem(itemTexts, currentItem, ITEM_TRANSLATOR, translator, 0);
			if (*translator != 0) {
				char name[PATH_SIZE];
				mustSaveProject = 1;
				dropResults(1);
				list = ITEM(currentItem).dependencies;
				STRING_COPY(name, ITEM(currentItem).name);
				splitName(name);
#ifdef TC101
				objectNameOf(output, pathName);
#else
				if (STRING_COMPARE(pathSuffix, resourceExtension) != 0) objectNameOf(output, pathName);
				else resourceNameOf(output, pathName);
#endif
				readObjectFile(output, &list);
				ITEM(currentItem).dependencies = list;
			}
			else if (newDependencies) {
				mustSaveProject = 1;
				dropResults(0);
				ITEM(currentItem).dependencies = newDependencies;
			}
		}
#ifdef BC30
		newDependencies = dependenciesLost = 0;
#else
		newDependencies = 0;
#endif
	}
}

/* when one file is compiled alone: it is the one that is being made, if the project has it */
#ifdef BC30
void setCurrentItem(char *name)
{
	newDependencies = dependenciesLost = 0;
	if ((currentItem = ITEM_NUMBER(name)) >= LAST_NUMBER) currentItem = NO_CURRENT_ITEM;
}
#else
void setCurrentItem(char *name)
{
	newDependencies = 0;
	if ((currentItem = ITEM_NUMBER(name)) < 0) currentItem = NO_CURRENT_ITEM;
}
#endif

/* before the project is saved: hidden files go, and the pools lose what is free */
void packWholeProject(void)
{
	struct projectItem far *p;
	int i;

	if (projectItems != 0) {
		i = 0;
		while ((p = &ITEM(i))->flags != ITEM_LAST) {
			if (p->flags & ITEM_HIDDEN) {
				if (p->dependencies != 0) deleteListOfItem(i);
				takeOutAFile(i);
			}
			else i++;
		}
		forgetUnusedRecords();
		reducePoolRoom(knownFiles);
		reducePoolRoom(itemTexts);
		reducePoolRoom(itemWindows);
	}
	else closeAllPools();
}

/* ---- the file that is being made */

/* its flags; 0 when it is not of the project */
int currentFlagsOfItem(void)
{
	if (IS_LISTED()) return ITEM(currentItem).flags;
	else return 0;
}

/* its options, its output and its translator; empty when it is not of the project */
void getLocalOptions(register char *to)
{
	if (IS_LISTED()) getTheTextOfItem(itemTexts, currentItem, ITEM_OPTIONS, to, 0);
	else *to = 0;
}

void fetchCurrentOutput(register char *to)
{
	if (IS_LISTED()) getTheTextOfItem(itemTexts, currentItem, ITEM_OUTPUT, to, 0);
	else *to = 0;
}

void translatorOfItem(register char *to)
{
	if (IS_LISTED()) getTheTextOfItem(itemTexts, currentItem, ITEM_TRANSLATOR, to, 0);
	else *to = 0;
}

/* when the list of the files was last changed, as DOS packs a time */
long getListChange(void)
{
	return ((projectDate far *)farAddress(&projectChanged))->when;
}

/* frees the list of the files and the three pools: there is no project */
void closeAllPools(void)
{
	if (projectItems != 0) freeHandle(projectItems);
	if (itemTexts != 0) freeHandle(itemTexts);
	if (itemWindows != 0) freeHandle(itemWindows);
	if (knownFiles != 0) freeHandle(knownFiles);
	knownFiles = projectItems = itemTexts = itemWindows = 0;
	mustSaveProject = 0;
}

#ifndef TC101
/* so that all is made again */
void removeAllLists(void)
{
	int i;

	if (projectItems != 0)
		for (i = 0; ITEM(i).flags != ITEM_LAST; i++) ITEM(i).dependencies = 0;
	if (knownFiles != 0) {
		freeHandle(knownFiles);
		knownFiles = 0;
	}
	mustSaveProject = 1;
}
#endif

/* SET_PROJECT_SEGMENT of the compiler's sources, which calls it for each segment of the object file (match: capitals in this name would give it another
   entry in the stub); the numbers are its own: 0 code, 1 data, 2 uninitialised data */
void set_project_segment(unsigned far *segment, unsigned class, int number, long size, unsigned lines)
{
	struct projectItem far *p;

#ifdef BC30
	if (currentItem < LAST_NUMBER) {
#else
	if (currentItem >= 0) {
#endif
		mustSaveProject = 1;
		p = &ITEM(currentItem);
		if (number == 0) {
			if (p->codeSize == UNKNOWN) p->codeSize = size;
			else p->codeSize += size;
#ifdef BC30
			p->lines += lines;
#else
			p->lines = p->lines + lines;
#endif
		}
		else if (number == 1 || number == 2)
			if (p->dataSize == UNKNOWN) p->dataSize = size;
			else p->dataSize += size;
	}
}

/* ---- the desktop file */

/* collects the names and windows of the files for the desktop file */
void packWindows(void)
{
	char name[PATH_SIZE + sizeof(struct windowState)];
	int i, length;

	if (projectItems != 0) {
		for (i = 0; ITEM(i).flags != ITEM_LAST; i++)
			if (!(ITEM(i).flags & ITEM_HIDDEN) && ITEM(i).places[ITEM_WINDOW] != 0) {
				STRING_COPY(name, ITEM(i).name);
				length = STRING_LENGTH(name) + 1;
				getTheTextOfItem(itemWindows, i, ITEM_WINDOW, name + length, sizeof(struct windowState));
				putIntoData(&desktopWindows, name, length + sizeof(struct windowState));
			}
		reducePoolRoom(desktopWindows);
	}
}

/* gives them back to the files of these names */
void restoreWindows(void)
{
	int number = 0, item;
	char name[PATH_SIZE];
	int i;

	while ((i = nextUsedInPool(desktopWindows, &number)) != -1) {
		STRING_COPY(name, IN_POOL(desktopWindows, i = offsetInPool(desktopWindows, i)));
		if ((item = ITEM_NUMBER(name)) != -1) {
			RTL_MEMMOVE(name, IN_POOL(desktopWindows, i + STRING_LENGTH(name) + 1), sizeof(struct windowState));
			replaceWindowOfItem(item, (struct windowState far *)name);
		}
	}
}
