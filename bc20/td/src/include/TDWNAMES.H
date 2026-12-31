/* TDWNAMES.H: other names for the linker, for Turbo Debugger for Windows of 2.0 only: 3.0's compiler does not go by the names.
   match: the compiler lists the names of an object by a sum made of a name's letters and length, and TLINK places the communal
   variables as it meets their names. So the order of the uninitialised data says something about each name, and these
   variables cannot have had the names that the sources use here. The names on the right fit the order; they are not
   Borland's, which are not known */
#ifndef TDWNAMES_H
#define TDWNAMES_H

#if defined(TDW) && !defined(BC30)
#define activeNode	activeTree
#define areaEmsHandle	keptEmsMemory
#define boxShows	messageType
#define boxState	boxMode
#define callersAX	biosFunction
#define charsToCompare	compareSize
#define codeAtExit	dosExit
#define colourSets	ourSets
#define currentClass	calledClass
#define dosActive	insideDos
#define dotWillDo	pointIs
#define dragging	dragNow
#define drawEverything	mustPaint
#define errorBoxRuns	errorRuns
#define errorCode	exceptionValue
#define foundMember	memberNamed
#define givenWindow	paneForWork
#define helpFile	manualStream
#define hintHeld	hintHeldNow
#define historyExists	stepsKept
#define historyInEms	undoEms
#define historyLast	lastHistory
#define lastNewValues	previousNewValues
#define lastProbe	entryProbe
#define leastElement	leastValue
#define levelDistance	levelIndent
#define lineAfter	sourceEnd
#define localsOfFrame	localsOfFrameValue
#define longAddress	longOperand
#define matchingNames	namesFound
#define mayShowList	mayListNames
#define memoryMissing	badRead
#define menuHasNext	menuAttached
#define moduleWhenTiled	tiledModule
#define namePosition	foundAt
#define nextLinePlace	nextPlace
#define numberOfLine	walkedCount
#define onlyType	typeIsAlone
#define openMenus	dropLevels
#define openingIcon	wakingIcon
#define parserTypes	parserList
#define programPsp	debuggeePsp
#define resizing	modeChanges
#define savedFpu	savedFpuArea
#define savedStackPointer	savedStackPointerNow
#define scratch		workText
#define searchKind	whatToSearch
#define secondColours	secondPalette
#define selectors	selectorsUsed
#define startPlace	mainAddress
#define statusToShow	statusLine
#define subjectCount	subjectTotal
#define symbolPageCount	emsOfSymbols
#define symbolsEms	pagesForNames
#define tableBlocks	firstOfTable
#define textAtColumn	leftOfText
#define textOfStart	expressionText
#define unusedLong	spareNumberHere
#define virtualList	virtualBases
#define waitRetrace	mustWait
#define wordsAreNames	wordNames
#define wordsKept	savedWordsKept
#endif

#endif
