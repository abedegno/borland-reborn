/* target: seg055 */
/* opts: -mm -p -Y -O -Z -d -y */
/* in 3.0: 55 at 0000 */
/* KEYTIMER.C: takes the keys from the BIOS at every tick of the clock, so that its buffer, which holds 15, does not get full
   while the IDE is busy */
#include "KEYS.H"
#include "VECTORS.H"

int keyQueueBusy;		/* above 0: the queue is in use, the tick leaves the keys where they are */
static void interrupt (far *oldTimer)();

/* match: not static, though used only here: the address is loaded with a relocation */
void interrupt timerTick(void)
{
	if (keyQueueBusy == 0) collectAll();
	oldTimer();
}

void startKeyTimer(void)
{
	keyQueueBusy = 0;
	oldTimer = RTL_GETVECT(TIMER_TICK);
	RTL_SETVECT(TIMER_TICK, timerTick);
}

void stopKeyTimer(void)
{
	RTL_SETVECT(TIMER_TICK, oldTimer);
}
