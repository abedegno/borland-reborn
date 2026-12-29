/* PROJDATE.H: when the list of the project's items was last changed */
#ifndef PROJDATE_H
#define PROJDATE_H

typedef struct {
	int version;			/* always 1; nothing in the IDE reads it (inferred) */
	unsigned long when;		/* the date and time as DOS packs them; -1: never */
} projectDate;
extern projectDate far projectChanged;		/* 1298:0000 */

extern long timeNow(void);			/* 118C:0103: as DOS has it for a file */

#endif
