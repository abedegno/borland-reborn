/* ACTIVITY.H: the activity windows of the profiler: Files (FILEACT.C, seg007) and Interrupts (INTWIN.C, ovr082), and what counts
   the interrupts of the program and tells the first one about its files (INTCOUNT.C, seg010) */
#ifndef ACTIVITY_H
#define ACTIVITY_H

#include "P1.H"
#include "P2.H"

/* the placeholders of P1.H for functions that have their names here */
#undef startInterruptCounts
#undef stopInterruptCounts
#undef interruptPacket
#undef filePacket
#undef noteOverlay

#define W_FILES		0x5E		/* window.kind; the others are in P2.H */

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

/* ---- FILEACT.C (seg007) */
int far pascal openFilesWindow(place *size);		/* 0848: 0 when there is no memory for it; SIZE can be 0 */
void far startFileLists(void);				/* 0998 */
void far forgetFiles(void);				/* 09CF */
void far pascal printFiles(window *w);			/* 0FD9 */
void far pascal writeFiles(int file);			/* 105F: into a file .tfs */
int far pascal readFiles(int file);			/* 1131: back from it; 1 when something was wrong */
extern char staleFiles;				/* 70A8h: the list of events has to be made again */

/* for the handler of INT 21h (seg010): the first of a pair before the call of DOS, the second after it. WENT is 1 when DOS gave
   back no error, and for a close when it gave back AX = 0; nothing here looks at it */
void far fileOpens(void);				/* 0ADA */
void far fileOpened(int handle, char *name, char how);	/* 0AEF: FO_ */
void far fileCloses(int handle);			/* 0BF9 */
void far fileClosed(int went);				/* 0C17 */
void far fileReads(int handle);				/* 0CAB */
void far fileWasRead(int bytes, int went);		/* 0DF6 */
void far fileWrites(int handle);			/* 0E0F */
void far fileWasWritten(int bytes, int went);		/* 0E2D */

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
extern watchedInterrupt interrupts[SLOTS + 1];	/* 44BEh */
extern char interruptCount;		/* 83B0h: of those that are in use */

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
extern interruptEvent recentEvents[MOST_CALLS];	/* 8182h, a ring: see eventIndex() */
extern unsigned char eventCount;	/* 83A9h */

typedef struct {
	char *name;			/* 0 ends the table */
	unsigned char number;
} numberName;
extern numberName commonInterrupts[];	/* 2EE4h: what "Pick" offers */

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

/* ---- INTCOUNT.C (seg010) */
int far pascal eventIndex(int n);	/* 043B: of the Nth call, from 1, in recentEvents[] */
void far clearInterruptCounts(void);	/* 0900 */
void far startInterruptLists(void);	/* 0994 */
void far startInterruptCounts(void);	/* 0A4C: hooks them, when the program goes on */
void far stopInterruptCounts(void);	/* 0B1A */
int far subfunctionsSeen(void);		/* 0B6A */
void far pascal interruptName(char *to, int n);		/* 0B74: of the Nth, from 1 */
void far pascal callName(char *to, int number, int function);	/* 0BD2 */
void far pascal subfunctionLine(char *to, int n, unsigned long *time, unsigned long *calls);	/* 0C3A: TO gets the name, or "" */
void far pascal interruptPacket(remoteCall *packet);	/* 0CA4: a call was counted on the other machine */
void far pascal filePacket(int ax, int bx);	/* 0DA7: DOS is called there */
void far pascal writeInterrupts(int file);	/* 0DC3: which are watched, into a file .tfa */
int far pascal readInterrupts(int file);	/* 0E12: 1 when something was wrong */
void far pascal writeInterruptCounts(int file);	/* 0ED7: the counts, into a file .tfs */
int far pascal readInterruptCounts(int file);	/* 0FFD */
void far pascal removeInterrupt(int slot);	/* 11CF */
void far pascal addInterrupt(int number);	/* 123E */
int far watchedBy(int number);		/* 1292: its slot + 1, or 0 */
int far interruptsWatched(void);	/* 12C2 */
void far removeAllInterrupts(void);	/* 12C7 */
void far measureHooks(void);		/* 134C: how long the counting itself takes */

/* ---- INTWIN.C (ovr082) */
int far pascal openInterruptWindow(place *size);	/* 05C6: 0 when there is no memory for it; SIZE can be 0 */
void far pascal renewInterruptCounts(window *w);		/* 081F: the counts have changed */
void far watchUsualInterrupts(void);	/* 09CD: 10h, 16h and 21h, if there are none */
void far printInterrupts(window *w);	/* 0E0F */
extern char staleSums;		/* 70BCh: the sums and the greatest counts have to be found again */

