/* segment: 10 at 0000 */
/* in BCC: 34 at 04FD */
/* in the IDE: 163 at 0193 */
/* SRCNAMES.C: the list of the source files. CPP.EXE only ever puts one in it. The compiler keeps the list until it opens the output. */
#include "TREES.H"
#include "CPP.H"
#include "DIAG.H"
#include "MEMORY.H"
#include "OPTIONS.H"
#include "RTL.H"
#ifdef BCC
#include "COMPILER.H"
#endif

struct SourceName far *SOURCE_NAMES;

/* adds the file that is being read */
void far pascal RECORD_SOURCE_NAME(void)
{
    struct SourceName far *source;
    struct SourceName far *last;

#ifdef BCC
    NOTE_SOURCE_FILE();
    if (SESSION_PHASE == PHASE_OUTPUT) {
        EMIT_DEPENDENCY(MESSAGE_FILE);
        return;
    }
#endif
    source = HEAP_ALLOC(STRING_LENGTH(MESSAGE_FILE) + sizeof(struct SourceName));
    source->next = 0;
    STRING_COPY(source->text, MESSAGE_FILE);
    if (!SOURCE_NAMES) {
        SOURCE_NAMES = source;
        return;
    }
    for (last = SOURCE_NAMES; last->next; last = last->next)
        ;
    last->next = source;
}
