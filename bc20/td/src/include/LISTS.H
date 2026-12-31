/* LISTS.H: growing arrays (ARRAY.C), lists of pointers (LIST.C) and of pairs (PAIRS.C, PAIRSORT.C), sorting and searching (SEARCH.C) */
#ifndef LISTS_H
#define LISTS_H

#include "TDWNAMES.H"

/* ---- growing arrays (ARRAY.C) and lists of pointers, which are numbered from 1 (LIST.C) */
typedef struct {
	unsigned count;
	unsigned room;			/* elements there is memory for */
	char *items;
} array;
typedef struct {
	unsigned count;
	unsigned room;
	void **items;
} list;
typedef int (far *visitor)(void *item, void *context, int number);

void * far pascal newArray(int room, int headerSize, int itemSize);	/* 0 without memory */
int far pascal growArray(array *a, int more, int itemSize);	/* makes room for MORE elements; 0 without memory */
void far pascal disposeList(list *l);
void far pascal disposeItems(list *l);
#ifdef BC30
void far emptyList(list *l);				/* disposeItems() without that: only the list forgets them */
#endif
void far pascal disposeListAndItems(list *l);
list * far pascal newList(int room);
void * far pascal listItem(list *l, int n);
int far pascal addItem(list *l, void *item);
int far pascal removeItem(list *l, void *item);
int far pascal findItem(list *l, void *item);
int far pascal forEach(list *l, visitor visit, void *context);
int far pascal listCount(list *l);
int far pascal insertList(list *l, list *from, unsigned at);
void far pascal removeRange(list *l, int first, int n, int disposeThem);
int far pascal insertItem(list *l, void *item, unsigned at);
int far pascal addString(list *l, char *s);		/* LIST.C */
void far pascal pushAndDispose(list *l, void *item, int limit);		/* LIST.C */
void far pascal pushAndForget(list *l, void *item, int limit);		/* LIST.C */
void far pascal joinLists(list *l, list *more, int drop, int limit);	/* LIST.C: puts MORE at the end or in front of L */
void far sortList(list *l, int (far *compare)(void *a, void *b));

/* ---- lists of pairs (PAIRS.C) */
typedef struct {
	void *first, *second;
} pair;
typedef struct {
	unsigned count;
	unsigned room;
	pair *items;
} pairs;
typedef int (far *pairVisitor)(pair *item, void *context);

pairs * far pascal newPairList(int room);
int far pascal addPair(pairs *l, void *first, void *second);	/* its number, or 0 */
int far pascal visitPairs(pairs *l, pairVisitor visit, void *context);	/* until VISIT gives back 0; 1 when it never did */
void far pascal emptyPairList(pairs *l);	/* disposes of what the pairs point to, but not of the list */
void far pascal freeListOfPairs(pairs *l);	/* disposes of the list, but not of what the pairs point to */

/* ---- more of the lists of pairs, which are numbered from 1 here (PAIRSORT.C) */
void far pascal cutPairs(pairs *l, int first, int n);	/* takes N out, from number FIRST on */
void * far pascal secondOf(pairs *l, int n);
void * far pascal firstOfPair(pairs *l, int n);
void far sortPairList(pairs *l, int (far *compare)(void *a, void *b));

/* ---- sorting */
void far pascal quickSort(void *array, int count, int size, int (far *compare)(void *a, void *b));

/* ---- searches (SEARCH.C) */
typedef int (far pascal *comparison)(void *key, void far *element);
#ifdef TD286				/* match: the order of the variables, as in SYMTAB.H */
#define lastProbe	lastElementSeen
#define unusedLong	unusedLongNumber
#endif
extern void far *lastProbe;		/* the last element that findSorted() looked at */
void far * far pascal findSorted(void *key, char far *array, int count, int size, comparison compare);
void far * far pascal findFirst(void *key, char far *element, int count, int size, comparison compare);

#endif
