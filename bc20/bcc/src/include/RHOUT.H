#ifndef RH_OUTPUT_NODE_VIEW_H
#define RH_OUTPUT_NODE_VIEW_H
#include "RHHEAP.H"
/* A node whose user keeps a far pointer to it at 0Eh. */
struct HeapOutputNodeView {
    unsigned char preceding_observed_fields[0x0e];
    unsigned int far *output;
};
extern unsigned int HEAP_STATUS;
#endif
