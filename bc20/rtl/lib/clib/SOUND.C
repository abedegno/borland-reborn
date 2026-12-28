/* opts: -B -Tm2 -O -Z -k- */
/* SOUND.C: sound() and nosound() */
#include <dos.h>

/* starts the speaker at frequency hertz; below 19 it does nothing, for the timer's divisor would not fit in 16 bits */
void sound(unsigned frequency)
{
	asm	mov	bx, frequency
	asm	mov	ax, 34DDh		/* the timer's clock, 1193181 Hz */
	asm	mov	dx, 12h
	asm	cmp	dx, bx
	asm	jnb	done
	asm	div	bx
	asm	mov	bx, ax
	asm	in	al, 61h
	asm	test	al, 3
	asm	jnz	divisor
	asm	or	al, 3			/* the speaker on, driven by timer channel 2 */
	asm	out	61h, al
	asm	mov	al, 0B6h
	asm	out	43h, al
divisor:
	asm	mov	al, bl
	asm	out	42h, al
	asm	mov	al, bh
	asm	out	42h, al
done:	;
}

/* turns the speaker off */
void nosound(void)
{
	asm	in	al, 61h
	asm	and	al, not 3
	asm	out	61h, al
}
