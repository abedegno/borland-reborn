/* MEMORY.H: the memory of the program.  The pools and the "keep" memory are in CPP.H. */
#ifndef MEMORY_H
#define MEMORY_H

extern unsigned long MIN_FREE_MEMORY;   /* the least that was free, for "Available memory" */
extern byte HEAP_STARTED;
extern byte ON_COMMAND_LINE;            /* the option that is read now stands on the command line, not in the configuration file */

#ifdef IDE
void far pascal INIT_MEMORY_MANAGER(void);
#else
void far pascal INIT_MEMORY_MANAGER(int argc, char far *far *argv);
#endif
void far pascal SHUTDOWN_MEMORY(void);
unsigned long far pascal FREE_MEMORY(void);
void far *far pascal MALLOC(unsigned size);     /* never given back */
void far *far pascal HEAP_ALLOC(unsigned size);
void far pascal HEAP_FREE(void far *block);

/* a piece of the "keep" memory, which is given back when a file is done */
struct KeepChunk {
    struct KeepChunk far *next, far *previous;
#ifdef BCC
    unsigned start;                     /* the record is always at offset 20h, and its memory begins here */
#endif
    unsigned left_free, left_end;                 /* what was left when the next one was made */
    unsigned size, total;               /* without and with this record */
    unsigned number;
};

struct KeepChunk far *far pascal NEW_KEEP_CHUNK(unsigned size);
void far pascal KEEP_ADDRESS_TO_NUMBER(struct KeepChunk far *far *address);
#ifdef BCC
/* for precompiled headers */
struct KeepChunk far *far pascal FIRST_KEEP_CHUNK(void);
struct KeepChunk far *far pascal NEXT_KEEP_CHUNK(struct KeepChunk far *chunk);
void far pascal GET_KEEP_CHUNK_PARTS(struct KeepChunk far *chunk, char far *far *records, unsigned far *end, unsigned far *size);
void far pascal GET_KEEP_CHUNK_ROOM(struct KeepChunk far *chunk, char far *far *records, unsigned far *end, unsigned far *size);
void far pascal KEEP_ADDRESSES_TO_NUMBERS(void);
void far pascal KEEP_NUMBERS_TO_ADDRESSES(void);
void far pascal CONVERT_KEEP_RECORDS(char far *record, unsigned end, int to_numbers);   /* 37:0897: the addresses in a chunk */
#endif

void far *far pascal SCRATCH_ALLOC_AX(void);
#define SCRATCH_ALLOC(size)     (_AX = (size), SCRATCH_ALLOC_AX())
void far pascal RESET_SCRATCH(void);

void far pascal FORGET_TRACKED_BLOCKS(void);
void far pascal FREE_ALL_MEMORY(void);          /* but not what MALLOC gave */
#endif
