/* target: seg005 */
/* tprof: seg025 */
/* tdw: seg023_0000 */
/* opts: -mm -O -d -Y -Z -r- -B */
/* EMS.C: expanded memory for the symbol table, for what windows cover and for the execution history */
#include <dos.h>
#include "EMS.H"
#include "REMOTE.H"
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
int emsUsed;				/* pages that the debugger has */
int monitorMapsEms;				/* answer to MONITOR_HASEMS */
int firstEms;			/* pages that were in use when the debugger started */
int emsFound;
int savedEms;				/* the handle for what windows cover; the page map is kept under it too */
int historyEms;				/* the handle for the execution history. Turbo Profiler has it, but never uses it */
unsigned emsSegment;			/* segment of the page frame, 0 without EMS */
int symbolsEms;				/* the handle for the symbol table */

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
		monitorMapsEms = _AX;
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
	return (emsFound = _AX) | monitorMapsEms;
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
	if (emsFound == 0)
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

void far startEms(void)
{
	if (findEms()) {
		_AH = EMS_FRAME;
		geninterrupt(EMS);
		if (_AH)
			emsError();
		emsSegment = _BX;
		firstEms = emsPagesInUse();
	} else
		useEms = 0;
}

int far emsPagesFree(void)
{
	asm	mov	ah, EMS_PAGES
	asm	int	EMS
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
		asm	int	EMS
		if (_AH == 0) {
			*handle = _DX;
			emsUsed += pages;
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
		savesInEms = allocateEms(pages, &savedEms);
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
		historyInEms = allocateEms(pages, &historyEms);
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
	if (monitorMapsEms) {
		_BX = MONITOR_SAVEMAP;
		geninterrupt(MONITOR);
	} else if (useEms && !linkOpen) {
		_AH = EMS_SAVEMAP;
		_DX = savedEms;
		geninterrupt(EMS);
	} else
		return;
	forgetSymbolPage();
#endif
}

void far restoreEmsMap(void)
{
#ifndef TDW
	if (monitorMapsEms) {
		_BX = MONITOR_RESTOREMAP;
		geninterrupt(MONITOR);
	} else if (savesInEms && !linkOpen) {
		_AH = EMS_RESTOREMAP;
		_DX = savedEms;
		geninterrupt(EMS);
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
		geninterrupt(EMS);
		if (_AH)
			emsError();
	}
}

void far pascal freeEms(int handle, int ofProgram)
{
	if (emsFound == 0 && ofProgram)
		_AH = 5;		/* not known: no function of EMS, whose numbers begin at 40h. 45h may be meant */
	else
		_AH = EMS_FREE;
	_DX = handle;
	geninterrupt(EMS);
	if (_AH)
		fatal("EMSfreehandle failed: %d", _AH);
}

void far freeSymbolsEms(void)
{
	if (symbolsInEms) {
		emsUsed -= symbolPageCount;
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
		freeEms(historyEms, 0);
	}
}
#endif

void far freeSavedAreasEms(void)
{
	if (savesInEms) {
		restoreEmsMap();
		savesInEms = 0;
		freeEms(savedEms, 0);
	}
}
