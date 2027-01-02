/* target: seg006 */
/* opts: -mm -p -Y -O -Z -d -y -B */
/* in 3.0: 3 at 0000 */
/* opts in 3.0: -B */
/* DELAY.C: waits some milliseconds by watching the timer chip.  The run-time library's delay() (rtl/lib/clib/DELAY.C), written a
   little differently. */

#ifdef BC30
extern unsigned biosSegment;			/* in protected mode a selector, which the start of the screen's part has got */
#define BIOS_DATA	biosSegment
#else
#define BIOS_DATA	40h
#endif
#define TICK_COUNT	6Ch
#define INT_CONTROLLER	20h
#define INT_MASK	21h
#define TIMER_0		40h
#define TIMER_CONTROL	43h
#define STEPS_PER_MS	1193UL

/* The time in steps of 1/1193182 second: the low word of the BIOS's tick count in DX, and in AX how far timer 0 has counted
   down since the last tick.  A tick that is due, but that the interrupts have not let through yet, is added here. */
static unsigned long readTimer(void)
{
	asm mov	ax, BIOS_DATA
	asm mov	es, ax
	asm mov	dx, INT_CONTROLLER
	asm mov	al, 0Ah				/* it is to show the requests */
	asm cli
	asm out	dx, al
	asm mov	al, 0				/* hold the count of timer 0 */
	asm out	TIMER_CONTROL, al
	asm in	al, dx
	asm mov	di, ax				/* the requests */
	asm in	al, TIMER_0
	asm mov	bl, al
	asm in	al, TIMER_0
	asm mov	bh, al
	asm not	bx				/* it counts down */
	asm in	al, INT_MASK
	asm mov	si, ax
	asm mov	al, 0FFh			/* no interrupts at all while the ticks are read */
	asm out	INT_MASK, al
	asm mov	dx, es:[TICK_COUNT]
	asm mov	ax, si
	asm out	INT_MASK, al
	asm sti
	asm mov	ax, di
	asm test al, 1				/* a tick is waiting, */
	asm je	noTick
	asm cmp	bx, 0FFh			/* and the count began again before it was read */
	asm ja	noTick
	asm inc	dx
noTick:
	asm xchg bx, ax
	return;					/* in DX:AX */
}

/* bug (seen by running, at midnight: a button stayed down for 10 seconds): the time begins at 0 again after 65536 ticks (an hour) and
   at midnight.  If the end is beyond that, the wait is over at
   once; if only the time gets there before the end is seen, the wait lasts until the time has come round. */
void pause(unsigned milliseconds)
{
	unsigned long start, end;

	start = readTimer();
	end = start + milliseconds * STEPS_PER_MS;
	while (readTimer() < end)
		;
}
