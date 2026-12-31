/* data: seg191-seg304 */
/* tdw data: seg044_0000 */
/* tdw bc30 data: seg093_0000 */
/* tdw bc30 behind: STRINGS */
/* tdw opts: -mm -2 -WS -O -d -Z -v -Fc -zEMESSAGES */
/* opts: -mm -O -d -Y -Z */
/* ERRTEXT.C: the error messages, and the titles of the boxes that ask for something. Each text is a far variable, so it gets a
   segment of its own and takes no room in DGROUP. Code names a message by its number in errors[] or headings[]. */
#include "MESSAGES.H"
#include "TEXTS.H"

/* MSGTEXT.C has these, because its tables use them as well */
/* `far' belongs to one name only: with it in front of the list the linker would look for the others in DGROUP */
extern char TEXT_FAR pickSymbolName[], TEXT_FAR noPreviousSearch[], TEXT_FAR searchNotFound[], TEXT_FAR noProgramLoaded[],
	TEXT_FAR enterSearchBytes[];

/* near texts, which other files use too */
extern char enterConditionText[];	/* "Enter expression for conditional breakpoint" */

/* those that the tables have more than once, or not in this order */
char TEXT_FAR enterAddressAndCount[] = "Enter memory address, count";
char TEXT_FAR videoModeNotAvailable[] = "Video mode not available";
char TEXT_FAR unexpectedEndOfLine[] = "Unexpected end of line";
char TEXT_FAR extraInput[] = "Extra input after expression";
char TEXT_FAR closingBracketExpected[] = "']' expected";
char TEXT_FAR invalidOperandS[] = "Invalid operand(s)";
char TEXT_FAR invalidCombination[] = "Invalid operator/data combination";
char TEXT_FAR enterAddressToGoTo[] = "Enter address to position to";

