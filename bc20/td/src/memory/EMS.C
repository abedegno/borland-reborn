/* target: seg005 */
/* tprof: seg025 */
/* tdw: seg023_0000 */
/* td286: seg076 */
/* td286 bc30: seg080 */
/* td286 opts: -r- -TjNOSMART */
/* opts: -mm -O -d -Y -Z -r- -B */
/* tprof bc30: seg030 */
/* tdw bc30: seg028_0000 */
/* tprofw bc30: seg022_1BE0 */
/* td bc30: seg005 */
/* EMS.C: expanded memory for the symbol table, for what windows cover and for the execution history */
#include <dos.h>
#include "EMS.H"
#include "REMOTE.H"
#ifdef TD286
#include "PROTECT.H"
#endif
#include "TOOLS.H"

#define DOS		0x21
#define DOS_GET_VECTOR	0x35
#define DEVICE_NAME	10		/* offset in the header of a device */
#define DEVICE_NAME_LENGTH 8
#define EMS		0x67
/* functions of the EMS driver, in AH; in AH it returns 0 or an error */
#define EMS_FRAME	0x41		/* the segment of the page frame in BX */
#define EMS_PAGES	0x42		/* how many pages are free, in BX */
#define EMS_ALLOCATE	0x43		/* BX pages; the handle in DX */
#define EMS_MAP		0x44		/* page BX of handle DX to page AL of the frame */
#define EMS_FREE	0x45
#define EMS_SAVEMAP	0x47
#define EMS_RESTOREMAP	0x48
#define EMS_ALLHANDLES	0x4D		/* fills a table at ES:DI, and gives the number of handles in BX */

/* functions of TD386, in BX */
#define MONITOR_HASEMS	0x29		/* AX: TD386 looks after the page frame itself */
#define MONITOR_SAVEMAP	0x2A
#define MONITOR_RESTOREMAP 0x2B

/* match: the compiler puts these in the order of a sum over their names */
int ownPages;				/* pages that the debugger has */
int td386HandlesEmsPages;		/* answer to MONITOR_HASEMS */
int usedEms;			/* pages that were in use when the debugger started */
int emsDriverPresent;
int areaEmsHandle;			/* the handle for what windows cover; the page map is kept under it too */
int undoEmsHandle;			/* the handle for the execution history. Turbo Profiler has it, but never uses it */
unsigned emsSegment;			/* segment of the page frame, 0 without EMS */
int symbolsEms;				/* the handle for the symbol table */

#ifdef TD286
#define EMS_CALL	callDriver()
unsigned emsFrame;			/* the segment of the page frame; emsSegment is a selector for it */
realRegisters driverRegisters;

/* the EMS driver is a real-mode program */
static void near callDriver(void)
{
	driverRegisters.ax = _AX;
	driverRegisters.bx = _BX;
	driverRegisters.dx = _DX;
	driverRegisters.di = _DI;
	driverRegisters.es = _ES;
	_DX = (unsigned)&driverRegisters;
	_BX = sizeof(driverRegisters);
	_AX = REAL_INTERRUPT << 8 | EMS;
	geninterrupt(DOS);
	_AX = driverRegisters.ax;
	_BX = driverRegisters.bx;
	_DX = driverRegisters.dx;
}

int far findEms(void)
{
	return real->emsPresent;
}

/* pages that all programs have together */
int far emsPagesInUse(void)
{
	return realEmsPagesInUse();
}
#else
#define EMS_CALL	geninterrupt(EMS)

/* look for an EMS driver by the name in the header of its device, which is in the segment of its interrupt */
int far findEms(void)
{
#ifdef TDW
	return 0;			/* the debugger does not use it under Windows, so nothing below does anything there */
#else
	asm	push	di
	asm	push	si
	if (monitorRuns) {
		_BX = MONITOR_HASEMS;
		geninterrupt(MONITOR);
		td386HandlesEmsPages = _AX;
	}
	asm	mov	ah, DOS_GET_VECTOR
	asm	mov	al, EMS
	asm	int	DOS
	asm	mov	di, DEVICE_NAME
	asm	lea	si, DGROUP:emsDevice
	asm	mov	cx, DEVICE_NAME_LENGTH
	asm	cld
	asm	repe	cmpsb
	asm	jne	none
	asm	mov	ax, 1
	asm	jmp	found
none:
	asm	mov	ax, 0
found:
	asm	pop	si
	asm	pop	di
	return (emsDriverPresent = _AX) | td386HandlesEmsPages;
#endif
}

