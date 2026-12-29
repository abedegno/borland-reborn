/* DATA.H: the variables of the far-memory heap in the program's DGROUP.  Some files declare others of them themselves. */
#ifndef DATA_H
#define DATA_H
extern unsigned char HEAP_DEFAULT_OWNER_TAG;        /* the tag of new nodes */
extern unsigned int HEAP_SAVED_TOP_KEY;             /* bank 0's top before SHRINK_HEAP_TO, for GROW_HEAP_TO */
extern unsigned int HEAP_DESCRIPTOR_SEGMENTS[];     /* the segment of each bank, 0 while there is none */
extern unsigned int OWNER_TAG_BITMAP[16];           /* a bit for each tag in use */
extern unsigned char HEAP_CPU_TYPE;                 /* 1 8086, 2 286, 3 386 */
#endif
