/* NAMES101.H: the names that a script can use in Turbo C++ 1.01's TEMC without defining them.
 * ACTIONS.C includes it. */

/* The macros. The editor of 1.01 has only simple commands; what version 2.0 has as one command, such
 * as PageUp, can be a macro of several here. */
char codeExit[] = RETURN(CMD_EXIT);
char codeWriteBlock[] = RETURN(CMD_WRITE_BLOCK);
char codeReadBlock[] = RETURN(CMD_READ_BLOCK);
char codeGetFindString[] = RETURN(CMD_GET_FIND_STRING);
char codeRepeatSearch[] = RETURN(CMD_REPEAT_SEARCH);
char codeReplace[] = RETURN(CMD_REPLACE);
char codeWordHelp[] = RETURN(CMD_WORD_HELP);
char codePrintBlock[] = RETURN(CMD_PRINT_BLOCK);
char codeScrollUp[] = { 25, 62, OP_END };	/* ScrollScreenUp, FixCursorPos */
char codeScrollDown[] = { 26, 62, OP_END };	/* ScrollScreenDown, FixCursorPos */
char codePageUp[] = { 63, 87, 62, OP_END };	/* FixScreenPos, PageUpRaw, FixCursorPos */
char codePageDown[] = { 63, 88, 62, OP_END };	/* FixScreenPos, PageDownRaw, FixCursorPos */
char codeDeleteLine[] = { 37, 29, OP_END };	/* 37 (delete the line), LeftOfLine */
char codeTopOfScreen[] = { 52, 31, OP_END };	/* SetPrevPos, TopOfScreenRaw */
char codeBottomOfScreen[] = { 52, 32, OP_END };	/* SetPrevPos, BottomOfScreenRaw */
char codeHomeCursor[] = { 52, 33, OP_END };	/* SetPrevPos, HomeCursorRaw */
char codeEndCursor[] = { 52, 34, OP_END };	/* SetPrevPos, EndCursorRaw */
char codeOpenLine[] = { 30, 58, 13, OP_END };	/* RightOfLine, LiteralChar 13 */
char codeSetBlockBeg[] = { 79, 43, 45, OP_END };	/* HideBlock, SetBlockBegRaw, HighlightBlock */
char codeSetBlockEnd[] = { 79, 44, 45, OP_END };	/* HideBlock, SetBlockEndRaw, HighlightBlock */
/* HideBlock, SetTempPos, RightOfLine, CursorCharRight, SetBlockEndRaw, CursorCharLeft,
 * LeftOfLine, SetBlockBegRaw, HighlightBlock, MoveToTempPos */
char codeMarkLine[] = { 79, 66, 30, 19, 44, 20, 29, 43, 45, 67, OP_END };
/* HideBlock, SetTempPos, CursorRight, WordLeft, RightOfWord, SetBlockEndRaw, WordLeft,
 * SetBlockBegRaw, HighlightBlock, MoveToTempPos */