/* pages that all programs have together */
int far emsPagesInUse(void)
{
	struct emsHandle *h;
	int count;
	int pages;
	struct emsHandle handles[255];

	h = handles;
	pages = 0;
	if (emsDriverPresent == 0)
		return 0;
	asm	mov	ax, ds
	asm	mov	es, ax
	asm	lea	di, handles
	asm	mov	ah, EMS_ALLHANDLES
	asm	int	EMS
	if (_AH)
		emsError();
	asm	mov	count, bx
	while (count--) {
		asm	mov	bx, h
		asm	mov	ax, [bx + 2]		/* its pages */
		asm	add	pages, ax
		asm	add	h, 4
	}
	return pages;
}
#endif

void far startEms(void)
{
	if (findEms()) {
		_AH = EMS_FRAME;
		EMS_CALL;
		if (_AH)
			emsError();
#ifdef TD286
		emsFrame = _BX;
		_BX = selectorFor(emsFrame);
#endif
		emsSegment = _BX;
		usedEms = emsPagesInUse();
	} else
		useEms = 0;
}

int far emsPagesFree(void)
{
	asm	mov	ah, EMS_PAGES
	EMS_CALL;
	asm	or	ah, ah
	asm	je	known
	asm	mov	bx, 0
known:
	return _BX;
}

static int near pascal allocateEms(int pages, int *handle)
{
	if (emsPagesFree() >= pages) {
		asm	mov	ah, EMS_ALLOCATE
		asm	mov	bx, pages
		EMS_CALL;
		if (_AH == 0) {
			*handle = _DX;
			ownPages += pages;
			return 1;
		}
	}
	return 0;
}

/* the three that follow return 0 when the pages cannot be had; ordinary memory is used then */
int far pascal emsForSymbols(int pages)
{
	freeSymbolsEms();
	if (pages && useEms)
		symbolsInEms = allocateEms(symbolPageCount = pages, &symbolsEms);
	return symbolsInEms;
}

int far pascal emsForSavedAreas(int pages)
{
	if (pages && useEms)
		savesInEms = allocateEms(pages, &areaEmsHandle);
	if (!savesInEms)
		useEms = 0;
	else
		saveEmsMap();
	return savesInEms;
}

#ifndef PROFILER
int far pascal emsForHistory(int pages)
{
	if (pages && useEms)
		historyInEms = allocateEms(pages, &undoEmsHandle);
	if (historyInEms == 0)
		useEms = 0;
	else
		saveEmsMap();
	return historyInEms;
}
#endif

/* keep which pages the program has in the frame, before the debugger uses it */
void far saveEmsMap(void)
{
#ifndef TDW
	if (td386HandlesEmsPages) {
		_BX = MONITOR_SAVEMAP;
		geninterrupt(MONITOR);
		forgetSymbolPage();
	} else if (useEms && !linkOpen) {
		asm	mov	ah, EMS_SAVEMAP		/* match: with _AH and _DX Turbo C 2.01 joins the two calls */
		asm	mov	dx, areaEmsHandle
		EMS_CALL;
		forgetSymbolPage();
	}
#endif
}

void far restoreEmsMap(void)
{
#ifndef TDW
	if (td386HandlesEmsPages) {
		_BX = MONITOR_RESTOREMAP;
		geninterrupt(MONITOR);
	} else if (savesInEms && !linkOpen) {
		_AH = EMS_RESTOREMAP;
		_DX = areaEmsHandle;
		EMS_CALL;
	}
#endif
}

/* put PAGE of the handle, which has PAGES of them, at place FRAMEPAGE of the frame */
void far pascal mapPage(int handle, unsigned page, char framePage, unsigned char pages)
{
	if (pages > page) {
		_DX = handle;
		_BX = page;
		_AL = framePage;
		_AH = EMS_MAP;
		EMS_CALL;
		if (_AH)
			emsError();
	}
}

void far pascal freeEms(int handle, int ofProgram)
{
	if (emsDriverPresent == 0 && ofProgram)
		_AH = 5;		/* not known: no function of EMS, whose numbers begin at 40h. 45h may be meant */
	else
		_AH = EMS_FREE;
	_DX = handle;
	EMS_CALL;
	if (_AH)
		fatal("EMSfreehandle failed: %d", _AH);
}

void far freeSymbolsEms(void)
{
	if (symbolsInEms) {
		ownPages -= symbolPageCount;
		symbolsInEms = 0;
		freeEms(symbolsEms, 0);
	}
}

#ifndef PROFILER
void far freeHistoryEms(void)
{
	if (historyInEms) {
		historyInEms = 0;
		restoreEmsMap();
		freeEms(undoEmsHandle, 0);
	}
}
#endif

void far freeSavedAreasEms(void)
{
	if (savesInEms) {
		restoreEmsMap();
		savesInEms = 0;
		freeEms(areaEmsHandle, 0);
	}
}
