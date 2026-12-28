/* opts: -O -Z -Vs */
/* iostream_withassign's constructor. */
#include <iostream.h>

/* Leaves the stream without a buffer: assigning to it gives it one. */
cdecl iostream_withassign::iostream_withassign()
{
}
