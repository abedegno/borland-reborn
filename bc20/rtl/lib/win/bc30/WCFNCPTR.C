/* opts: -O1 */
/* library: CWIN */
/* WCFNCPTR.C: the functions that _read() and _write() call for a terminal. EasyWin sets them. */
#include <stddef.h>

int (*__ReadBufFPtr)(void *buf, unsigned len) = NULL;
void (*__WriteBufFPtr)(const void *buf, unsigned len) = NULL;
