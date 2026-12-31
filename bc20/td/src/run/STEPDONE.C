/* target: seg042 */
/* td286: seg004 */
/* td286 bc30: seg004 */
/* tdw: seg033_02EC */
/* opts: -mm -O -d -Y -Z */
/* tdw bc30: seg042_0502 */
/* td bc30: seg042 */
/* STEPDONE.C: what to do when the program reaches one of the points that LINESCAN.ASM has put into a line */
#include <dos.h>
#include "RUN.H"
#include "LINESCAN.H"
#include "CLASSES.H"
#include "OVERLAYS.H"
#include "TOOLS.H"

/* variables that the headers declare */
char originalKind, startsPassed;

/* the answer to LINESCAN.ASM: the line in AX, and 0 in DX. match: no expression gives this order in Turbo C 2.01 */
#ifdef TD286
#define ANSWER_LINE(line)	_DX = 0; _AX = line
#else
#define ANSWER_LINE(line)	return (long)MK_FP(0, line)
#endif

static char lastPoint;			/* the point whose instruction has run alone, or -1 */
#define NO_POINT	-1

int far pascal pointReached(int kind)
{
	int usesScreen = 0;

	lastPoint = NO_POINT;
	switch (kind) {
	case POINT_ES:
	case POINT_DS_ES:
		if (isScreenSegment(regsOfDebuggee.es)) {
			usesScreen = 1;
			break;
		}
		if (kind == POINT_ES)
			break;
	case POINT_DS:
		if (!isScreenSegment(regsOfDebuggee.ds))
			break;
	case POINT_CALL:
	case POINT_INT:
		usesScreen = 1;
		break;
	case POINT_AGAIN:
		if (startsPassed++ == 0) {
			if (originalKind != -1) {
				int answer;

				answer = pointReached(originalKind);
				if (answer == GO_RUN || answer == GO_STEP)
					break;
				return answer;
			}
			break;
		}
	case POINT_EXIT:
		findPlaceOnce();
		dropScanPoints();
		if (programPlace.line == 0)
			return GO_ON;
		return programPlace.line < 0;		/* GO_NEXT_LINE or GO_STOP */
	}
	if (usesScreen) {
		giveScreen();
		allowScreen();
		return GO_RUN;
	}
	takeScanPoint();
	return GO_STEP;
}

int far pascal pointPassed(int kind)
{
	address at;
	int unused;

	if ((lastPoint = kind) > POINT_DS_ES)
		putScanPoint();
	switch (kind) {
	case POINT_DS:
	case POINT_ES:
	case POINT_DS_ES:
	case POINT_CALL:
	case POINT_INT:
	case POINT_EXIT:
	case POINT_AGAIN:
		return GO_RUN;
	case POINT_FAR_JUMP:
		if (isInLine(programAt.segment, programAt.offset))
			return GO_SCAN;
	case POINT_FAR_CALL:
		at = programAt;
		if (headerOfSymbols.flags & DF_CPP && passThunk(&at, &unused)) {
			addExit(at.segment, at.offset);
			return GO_RUN;
		}
		if (inStub(regsOfDebuggee.cs))
			behindStub(&programAt, 4);
		findPlaceOnce();
		if (programPlace.line == 0) {
			giveScreen();
			allowScreen();
			return GO_RUN;
		}
	case POINT_ODD:
		if (readWord(&programCounter) == overlayInstruction)
			return GO_ON;
		programCounter.offset = programAt.offset;
		findPlaceOnce();
		dropScanPoints();
	}
	if (programPlace.line == 0) {
		if (kind == POINT_ODD) {
			resumeManner = RUN_FREELY;
			return GO_ON;
		}
		return GO_STOP;
	}
	return programPlace.line < 0;
}

int far waitsForOverlay(void)
{
	int waits = lastPoint == POINT_FAR_CALL || lastPoint == POINT_ODD;

	lastPoint = NO_POINT;
	return waits;
}

long far pascal startOfLine(unsigned segment, unsigned offset, address far *to)
{
	sourcePlace place;
	address at;
#ifdef BC30
	unsigned start;
#endif

	at.segment = segment;
	at.offset = offset;
	toStubAddress(&at);
	*to = at;
#ifdef BC30
	start = to->offset;
	if (placeOf(&at, &place, &start) < 0)
		place.line = -place.line;
	to->offset = start;
#else
	if (PLACE_OF(&at, &place) < 0) {
		place.line = -place.line;
		POSITION_OF(&at, &place);
	}
#endif
	ANSWER_LINE(place.line);
}

long far pascal lineOfCall(unsigned segment, unsigned offset, address far *to)
{
	sourcePlace place;
	address at;

	at.segment = segment;
	at.offset = offset;
	toStubAddress(&at);
	*to = at;
	if (PLACE_OF(&at, &place) < 0)
		place.line = 0;
#ifndef TD286
	else if (isWindows() && place.line == 0 && loadSymbolsFor(segment) && PLACE_OF(&at, &place) < 0)
		place.line = 0;
#endif
	ANSWER_LINE(place.line);
}
