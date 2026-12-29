#ifndef RHENTRY_H
#define RHENTRY_H
#include "RHHEAP.H"
/* The two functions at 22h and 24h of a bank's control record: allocate and release. */
typedef HeapNode near * (near pascal *HeapAllocateEntry)(unsigned int request);
typedef unsigned int (near pascal *HeapReleaseEntry)(HeapNode near *node);
struct HeapEntryBankView {
    unsigned char preceding_observed_control[0x22];
    HeapAllocateEntry allocate_node;
    HeapReleaseEntry release_node;
};
#define HEAP_ENTRY_BANK ((struct HeapEntryBankView near *)&ACTIVE_HEAP)
#endif
