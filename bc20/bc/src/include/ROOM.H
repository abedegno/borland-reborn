/* ROOM.H: memory as a whole, and code that must stay where it is */
#ifndef ROOM_H
#define ROOM_H

extern signed char haveExtended;	/* DS:001A */
extern unsigned stackRoom(void);			/* 0596:000F */
/* in the heap's and overlay manager's sources of the compiler (bcc/src) */
extern void PIN_SEGMENT(unsigned segment);		/* 0596:2FB0 */
extern void UNPIN_SEGMENT(unsigned segment);		/* 0596:30B6 */
extern int memoryShort(void);				/* 0596:2E02 */
extern void tellMemoryShort(void);			/* 0496:03AE */

#endif
