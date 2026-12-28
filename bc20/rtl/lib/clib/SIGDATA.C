/* opts: -O -Z */
/* SIGDATA.C: the address of signal(), set by its first call, so that other modules can
 * raise signals without linking it in. */

void (*__SignalPtr)();
