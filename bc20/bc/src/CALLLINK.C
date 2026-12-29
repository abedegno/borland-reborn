/* target: ovr126 */
/* opts: -mm -p -Y -O -Z -d -y */
/* runs the linker that is part of the IDE */
#include <dos.h>
#include "RTL.H"
#include "HEAP.H"
#include "MESSAGE.H"
#include "CATCH.H"
#include "ROOM.H"
#include "LINKER.H"

extern unsigned char OPTION_LINE_NUMBERS;	/* DS:66AA */

void linkerName(char far *to)
{
    STRING_COPY(to, (char far *)((long)(unsigned)*linkText << 16 | (unsigned)(linkOutput + 2)));
}

int callLinker(void)
{
    unsigned long limit;
    int result = 0;

    if (!CATCH_ERROR()) {
        if (firstFile[0] == ' ') firstFile[0] = 0;
        forgetMessages(2, 0L);
        linkForDebug = debugInfo != 2;
        linkLines = OPTION_LINE_NUMBERS;
        limit = C31_MEMORY_LIMIT();
        if (!haveExtended) C31_SET_MEMORY_LIMIT(limit + stackRoom());
        PIN_SEGMENT(FP_SEG(startLinker));
        result = startLinker();
        UNPIN_SEGMENT(FP_SEG(startLinker));
        C31_SET_MEMORY_LIMIT(limit);
        if (!result) linkState = 0;
    }
    catchDepth--;
    return result;
}
