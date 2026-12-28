/* opts: -O -Z -Vs */
/* istream_withassign's constructor. */
#include <iostream.h>

/* Leaves the stream without a buffer: assigning to it gives it one. */
cdecl istream_withassign::istream_withassign()
{
}
