; DEFTABLE: the keys of the editor as the IDE has them, for the command that puts back the default ones.
; KEYTABLE.PAS has the layout, and TEMC makes such tables (bc20/temc/src/include/CONFIG.H); the names of the
; editor's commands are those of TEMC. It is data, but Turbo Pascal links it as a routine.

        .model  tpascal

OP_END                  equ     1       ; the end of a macro
OP_TABLE                equ     2       ; + table: read another key, and look it up there
OP_RETURN               equ     3       ; + word: leave the editor with this number, a command of the IDE
OP_MOVEMARK             equ     36h     ; + number
OP_SETMARK              equ     37h     ; + number
OP_LITERAL              equ     39h     ; + character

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
SetBlockBeg                 equ  42
SetBlockEnd                 equ  43
HighlightBlock              equ  44
ToggleHideBlock             equ  45
MoveToBlockBeg              equ  46
MoveToBlockEnd              equ  47
CopyBlock                   equ  48
MoveBlock                   equ  49
DeleteBlock                 equ  50
SetPrevPos                  equ  51
SwapPrevPos                 equ  52
FixCursorPos                equ  61
FixScreenPos                equ  62
CenterFixScreenPos          equ  63
SetTempPos                  equ  65
MoveToTempPos               equ  66
IndentBlock                 equ  69
OutdentBlock                equ  70
ToggleAutoIndent            equ  71
ToggleAutoOutdent           equ  73
RightOfWord                 equ  75
MatchPairForward            equ  76
MatchPairBackward           equ  77
HideBlock                   equ  78
ToggleTabbingMode           equ  80
ToggleOptimalFillMode       equ  82
SmartTab                    equ  83
CursorSwitchedRight         equ  84
CursorSwitchedLeft          equ  85
PageUp                      equ  86
PageDown                    equ  87
ToggleCursorThroughTabMode  equ  89
UnDo                        equ  91
ReDo                        equ  92

NEXT_PLAIN              equ     0       ; a key after the first: as it is
NEXT_CTRL               equ     1       ; with or without Ctrl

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

; table 1: the keys without a character, by their second byte
Keys1                   label   byte
        KEYENTRY <14, 0, mDeleteCharLeft-DefaultTable>
        KEYENTRY <9, 0, mTab-DefaultTable>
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
        KEYENTRY <27, 0, mUndoCommand-DefaultTable>

; table 2: the keys after Ctrl-K
Keys2                   label   byte
        KEYENTRY <'B'-40h, NEXT_CTRL, mSetBlockBegin-DefaultTable>
        KEYENTRY <'C'-40h, NEXT_CTRL, mCopyBlock-DefaultTable>
        KEYENTRY <'D'-40h, NEXT_CTRL, mExitEditor-DefaultTable>
        KEYENTRY <'H'-40h, NEXT_CTRL, mHideBlock-DefaultTable>
        KEYENTRY <'I'-40h, NEXT_CTRL, mBlockIndent-DefaultTable>
        KEYENTRY <'K'-40h, NEXT_CTRL, mSetBlockEnd-DefaultTable>
        KEYENTRY <'L'-40h, NEXT_CTRL, mMarkLine-DefaultTable>
        KEYENTRY <'P'-40h, NEXT_CTRL, mPrintBlock-DefaultTable>
        KEYENTRY <'Q'-40h, NEXT_CTRL, mExitEditor-DefaultTable>
        KEYENTRY <'R'-40h, NEXT_CTRL, mReadBlock-DefaultTable>
        KEYENTRY <'S'-40h, NEXT_CTRL, mSaveFile-DefaultTable>
        KEYENTRY <'T'-40h, NEXT_CTRL, mMarkWord-DefaultTable>
        KEYENTRY <'U'-40h, NEXT_CTRL, mBlockUnindent-DefaultTable>
        KEYENTRY <'V'-40h, NEXT_CTRL, mMoveBlock-DefaultTable>
        KEYENTRY <'W'-40h, NEXT_CTRL, mWriteBlock-DefaultTable>
        KEYENTRY <'Y'-40h, NEXT_CTRL, mDeleteBlock-DefaultTable>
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
        KEYENTRY <'A'-40h, NEXT_CTRL, mFindAndReplace-DefaultTable>
        KEYENTRY <'B'-40h, NEXT_CTRL, mMoveToBlockBegin-DefaultTable>
        KEYENTRY <'C'-40h, NEXT_CTRL, mBottomOfFile-DefaultTable>
        KEYENTRY <'D'-40h, NEXT_CTRL, mRightOfLine-DefaultTable>
        KEYENTRY <'E'-40h, NEXT_CTRL, mTopOfScreen-DefaultTable>
        KEYENTRY <'F'-40h, NEXT_CTRL, mFindString-DefaultTable>
        KEYENTRY <'K'-40h, NEXT_CTRL, mMoveToBlockEnd-DefaultTable>
        KEYENTRY <'P'-40h, NEXT_CTRL, mMoveToPreviousPos-DefaultTable>
        KEYENTRY <'R'-40h, NEXT_CTRL, mTopOfFile-DefaultTable>
        KEYENTRY <'S'-40h, NEXT_CTRL, mLeftOfLine-DefaultTable>
        KEYENTRY <'X'-40h, NEXT_CTRL, mBottomOfScreen-DefaultTable>
        KEYENTRY <'Y'-40h, NEXT_CTRL, mDeleteToEndOfLine-DefaultTable>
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
        KEYENTRY <'['-40h, NEXT_CTRL, mMatchPair-DefaultTable>
        KEYENTRY <']'-40h, NEXT_CTRL, mMatchPairBackward-DefaultTable>