/* errors */
char TEXT_FAR invalidInstructionMnemonic[] = "Invalid instruction mnemonic";
#ifndef BC30
char TEXT_FAR invalidSeparator[] = "Invalid operand separator";
#endif
char TEXT_FAR notWithThisOperator[] = "Register cannot be used with this operator";
#ifndef BC30
char TEXT_FAR sameRegisterTwice[] = "Can't use same register twice";
#endif
char TEXT_FAR badAddressRegister[] = "Invalid register in address expression";
char TEXT_FAR registerOrDisplacementExpected[] = "Register or displacement expected";
char TEXT_FAR badAddressRegisters[] = "Invalid register combination in address expression";
#ifndef BC30
char TEXT_FAR invalidFarDataAddress[] = "Invalid FARDATA address";
#endif
char TEXT_FAR moreThanOneOverride[] = "Can't have more than one segment override";
char TEXT_FAR invalidRegister[] = "Invalid register";
char TEXT_FAR invalidSymbolInOperand[] = "Invalid symbol in operand";
char TEXT_FAR onlyOneOperandSizeAllowed[] = "Only one operand size allowed";
char TEXT_FAR unknownOperandSize[] = "Operand size unknown";
char TEXT_FAR immediateOutOfRange[] = "Immediate operand out of range";
char TEXT_FAR destinationTooFar[] = "Destination too far away";
char TEXT_FAR invalidInstruction[] = "Invalid instruction";
#ifdef BC30
char TEXT_FAR cannotBreakAtAddress[] = "Can't set a breakpoint at this location";
#else
char TEXT_FAR cannotBreakAtAddress[] = "Can't set a breakpoint at this address";
#endif
char TEXT_FAR invalidPassCount[] = "Invalid passcount entered";
char TEXT_FAR errorReadingBlock[] = "Error reading block into memory";
char TEXT_FAR errorWritingBlock[] = "Error writing block to disk";
char TEXT_FAR countTooLarge[] = "Count value too large";
char TEXT_FAR overlayNotLoaded[] = "Overlay not loaded";
char TEXT_FAR errorOpeningFile[] = "Error opening file %s";
char TEXT_FAR errorWritingLogFile[] = "Error writing log file %s";
char TEXT_FAR alreadyLogging[] = "Already logging to a file";
char TEXT_FAR sourceFileNotFound[] = "Source file %s not found";
char TEXT_FAR noLineNumbers[] = "No modules have line number information";
char TEXT_FAR noCoprocessorFound[] = "No coprocessor or emulator installed";
char TEXT_FAR errorWritingFile[] = "Error writing to file";
char TEXT_FAR pathNotFound[] = "Path not found";
char TEXT_FAR reloadForArguments[] = "Reload program so arguments take effect?";
char TEXT_FAR unterminatedString[] = "Unterminated string";
char TEXT_FAR invalidCharacterConstant[] = "Invalid character constant";
char TEXT_FAR unknownCharacter[] = "Unknown character";
char TEXT_FAR operandMustBeInMemory[] = "Operand must be memory location";
char TEXT_FAR expressionTooComplex[] = "Expression too complex";
char TEXT_FAR symbolNotFound[] = "Symbol not found";
#ifdef BC30
char TEXT_FAR variableNotAvailable[] = "Variable not available";
#endif
char TEXT_FAR noTypeForSymbol[] = "No type information for this symbol";
char TEXT_FAR keywordNotSymbol[] = "Keyword not a symbol";
char TEXT_FAR closingParenthesisExpected[] = "')' expected";
char TEXT_FAR unknownSymbol[] = "Unknown symbol";
char TEXT_FAR invalidArgumentList[] = "Invalid argument list";
char TEXT_FAR notAFunctionName[] = "Not a function name";
char TEXT_FAR invalidFunctionParameters[] = "Invalid function parameter(s)";
char TEXT_FAR leftSideNotARecord[] = "Left side not a record, structure or union";
char TEXT_FAR notARecordMember[] = "Not a record, structure or union member";
char TEXT_FAR unknownRecordName[] = "Unknown record, structure or union name";
char TEXT_FAR invalidTypeCast[] = "Invalid type cast";
char TEXT_FAR colonExpected[] = "':' expected";
char TEXT_FAR syntaxErrorText[] = "Syntax error";
char TEXT_FAR divideByZero[] = "Divide by zero";
char TEXT_FAR inactiveScope[] = "Cannot access an inactive scope";
char TEXT_FAR initializationNotComplete[] = "Initialization not complete";
char TEXT_FAR ambiguousSymbolName[] = "Ambiguous symbol name";
char TEXT_FAR valueOutOfRange[] = "Value out of range";
char TEXT_FAR sideEffectsNotPermitted[] = "Expression with side effects not permitted";
char TEXT_FAR illegalCall[] = "Illegal procedure or function call";
char TEXT_FAR constructorsNotCallable[] = "Constructors and destructors cannot be called";
char TEXT_FAR invalidFormatString[] = "Invalid format string";
char TEXT_FAR invalidValueEntered[] = "Invalid value entered";
char TEXT_FAR noHardwareDebugging[] = "No hardware debugging available";
char TEXT_FAR noMoreHardwareBreakpoints[] = "Can't set any more hardware breakpoints";
char TEXT_FAR notAHardwareBreakpoint[] = "Can't set that sort of hardware breakpoint";
char TEXT_FAR noConditionInHardware[] = "Can't set hardware condition on this breakpoint";
char TEXT_FAR noClassesInProgram[] = "Program has no objects or classes";
#ifndef TDW				/* Turbo Debugger for Windows has no messages about staying resident */
char TEXT_FAR cannotGoResidentYet[] = "Can't go resident until user program terminates";
char TEXT_FAR notWhenDebuggerResident[] = "Can't do this when Turbo Debugger is resident";
char TEXT_FAR notWhenProgramResident[] = "Can't do this when user program is resident";
#endif
#ifndef TD286				/* it does not know the programs of Windows */
char TEXT_FAR invalidWindowHandle[] = "Invalid window handle";
#ifndef BC30				/* from 3.0 on MSGTEXT.C has them */
char TEXT_FAR dllAlreadyInList[] = "DLL already in list";
char TEXT_FAR dllNotLoaded[] = "DLL not loaded";
#endif
#endif

