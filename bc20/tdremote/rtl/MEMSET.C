/* opts: -B -O -Z */
/* MEMSET.C: setmem() and memset() fill a block of memory with one byte value */
/* match: memset() passes c on as an int, so no prototype of setmem() with a char is in sight */
typedef unsigned size_t;

/* fills length bytes at dest with value: an odd first byte alone, then whole words */
void setmem(void *dest, unsigned length, int value)
{
	_ES = _DS;
	asm	mov	di, dest
	asm	mov	cx, length
	asm	mov	al, byte ptr value
	asm	mov	ah, al
	asm	cld
	asm	test	di, 1
	asm	jz	aligned
	asm	jcxz	done
	asm	stosb
	asm	dec	cx
aligned:
	asm	shr	cx, 1
	asm	rep	stosw
	asm	jnc	done
	asm	stosb
done:
	;
}

/* fills n bytes at s with c; returns s */
void *memset(void *s, int c, size_t n)
{
	setmem(s, n, c);
	return s;
}
