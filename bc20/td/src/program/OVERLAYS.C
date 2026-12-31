/* target: ovr152 */
/* tprof: seg037 */
/* tdw: seg011_1204 */
/* td286: seg037 */
/* td286 bc30: seg039 */
/* opts: -mm -O -d -Y -Z */
/* tprof bc30: seg042 */
/* tdw bc30: seg012_15A0 */
/* tprofw bc30: seg033_0000 */
/* td bc30: ovr160 */
/* OVERLAYS.C: programs with overlays: from the segment that an overlay is loaded in to its stub, and back */
#include <dos.h>
#include "TARGET.H"
#include "SYMBOLS.H"
#include "DISASM.H"
#include "OVERLAYS.H"
#include "TOOLS.H"
#ifdef PROFILER
#include "OVERWIN.H"
#endif

#define NO_BACK_LINK	0xFF
#define INT_3F		0x3FCD		/* the instruction, as a word */
#define NE_SIGNATURE	0x454E		/* the tables of a Windows module begin with "NE" */
#define CS_PREFIX	0x2E
#define ENTRY_INT	5		/* offsets in an entry of a movable segment: INT 3Fh, a segment number and an offset, */
#define ENTRY_SEGMENT	7
#define ENTRY_OFFSET	8
#define FAR_JUMP_OFFSET	6		/* or, when it is loaded, a far jump */
#define FAR_JUMP_SEGMENT 8

#if !defined(TDW) || !defined(PROFILER)
#define KNOWS_STUB_LIST			/* Turbo Profiler for Windows does not look for the list of the stubs */
#endif

static unsigned lastLoadedSegment;	/* what codeToStubSegment() found the last time: the segment with the code */
static unsigned lastStub;		/* and its stub */
#ifdef KNOWS_STUB_LIST
static address firstStub;		/* where the list of stubs begins */
static address overlayList;		/* the program's variable with the address of the list of stubs; segment 0: none */
#endif

unsigned char backLink = NO_BACK_LINK;	/* where in the paragraph before the code its stub is noted */
unsigned overlayInstruction = INT_3F;

#define inCase(exact, small)	(!nameCase ? exact : small)

int far pascal inStub(unsigned segment)
{
	address at;

	if (withOverlays && segment < SCREEN_MEMORY && segment >= programPsp) {
		at.segment = segment;
		at.offset = 0;
		if (readWord(&at) == overlayInstruction)
			return 1;
	}
	return 0;
}

/* from the stub to the segment the overlay is in; 0 when it is not loaded */
static int far pascal loadedSegment(unsigned *segment)
{
	address at;

	at.segment = *segment;
	at.offset = STUB_LOADED;
	return (*segment = readWord(&at)) == 0 ? 0 : 1;
}

/* the same for any segment; 0 only for an overlay that is not loaded */
int far pascal adjustSegment(unsigned *segment)
{
	return inStub(*segment) ? loadedSegment(segment) : 1;
}

/* comparison for findFirst(): code of S, which is an overlay that is loaded, is AT; AT gets the segment of ... */
int far pascal compareInOverlayCode(address *at, segmentRecord far *s)
{
	address limit;
	int order = 1;

	limit.segment = s->segment;
	limit.offset = s->offset;
	if (s->length && inStub(limit.segment) && loadedSegment(&limit.segment)
	    && (order = compareAddresses(at, &limit)) == 1) {
		limit.offset = s->offset + s->length - 1;
		if ((order = compareAddresses(at, &limit)) != 1) {
			at->offset += (limit.segment - at->segment) << 4;	/* bug (read, not run): the wrong sign */
			at->segment = limit.segment;
			order = 0;
		}
	}
	return order;
}

