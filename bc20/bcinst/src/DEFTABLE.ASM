; DEFTABLE: the keys of the editor as the IDE has them, for the command that puts back the default ones.
; KEYTABLE.PAS has the layout, and TEMC makes such tables (bc20/temc/src/include/CONFIG.H); the names of the
; editor's commands are those of TEMC. It is data, but Turbo Pascal links it as a routine.
;
; bug: KEYTABLE.PAS of 1.00 has the macros of 1.01, and does not know two forms that this table has in 1.00:
; OP_INSERT in the commands for a new line, and OP_RETURN with 12 to 17. UnpackTable gives up at the first one
; that it does not know, Ctrl-N, so 'restore factory defaults' leaves the keys as they were (only read, not run)

        .model  tpascal

; the editor of 1.01 has a command more, RestoreLine, so all numbers behind it are one higher
ifdef TC101
UP                      equ     1
else
UP                      equ     0
endif

OP_END                  equ     1       ; the end of a macro
OP_TABLE                equ     2       ; + table: read another key, and look it up there
OP_RETURN               equ     3       ; + word: leave the editor with this number, a command of the IDE
OP_MOVEMARK             equ     36h+UP  ; + number
OP_SETMARK              equ     37h+UP  ; + number
OP_LITERAL              equ     39h+UP  ; + character

ifdef TC100
OP_INSERT               equ     38h+UP  ; + text, closed by a zero byte
NEW_LINE                equ     <OP_INSERT, 13, 0>
else
NEW_LINE                equ     <OP_LITERAL, 13>
endif

; the commands of the editor
CursorRight                 equ  17
CursorLeft                  equ  18
CursorCharRight             equ  19
CursorCharLeft              equ  20
CursorUp                    equ  21
CursorDown                  equ  22
WordLeft                    equ  23
WordRight                   equ  24
ScrollScreenUp              equ  25
ScrollScreenDown            equ  26
LeftOfLine                  equ  29
RightOfLine                 equ  30
TopOfScreen                 equ  31
BottomOfScreen              equ  32
HomeCursor                  equ  33
EndCursor                   equ  34
ToggleInsert                equ  35
DeleteLine                  equ  37
DeleteToEOL                 equ  38
DeleteWord                  equ  39
DeleteChar                  equ  40
BackspaceDelete             equ  41
ifdef TC101
RestoreLine                 equ  42
endif
SetBlockBeg                 equ  42 + UP
SetBlockEnd                 equ  43 + UP
HighlightBlock              equ  44 + UP
ToggleHideBlock             equ  45 + UP
MoveToBlockBeg              equ  46 + UP
MoveToBlockEnd              equ  47 + UP
CopyBlock                   equ  48 + UP
MoveBlock                   equ  49 + UP
DeleteBlock                 equ  50 + UP
SetPrevPos                  equ  51 + UP
SwapPrevPos                 equ  52 + UP
FixCursorPos                equ  61 + UP
FixScreenPos                equ  62 + UP
CenterFixScreenPos          equ  63 + UP
SetTempPos                  equ  65 + UP
MoveToTempPos               equ  66 + UP
IndentBlock                 equ  69 + UP
OutdentBlock                equ  70 + UP
ToggleAutoIndent            equ  71 + UP
ToggleAutoOutdent           equ  73 + UP
RightOfWord                 equ  75 + UP
MatchPairForward            equ  76 + UP
MatchPairBackward           equ  77 + UP
HideBlock                   equ  78 + UP
ToggleTabbingMode           equ  80 + UP
ToggleOptimalFillMode       equ  82 + UP
SmartTab                    equ  83 + UP
CursorSwitchedRight         equ  84 + UP
CursorSwitchedLeft          equ  85 + UP
PageUp                      equ  86 + UP
PageDown                    equ  87 + UP
ToggleCursorThroughTabMode  equ  89 + UP
UnDo                        equ  91 + UP
ReDo                        equ  92 + UP

NEXT_PLAIN              equ     0       ; a key after the first: as it is
NEXT_CTRL               equ     1       ; with or without Ctrl

; how a letter that follows another key is stored
ifdef TC101
LETTER                  equ     0
else
LETTER                  equ     40h     ; as Ctrl and the letter
endif

KEYENTRY                struc
keyChar                 db      0
keyModifier             db      0
keyMacro                dw      0       ; offset of the macro
KEYENTRY                ends