/* titles */
char TEXT_FAR enterSearchInstruction[] = "Enter search instruction or bytes";
char TEXT_FAR enterNewData[] = "Enter new data bytes";
char TEXT_FAR enterInstruction[] = "Enter instruction to assemble";
char TEXT_FAR enterNewValue[] = "Enter new value";
char TEXT_FAR enterPortNumber[] = "Enter port number";
char TEXT_FAR enterPortAndValue[] = "Enter port number, value to output";
char TEXT_FAR enterSourceAndDestination[] = "Enter source address, destination, count";
char TEXT_FAR enterFillRange[] = "Enter address, count, byte value";
char TEXT_FAR enterReadFileName[] = "Enter read file name";
char TEXT_FAR enterWriteFileName[] = "Enter write file name";
char TEXT_FAR enterFileToView[] = "Enter name of file to view";
char TEXT_FAR enterLogFileName[] = "Enter log file name";
char TEXT_FAR enterLogComment[] = "Enter comment to add to end of log";
char TEXT_FAR pickModuleTitle[] = "Pick a module";
char TEXT_FAR pickSourceTitle[] = "Pick a source file";
char TEXT_FAR enterCoprocessorValue[] = "Enter new coprocessor register value";
char TEXT_FAR enterProgramName[] = "Enter program name to load";
char TEXT_FAR enterVariableToInspect[] = "Enter variable to inspect";
char TEXT_FAR enterTypeCast[] = "Enter type cast";
char TEXT_FAR enterWatchExpression[] = "Enter expression to watch";
char TEXT_FAR editWatchExpression[] = "Edit watch expression";
char TEXT_FAR enterNewDirectory[] = "Enter new directory";
#ifndef BC30
char TEXT_FAR enterExpressionToEvaluate[] = "Enter expression to evaluate";
#endif
char TEXT_FAR enterArguments[] = "Enter command line arguments";
char TEXT_FAR enterSourcePath[] = "Enter source directory path";
char TEXT_FAR enterTabSpacing[] = "Enter tab column spacing";
char TEXT_FAR enterAddressToRunTo[] = "Enter code address to execute to";
char TEXT_FAR enterAnimateDelay[] = "Enter animate delay (10ths of sec)";
char TEXT_FAR enterInspectRange[] = "Enter inspect start index, range";
#ifndef BC30
char TEXT_FAR enterMemoryAddress[] = "Enter memory address";
#endif
#if defined(BC30) && !defined(TD286)
char TEXT_FAR enterSelector[] = "Enter new selector";
#endif
char TEXT_FAR enterRelocationSegment[] = "Enter new relocation segment value";
char TEXT_FAR enterSymbolTableName[] = "Enter symbol table name";
#ifndef TD286
char TEXT_FAR enterDllName[] = "Enter DLL name to debug startup code";
#endif
#ifdef BC30
char TEXT_FAR enterFillValue[] = "Enter value to fill marked block";
char TEXT_FAR enterBlockDestination[] = "Enter destination address for marked block";
#endif

