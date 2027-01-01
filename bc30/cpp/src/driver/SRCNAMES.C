/* segment: 10 at 0000 */
/* in BCC: 34 at 04FD */
/* SRCNAMES.C: the list of the source files. CPP.EXE only ever puts one in it. */
#include "TREES.H"
#include "CPP.H"
#include "DIAG.H"
#include "MEMORY.H"
#include "OPTIONS.H"
#include "RTL.H"

struct SourceName far *SOURCE_NAMES;

/* adds the file that is being read */
void far pascal RECORD_SOURCE_NAME(void)
{
    struct SourceName far *source;
    struct SourceName far *last;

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
