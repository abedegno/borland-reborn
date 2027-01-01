/* in BCC: 37 at 0A76 */
/* KEEPADDR.C: an address in the kept memory, when a file of precompiled headers has been read */
#include "TREES.H"
#include "CPP.H"
#include "PCH.H"

/* the opposite of KEEP_ADDRESS_TO_NUMBER in MEMORY.C: the upper half is the number of a chunk, and becomes the segment where that
   chunk is now */
void far pascal KEEP_NUMBER_TO_ADDRESS(void far *far *address)
{
    void far *pointer = *address;
    struct SavedChunk far *chunk;

    if (pointer) {
        chunk = KEEP_CHUNKS + (((unsigned *) &pointer)[1] - 1);
        ((unsigned far *) address)[0] += chunk->start;
        ((unsigned far *) address)[1] = chunk->segment;
    }
}