#ifdef BC30
message TEXT_FAR errors[] = {
	/*  0 */ { invalidOperandS, 332 },
	/*  1 */ { invalidInstructionMnemonic, 333 },
	/*  2 */ { extraInput, 334 },
	/*  3 */ { notWithThisOperator, 335 },
	/*  4 */ { badAddressRegister, 342 },
	/*  5 */ { registerOrDisplacementExpected, 336 },
	/*  6 */ { badAddressRegisters, 337 },
	/*  7 */ { closingBracketExpected, 338 },
	/*  8 */ { moreThanOneOverride, 339 },
	/*  9 */ { unexpectedEndOfLine, 340 },
	/* 10 */ { invalidRegister, 341 },
	/* 11 */ { invalidSymbolInOperand, 343 },
	/* 12 */ { onlyOneOperandSizeAllowed, 344 },
	/* 13 */ { unknownOperandSize, 345 },
	/* 14 */ { immediateOutOfRange, 346 },
	/* 15 */ { destinationTooFar, 347 },
	/* 16 */ { invalidInstruction, 348 },
	/* 17 */ { cannotBreakAtAddress, 364 },
	/* 18 */ { invalidPassCount, 164 },
	/* 19 */ { noPreviousSearch, 148 },
	/* 20 */ { searchNotFound, 149 },
	/* 21 */ { errorReadingBlock, 271 },
	/* 22 */ { errorWritingBlock, 272 },
	/* 23 */ { countTooLarge, 273 },
	/* 24 */ { overlayNotLoaded, 274 },
	/* 25 */ { errorWritingLogFile, 354 },
	/* 26 */ { errorOpeningFile, 151 },
	/* 27 */ { alreadyLogging, 355 },
	/* 28 */ { sourceFileNotFound, 331 },
	/* 29 */ { noLineNumbers, 395 },
	/* 30 */ { noCoprocessorFound, 376 },
	/* 31 */ { noProgramLoaded, 153 },
	/* 32 */ { cannotChangeText, 155 },
	/* 33 */ { errorWritingFile, 396 },
	/* 34 */ { pathNotFound, 388 },
	/* 35 */ { videoModeNotAvailable, 312 },
	/* 36 */ { reloadForArguments, 316 },
	/* 37 */ { unterminatedString, 277 },
	/* 38 */ { invalidCharacterConstant, 281 },
	/* 39 */ { unknownCharacter, 282 },
	/* 40 */ { operandMustBeInMemory, 283 },
	/* 41 */ { expressionTooComplex, 367 },
	/* 42 */ { symbolNotFound, 382 },
	/* 43 */ { variableNotAvailable, 684 },
	/* 44 */ { noTypeForSymbol, 300 },
	/* 45 */ { unexpectedEndOfLine, 298 },
	/* 46 */ { keywordNotSymbol, 369 },
	/* 47 */ { closingParenthesisExpected, 301 },
	/* 48 */ { unknownSymbol, 299 },
	/* 49 */ { invalidArgumentList, 291 },
	/* 50 */ { notAFunctionName, 292 },
	/* 51 */ { invalidFunctionParameters, 293 },
	/* 52 */ { invalidCombination, 294 },
	/* 53 */ { closingBracketExpected, 302 },
	/* 54 */ { leftSideNotARecord, 303 },
	/* 55 */ { notARecordMember, 304 },
	/* 56 */ { unknownRecordName, 295 },
	/* 57 */ { invalidTypeCast, 296 },
	/* 58 */ { colonExpected, 278 },
	/* 59 */ { extraInput, 279 },
	/* 60 */ { syntaxErrorText, 280 },
	/* 61 */ { invalidCombination, 284 },
	/* 62 */ { invalidCombination, 285 },
	/* 63 */ { invalidCombination, 286 },
	/* 64 */ { invalidCombination, 287 },
	/* 65 */ { invalidCombination, 288 },
	/* 66 */ { invalidCombination, 289 },
	/* 67 */ { divideByZero, 290 },
	/* 68 */ { invalidOperandS, 297 },
	/* 69 */ { inactiveScope, 374 },
	/* 70 */ { initializationNotComplete, 310 },
	/* 71 */ { ambiguousSymbolName, 311 },
	/* 72 */ { valueOutOfRange, 306 },
	/* 73 */ { sideEffectsNotPermitted, 308 },
	/* 74 */ { illegalCall, 307 },
	/* 75 */ { constructorsNotCallable, 564 },
	/* 76 */ { invalidFormatString, 309 },
	/* 77 */ { invalidValueEntered, 349 },
	/* 78 */ { noHardwareDebugging, 514 },
	/* 79 */ { noMoreHardwareBreakpoints, 515 },
	/* 80 */ { notAHardwareBreakpoint, 516 },
	/* 81 */ { noConditionInHardware, 517 },
	/* 82 */ { noClassesInProgram, 557 },
#ifdef TDW
	/* 83 */ { invalidWindowHandle, 639 }
#else
	/* 83 */ { cannotGoResidentYet, 582 },
	/* 84 */ { notWhenDebuggerResident, 581 },
	/* 85 */ { notWhenProgramResident, 588 }
#ifndef TD286
	, /* 86 */ { invalidWindowHandle, 639 }
#endif
#endif
};
#else
message TEXT_FAR errors[] = {
	/*  0 */ { invalidOperandS, 318 },
	/*  1 */ { invalidInstructionMnemonic, 319 },
	/*  2 */ { extraInput, 320 },
	/*  3 */ { invalidSeparator, 321 },
	/*  4 */ { notWithThisOperator, 322 },
	/*  5 */ { sameRegisterTwice, 323 },
	/*  6 */ { badAddressRegister, 331 },
	/*  7 */ { registerOrDisplacementExpected, 324 },
	/*  8 */ { badAddressRegisters, 325 },
	/*  9 */ { closingBracketExpected, 326 },
	/* 10 */ { invalidFarDataAddress, 327 },
	/* 11 */ { moreThanOneOverride, 328 },
	/* 12 */ { unexpectedEndOfLine, 329 },
	/* 13 */ { invalidRegister, 330 },
	/* 14 */ { invalidSymbolInOperand, 332 },
	/* 15 */ { onlyOneOperandSizeAllowed, 333 },
	/* 16 */ { unknownOperandSize, 334 },
	/* 17 */ { immediateOutOfRange, 335 },
	/* 18 */ { destinationTooFar, 336 },
	/* 19 */ { invalidInstruction, 337 },
	/* 20 */ { cannotBreakAtAddress, 353 },
	/* 21 */ { invalidPassCount, 162 },
	/* 22 */ { noPreviousSearch, 145 },
	/* 23 */ { searchNotFound, 146 },
	/* 24 */ { errorReadingBlock, 269 },
	/* 25 */ { errorWritingBlock, 270 },
	/* 26 */ { countTooLarge, 271 },
	/* 27 */ { overlayNotLoaded, 272 },
	/* 28 */ { errorOpeningFile, 148 },
	/* 29 */ { errorWritingLogFile, 343 },
	/* 30 */ { alreadyLogging, 344 },
	/* 31 */ { sourceFileNotFound, 317 },
	/* 32 */ { noLineNumbers, 384 },
	/* 33 */ { noProgramLoaded, 149 },
	/* 34 */ { noCoprocessorFound, 365 },
	/* 35 */ { noProgramLoaded, 151 },
	/* 36 */ { cannotChangeText, 153 },
	/* 37 */ { errorWritingFile, 385 },
	/* 38 */ { pathNotFound, 377 },
	/* 39 */ { videoModeNotAvailable, 310 },
	/* 40 */ { reloadForArguments, 314 },
	/* 41 */ { unterminatedString, 275 },
	/* 42 */ { invalidCharacterConstant, 279 },
	/* 43 */ { unknownCharacter, 280 },
	/* 44 */ { operandMustBeInMemory, 281 },
	/* 45 */ { expressionTooComplex, 356 },
	/* 46 */ { symbolNotFound, 371 },
	/* 47 */ { noTypeForSymbol, 298 },
	/* 48 */ { unexpectedEndOfLine, 296 },
	/* 49 */ { keywordNotSymbol, 358 },
	/* 50 */ { closingParenthesisExpected, 299 },
	/* 51 */ { unknownSymbol, 297 },
	/* 52 */ { invalidArgumentList, 289 },
	/* 53 */ { notAFunctionName, 290 },
	/* 54 */ { invalidFunctionParameters, 291 },
	/* 55 */ { invalidCombination, 292 },
	/* 56 */ { closingBracketExpected, 300 },
	/* 57 */ { leftSideNotARecord, 301 },
	/* 58 */ { notARecordMember, 302 },
	/* 59 */ { unknownRecordName, 293 },
	/* 60 */ { invalidTypeCast, 294 },
	/* 61 */ { colonExpected, 276 },
	/* 62 */ { extraInput, 277 },
	/* 63 */ { syntaxErrorText, 278 },
	/* 64 */ { invalidCombination, 282 },
	/* 65 */ { invalidCombination, 283 },
	/* 66 */ { invalidCombination, 284 },
	/* 67 */ { invalidCombination, 285 },
	/* 68 */ { invalidCombination, 286 },
	/* 69 */ { invalidCombination, 287 },
	/* 70 */ { divideByZero, 288 },
	/* 71 */ { invalidOperandS, 295 },
	/* 72 */ { inactiveScope, 363 },
	/* 73 */ { initializationNotComplete, 308 },
	/* 74 */ { ambiguousSymbolName, 309 },
	/* 75 */ { valueOutOfRange, 304 },
	/* 76 */ { sideEffectsNotPermitted, 306 },
	/* 77 */ { illegalCall, 305 },
	/* 78 */ { constructorsNotCallable, 554 },
	/* 79 */ { invalidFormatString, 307 },
	/* 80 */ { invalidValueEntered, 338 },
	/* 81 */ { noHardwareDebugging, 503 },
	/* 82 */ { noMoreHardwareBreakpoints, 504 },
	/* 83 */ { notAHardwareBreakpoint, 506 },
	/* 84 */ { noConditionInHardware, 507 },
	/* 85 */ { noClassesInProgram, 547 },
#ifdef TDW
	/* 86 */ { invalidWindowHandle, 625 },
	/* 87 */ { dllAlreadyInList, 633 },
	/* 88 */ { dllNotLoaded, 641 }
#else
	/* 86 */ { cannotGoResidentYet, 568 },
	/* 87 */ { notWhenDebuggerResident, 567 },
	/* 88 */ { notWhenProgramResident, 574 }
#ifndef TD286
	,
	/* 89 */ { invalidWindowHandle, 625 },
	/* 90 */ { dllAlreadyInList, 633 },
	/* 91 */ { dllNotLoaded, 641 }
#endif
#endif
};
#endif

