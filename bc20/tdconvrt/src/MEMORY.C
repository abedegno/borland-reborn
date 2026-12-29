/* opts: -mm -O -d */
/*
 * Memory. No allocation returns NULL: the program ends instead.
 */
#include <alloc.h>
#include <mem.h>
#include "TDCONVRT.H"

char noMemory[] = "Not enough memory to perform conversion";
char noFarMemory[] = "Not enough memory to perform conversion";

/* NULL is allowed */
void release(register void *p)
{
	if (p)
		free(p);
}

/* N bytes of zeros; NULL when N is 0 */
void *allocate(register unsigned n)
{
	register void *p;

	p = 0;
	if (n) {
		if ((p = malloc(n)) == 0)
			fatal(noMemory);
		setmem(p, n, 0);
	}
	return p;
}

/* does not clear the memory, and may return NULL */
void far *tryFarAllocate(long n)
{
	void far *p;

	p = farmalloc(n);
	return p;
}

/* zeroed far memory. When there is too little, the cache gives up blocks until there is enough */
void far *farAllocate(long n)
{
	void far *p;

	p = 0;
	if (n) {
		while (p == 0) {
			p = tryFarAllocate(n);
			if (p == 0)
				giveUpBlock();
		}
		farMemset(p, n, 0);
	}
	return p;
}

/* NULL is allowed */
void farRelease(void far *p)
{
	if (p)
		farfree(p);
}

/* a new place for old, which is released */
void *resize(register void *old, unsigned oldSize, unsigned newSize)
{
	register void *new;

	new = allocate(newSize);
	movmem(old, new, oldSize);
	release(old);
	return new;
}