PAIR                    struc
pairKind                db      0       ; 1 for brackets, 0 for comments and quotes, 2 at the end
pairOpen1               db      0
pairOpen2               db      0
pairClose1              db      0
pairClose2              db      0
PAIR                    ends

        .code
        public  DefaultTable

DefaultTable            proc    near
        dw      TableEnd-DefaultTable
        dw      Pairs-DefaultTable

; the characters of a word: digits, letters and _. Character 0 is the top bit of the first byte
        db      000h, 000h, 000h, 000h, 000h, 000h, 0FFh, 0C0h
        db      07Fh, 0FFh, 0FFh, 0E1h, 07Fh, 0FFh, 0FFh, 0E0h
        db      000h, 000h, 000h, 000h, 000h, 000h, 000h, 000h
        db      000h, 000h, 000h, 000h, 000h, 000h, 000h, 000h

; the keys that have a command
        db      0FFh, 0FBh, 0FFh, 0FFh, 000h, 000h, 000h, 000h
        db      000h, 000h, 000h, 000h, 000h, 000h, 000h, 001h
        db      000h, 000h, 000h, 000h, 000h, 000h, 000h, 000h
        db      000h, 000h, 000h, 000h, 000h, 000h, 000h, 001h

; where the tables of keys are, and how many keys each has
        dw      Keys0-DefaultTable, (Keys1-Keys0)/size KEYENTRY
        dw      Keys1-DefaultTable, (Keys2-Keys1)/size KEYENTRY
        dw      Keys2-DefaultTable, (Keys3-Keys2)/size KEYENTRY
        dw      Keys3-DefaultTable, (Keys4-Keys3)/size KEYENTRY
        dw      Keys4-DefaultTable, (Macros-Keys4)/size KEYENTRY

; table 0: the keys that give a character
Keys0                   label   byte
        KEYENTRY <'A'-40h, 0, mWordLeft-DefaultTable>
        KEYENTRY <'C'-40h, 0, mPageDown-DefaultTable>
        KEYENTRY <'D'-40h, 0, mCursorRight-DefaultTable>
        KEYENTRY <'E'-40h, 0, mCursorUp-DefaultTable>
        KEYENTRY <'F'-40h, 0, mWordRight-DefaultTable>
        KEYENTRY <'G'-40h, 0, mDeleteChar-DefaultTable>
        KEYENTRY <'H'-40h, 0, mDeleteCharLeft-DefaultTable>
        KEYENTRY <'I'-40h, 0, mTab-DefaultTable>
        KEYENTRY <'K'-40h, 0, mAfterCtrlK-DefaultTable>
        KEYENTRY <'L'-40h, 0, mSearchAgain-DefaultTable>
        KEYENTRY <'N'-40h, 0, mInsertLine-DefaultTable>
        KEYENTRY <'O'-40h, 0, mAfterCtrlO-DefaultTable>
        KEYENTRY <'P'-40h, 0, mInsertControlChar-DefaultTable>
        KEYENTRY <'Q'-40h, 0, mAfterCtrlQ-DefaultTable>
        KEYENTRY <'R'-40h, 0, mPageUp-DefaultTable>
        KEYENTRY <'S'-40h, 0, mCursorLeft-DefaultTable>
        KEYENTRY <'T'-40h, 0, mDeleteWord-DefaultTable>
        KEYENTRY <'V'-40h, 0, mToggleInsert-DefaultTable>
        KEYENTRY <'W'-40h, 0, mScrollUp-DefaultTable>
        KEYENTRY <'X'-40h, 0, mCursorDown-DefaultTable>
        KEYENTRY <'Y'-40h, 0, mDeleteLine-DefaultTable>
        KEYENTRY <'Z'-40h, 0, mScrollDown-DefaultTable>
ifdef TC101
        KEYENTRY <127, 0, mDeleteCharLeft-DefaultTable>                 ; Ctrl-Backspace
endif

; table 1: the keys without a character, by their second byte
Keys1                   label   byte
ifndef TC101
        KEYENTRY <14, 0, mDeleteCharLeft-DefaultTable>
        KEYENTRY <9, 0, mTab-DefaultTable>
