/* target: seg084 */
/* compiler: TC201 */
/* opts: -mm -p -O -Z */
/* FSTRNCMP.C: strncmp() for far texts, as a pascal function; the IDE of 3.0 has the library's own */
#include "FILENAME.H"

/* compares at most MOST letters: 0 if they are equal, else below or above 0 */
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
