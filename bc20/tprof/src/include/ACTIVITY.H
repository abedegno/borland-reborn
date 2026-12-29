/* ACTIVITY.H: the activity windows of the profiler: Files (FILESWIN.C) and Interrupts (INTWIN.C), and what counts
   the interrupts of the program and tells the first one about its files (INTCOUNT.C) */
#ifndef ACTIVITY_H
#define ACTIVITY_H

#include "WINDOWS.H"

/* ---- what is kept. Times are those of the profiler's clock (TIMER.C). In active mode they count from the start of the program,
   without the time that the profiler took; in the others `at' is what the clock showed. The .tfs files hold both records as they
   are here */
typedef struct {
	unsigned long bytes;
	int count;
	unsigned long time;		/* that all of them took */
} fileTotals;

typedef struct {
	list *transfers;		/* of transfer; 0 when "Detail" was off, or the open failed */
	int handle;
	char *name;
	unsigned long opened;		/* when */
	unsigned long closed;		/* when; 0: it is open still */
	unsigned char openOrder;	/* calls that began at the same tick are numbered */
	unsigned char closeOrder;
	char how;			/* FO_ */
	fileTotals reads, writes;
	unsigned long openTime;		/* how long it took to open it */
	unsigned long closeTime;
} fileRecord;
#define FO_OPENED	0
#define FO_CREATED	1
#define FO_FAILED	2

typedef struct {
	char writes;			/* 1: a write, 0: a read */
	unsigned long at;		/* when */
	unsigned long took;
	int bytes;
	unsigned char order;		/* as in a fileRecord */
} transfer;

/* ---- FILESWIN.C */
int far pascal openFilesWindow(place *size);		/* 0 when there is no memory for it; SIZE can be 0 */
void far startFileLists(void);
void far forgetFiles(void);
void far pascal printFiles(window *w);
void far pascal writeFiles(int file);			/* into a file .tfs */
int far pascal readFiles(int file);			/* back from it; 1 when something was wrong */
#define FILES_BEGIN	0x8000				/* the first record. The caller of readFiles() has read it */
extern char staleFiles;				/* the list of events has to be made again */

/* for the handler of INT 21h in INTCOUNT.C: the first of a pair before the call of DOS, the second after it. WENT is 1 when
   DOS gave back no error, and for a close when it gave back AX = 0; nothing here looks at it */
void far fileOpens(void);
void far fileOpened(int handle, char *name, char how);	/* FO_ */
void far fileCloses(int handle);
void far fileClosed(int went);
void far fileReads(int handle);
void far fileWasRead(int bytes, int went);
void far fileWrites(int handle);
void far fileWasWritten(int bytes, int went);

/* ---- the interrupts that are watched */
#define SLOTS		5		/* so many at once */
#define DOS_SLOT	5		/* one more, for INT 21h when only the File activity window needs it */
#define INT_DOS		0x21

typedef struct {
	void (far *handler)(void);	/* of this slot, in INTCOUNT.C */
	char collects;			/* "Collection": 0: it is not hooked */
	char bySubfunction;		/* "Subfunctions": counts for each value of AH, too */
	unsigned char number;
	unsigned long calls;
	unsigned long time;		/* that all of them took */
	char unused;
} watchedInterrupt;
extern watchedInterrupt interrupts[SLOTS + 1];
extern char interruptCount;		/* of those that are in use */

typedef struct {
	unsigned char number;
	unsigned long calls;
	unsigned long time;
	unsigned char function;		/* AH */
} subfunctionCount;

/* a single call. The last 50 are kept */
typedef struct {
	unsigned char number;
	unsigned char level;		/* calls of watched interrupts that it is inside of */
	unsigned long took;
	unsigned long at;		/* when */
	unsigned char function;
} interruptEvent;
#define MOST_CALLS	50
extern interruptEvent recentEvents[MOST_CALLS];	/* a ring: see eventIndex() */
extern unsigned char eventCount;

typedef struct {
	char *name;			/* 0 ends the table */
	unsigned char number;
} numberName;
extern numberName commonInterrupts[];	/* what "Pick" offers */

/* what TDREMOTE sends after an interrupt */
typedef struct {
	char number;
	long at;
	unsigned long took;
	char function;
	char depth;			/* calls of watched interrupts that the program is in, with this one */
	address name;			/* the program's DS:DX */
	int answer;			/* AX after the call */
	unsigned bx;
	unsigned flags;
} remoteCall;

/* ---- INTCOUNT.C */
int far pascal eventIndex(int n);	/* of the Nth call, from 1, in recentEvents[] */
void far clearInterruptCounts(void);
void far startInterruptLists(void);
void far startInterruptCounts(void);	/* hooks them, when the program goes on */
void far stopInterruptCounts(void);
int far subfunctionsSeen(void);
void far pascal interruptName(char *to, int n);		/* of the Nth, from 1 */
void far pascal callName(char *to, int number, int function);
void far pascal subfunctionLine(char *to, int n, unsigned long *time, unsigned long *calls);	/* TO gets the name, or "" */
void far pascal interruptPacket(remoteCall *packet);	/* a call was counted on the other machine */
void far pascal filePacket(int ax, int bx);	/* DOS is called there */
int far pascal writeInterrupts(int file);	/* which are watched, into a file .tfa */
int far pascal readInterrupts(int file);	/* 1 when something was wrong */
#define WATCHED_BEGIN	0x7000			/* the first record. The caller of readInterrupts() has read it */
void far pascal writeInterruptCounts(int file);	/* the counts, into a file .tfs */
int far pascal readInterruptCounts(int file);
#define COUNTS_BEGIN	0x5000			/* the same for readInterruptCounts() */
void far pascal removeInterrupt(int slot);
void far pascal addInterrupt(int number);
int far watchedBy(int number);		/* its slot + 1, or 0 */
int far interruptsWatched(void);
void far removeAllInterrupts(void);
void far measureHooks(void);		/* how long the counting itself takes */

/* ---- INTWIN.C */
int far pascal openInterruptWindow(place *size);	/* 0 when there is no memory for it; SIZE can be 0 */
void far pascal renewInterruptCounts(window *w);		/* the counts have changed */
void far watchUsualInterrupts(void);	/* 10h, 16h and 21h, if there are none */
void far printInterrupts(window *w);
extern char staleSums;		/* the sums and the greatest counts have to be found again */

#endif