endif
        KEYENTRY <71, 0, mLeftOfLine-DefaultTable>                      ; Home
        KEYENTRY <72, 0, mCursorUp-DefaultTable>                        ; Up
        KEYENTRY <73, 0, mPageUp-DefaultTable>                          ; PgUp
        KEYENTRY <75, 0, mCursorLeft-DefaultTable>                      ; Left
        KEYENTRY <77, 0, mCursorRight-DefaultTable>                     ; Right
        KEYENTRY <79, 0, mRightOfLine-DefaultTable>                     ; End
        KEYENTRY <80, 0, mCursorDown-DefaultTable>                      ; Down
        KEYENTRY <81, 0, mPageDown-DefaultTable>                        ; PgDn
        KEYENTRY <82, 0, mToggleInsert-DefaultTable>                    ; Ins
        KEYENTRY <83, 0, mDeleteChar-DefaultTable>                      ; Del
        KEYENTRY <115, 0, mWordLeft-DefaultTable>                       ; Ctrl-Left
        KEYENTRY <116, 0, mWordRight-DefaultTable>                      ; Ctrl-Right
        KEYENTRY <117, 0, mBottomOfScreen-DefaultTable>                 ; Ctrl-End
        KEYENTRY <118, 0, mBottomOfFile-DefaultTable>                   ; Ctrl-PgDn
        KEYENTRY <119, 0, mTopOfScreen-DefaultTable>                    ; Ctrl-Home
        KEYENTRY <132, 0, mTopOfFile-DefaultTable>                      ; Ctrl-PgUp
ifndef TC101
        KEYENTRY <27, 0, mUndoCommand-DefaultTable>
endif

; table 2: the keys after Ctrl-K
Keys2                   label   byte
        KEYENTRY <'B'-LETTER, NEXT_CTRL, mSetBlockBegin-DefaultTable>
        KEYENTRY <'C'-LETTER, NEXT_CTRL, mCopyBlock-DefaultTable>
        KEYENTRY <'D'-LETTER, NEXT_CTRL, mExitEditor-DefaultTable>
        KEYENTRY <'H'-LETTER, NEXT_CTRL, mHideBlock-DefaultTable>
        KEYENTRY <'I'-LETTER, NEXT_CTRL, mBlockIndent-DefaultTable>
        KEYENTRY <'K'-LETTER, NEXT_CTRL, mSetBlockEnd-DefaultTable>
        KEYENTRY <'L'-LETTER, NEXT_CTRL, mMarkLine-DefaultTable>
        KEYENTRY <'P'-LETTER, NEXT_CTRL, mPrintBlock-DefaultTable>
        KEYENTRY <'Q'-LETTER, NEXT_CTRL, mExitEditor-DefaultTable>
        KEYENTRY <'R'-LETTER, NEXT_CTRL, mReadBlock-DefaultTable>
        KEYENTRY <'S'-LETTER, NEXT_CTRL, mSaveFile-DefaultTable>
        KEYENTRY <'T'-LETTER, NEXT_CTRL, mMarkWord-DefaultTable>
        KEYENTRY <'U'-LETTER, NEXT_CTRL, mBlockUnindent-DefaultTable>
        KEYENTRY <'V'-LETTER, NEXT_CTRL, mMoveBlock-DefaultTable>
        KEYENTRY <'W'-LETTER, NEXT_CTRL, mWriteBlock-DefaultTable>
        KEYENTRY <'Y'-LETTER, NEXT_CTRL, mDeleteBlock-DefaultTable>
        KEYENTRY <'0', NEXT_PLAIN, mSetMarker0-DefaultTable>
        KEYENTRY <'1', NEXT_PLAIN, mSetMarker1-DefaultTable>
        KEYENTRY <'2', NEXT_PLAIN, mSetMarker2-DefaultTable>
        KEYENTRY <'3', NEXT_PLAIN, mSetMarker3-DefaultTable>
        KEYENTRY <'4', NEXT_PLAIN, mSetMarker4-DefaultTable>
        KEYENTRY <'5', NEXT_PLAIN, mSetMarker5-DefaultTable>
        KEYENTRY <'6', NEXT_PLAIN, mSetMarker6-DefaultTable>
        KEYENTRY <'7', NEXT_PLAIN, mSetMarker7-DefaultTable>
        KEYENTRY <'8', NEXT_PLAIN, mSetMarker8-DefaultTable>
        KEYENTRY <'9', NEXT_PLAIN, mSetMarker9-DefaultTable>

