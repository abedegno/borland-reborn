/* target: seg042 */
/* opts: -mm -O -d -Y -Z */
/* STEPDONE.C: what to do when the program reaches one of the points that LINESCAN.ASM has put into a line */
#include <dos.h>
#include "TD.H"
#include "A2.H"
#include "E1.H"
#include "A3.H"
#include "C1.H"
#include "E8.H"
#include "E3.H"

extern char lastPoint;			/* 9DBCh: the point whose instruction has run alone, or -1 */
#define NO_POINT	-1

int far pascal pointReached(int kind)
{
	int usesScreen = 0;
	int answer;

	lastPoint = NO_POINT;
	switch (kind) {
	case POINT_ES:
	case POINT_DS_ES:
		if (isScreenSegment(programRegs.es)) {
			usesScreen = 1;
			break;
		}
		if (kind == POINT_ES)
			break;
	case POINT_DS:
		if (!isScreenSegment(programRegs.ds))
			break;
	case POINT_CALL:
	case POINT_INT:
		usesScreen = 1;
		break;
	case POINT_AGAIN:
		if (startsPassed++ == 0) {
			if (kindAtStart != -1) {
				answer = pointReached(kindAtStart);
				if (answer == GO_RUN || answer == GO_STEP)
					break;
				return answer;
			}
			break;
		}
	case POINT_EXIT:
		findPlaceOnce();
		dropScanPoints();
		if (currentPlace.line == 0)
			return GO_ON;
		return currentPlace.line < 0;		/* GO_NEXT_LINE or GO_STOP */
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
		if (debugInfo.flags & DF_CPP && passThunk(&at, &unused)) {
			addExit(at.segment, at.offset);
			return GO_RUN;
		}
		if (inStub(programRegs.cs))
			behindStub(&programAt, 4);
		findPlaceOnce();
		if (currentPlace.line == 0) {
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
	if (currentPlace.line == 0) {
		if (kind == POINT_ODD) {
			runMode = RUN_FREELY;
			return GO_ON;
		}
		return GO_STOP;
	}
	return currentPlace.line < 0;
}

int far waitsForOverlay(void)
{
	int waits = lastPoint == POINT_FAR_CALL || lastPoint == POINT_ODD;

	lastPoint = NO_POINT;
	return waits;
}

long far pascal startOfLine(register unsigned segment, register unsigned offset, address far *to)
{
	sourcePlace place;
	address at;

	at.segment = segment;
	at.offset = offset;
	toStubAddress(&at);
	*to = at;
	if (placeOf(&at, &place) < 0) {
		place.line = -place.line;
		codeOfLine(&at, &place);
	}
	return (long)MK_FP(0, place.line);
}

long far pascal lineOfCall(register unsigned segment, register unsigned offset, address far *to)
{
	sourcePlace place;
	address at;

	at.segment = segment;
	at.offset = offset;
	toStubAddress(&at);
	*to = at;
	if (placeOf(&at, &place) < 0)
		place.line = 0;
	else if (isWindows() && place.line == 0 && loadSymbolsFor(segment) && placeOf(&at, &place) < 0)
		place.line = 0;
	return (long)MK_FP(0, place.line);
}