/* ---- PRINT.C (ovr070) */
extern int printFailed;		/* 6D24h: writing has failed: nothing more is printed */
extern unsigned char printsGraphics;	/* 5F63h: 1: the printer has the characters of the IBM PC */
void far printLine(char *format, ...);	/* 01CC: a line that is as wide as the paper at most */
void far printText(char *line);		/* 0245: the same without a format */
int far paperColumns(void);		/* 0291 */
int far openPrinter(void);		/* 02DC: or the file. 0: no */
void far closePrinter(void);		/* 0299 */
int far printWindows(window *w);	/* 041D: the commands of the menus */
int far printModules(window *w);	/* 0428 */
int far choosePrinter(window *w);	/* 0434 */
int far choosePrintFile(window *w);	/* 044A */
char * far columnsText(void);		/* 048C */
char * far rowsText(void);		/* 04A8 */
char * far printerText(void);		/* 04C4 */
int far askPrintOptions(window *w);	/* 06B7 */

/* ---- OVERWIN.C (ovr081) */
int far pascal openOverlayWindow(place *size);	/* 0376 */
void far pascal noteOverlay(unsigned segment);	/* 0512: an overlay has come into memory */
void far startOverlayCounts(void);	/* 0542 */
void far forgetOverlays(void);		/* 0573: and closes the window */
void far pascal refreshOverlays(window *w);	/* 06A9 */
void far pascal writeOverlays(int file);	/* 06EA: into a file .tfs */
int far pascal readOverlays(int file);	/* 074A: 1 when something was wrong */
void far pascal printOverlays(window *w);	/* 09A4 */
extern char staleOverlays;		/* 709Ch */

/* ---- CALLWIN.C (ovr083, ovr084) */
int far pascal openCallersOf(place *size, int number);	/* 0198: at the area with this number, or 0 */
int far openCallers(place *size);	/* 0291 */
void far pascal printCallers(window *w);	/* 0323 */
void far noteAllCallers(void);		/* 0610: "Callers" was switched on: if no area notes them, all routines do now */
void far renewCallers(window *w);	/* 063B */
extern char staleCallers;		/* 70BEh */

/* ---- of other packages. The names of the variables are provisional; those of the clock and the settings are in P1.H, the texts of
   times in P2.H */
extern char filesTitle[];		/* DS:199F: "Files" */
extern char interruptsTitle[];		/* DS:1994: "Interrupts" */
extern char *settingTexts[];		/* DS:19FA: "Enabled", "Disabled" */
extern char printedTimeBars[];		/* DS:1356: by printsGraphics, as the next two */
extern char printedBars[];		/* DS:1358 */
extern char printedLines[];		/* DS:135A */

#define countRemotely	ovr127_05FF
#define stopRemotely	ovr127_061E
#define clearMonitorVector	seg015_0030
void far countRemotely(int number);			/* TDREMOTE hooks an interrupt */
void far stopRemotely(int number);
void far pascal clearMonitorVector(int number);		/* for setMonitorVector() */
void far readClockHere(void);				/* TIMER.C: as readClock(), but AL bit 0 is 1 when a tick of the timer waits */
#define printProfile	ovr079_10C3
#define printAreas	ovr075_0118
#define printModuleList	ovr072_0885
void far printProfile(window *w);			/* the Execution Profile window */
void far pascal printAreas(window *w);			/* the Areas window */
int far printModuleList(void);
extern char productText[], versionText[];	/* DS:09D2, DS:09E2: "Turbo Profiler ", "Version 1.11" */
extern char areasTitle[], profileTitle[], callersTitle[], overlaysTitle[];	/* DS:197D, DS:1975 ("Profile"), DS:1983, DS:198B */
#define showSourceAt	ovr074_020C
#define showAreaInSource	ovr074_03CE
#define showAreaInProfile	ovr079_0000
#define showInAreas	ovr077_03BB
void far pascal showSourceAt(sourcePlace *at, int flag);
int far pascal showAreaInSource(area far *a);
int far pascal showAreaInProfile(place *size, int number, int shown);
int far pascal showInAreas(address *at);
void far ovr077_0437(void);
void far pascal ovr077_05AB(char *name, address *at, char kind, char what);
void far ovr077_05DF(int what);
extern unsigned nameWidth;			/* DS:5F64: columns for the name of an area */
#define hexNumber	ovr086_0697
int far hexNumber(char *text);			/* 0 when another character is in it */

#endif