/* from the segment that an overlay is in to its stub; the others are left as they are */
void far pascal codeToStubSegment(address *at)
{
	if (withOverlays == 0)
		return;
	if (backLink != NO_BACK_LINK) {
		address link;
		unsigned segment;

		link.segment = at->segment - 1;
		link.offset = backLink;
		segment = link.segment = readWord(&link);
		if (inStub(segment) && loadedSegment(&segment) && at->segment == segment) {
			lastLoadedSegment = at->segment;
			lastStub = at->segment = link.segment;
		}
		return;
	}
	if (at->segment == lastLoadedSegment) {
		unsigned segment;

		if (inStub(segment = lastStub) && loadedSegment(&segment) && segment == lastLoadedSegment) {
			at->segment = lastStub;
			return;
		}
	}
#ifdef KNOWS_STUB_LIST
	/* match: in TDW, which is compiled with -v, equal ends of two blocks become one only when neither is in a block with variables */
	if (overlayList.segment && at->segment) {
		if (!firstStub.segment)
			readBlock(&firstStub, &overlayList, sizeof(address));
		if (!firstStub.segment)
			return;
		{
			address stub, next;

			next = firstStub;
			for (;;) {
				stub.offset = 0;
				stub.segment = readWord(&next);
#if defined(BC30) && !defined(TD286)
				if (readWord(&stub) == overlayInstruction) {
					stub.offset = STUB_LOADED;
					if (readWord(&stub) == at->segment) {
						lastLoadedSegment = at->segment;
						lastStub = at->segment = stub.segment;
						return;
					}
					next.offset += 2;
				} else {
					lastStub = lastLoadedSegment = at->segment;
					break;
				}
			}
		}
#else
				if (readWord(&stub) != overlayInstruction)
					break;
				stub.offset = STUB_LOADED;
				if (readWord(&stub) == at->segment) {
					lastLoadedSegment = at->segment;
					lastStub = at->segment = stub.segment;
					return;
				}
				next.offset += 2;
			}
		}
		lastStub = lastLoadedSegment = at->segment;
#endif
	} else
#endif
	{
		{
			segmentRecord far *s;

			s = findFirst(at, (char far *)codeSegmentNumber(1), headerOfSymbols.segments, sizeof(segmentRecord),
				(comparison)compareInOverlayCode);
			if (s) {
				lastLoadedSegment = at->segment;
				lastStub = at->segment = s->segment;
				return;
			}
		}
		lastStub = lastLoadedSegment = at->segment;
	}
}

/* the address with the segment of the stub, unless the overlay is not loaded */
void far pascal toStubAddress(address *at)
{
	address a;

	a = *at;
	if (adjustSegment(&a.segment)) {
		codeToStubSegment(&a);
		*at = a;
	}
}

/* HOOK is the address of the overlay manager's pointer for debuggers */
static void near pascal hookManager(address *hook)
{
	withOverlays = 1;
#if defined(BC30) && !defined(TD286)
	target->hookOverlays(headerOfSymbols.hook = MK_FP(hook->segment, hook->offset));
#else
	target->hookOverlays(headerOfSymbols.hook = *(void far **)hook);
#endif
#if defined(PROFILER) && !defined(BC30)
	zeroTheOverlayCounts();
#endif
}

/* target->hookOverlays for a program here. TD286.EXE has it too, but uses the one in REALPART.C */
#ifdef TD286
#define plantHookHere	plantHookDirectly
#endif
#if !defined(TDW) || !defined(BC30)		/* EMPTY.C: from 3.0 on Turbo Debugger for Windows has none */
void far pascal plantHookHere(void far *hook)
{
	*(void far * far *)headerOfSymbols.hook = overlayHook;
}
#endif

