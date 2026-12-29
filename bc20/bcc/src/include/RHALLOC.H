/* RHALLOC.H: the declarations and record layouts of heap/HPALLOC.C. */
#ifndef RHALLOC_H
#define RHALLOC_H
#include "RHHEAP.H"
/* The slot at 26h of a bank's control record: in the banks that can allocate it is the function
   that finds room for a request, in bank 5 one that is only told of the request. */
typedef HeapNode near * (near pascal *HeapAllocateRequest)(unsigned int request);
typedef void (near pascal *HeapNotifyRequest)(unsigned int request);
union HeapRequestSlot {
    HeapAllocateRequest allocate;
    HeapNotifyRequest notify;
};
struct HeapRequestBankView {
    unsigned char preceding_observed_control[0x26];
    union HeapRequestSlot request26;
};
#define HEAP_REQUEST_BANK ((struct HeapRequestBankView near *)&ACTIVE_HEAP)
#endif
