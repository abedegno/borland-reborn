/* PROJECT.H: the project and its items (1281) */
#ifndef PROJECT_H
#define PROJECT_H

struct projectItem { char unused[20]; char name[88]; };	/* 108 bytes */
extern unsigned projectItems;			/* DS:9FD6: handle of them */
extern char projectName[];			/* DS:894C: empty when there is none */
extern char projectOpen;			/* DS:8D86: it has items; else projectName is a single source */

/* the item that is being compiled; none of these does anything when the file is not in the project */
extern void selectItem(char *name);		/* 1281:24B4 */
extern void deselectItem(void);			/* 1281:1E62 */
extern void beginItem(int clear);		/* 1281:1F2E */
extern void endItem(int good);			/* 1281:2333 */
extern int itemFlags(void);			/* 1281:2559 */
#define NO_DEBUG_INFO	8
#define OWN_OPTIONS	16
extern void itemOptions(char *to);		/* 1281:2583 */
extern void itemObject(char *to);		/* 1281:25AD: name of its object file, or an empty text */
extern void itemTranslator(char *to);		/* 1281:25DA: title of its program, empty for the compiler */
extern int programItem(int *number);		/* 1281:130F: the item that gives the program its name; -1: none */
extern void forgetTimes(void);			/* 1281:267D: so that all is compiled again */

#endif