/* find out from the names of a new program whether it has overlays, and where its data is */
void far lookForOverlayNames(void)
{
	address at;

#if defined(BC30) && !defined(TD286)
#ifndef PROFILER
	watchOwlDispatch();
#endif
#endif
	if (symbolTable->units) {
#ifdef PROFILER
		if (lookInSystemUnit(&at, "OVRDEBUGPTR") != UNKNOWN_TYPE && (headerOfSymbols.flags & DF_OVERLAYS))
			hookManager(&at);
#else
		if (lookInSystemUnit(&at, "OVRDEBUGPTR") != UNKNOWN_TYPE) {
			staticsOfProgram = at.segment;
			if (headerOfSymbols.flags & DF_OVERLAYS)
				hookManager(&at);
		} else if (lookInSystemUnit(&at, "INOUTRES") != UNKNOWN_TYPE)
			staticsOfProgram = at.segment;
#endif
		return;
	}
	if (debugExtra.classes && findGlobalSymbolNamed(&at, "__psp", 0) != UNKNOWN_TYPE)
		staticsOfProgram = at.segment;
	if (findGlobalSymbolNamed(&at, inCase("__ovrHook__", "__ovrhook__"), 0) != UNKNOWN_TYPE) {
		hookManager(&at);
		if (findGlobalSymbolNamed(&at, inCase("__ovrTrap__", "__ovrtrap__"), 0) != UNKNOWN_TYPE)
			overlayInstruction = readWord(&at);
#ifdef KNOWS_STUB_LIST
		if (findGlobalSymbolNamed(&overlayList, inCase("_ovrSegList_", "_ovrseglist_"), 0) != UNKNOWN_TYPE)
			readBlock(&firstStub, &overlayList, sizeof(address));
		else
			overlayList.segment = 0;
#endif
		if (findGlobalSymbolNamed(&at, inCase("__ovrBackLink__", "__ovrbacklink__"), 0) != UNKNOWN_TYPE)
			backLink = readByte(&at);
		else
			backLink = NO_BACK_LINK;
	} else if (findGlobalSymbolNamed(&at, inCase("_ovrHook_", "_ovrhook_"), 0) != UNKNOWN_TYPE) {
		hookManager(&at);
		if (findGlobalSymbolNamed(&at, inCase("_ovrTrap_", "_ovrtrap_"), 0) != UNKNOWN_TYPE)
			overlayInstruction = readWord(&at);
#ifdef KNOWS_STUB_LIST
		if (findGlobalSymbolNamed(&overlayList, inCase("_ovrSegList_", "_ovrseglist_"), 0) != UNKNOWN_TYPE)
			readBlock(&firstStub, &overlayList, sizeof(address));
		else
			overlayList.segment = 0;
#endif
		if (findGlobalSymbolNamed(&at, inCase("_ovrBackLink_", "_ovrbacklink_"), 0) != UNKNOWN_TYPE)
			backLink = readByte(&at);
		else
			backLink = NO_BACK_LINK;
	}
}

#ifdef PROFILER
/* only whether the program has overlays: for the time when it is not loaded yet, but its symbols are */
void far findOverlays(void)
{
	address at;

	if (symbolTable->units) {
		if (lookInSystemUnit(&at, "OVRDEBUGPTR") != UNKNOWN_TYPE && (headerOfSymbols.flags & DF_OVERLAYS))
			withOverlays = 1;
	} else if (findGlobalSymbolNamed(&at, inCase("__ovrHook__", "__ovrhook__"), 0) != UNKNOWN_TYPE)
		withOverlays = 1;
	else if (findGlobalSymbolNamed(&at, inCase("_ovrHook_", "_ovrhook_"), 0) != UNKNOWN_TYPE)
		withOverlays = 1;
}
#endif

/* the offset that the stub of AT keeps at STUB_RETURN */
void far stubCodeOffset(address *at)
{
	at->offset = STUB_RETURN;
	at->offset = readWord(at);
}

#ifndef TD286
#if !defined(PROFILER) || defined(BC30)
#define HAS_WINDOWS_MODULES		/* their entry tables stand between a call and the function */
#endif
#endif
#ifdef HAS_WINDOWS_MODULES
/* AT is in the entry table of a Windows module, at an entry for a segment that can be moved */
int far atMovableEntry(address *at)
{
	return windowsProgram && wordAt(at->segment, 0) == NE_SIGNATURE && readByte(at) == CS_PREFIX;
}
#endif

/* AT is where a call goes to: change it to the function itself when that is only a stub or an entry */
#ifndef HAS_WINDOWS_MODULES
void far pascal behindStub(address *at, int flow)
{
#else
void far pascal behindStub(address *at, int flow)
{
	unsigned entry;

	if (flow == FLOW_CALL && atMovableEntry(at)) {
		entry = at->offset;
		if (wordAt(at->segment, at->offset + ENTRY_INT) == INT_3F) {
			at->offset = wordAt(at->segment, entry + ENTRY_OFFSET);
			at->segment = windowsProgram ? selectors[(unsigned char)byteAt(at->segment, entry + ENTRY_SEGMENT)]
				: (unsigned char)byteAt(at->segment, entry + ENTRY_SEGMENT);
		} else {
			at->offset = wordAt(at->segment, entry + FAR_JUMP_OFFSET);
			at->segment = wordAt(at->segment, entry + FAR_JUMP_SEGMENT);
		}
	} else
#endif
	if (flow == FLOW_CALL && inStub(at->segment)) {
		if (readWord(at) == overlayInstruction)
			at->offset += 2;
		else
			at->offset++;
		at->offset = readWord(at);
	} else
		toStubAddress(at);
}
