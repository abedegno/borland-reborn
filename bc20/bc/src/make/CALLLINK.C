/* target: ovr126 */
/* opts: -mm -p -Y -O -Z -d -y */
/* in 3.0: 9 at 0481 */
/* CALLLINK.C: runs the linker that is part of the IDE */
#include <dos.h>
#include "RTL.H"
#include "HEAP.H"
#include "HEAPPOOL.H"
#include "MESSAGE.H"
#include "CATCH.H"
#include "ROOM.H"
#include "LINKER.H"
#include "OPTIONS.H"
#include "IDEMAIN.H"
#include "BUILD.H"

/* the name of the program that is linked: the first text of the linker's list of outputs (BUILD.C) */
void linkedProgram(char far *to)
{
	STRING_COPY(to, ADDRESS((unsigned)*linkText, (unsigned)(linkOutput + 2)));
}

/* Links the program with the options of the IDE. Returns what startLinker() gives, 0 for a program without errors; but also 0 when
   an error comes back to CATCH_ERROR() here (read, not run) */
int callLinker(void)
{
	unsigned long limit;
	int result = 0;

	if (!CATCH_ERROR()) {
		if (firstFile[0] == ' ') firstFile[0] = 0;
		forgetMessages(2, 0L);
		linkForDebug = debugInfo != DEBUG_INFO_NONE;
		linkLines = OPTION_LINE_NUMBERS;
		limit = GET_MEMORY_LIMIT();
#ifdef TC101
		SET_MEMORY_LIMIT(limit + (int)(linkerSize() + 15) / 16);
#else
		if (!haveExtended) SET_MEMORY_LIMIT(limit + linkerSize());
#endif
		PIN_SEGMENT(FP_SEG(startLinker));
		result = startLinker();
		UNPIN_SEGMENT(FP_SEG(startLinker));
		SET_MEMORY_LIMIT(limit);
		if (!result) linkState = 0;
	}
	catchDepth--;
	return result;
}
