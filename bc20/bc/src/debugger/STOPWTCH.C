/* target: seg021 */
/* opts: -mm -p -Y -O -Z -d -y */
/* in 3.0: 16 at 03D8 */
/* STOPWTCH.C: measures time in microseconds, with the timer's channel 0 and the BIOS's count of ticks */
#pragma inline

#define TIMER_COUNT	40h	/* ports: the count of channel 0, */
#define TIMER_CONTROL	43h	/* and the control word */
#define BOTH_BYTES	30h	/* read and write the low byte, then the high one */
#define BIOS_DATA	40h
#define BIOS_TICKS	6Ch

static unsigned long startTime;		/* in counts of the timer: the ticks in the high word */

/* sets the mode of channel 0 and starts it from 65536. In mode 2 it counts by one and can be read, the BIOS uses mode 3 */
void far setTimerMode(char mode)
{
	asm	mov	al, mode
	asm	shl	al, 1
	asm	add	al, BOTH_BYTES
	asm	out	TIMER_CONTROL, al
	asm	xor	al, al
	asm	out	TIMER_COUNT, al
	asm	out	TIMER_COUNT, al
}

/* DX:BX = the time. The timer counts down */
#define READ_TIME \
	asm	cli; \
	asm	xor	ax, ax; \
	asm	out	TIMER_CONTROL, al; \
	asm	in	al, TIMER_COUNT; \
	asm	mov	bl, al; \
	asm	in	al, TIMER_COUNT; \
	asm	mov	bh, al; \
	asm	neg	bx; \
	asm	push	ds; \
	asm	mov	ax, BIOS_DATA; \
	asm	mov	ds, ax; \
	asm	mov	dx, ds:[BIOS_TICKS]; \
	asm	pop	ds; \
	asm	sti

void far startStopwatch(void)
{
	READ_TIME;
	asm	push	ax
	asm	push	ds
	asm	mov	ax, DGROUP
	asm	mov	ds, ax
	asm	mov	word ptr startTime, bx
	asm	mov	word ptr startTime + 2, dx
	asm	pop	ds
	asm	pop	ax
}

/* the microseconds since then: counts * 215 / 256 */
unsigned long far readStopwatch(void)
{
	READ_TIME;
	asm	push	ax
	asm	push	ds
	asm	mov	ax, DGROUP
	asm	mov	ds, ax
	asm	sub	bx, word ptr startTime
	asm	sbb	dx, word ptr startTime + 2
	asm	pop	ds
	asm	pop	ax
	asm	push	dx
	asm	mov	cx, 215
	asm	mov	ax, bx
	asm	mul	cx
	asm	mov	bl, ah
	asm	mov	bh, dl
	asm	pop	ax
	asm	mul	cx
	asm	add	al, bh
	asm	adc	ah, 0
	asm	adc	dl, 0
	asm	mov	dh, dl
	asm	mov	dl, ah
	asm	mov	bh, al
	asm	mov	ax, bx
	/* and that is the value, with DX */
}