; table 4: the keys after Ctrl-O
Keys4                   label   byte
        KEYENTRY <'F'-40h, NEXT_CTRL, mToggleOptimalFill-DefaultTable>
        KEYENTRY <'I'-40h, NEXT_CTRL, mToggleAutoindent-DefaultTable>
        KEYENTRY <'O'-40h, NEXT_CTRL, mBreakLine-DefaultTable>
        KEYENTRY <'R'-40h, NEXT_CTRL, mCursorThroughTabs-DefaultTable>
        KEYENTRY <'T'-40h, NEXT_CTRL, mToggleTabs-DefaultTable>
        KEYENTRY <'U'-40h, NEXT_CTRL, mToggleUnindent-DefaultTable>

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
mLeftOfLine             db      LeftOfLine, OP_END
mRightOfLine            db      RightOfLine, OP_END
mTopOfScreen            db      SetPrevPos, TopOfScreen, OP_END
mBottomOfScreen         db      SetPrevPos, BottomOfScreen, OP_END
mTopOfFile              db      SetPrevPos, HomeCursor, OP_END
mBottomOfFile           db      SetPrevPos, EndCursor, OP_END
mBreakLine              db      RightOfLine, OP_LITERAL, 13, OP_END
mSetBlockBegin          db      HideBlock, SetBlockBeg, HighlightBlock, OP_END
mSetBlockEnd            db      HideBlock, SetBlockEnd, HighlightBlock, OP_END
mMarkLine               db      HideBlock, SetTempPos, RightOfLine, CursorCharRight, SetBlockEnd
                        db      CursorCharLeft, LeftOfLine, SetBlockBeg, HighlightBlock, MoveToTempPos, OP_END
mMarkWord               db      HideBlock, SetTempPos, CursorRight, WordLeft, RightOfWord
                        db      SetBlockEnd, WordLeft, SetBlockBeg, HighlightBlock, MoveToTempPos, OP_END
mMoveToBlockBegin       db      SetPrevPos, MoveToBlockBeg, CenterFixScreenPos, OP_END
mMoveToBlockEnd         db      SetPrevPos, MoveToBlockEnd, CenterFixScreenPos, OP_END
mMoveToPreviousPos      db      SwapPrevPos, CenterFixScreenPos, OP_END
mUndoCommand            db      UnDo, OP_END
mRedoCommand            db      ReDo, OP_END
mHideBlock              db      ToggleHideBlock, OP_END
mCopyBlock              db      CopyBlock, HighlightBlock, CenterFixScreenPos, OP_END
mMoveBlock              db      MoveBlock, HighlightBlock, CenterFixScreenPos, OP_END
mDeleteBlock            db      DeleteBlock, CenterFixScreenPos, HideBlock, OP_END
mBlockIndent            db      IndentBlock, OP_END
mBlockUnindent          db      OutdentBlock, OP_END
mInsertLine             db      OP_LITERAL, 13, CursorCharLeft, OP_END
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
mToggleInsert           db      ToggleInsert, OP_END
mToggleAutoindent       db      ToggleAutoIndent, OP_END
mToggleUnindent         db      ToggleAutoOutdent, OP_END
mToggleOptimalFill      db      ToggleOptimalFillMode, OP_END
mToggleTabs             db      ToggleTabbingMode, OP_END
mCursorThroughTabs      db      ToggleCursorThroughTabMode, OP_END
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
DefaultTable            endp

        end
