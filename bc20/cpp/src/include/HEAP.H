/* HEAP.H: functions of the heap sources shared with other files: one
   prototype each, written as its definition is (the defining source on each line). */
#ifndef HEAP_H
#define HEAP_H
#include "RHHEAP.H"
void far pascal _loadds FREE_TAG_NODES(unsigned char owner);                        /* HPFREETG.C */
void far pascal _loadds SET_DEFAULT_OWNER_TAG(unsigned char value);                 /* HPTAGS.C */
unsigned char far pascal _loadds GET_DEFAULT_OWNER_TAG(void);                       /* HPTAGS.C */
void far pascal _loadds FREE_OWNER_TAG(unsigned char tag);                          /* HPHSIZE.C */
long far pascal _loadds HEAP_SPACE_BELOW_LIMIT(void);                               /* HPSPACE.C */
long far pascal _loadds INIT_EMS_BANK(unsigned int handle,unsigned int first, unsigned int pages); /* EMSINIT.C */
#endif