char codeMarkWord[] = { 79, 66, 17, 23, 76, 44, 23, 43, 45, 67, OP_END };
char codeMoveToBlockBeg[] = { 52, 47, 64, OP_END };	/* SetPrevPos, MoveToBlockBegRaw, CenterFixScreenPos */
char codeMoveToBlockEnd[] = { 52, 48, 64, OP_END };	/* SetPrevPos, MoveToBlockEndRaw, CenterFixScreenPos */
char codeMoveToPrevPos[] = { 52, 64, OP_END };	/* SetPrevPos, CenterFixScreenPos */
char codeCopyBlock[] = { 49, 45, 64, OP_END };	/* CopyBlockRaw, HighlightBlock, CenterFixScreenPos */
char codeMoveBlock[] = { 50, 45, 64, OP_END };	/* MoveBlockRaw, HighlightBlock, CenterFixScreenPos */
char codeDeleteBlock[] = { 51, 64, 79, OP_END };	/* DeleteBlockRaw, CenterFixScreenPos, HideBlock */
char codeBreakLine[] = { 58, 13, 20, OP_END };	/* LiteralChar 13, CursorCharLeft */
char codeQuit[] = RETURN(CMD_QUIT);
char codeNextWindow[] = RETURN(CMD_NEXT_WINDOW);
char codeHelp[] = RETURN(CMD_HELP);
char codeLastHelp[] = RETURN(CMD_LAST_HELP);
char codeZoomWindow[] = RETURN(CMD_ZOOM_WINDOW);
char codeMenu[] = RETURN(CMD_MENU);
char codeCloseWindow[] = RETURN(CMD_CLOSE_WINDOW);
char codeOpenFile[] = RETURN(CMD_OPEN_FILE);
char codeSaveFile[] = RETURN(CMD_SAVE_FILE);
char codeNextError[] = RETURN(CMD_NEXT_ERROR);
char codePrevError[] = RETURN(CMD_PREV_ERROR);
char codeCompileFile[] = RETURN(CMD_COMPILE_FILE);
char codeMakeProject[] = RETURN(CMD_MAKE_PROJECT);
char codeViewUserScreen[] = RETURN(CMD_VIEW_USER_SCREEN);
char codeRunProgram[] = RETURN(CMD_RUN_PROGRAM);
char codeTrace[] = RETURN(CMD_TRACE);
char codeStep[] = RETURN(CMD_STEP);
char codeRunToHere[] = RETURN(CMD_RUN_TO_HERE);
char codeModify[] = RETURN(CMD_MODIFY);
char codeSetBreakpoint[] = RETURN(CMD_SET_BREAKPOINT);
char codeAddWatch[] = RETURN(CMD_ADD_WATCH);
char codeResetProgram[] = RETURN(CMD_RESET_PROGRAM);
char codeViewCallStack[] = RETURN(CMD_VIEW_CALL_STACK);
char codeInspect[] = RETURN(CMD_INSPECT);
char codeGotoWindow1[] = RETURN(CMD_GOTO_WINDOW1);
char codeGotoWindow2[] = RETURN(CMD_GOTO_WINDOW2);
char codeGotoWindow3[] = RETURN(CMD_GOTO_WINDOW3);
char codeGotoWindow4[] = RETURN(CMD_GOTO_WINDOW4);
char codeGotoWindow5[] = RETURN(CMD_GOTO_WINDOW5);
char codeGotoWindow6[] = RETURN(CMD_GOTO_WINDOW6);
char codeGotoWindow7[] = RETURN(CMD_GOTO_WINDOW7);
char codeGotoWindow8[] = RETURN(CMD_GOTO_WINDOW8);
char codeGotoWindow9[] = RETURN(CMD_GOTO_WINDOW9);
char codeWindowList[] = RETURN(CMD_WINDOW_LIST);
char codeUnnamed[] = RETURN(CMD_80);
char codeSystemMenu[] = RETURN(CMD_SYSTEM_MENU);
char codeFileMenu[] = RETURN(CMD_FILE_MENU);
char codeEditMenu[] = RETURN(CMD_EDIT_MENU);
char codeSearchMenu[] = RETURN(CMD_SEARCH_MENU);
char codeRunMenu[] = RETURN(CMD_RUN_MENU);
char codeCompileMenu[] = RETURN(CMD_COMPILE_MENU);
char codeDebugMenu[] = RETURN(CMD_DEBUG_MENU);
char codeOptionsMenu[] = RETURN(CMD_OPTIONS_MENU);
char codeWindowMenu[] = RETURN(CMD_WINDOW_MENU);
char codeHelpMenu[] = RETURN(CMD_HELP_MENU);
char codeClipCut[] = RETURN(CMD_CLIP_CUT);
char codeClipPaste[] = RETURN(CMD_CLIP_PASTE);
char codeClipCopy[] = RETURN(CMD_CLIP_COPY);
char codeClipClear[] = RETURN(CMD_CLIP_CLEAR);
char codeClipShow[] = RETURN(CMD_CLIP_SHOW);

/* what the code of a MACRO in predefined[] stands for. No name has 63. */
char *macros[] = {
	codeExit, codeWriteBlock, codeReadBlock, codeGetFindString, codeRepeatSearch,
	codeReplace, codeWordHelp, codePrintBlock, codeScrollUp, codeScrollDown,
	codePageUp, codePageDown, codeDeleteLine, codeTopOfScreen, codeBottomOfScreen,
	codeHomeCursor, codeEndCursor, codeOpenLine, codeSetBlockBeg, codeSetBlockEnd,
	codeMarkLine, codeMarkWord, codeMoveToBlockBeg, codeMoveToBlockEnd,
	codeMoveToPrevPos, codeCopyBlock, codeMoveBlock, codeDeleteBlock, codeBreakLine,
	codeQuit, codeNextWindow, codeHelp, codeLastHelp, codeZoomWindow, codeMenu,
	codeCloseWindow, codeOpenFile, codeSaveFile, codeNextError, codePrevError,
	codeCompileFile, codeMakeProject, codeViewUserScreen, codeRunProgram, codeTrace,
	codeStep, codeRunToHere, codeModify, codeSetBreakpoint, codeAddWatch,
	codeResetProgram, codeViewCallStack, codeInspect, codeGotoWindow1,
	codeGotoWindow2, codeGotoWindow3, codeGotoWindow4, codeGotoWindow5,
	codeGotoWindow6, codeGotoWindow7, codeGotoWindow8, codeGotoWindow9,
	codeWindowList, codeUnnamed, codeSystemMenu, codeFileMenu, codeEditMenu,
	codeSearchMenu, codeRunMenu, codeCompileMenu, codeDebugMenu, codeOptionsMenu,
	codeWindowMenu, codeHelpMenu, codeClipCut, codeClipPaste, codeClipCopy,
	codeClipClear, codeClipShow
};

