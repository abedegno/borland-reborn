/* target: seg084 */
/* compiler: TC201 */
/* opts: -mm -p -O -Z */
/* in 3.0: 1 at 1A65 */
/* opts in 3.0: -B -Tm2 */
/* FSTRNCMP.C: strncmp() for far texts, as a pascal function */
#include "FILENAME.H"

/* compares at most MOST letters: 0 if they are equal, else below or above 0 */
#ifdef BC30
int compareLetters(char far *a, char far *b, int most)
{
	asm mov	dx, ds
	asm cld
	asm les	di, b
	asm mov	si, di
	asm mov	ax, most
	asm mov	cx, ax
	asm jcxz done
	asm mov	bx, ax
	asm xor	al, al
	asm repne scasb
	asm sub	bx, cx			/* no more than B and its 0 */
	asm mov	cx, bx
	asm mov	di, si
	asm lds	si, a
	asm repe cmpsb
	asm mov	al, [si-1]
	asm mov	bl, es:[di-1]
	asm xor	ah, ah
	asm mov	bh, ah
	asm sub	ax, bx
done:
	asm mov	ds, dx
}
#endif

#ifndef BC30
int compareLetters(char far *a, char far *b, int most)
{
	asm cld
	asm push ds
	asm les	di, b
	asm mov	si, di
	asm mov	cx, most
	asm jcxz none
	asm mov	bx, cx
	asm xor	al, al
	asm repne scasb
	asm sub	bx, cx			/* no more than B and its 0 */
	asm mov	cx, bx
	asm mov	di, si
	asm lds	si, a
	asm repe cmpsb
	asm mov	al, [si-1]
	asm xor	ah, ah
	asm mov	cl, es:[di-1]
	asm xor	ch, ch
	asm sub	ax, cx
done:
	asm pop	ds
	return;
none:
	asm xchg ax, cx
	asm jmp	done
}
#endif
