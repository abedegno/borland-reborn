/* opts: -B -Tm2 -O1 */
/* QSORT.C: qsort(), a quicksort with the median of three */
#include <stdlib.h>
#include <_asm.h>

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

/* sorts the count elements from pivot on. Those equal to the pivot are gathered at the front, up to pivotEnd, and
 * put between the two parts before these are sorted, the smaller one first and the other by going round again. */
static void pascal near Sort(char HUGE_ *pivot, unsigned count)
{
	char HUGE_ *left;
	char HUGE_ *right;
	char HUGE_ *pivotEnd;
	char HUGE_ *swapPivot;
	char HUGE_ *swapLeft;
	unsigned below;
	int cmp;

again:
	if (count <= 2) {
		if (count == 2) {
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
	left = pivotEnd = pivot + elemSize;
	do {
		while ((cmp = order(left, pivot)) <= 0) {
			if (cmp == 0) {
				Exchange(left, pivotEnd);
				pivotEnd += elemSize;
			}
			if (left >= right)
				goto met;
			left += elemSize;
		}
		while (left < right) {
			if ((cmp = order(pivot, right)) < 0)
				right -= elemSize;
			else {
				Exchange(left, right);
				if (cmp != 0) {
					left += elemSize;
					right -= elemSize;
				}
				break;
			}
		}
	} while (left < right);
met:
	if (order(left, pivot) <= 0)
		left = left + elemSize;
	swapLeft = left - elemSize;
	swapPivot = pivot;
	while (swapPivot < pivotEnd && swapLeft >= pivotEnd) {
		Exchange(swapPivot, swapLeft);
		swapPivot += elemSize;
		swapLeft -= elemSize;
	}
	below = (left - pivotEnd) / elemSize;
	count = (pivot + count * elemSize - left) / elemSize;
	if (count < below) {
		Sort(left, count);
		count = below;
	} else {
		Sort(pivot, below);
		pivot = left;
	}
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
