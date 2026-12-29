/* HEAPPOOL.H: pools and handles of the heap, and overlays that hold data; all in the sources of the compiler (bcc/src), which has no header for them */
#ifndef HEAPPOOL_H
#define HEAPPOOL_H

extern unsigned POOL_INIT(unsigned far *pool, unsigned size);
extern unsigned POOL_ALLOC(unsigned far *pool, unsigned size);
extern void RESIZE_POOL_BLOCK(unsigned far *pool, unsigned size);
extern void FREE_HANDLE_BLOCK(unsigned far *pool);
extern void HEAP_MODE_SET_BIT13(unsigned far *block);

/* brings the overlay of a far datum into memory and gives the address where it is now; that holds until the next overlay is loaded */
extern void far *OVR_ENSURE_IMAGE_LOADED(void far *image);

#endif