#ifdef BC30
message TEXT_FAR headings[] = {
	/*  0 */ { enterAddressAndCount, 352 },
	/*  1 */ { enterConditionText, 162 },
	/*  2 */ { enterAddressToGoTo, 260 },
	/*  3 */ { enterAddressToGoTo, 259 },
	/*  4 */ { enterSearchBytes, 145 },
	/*  5 */ { enterSearchInstruction, 144 },
	/*  6 */ { enterNewData, 375 },
	/*  7 */ { enterInstruction, 146 },
	/*  8 */ { enterAddressToGoTo, 147 },
	/*  9 */ { enterNewValue, 258 },
	/* 10 */ { enterPortNumber, 261 },
	/* 11 */ { enterPortAndValue, 262 },
	/* 12 */ { enterAddressAndCount, 264 },
	/* 13 */ { enterSourceAndDestination, 265 },
	/* 14 */ { enterFillRange, 266 },
	/* 15 */ { enterAddressAndCount, 267 },
	/* 16 */ { enterAddressAndCount, 268 },
	/* 17 */ { enterReadFileName, 269 },
	/* 18 */ { enterWriteFileName, 270 },
	/* 19 */ { enterFileToView, 17 },
	/* 20 */ { enterLogFileName, 353 },
	/* 21 */ { enterLogComment, 390 },
	/* 22 */ { enterAddressToGoTo, 385 },
	/* 23 */ { pickModuleTitle, 383 },
	/* 24 */ { pickSourceTitle, 313 },
	/* 25 */ { enterCoprocessorValue, 379 },
	/* 26 */ { enterProgramName, 152 },
	/* 27 */ { enterVariableToInspect, 156 },
	/* 28 */ { enterTypeCast, 157 },
	/* 29 */ { enterWatchExpression, 166 },
	/* 30 */ { editWatchExpression, 167 },
	/* 31 */ { enterNewDirectory, 387 },
	/* 32 */ { enterArguments, 314 },
	/* 33 */ { enterSourcePath, 315 },
	/* 34 */ { enterTabSpacing, 117 },
	/* 35 */ { enterAddressToRunTo, 275 },
	/* 36 */ { enterAnimateDelay, 276 },
	/* 37 */ { enterInspectRange, 350 },
	/* 38 */ { pickSymbolName, 575 },
#ifdef TD286
	/* 39 */ { enterRelocationSegment, 585 },
	/* 40 */ { enterSymbolTableName, 586 },
	/* 41 */ { enterFillValue, 681 },
	/* 42 */ { enterBlockDestination, 682 }
#else
	/* 39 */ { enterSelector, 579 },
	/* 40 */ { enterRelocationSegment, 585 },
	/* 41 */ { enterSymbolTableName, 586 },
	/* 42 */ { enterDllName, 646 },
	/* 43 */ { enterFillValue, 681 },
	/* 44 */ { enterBlockDestination, 682 }
#endif
};
#else
message TEXT_FAR headings[] = {
	/*  0 */ { enterAddressAndCount, 341 },
	/*  1 */ { enterConditionText, 160 },
	/*  2 */ { enterAddressToGoTo, 258 },
	/*  3 */ { enterAddressToGoTo, 257 },
	/*  4 */ { enterSearchBytes, 142 },
	/*  5 */ { enterSearchInstruction, 141 },
	/*  6 */ { enterNewData, 364 },
	/*  7 */ { enterInstruction, 143 },
	/*  8 */ { enterAddressToGoTo, 144 },
	/*  9 */ { enterNewValue, 256 },
	/* 10 */ { enterPortNumber, 259 },
	/* 11 */ { enterPortAndValue, 260 },
	/* 12 */ { enterAddressAndCount, 262 },
	/* 13 */ { enterSourceAndDestination, 263 },
	/* 14 */ { enterFillRange, 264 },
	/* 15 */ { enterAddressAndCount, 265 },
	/* 16 */ { enterAddressAndCount, 266 },
	/* 17 */ { enterReadFileName, 267 },
	/* 18 */ { enterWriteFileName, 268 },
	/* 19 */ { enterFileToView, 17 },
	/* 20 */ { enterLogFileName, 342 },
	/* 21 */ { enterLogComment, 379 },
	/* 22 */ { enterAddressToGoTo, 374 },
	/* 23 */ { pickModuleTitle, 372 },
	/* 24 */ { pickSourceTitle, 311 },
	/* 25 */ { enterCoprocessorValue, 368 },
	/* 26 */ { enterProgramName, 150 },
	/* 27 */ { enterVariableToInspect, 154 },
	/* 28 */ { enterTypeCast, 155 },
	/* 29 */ { enterWatchExpression, 164 },
	/* 30 */ { editWatchExpression, 165 },
	/* 31 */ { enterNewDirectory, 376 },
	/* 32 */ { enterExpressionToEvaluate, 166 },
	/* 33 */ { enterArguments, 312 },
	/* 34 */ { enterSourcePath, 313 },
	/* 35 */ { enterTabSpacing, 114 },
	/* 36 */ { enterAddressToRunTo, 273 },
	/* 37 */ { enterAnimateDelay, 274 },
	/* 38 */ { enterInspectRange, 339 },
	/* 39 */ { enterMemoryAddress, 505 },
	/* 40 */ { pickSymbolName, 565 },
	/* 41 */ { enterRelocationSegment, 571 },
	/* 42 */ { enterSymbolTableName, 572 }
#ifndef TD286
	, /* 43 */ { enterDllName, 632 }
#endif
};
#endif
