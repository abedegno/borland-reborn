/* DATA.H: the variables of the far-memory heap in the program's DGROUP.  Some files declare others of them themselves. */
#ifndef DATA_H
#define DATA_H
extern unsigned int HEAP_START_SEG;                 /* the heap's first segment */
extern unsigned char DOS_HOST_MODE;
extern unsigned int EXTENDER_HEAP_TOP;
extern unsigned int SWAP_FILE_PREPARED;             /* SWAP_PREPARE_FILE has made the swap file */
extern unsigned char HEAP_DEFAULT_OWNER_TAG;        /* the tag of new nodes */
extern unsigned int HEAP_ACTIVE_SEGMENT;            /* the bank that is being worked on */
extern unsigned char HANDLE_RING_NEWEST;            /* slot of the ring (HPRING.C) */
extern unsigned char HANDLE_RING_TAG_CURSOR;        /* where tagging goes on */
extern unsigned char HANDLE_RING_UNTAG_CURSOR;
extern unsigned int HEAP_DESCRIPTOR_SEGMENTS[];     /* the segment of each bank, 0 while there is none */
extern unsigned int OWNER_TAG_BITMAP[16];           /* a bit for each tag in use */
extern unsigned char HEAP_CPU_TYPE;                 /* 1 8086, 2 286, 3 386 */
extern int EMS_PAGE_LIMIT;
extern long EXT_MEMORY_BASE;
extern unsigned long EXT_MEMORY_BANK_SIZE;
extern unsigned int HEAP_SIZE_PARAS;
extern unsigned int MALLOC_POOL_LENGTH_MARK;        /* the length that RESTORE_MALLOC_POOL_MARK goes back to */
extern unsigned int MALLOC_POOL_SEG;
extern unsigned int MALLOC_POOL_LENGTH;             /* bytes used */
extern unsigned int MALLOC_POOL_WORD6;
#endif
