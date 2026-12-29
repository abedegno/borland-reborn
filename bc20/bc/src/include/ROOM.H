/* ROOM.H: memory as a whole, and code that must stay where it is */
#ifndef ROOM_H
#define ROOM_H

extern signed char haveExtended;
extern unsigned linkerSize(void);			/* the size of the overlay with the linker */
/* in the heap's and overlay manager's sources of the compiler (bcc/src) */
extern void PIN_SEGMENT(unsigned segment);
extern void UNPIN_SEGMENT(unsigned segment);
extern int memoryShort(void);

#endif
