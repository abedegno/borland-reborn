/* opts: -B -Tm2 -O -Z */
/* QSORT.C: qsort(), a quicksort with the median of three */
#include <stdlib.h>
#include <_clib4.h>

typedef int (*Compare)(const void *, const void *);

static Compare order;		/* the caller's compare function */
static unsigned elemSize;

#ifdef __HUGE__
#define HUGE_	huge		/* elements past one segment */
#else
#define HUGE_
#endif

/* exchanges two elements */
static void pascal near Exchange(void *left, void *right)
{
#if LDATA
	asm	push	ds
#else
	asm	push	ds
	asm	pop	es
#endif
	asm	cld
	asm	mov	cx, elemSize
	asm	LES_	di, right
	asm	LDS_	si, left
	asm	shr	cx, 1
	asm	jnc	words
	asm	mov	al, ES_ [di]		/* an odd size: one byte first */
	asm	movsb
	asm	mov	[si - 1], al
	asm	jz	done			/* the flags are still the shift's */
words:
	asm	mov	ax, ES_ [di]
	asm	movsw
	asm	mov	[si - 2], ax
	asm	loop	words
done:	;
	POP_DS
}

/* sorts the count elements from pivot on */
static void pascal near Sort(char *pivot, unsigned count)
{
	char HUGE_ *left;
	char HUGE_ *right;
	unsigned below;

again:
	if (count < 2) {
		if (count == 2) {	/* bug: never so here, for the test above should be count <= 2; what follows sorts two as well */
			if (order(pivot, right = pivot + elemSize) > 0)
				Exchange(pivot, right);
		}
		return;
	}
	right = pivot + (count - 1) * elemSize;
	left = pivot + (count >> 1) * elemSize;
	if (order(left, right) > 0)
		Exchange(left, right);
	if (order(left, pivot) > 0)
		Exchange(left, pivot);
	else if (order(pivot, right) > 0)
		Exchange(pivot, right);
	if (count == 3) {
		Exchange(pivot, left);
		return;
	}
	left = pivot + elemSize;
	do {
		while (order(left, pivot) < 0) {
			if (left >= right)
				goto met;
			left += elemSize;
		}
		while (left < right) {
			if (order(pivot, right) <= 0)
				right -= elemSize;
			else {
				Exchange(left, right);
				left += elemSize;
				right -= elemSize;
				break;
			}
		}
	} while (left < right);
met:
	if (order(left, pivot) < 0)
		Exchange(left, pivot);
	below = (left - pivot) / elemSize;
	if ((count -= below) != 0)
		Sort(left, count);
	count = below;
	goto again;
}

/* sorts nelem elements of width bytes from base on by fcmp */
void qsort(void *base, size_t nelem, size_t width, int (*fcmp)(const void *, const void *))
{
	if ((elemSize = width) != 0) {
		order = fcmp;
		Sort(base, nelem);
	}
}