; table 3: the keys after Ctrl-Q
Keys3                   label   byte
        KEYENTRY <'A'-LETTER, NEXT_CTRL, mFindAndReplace-DefaultTable>
        KEYENTRY <'B'-LETTER, NEXT_CTRL, mMoveToBlockBegin-DefaultTable>
        KEYENTRY <'C'-LETTER, NEXT_CTRL, mBottomOfFile-DefaultTable>
        KEYENTRY <'D'-LETTER, NEXT_CTRL, mRightOfLine-DefaultTable>
        KEYENTRY <'E'-LETTER, NEXT_CTRL, mTopOfScreen-DefaultTable>
        KEYENTRY <'F'-LETTER, NEXT_CTRL, mFindString-DefaultTable>
        KEYENTRY <'K'-LETTER, NEXT_CTRL, mMoveToBlockEnd-DefaultTable>
ifdef TC101
        KEYENTRY <'L'-LETTER, NEXT_CTRL, mRestoreLine-DefaultTable>
endif
        KEYENTRY <'P'-LETTER, NEXT_CTRL, mMoveToPreviousPos-DefaultTable>
        KEYENTRY <'R'-LETTER, NEXT_CTRL, mTopOfFile-DefaultTable>
        KEYENTRY <'S'-LETTER, NEXT_CTRL, mLeftOfLine-DefaultTable>
        KEYENTRY <'X'-LETTER, NEXT_CTRL, mBottomOfScreen-DefaultTable>
        KEYENTRY <'Y'-LETTER, NEXT_CTRL, mDeleteToEndOfLine-DefaultTable>
        KEYENTRY <'0', NEXT_PLAIN, mMoveToMarker0-DefaultTable>
        KEYENTRY <'1', NEXT_PLAIN, mMoveToMarker1-DefaultTable>
        KEYENTRY <'2', NEXT_PLAIN, mMoveToMarker2-DefaultTable>
        KEYENTRY <'3', NEXT_PLAIN, mMoveToMarker3-DefaultTable>
        KEYENTRY <'4', NEXT_PLAIN, mMoveToMarker4-DefaultTable>
        KEYENTRY <'5', NEXT_PLAIN, mMoveToMarker5-DefaultTable>
        KEYENTRY <'6', NEXT_PLAIN, mMoveToMarker6-DefaultTable>
        KEYENTRY <'7', NEXT_PLAIN, mMoveToMarker7-DefaultTable>
        KEYENTRY <'8', NEXT_PLAIN, mMoveToMarker8-DefaultTable>
        KEYENTRY <'9', NEXT_PLAIN, mMoveToMarker9-DefaultTable>
        KEYENTRY <'['-LETTER, NEXT_CTRL, mMatchPair-DefaultTable>
        KEYENTRY <']'-LETTER, NEXT_CTRL, mMatchPairBackward-DefaultTable>

; table 4: the keys after Ctrl-O
Keys4                   label   byte
        KEYENTRY <'F'-LETTER, NEXT_CTRL, mToggleOptimalFill-DefaultTable>
        KEYENTRY <'I'-LETTER, NEXT_CTRL, mToggleAutoindent-DefaultTable>
        KEYENTRY <'O'-LETTER, NEXT_CTRL, mBreakLine-DefaultTable>
        KEYENTRY <'R'-LETTER, NEXT_CTRL, mCursorThroughTabs-DefaultTable>
        KEYENTRY <'T'-LETTER, NEXT_CTRL, mToggleTabs-DefaultTable>
        KEYENTRY <'U'-LETTER, NEXT_CTRL, mToggleUnindent-DefaultTable>

