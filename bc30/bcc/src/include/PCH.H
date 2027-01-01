/* PCH.H: precompiled headers. All that the compiler keeps (KEEP_ALLOC) is written to a file, and read again into other segments.
   In the file a far pointer is a number: which chunk of the kept memory it points into, and where. */
#ifndef PCH_H
#define PCH_H

/* One chunk of the kept memory, by its number - 1; struct KeepChunk is at its start. The four words stand in the file as they
   are here. After the chunks have been read the first two are what KEEP_NUMBER_TO_ADDRESS needs: the segment where the chunk is now,
   and what has to be added to an offset. */
struct SavedChunk {
    unsigned segment;
    unsigned start;                     /* 2h: the offset of the first record */
    unsigned end;                       /* 4h: the offset behind the last one */
    unsigned size;                      /* 6h: what NEW_KEEP_CHUNK has to be asked for */
};
#ifndef PCH_C
extern struct SavedChunk far *KEEP_CHUNKS;              /* 64E2 */
extern int HEADER_LOADED;               /* 64E6: precompiled headers were used */
#endif

void far pascal KEEP_NUMBER_TO_ADDRESS(void far *far *address);         /* 37:0A76: the opposite of KEEP_ADDRESS_TO_NUMBER (MEMORY.H) */

/* The streams of tokens that the kept records need: BODY_STREAM, and the one of the input (segment 16). They go to the file, or come
   from it, through the function, which has to return 0. Not 0: it failed. */
int far pascal WRITE_TOKEN_STREAMS(int (far pascal *write)(void far *from, unsigned size));             /* 16:006C */
int far pascal READ_TOKEN_STREAMS(int (far pascal *read)(void far *to, unsigned size));                 /* 16:0124 */
extern unsigned TOKEN_STREAMS_SIZE;     /* 165E: what WRITE_TOKEN_STREAMS writes: 120, two records of 3Ch bytes */

/* The variables that point into the kept memory: their values are in the file, too. The table is in TOPLEVEL.INC. */
#define SAVED_VARIABLES 55
#define C_VARIABLES     9               /* the first of them; the others belong to C++ */
extern void far *far *VARIABLES_TO_SAVE[SAVED_VARIABLES];
#endif
