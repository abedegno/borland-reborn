/* opts: -O -Z */
/* SIGDATA.C: __SignalPtr, the address of signal(), set by its first call, so that other modules can
 * raise signals without linking it in. */
#include <_process.h>

void (*__SignalPtr)();