; the macros. What the IDE does for mReturn10 and mReturn19 is not known; TEMC has no name for them
Macros                  label   byte
mAfterCtrlK             db      OP_TABLE, 2, OP_END
mAfterCtrlQ             db      OP_TABLE, 3, OP_END
mAfterCtrlO             db      OP_TABLE, 4, OP_END
mCharLeft               db      CursorLeft, OP_END
mCharRight              db      CursorRight, OP_END
mNextChar               db      CursorCharRight, OP_END
mPreviousChar           db      CursorCharLeft, OP_END
mCursorRight            db      CursorSwitchedRight, OP_END
mCursorLeft             db      CursorSwitchedLeft, OP_END
mCursorUp               db      CursorUp, OP_END
mCursorDown             db      CursorDown, OP_END
mScrollDown             db      ScrollScreenUp, FixCursorPos, OP_END
mScrollUp               db      ScrollScreenDown, FixCursorPos, OP_END
mPageUp                 db      FixScreenPos, PageUp, FixCursorPos, OP_END
mPageDown               db      FixScreenPos, PageDown, FixCursorPos, OP_END
mWordLeft               db      WordLeft, OP_END
mWordRight              db      WordRight, OP_END
mDeleteCharLeft         db      BackspaceDelete, OP_END
mDeleteChar             db      DeleteChar, OP_END
mDeleteLine             db      DeleteLine, LeftOfLine, OP_END
mDeleteToEndOfLine      db      DeleteToEOL, OP_END
mDeleteWord             db      DeleteWord, OP_END
ifdef TC101
mRestoreLine            db      RestoreLine, OP_END
endif
mLeftOfLine             db      LeftOfLine, OP_END
mRightOfLine            db      RightOfLine, OP_END
mTopOfScreen            db      SetPrevPos, TopOfScreen, OP_END
mBottomOfScreen         db      SetPrevPos, BottomOfScreen, OP_END
mTopOfFile              db      SetPrevPos, HomeCursor, OP_END
mBottomOfFile           db      SetPrevPos, EndCursor, OP_END
mBreakLine              db      RightOfLine, NEW_LINE, OP_END
mSetBlockBegin          db      HideBlock, SetBlockBeg, HighlightBlock, OP_END
mSetBlockEnd            db      HideBlock, SetBlockEnd, HighlightBlock, OP_END
mMarkLine               db      HideBlock, SetTempPos, RightOfLine, CursorCharRight, SetBlockEnd
                        db      CursorCharLeft, LeftOfLine, SetBlockBeg, HighlightBlock, MoveToTempPos, OP_END
mMarkWord               db      HideBlock, SetTempPos, CursorRight, WordLeft, RightOfWord
                        db      SetBlockEnd, WordLeft, SetBlockBeg, HighlightBlock, MoveToTempPos, OP_END
