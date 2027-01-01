/* PCH.H: precompiled headers. All that the compiler keeps (KEEP_ALLOC) is written to a file, and read again into other segments.
   In the file a far pointer is a number: which chunk of the kept memory it points into, and where. */
#ifndef PCH_H
#define PCH_H

/* one chunk of the kept memory, 8 bytes, by its number - 1. Its first far pointer has the segment at 0, and 2h has what is added to the offset */
struct KeepChunk { unsigned segment; unsigned distance; char w4[4]; };
extern struct KeepChunk far *KEEP_CHUNKS;               /* 64E2 */

void far pascal KEEP_NUMBER_TO_ADDRESS(void far *_ss *pointer);         /* 37:0A76: the opposite of KEEP_ADDRESS_TO_NUMBER (MEMORY.H) */
void far pascal CONVERT_KEEP_RECORDS(void);                             /* 37:0897: all pointers of a chunk; its parameters are not known yet */

/* the streams of tokens that the kept records need: BODY_STREAM, and the one of the input (segment 16). FILE: the number of the open
   file (probably). Not 0: it failed */
int far pascal WRITE_TOKEN_STREAMS(int file);                           /* 16:006C */
int far pascal READ_TOKEN_STREAMS(int file);                            /* 16:0124 */
#endif
