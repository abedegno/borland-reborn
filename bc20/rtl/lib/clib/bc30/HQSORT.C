/* opts: -B -Tm2 -O1 */
/* HQSORT.C: _hqsort(), qsort() for huge pointers and far compare functions in every memory model. Elements equal to the
   pivot are collected at the front, and go between the two parts at the end of each pass. */
#include <stdlib.h>
#include <_asm.h>
#include <_rtldll.h>

typedef int (far *Compare)(const void huge *, const void huge *);

static Compare order;		/* the caller's compare function */
static unsigned elemSize;

/* exchanges two elements */
static void pascal near Exchange(void huge *left, void huge *right)
{
	asm	push	ds
	asm	cld
	asm	mov	cx, elemSize
	asm	les	di, right
	asm	lds	si, left
	asm	shr	cx, 1
	asm	jnc	words
	asm	mov	al, es:[di]		/* an odd size: one byte first */
	asm	movsb
	asm	mov	[si - 1], al
	asm	jz	done			/* the flags are still the shift's */
words:
	asm	mov	ax, es:[di]
	asm	movsw
	asm	mov	[si - 2], ax
	asm	loop	words
done:	;
	asm	pop	ds
}

/* sorts the count elements from pivot on */
/* bug: the products with elemSize are worked out in 16 bits, so an array of more than 64K is not sorted right */
static void pascal near Sort(char huge *pivot, unsigned count)
{
	char huge *left;
	char huge *right;
	char huge *equalEnd;		/* the end of the elements at the front that equal the pivot */
	char huge *front;
	char huge *back;
	int result;			/* match: later the number of elements below the pivot */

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
	left = equalEnd = pivot + elemSize;
	do {
		while ((result = order(left, pivot)) <= 0) {
			if (result == 0) {
				Exchange(left, equalEnd);
				equalEnd += elemSize;
			}
			if (left >= right)
				goto met;
			left += elemSize;
		}
		while (left < right) {
			if ((result = order(pivot, right)) < 0)
				right -= elemSize;
			else {
				Exchange(left, right);
				if (result != 0) {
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
	back = left - elemSize;
	front = pivot;
	while (front < equalEnd && back >= equalEnd) {
		Exchange(front, back);
		front += elemSize;
		back -= elemSize;
	}
	result = (left - equalEnd) / elemSize;
	count = (pivot + count * elemSize - left) / elemSize;
	if (count < result) {
		Sort(left, count);
		count = result;
	}
	else {
		Sort(pivot, result);
		pivot = left;
	}
	goto again;
}

/* sorts nelem elements of width bytes from base on by fcmp */
void far _FARFUNC _hqsort(void huge *base, size_t nelem, size_t width, int (far *fcmp)(const void huge *, const void huge *))
{
	if ((elemSize = width) != 0) {
		order = fcmp;
		Sort(base, nelem);
	}
}