mMoveToBlockBegin       db      SetPrevPos, MoveToBlockBeg, CenterFixScreenPos, OP_END
mMoveToBlockEnd         db      SetPrevPos, MoveToBlockEnd, CenterFixScreenPos, OP_END
mMoveToPreviousPos      db      SwapPrevPos, CenterFixScreenPos, OP_END
ifndef TC101
mUndoCommand            db      UnDo, OP_END
mRedoCommand            db      ReDo, OP_END
endif
mHideBlock              db      ToggleHideBlock, OP_END
mCopyBlock              db      CopyBlock, HighlightBlock, CenterFixScreenPos, OP_END
mMoveBlock              db      MoveBlock, HighlightBlock, CenterFixScreenPos, OP_END
mDeleteBlock            db      DeleteBlock, CenterFixScreenPos, HideBlock, OP_END
mBlockIndent            db      IndentBlock, OP_END
mBlockUnindent          db      OutdentBlock, OP_END
mInsertLine             db      NEW_LINE, CursorCharLeft, OP_END
mTab                    db      SmartTab, OP_END
mSetMarker0             db      OP_SETMARK, 0, OP_END
mSetMarker1             db      OP_SETMARK, 1, OP_END
mSetMarker2             db      OP_SETMARK, 2, OP_END
mSetMarker3             db      OP_SETMARK, 3, OP_END
mSetMarker4             db      OP_SETMARK, 4, OP_END
mSetMarker5             db      OP_SETMARK, 5, OP_END
mSetMarker6             db      OP_SETMARK, 6, OP_END
mSetMarker7             db      OP_SETMARK, 7, OP_END
mSetMarker8             db      OP_SETMARK, 8, OP_END
mSetMarker9             db      OP_SETMARK, 9, OP_END
mMoveToMarker0          db      OP_MOVEMARK, 0, CenterFixScreenPos, OP_END
mMoveToMarker1          db      OP_MOVEMARK, 1, CenterFixScreenPos, OP_END
mMoveToMarker2          db      OP_MOVEMARK, 2, CenterFixScreenPos, OP_END
mMoveToMarker3          db      OP_MOVEMARK, 3, CenterFixScreenPos, OP_END
mMoveToMarker4          db      OP_MOVEMARK, 4, CenterFixScreenPos, OP_END
mMoveToMarker5          db      OP_MOVEMARK, 5, CenterFixScreenPos, OP_END
mMoveToMarker6          db      OP_MOVEMARK, 6, CenterFixScreenPos, OP_END
mMoveToMarker7          db      OP_MOVEMARK, 7, CenterFixScreenPos, OP_END
mMoveToMarker8          db      OP_MOVEMARK, 8, CenterFixScreenPos, OP_END
mMoveToMarker9          db      OP_MOVEMARK, 9, CenterFixScreenPos, OP_END
mMatchPair              db      MatchPairForward, OP_END
mMatchPairBackward      db      MatchPairBackward, OP_END
mInsertControlChar      db      OP_LITERAL, OP_END
mExitEditor             db      OP_RETURN, 1,0, OP_END
mWriteBlock             db      OP_RETURN, 2,0, OP_END
mReadBlock              db      OP_RETURN, 3,0, OP_END
mFindString             db      OP_RETURN, 4,0, OP_END
mSearchAgain            db      OP_RETURN, 5,0, OP_END
mFindAndReplace         db      OP_RETURN, 6,0, OP_END
mWordHelp               db      OP_RETURN, 9,0, OP_END
mReturn10               db      OP_RETURN, 10,0, OP_END
mPrintBlock             db      OP_RETURN, 11,0, OP_END
ifdef TC100
; in 1.00 the IDE switches the modes of the editor
mToggleInsert           db      OP_RETURN, 12,0, OP_END
mToggleAutoindent       db      OP_RETURN, 13,0, OP_END
mToggleUnindent         db      OP_RETURN, 14,0, OP_END
mToggleOptimalFill      db      OP_RETURN, 15,0, OP_END
mToggleTabs             db      OP_RETURN, 16,0, OP_END
mCursorThroughTabs      db      OP_RETURN, 17,0, OP_END
else
mToggleInsert           db      ToggleInsert, OP_END
mToggleAutoindent       db      ToggleAutoIndent, OP_END
mToggleUnindent         db      ToggleAutoOutdent, OP_END
mToggleOptimalFill      db      ToggleOptimalFillMode, OP_END
mToggleTabs             db      ToggleTabbingMode, OP_END
mCursorThroughTabs      db      ToggleCursorThroughTabMode, OP_END
endif
mSaveFile               db      OP_RETURN, 18,0, OP_END
mReturn19               db      OP_RETURN, 19,0, OP_END

; the characters that go together
Pairs                   label   byte
        PAIR    <0, '/', '*', '*', '/'>
        PAIR    <1, '(', 0, ')', 0>
        PAIR    <1, '[', 0, ']', 0>
        PAIR    <1, '{', 0, '}', 0>
        PAIR    <1, '<', 0, '>', 0>
        PAIR    <0, '"', 0, '"', 0>
        PAIR    <0, "'", 0, "'", 0>
        PAIR    <2, 0, 0, 0, 0>
TableEnd                label   byte
ifdef TC100
; in 1.00 the table was cut out of a program as 1001 bytes. What follows it there is the start of the compiler's
; list of the places of its messages (TCC.EXE has the same list); nothing here uses it
        db      17 dup (0)
        dw       738,  746,  774,  802,  833,  864,  898,  912,  938,  958,  983, 1025
        dw      1046, 1079, 1108, 1136, 1169, 1211, 1231, 1254, 1274, 1303, 1327, 1352
        dw      1371, 1401, 1425, 1450, 1478, 1507, 1536, 1558, 1595, 1632, 1653, 1693
        dw      1723, 1748, 1773, 1799, 1817, 1870, 1927,    0, 1945, 1972, 2007, 2037
        dw      2056, 2083, 2118, 2147, 2181, 2208, 2236, 2266, 2289, 2322,    0, 2342
        dw      2358, 2393, 2416, 2439, 2462, 2501, 2527, 2552, 2576, 2595, 2617, 2645
        dw         0, 2665, 2689, 2716, 2736, 2783, 2831, 2862, 2894, 2930, 2955, 2983
        dw      3011, 3058, 3100, 3125, 3152, 3189, 3211, 3235
        db      0BCh                            ; half of 0CBCh
endif
DefaultTable            endp

        end
