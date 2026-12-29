/* target: seg055 */
/* opts: -mm -p -Y -O -Z -d -y */
/* KEYTIMER.C: takes the keys from the BIOS at every tick of the clock, so that its buffer, which holds 15, does not get full
   while the IDE is busy */
#include "KEYS.H"
#include "VECTORS.H"

int noBreaks;
static void interrupt (far *oldTimer)();

/* match: not static, though used only here: the address is loaded with a relocation */
void interrupt timerTick(void)
{
	if (noBreaks == 0) collectAll();
	oldTimer();
}

void startKeyTimer(void)
{
	noBreaks = 0;
	oldTimer = RTL_GETVECT(TIMER_TICK);
	RTL_SETVECT(TIMER_TICK, timerTick);
}

void stopKeyTimer(void)
{
	RTL_SETVECT(TIMER_TICK, oldTimer);
}