SYMBOL predefined[] = {
	{ "FullPaintScreen", EDITOR, 8 },
	{ "PaintScreen", EDITOR, 9 },
	{ "SmartRefreshScreen", EDITOR, 10 },
	{ "CursorRight", EDITOR, 17 },
	{ "CursorLeft", EDITOR, 18 },
	{ "CursorCharRight", EDITOR, 19 },
	{ "CursorCharLeft", EDITOR, 20 },
	{ "CursorUp", EDITOR, 21 },
	{ "CursorDown", EDITOR, 22 },
	{ "WordLeft", EDITOR, 23 },
	{ "WordRight", EDITOR, 24 },
	{ "ScrollScreenUp", EDITOR, 25 },
	{ "ScrollScreenDown", EDITOR, 26 },
	{ "PageScreenUp", EDITOR, 27 },
	{ "PageScreenDown", EDITOR, 28 },
	{ "LeftOfLine", EDITOR, 29 },
	{ "RightOfLine", EDITOR, 30 },
	{ "TopOfScreenRaw", EDITOR, 31 },
	{ "BottomOfScreenRaw", EDITOR, 32 },
	{ "HomeCursorRaw", EDITOR, 33 },
	{ "EndCursorRaw", EDITOR, 34 },
	{ "ToggleInsert", EDITOR, 35 },
	{ "SetInsertMode", EDITOR, 36 },
	{ "DeleteToEOL", EDITOR, 38 },
	{ "DeleteWord", EDITOR, 39 },
	{ "DeleteChar", EDITOR, 40 },
	{ "BackspaceDelete", EDITOR, 41 },
	{ "RestoreLine", EDITOR, 42 },
	{ "SetBlockBegRaw", EDITOR, 43 },
	{ "SetBlockEndRaw", EDITOR, 44 },
	{ "HighlightBlock", EDITOR, 45 },
	{ "ToggleHideBlock", EDITOR, 46 },
	{ "MoveToBlockBegRaw", EDITOR, 47 },
	{ "MoveToBlockEndRaw", EDITOR, 48 },
	{ "CopyBlockRaw", EDITOR, 49 },
	{ "MoveBlockRaw", EDITOR, 50 },
	{ "DeleteBlockRaw", EDITOR, 51 },
	{ "SetPrevPos", EDITOR, 52 },
	{ "SwapPrevPos", EDITOR, 53 },
	{ "MoveToPrevPos", EDITOR, 54 },
	{ "MoveToMark", EDITOR, 55 },
	{ "SetMark", EDITOR, 56 },
	{ "InsertText", EDITOR, 57 },
	{ "LiteralChar", EDITOR, 58 },
	{ "FixCursorPos", EDITOR, 62 },
	{ "FixScreenPos", EDITOR, 63 },
	{ "CenterFixScreenPos", EDITOR, 64 },
	{ "SetTempPos", EDITOR, 66 },
	{ "MoveToTempPos", EDITOR, 67 },
	{ "IndentBlock", EDITOR, 70 },
	{ "OutdentBlock", EDITOR, 71 },
	{ "ToggleAutoIndent", EDITOR, 72 },
	{ "SetAutoIndent", EDITOR, 73 },
	{ "ToggleAutoOutdent", EDITOR, 74 },
	{ "SetAutoOutdent", EDITOR, 75 },
	{ "RightOfWord", EDITOR, 76 },
	{ "MatchPairForward", EDITOR, 77 },
	{ "MatchPairBackward", EDITOR, 78 },
	{ "HideBlock", EDITOR, 79 },
	{ "SetTabbingMode", EDITOR, 80 },
	{ "ToggleTabbingMode", EDITOR, 81 },
	{ "SetOptimalFillMode", EDITOR, 82 },
	{ "ToggleOptimalFillMode", EDITOR, 83 },
	{ "SmartTab", EDITOR, 84 },
	{ "CursorSwitchedRight", EDITOR, 85 },
	{ "CursorSwitchedLeft", EDITOR, 86 },
	{ "PageUpRaw", EDITOR, 87 },
	{ "PageDownRaw", EDITOR, 88 },
	{ "ToggleRoamingCursorMode", EDITOR, 90 },
	{ "SetRoamingCursorMode", EDITOR, 91 },
	{ "Exit", MACRO, 0 },
	{ "WriteBlock", MACRO, 1 },
	{ "ReadBlock", MACRO, 2 },
	{ "GetFindString", MACRO, 3 },
	{ "RepeatSearch", MACRO, 4 },
	{ "Replace", MACRO, 5 },
	{ "WordHelp", MACRO, 6 },
	{ "PrintBlock", MACRO, 7 },
	{ "ScrollUp", MACRO, 8 },
	{ "ScrollDown", MACRO, 9 },
	{ "PageUp", MACRO, 10 },
	{ "PageDown", MACRO, 11 },
	{ "DeleteLine", MACRO, 12 },
	{ "TopOfScreen", MACRO, 13 },
	{ "BottomOfScreen", MACRO, 14 },
	{ "HomeCursor", MACRO, 15 },
	{ "EndCursor", MACRO, 16 },
	{ "OpenLine", MACRO, 17 },
	{ "SetBlockBeg", MACRO, 18 },
	{ "SetBlockEnd", MACRO, 19 },
	{ "MarkLine", MACRO, 20 },
	{ "MarkWord", MACRO, 21 },
	{ "MoveToBlockBeg", MACRO, 22 },
	{ "MoveToBlockEnd", MACRO, 23 },
	{ "MoveToPrevPos", MACRO, 24 },
	{ "CopyBlock", MACRO, 25 },
	{ "MoveBlock", MACRO, 26 },
	{ "DeleteBlock", MACRO, 27 },
	{ "BreakLine", MACRO, 28 },
	{ "Quit", MACRO, 29 },
	{ "NextWindow", MACRO, 30 },
	{ "Help", MACRO, 31 },
	{ "LastHelp", MACRO, 32 },
	{ "ZoomWindow", MACRO, 33 },
	{ "Menu", MACRO, 34 },
	{ "CloseWindow", MACRO, 35 },
	{ "OpenFile", MACRO, 36 },
	{ "SaveFile", MACRO, 37 },
	{ "NextError", MACRO, 38 },
	{ "PrevError", MACRO, 39 },
	{ "CompileFile", MACRO, 40 },
	{ "MakeProject", MACRO, 41 },
	{ "ViewUserScreen", MACRO, 42 },
	{ "RunProgram", MACRO, 43 },
	{ "Trace", MACRO, 44 },
	{ "Step", MACRO, 45 },
	{ "RunToHere", MACRO, 46 },
	{ "Modify", MACRO, 47 },
	{ "SetBreakpoint", MACRO, 48 },
	{ "AddWatch", MACRO, 49 },
	{ "ResetProgram", MACRO, 50 },
	{ "ViewCallStack", MACRO, 51 },
	{ "Inspect", MACRO, 52 },
	{ "GotoWindow1", MACRO, 53 },
	{ "GotoWindow2", MACRO, 54 },
	{ "GotoWindow3", MACRO, 55 },
	{ "GotoWindow4", MACRO, 56 },
	{ "GotoWindow5", MACRO, 57 },
	{ "GotoWindow6", MACRO, 58 },
	{ "GotoWindow7", MACRO, 59 },
	{ "GotoWindow8", MACRO, 60 },
	{ "GotoWindow9", MACRO, 61 },
	{ "WindowList", MACRO, 62 },
	{ "SystemMenu", MACRO, 64 },
	{ "FileMenu", MACRO, 65 },
	{ "EditMenu", MACRO, 66 },
	{ "SearchMenu", MACRO, 67 },
	{ "RunMenu", MACRO, 68 },
	{ "CompileMenu", MACRO, 69 },
	{ "DebugMenu", MACRO, 70 },
	{ "OptionsMenu", MACRO, 71 },
	{ "WindowMenu", MACRO, 72 },
	{ "HelpMenu", MACRO, 73 },
	{ "ClipCut", MACRO, 74 },
	{ "ClipPaste", MACRO, 75 },
	{ "ClipCopy", MACRO, 76 },
	{ "ClipClear", MACRO, 77 },
	{ "ClipShow", MACRO, 78 }
};

#define NPREDEFINED (sizeof predefined / sizeof predefined[0])
