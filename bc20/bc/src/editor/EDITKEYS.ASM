; /* target: ovr383 */
; only data
; EDITKEYS.ASM: the keys of the editor, until the configuration file (section 9) or BCINST gives others. TEMC makes
; such tables; KEYTABLE.INC has the layout, and the names of the commands are TEMC's. The numbers are those of the
; table in EDITCMDS.ASM. BCINST has the same table (bc20/bcinst/src/DEFTABLE.ASM).

ifdef   TC101
SHIFT                   equ     1       ; the commands from 42 on: RestoreLine is a command more
AFTERCTRL               equ     0       ; the second key after Ctrl-K, Ctrl-O and Ctrl-Q stands in the tables as the letter
else
SHIFT                   equ     0
AFTERCTRL               equ     40h     ; and here as its control character
endif

OP_END                  equ     1       ; the end of a macro
OP_TABLE                equ     2       ; + table: read another key, and look it up there
OP_RETURN               equ     3       ; + word: leave the editor with this number, a command of the IDE
OP_MOVEMARK             equ     36h+SHIFT     ; + number
OP_SETMARK              equ     37h+SHIFT     ; + number
OP_LITERAL              equ     39h+SHIFT     ; + character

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
ifdef   TC101
RestoreLine                 equ  42
endif
SetBlockBeg                 equ  42+SHIFT
SetBlockEnd                 equ  43+SHIFT
HighlightBlock              equ  44+SHIFT
ToggleHideBlock             equ  45+SHIFT
MoveToBlockBeg              equ  46+SHIFT
MoveToBlockEnd              equ  47+SHIFT
CopyBlock                   equ  48+SHIFT
MoveBlock                   equ  49+SHIFT
DeleteBlock                 equ  50+SHIFT
SetPrevPos                  equ  51+SHIFT
SwapPrevPos                 equ  52+SHIFT
FixCursorPos                equ  61+SHIFT
FixScreenPos                equ  62+SHIFT
CenterFixScreenPos          equ  63+SHIFT
SetTempPos                  equ  65+SHIFT
MoveToTempPos               equ  66+SHIFT
IndentBlock                 equ  69+SHIFT
OutdentBlock                equ  70+SHIFT
ToggleAutoIndent            equ  71+SHIFT
ToggleAutoOutdent           equ  73+SHIFT
RightOfWord                 equ  75+SHIFT
MatchPairForward            equ  76+SHIFT
MatchPairBackward           equ  77+SHIFT
HideBlock                   equ  78+SHIFT
ToggleTabbingMode           equ  80+SHIFT
ToggleOptimalFillMode       equ  82+SHIFT
SmartTab                    equ  83+SHIFT
CursorSwitchedRight         equ  84+SHIFT
CursorSwitchedLeft          equ  85+SHIFT
PageUp                      equ  86+SHIFT
PageDown                    equ  87+SHIFT
ToggleCursorThroughTabMode  equ  89+SHIFT
ifndef  TC101
UnDo                        equ  91
ReDo                        equ  92
endif

        include KEYTABLE.INC

EDITKEYS_TEXT           segment para public '@OVYDATA'
        assume  cs:EDITKEYS_TEXT
        public  EDITORKEYS

EDITORKEYS              label   byte
        dw      TableEnd-EDITORKEYS
        dw      Pairs-EDITORKEYS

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
        dw      Keys0-EDITORKEYS, (Keys1-Keys0)/size KEYENTRY
        dw      Keys1-EDITORKEYS, (Keys2-Keys1)/size KEYENTRY
        dw      Keys2-EDITORKEYS, (Keys3-Keys2)/size KEYENTRY
        dw      Keys3-EDITORKEYS, (Keys4-Keys3)/size KEYENTRY
        dw      Keys4-EDITORKEYS, (Macros-Keys4)/size KEYENTRY

; table 0: the keys that give a character
Keys0                   label   byte
        KEYENTRY <'A'-40h, 0, mWordLeft-EDITORKEYS>
        KEYENTRY <'C'-40h, 0, mPageDown-EDITORKEYS>
        KEYENTRY <'D'-40h, 0, mCursorRight-EDITORKEYS>
        KEYENTRY <'E'-40h, 0, mCursorUp-EDITORKEYS>
        KEYENTRY <'F'-40h, 0, mWordRight-EDITORKEYS>
        KEYENTRY <'G'-40h, 0, mDeleteChar-EDITORKEYS>
        KEYENTRY <'H'-40h, 0, mDeleteCharLeft-EDITORKEYS>
        KEYENTRY <'I'-40h, 0, mTab-EDITORKEYS>
        KEYENTRY <'K'-40h, 0, mAfterCtrlK-EDITORKEYS>
        KEYENTRY <'L'-40h, 0, mSearchAgain-EDITORKEYS>
        KEYENTRY <'N'-40h, 0, mInsertLine-EDITORKEYS>
        KEYENTRY <'O'-40h, 0, mAfterCtrlO-EDITORKEYS>
        KEYENTRY <'P'-40h, 0, mInsertControlChar-EDITORKEYS>
        KEYENTRY <'Q'-40h, 0, mAfterCtrlQ-EDITORKEYS>
        KEYENTRY <'R'-40h, 0, mPageUp-EDITORKEYS>
        KEYENTRY <'S'-40h, 0, mCursorLeft-EDITORKEYS>
        KEYENTRY <'T'-40h, 0, mDeleteWord-EDITORKEYS>
        KEYENTRY <'V'-40h, 0, mToggleInsert-EDITORKEYS>
        KEYENTRY <'W'-40h, 0, mScrollUp-EDITORKEYS>
        KEYENTRY <'X'-40h, 0, mCursorDown-EDITORKEYS>
        KEYENTRY <'Y'-40h, 0, mDeleteLine-EDITORKEYS>
        KEYENTRY <'Z'-40h, 0, mScrollDown-EDITORKEYS>
ifdef   TC101
        KEYENTRY <127, 0, mDeleteCharLeft-EDITORKEYS>                 ; Ctrl-Backspace
endif

; table 1: the keys without a character, by their second byte
Keys1                   label   byte
ifndef  TC101
        KEYENTRY <14, 0, mDeleteCharLeft-EDITORKEYS>
        KEYENTRY <9, 0, mTab-EDITORKEYS>
endif
        KEYENTRY <71, 0, mLeftOfLine-EDITORKEYS>                      ; Home
        KEYENTRY <72, 0, mCursorUp-EDITORKEYS>                        ; Up
        KEYENTRY <73, 0, mPageUp-EDITORKEYS>                          ; PgUp
        KEYENTRY <75, 0, mCursorLeft-EDITORKEYS>                      ; Left
        KEYENTRY <77, 0, mCursorRight-EDITORKEYS>                     ; Right
        KEYENTRY <79, 0, mRightOfLine-EDITORKEYS>                     ; End
        KEYENTRY <80, 0, mCursorDown-EDITORKEYS>                      ; Down
        KEYENTRY <81, 0, mPageDown-EDITORKEYS>                        ; PgDn
        KEYENTRY <82, 0, mToggleInsert-EDITORKEYS>                    ; Ins
        KEYENTRY <83, 0, mDeleteChar-EDITORKEYS>                      ; Del
        KEYENTRY <115, 0, mWordLeft-EDITORKEYS>                       ; Ctrl-Left
        KEYENTRY <116, 0, mWordRight-EDITORKEYS>                      ; Ctrl-Right
        KEYENTRY <117, 0, mBottomOfScreen-EDITORKEYS>                 ; Ctrl-End
        KEYENTRY <118, 0, mBottomOfFile-EDITORKEYS>                   ; Ctrl-PgDn
        KEYENTRY <119, 0, mTopOfScreen-EDITORKEYS>                    ; Ctrl-Home
        KEYENTRY <132, 0, mTopOfFile-EDITORKEYS>                      ; Ctrl-PgUp
ifndef  TC101
        KEYENTRY <27, 0, mUndoCommand-EDITORKEYS>
endif

; table 2: the keys after Ctrl-K
Keys2                   label   byte
        KEYENTRY <'B'-AFTERCTRL, SAME_CTRL, mSetBlockBegin-EDITORKEYS>
        KEYENTRY <'C'-AFTERCTRL, SAME_CTRL, mCopyBlock-EDITORKEYS>
        KEYENTRY <'D'-AFTERCTRL, SAME_CTRL, mExitEditor-EDITORKEYS>
        KEYENTRY <'H'-AFTERCTRL, SAME_CTRL, mHideBlock-EDITORKEYS>
        KEYENTRY <'I'-AFTERCTRL, SAME_CTRL, mBlockIndent-EDITORKEYS>
        KEYENTRY <'K'-AFTERCTRL, SAME_CTRL, mSetBlockEnd-EDITORKEYS>
        KEYENTRY <'L'-AFTERCTRL, SAME_CTRL, mMarkLine-EDITORKEYS>
        KEYENTRY <'P'-AFTERCTRL, SAME_CTRL, mPrintBlock-EDITORKEYS>
        KEYENTRY <'Q'-AFTERCTRL, SAME_CTRL, mExitEditor-EDITORKEYS>
        KEYENTRY <'R'-AFTERCTRL, SAME_CTRL, mReadBlock-EDITORKEYS>
        KEYENTRY <'S'-AFTERCTRL, SAME_CTRL, mSaveFile-EDITORKEYS>
        KEYENTRY <'T'-AFTERCTRL, SAME_CTRL, mMarkWord-EDITORKEYS>
        KEYENTRY <'U'-AFTERCTRL, SAME_CTRL, mBlockUnindent-EDITORKEYS>
        KEYENTRY <'V'-AFTERCTRL, SAME_CTRL, mMoveBlock-EDITORKEYS>
        KEYENTRY <'W'-AFTERCTRL, SAME_CTRL, mWriteBlock-EDITORKEYS>
        KEYENTRY <'Y'-AFTERCTRL, SAME_CTRL, mDeleteBlock-EDITORKEYS>
        KEYENTRY <'0', 0, mSetMarker0-EDITORKEYS>
        KEYENTRY <'1', 0, mSetMarker1-EDITORKEYS>
        KEYENTRY <'2', 0, mSetMarker2-EDITORKEYS>
        KEYENTRY <'3', 0, mSetMarker3-EDITORKEYS>
        KEYENTRY <'4', 0, mSetMarker4-EDITORKEYS>
        KEYENTRY <'5', 0, mSetMarker5-EDITORKEYS>
        KEYENTRY <'6', 0, mSetMarker6-EDITORKEYS>
        KEYENTRY <'7', 0, mSetMarker7-EDITORKEYS>
        KEYENTRY <'8', 0, mSetMarker8-EDITORKEYS>
        KEYENTRY <'9', 0, mSetMarker9-EDITORKEYS>

; table 3: the keys after Ctrl-Q
Keys3                   label   byte
        KEYENTRY <'A'-AFTERCTRL, SAME_CTRL, mFindAndReplace-EDITORKEYS>
        KEYENTRY <'B'-AFTERCTRL, SAME_CTRL, mMoveToBlockBegin-EDITORKEYS>
        KEYENTRY <'C'-AFTERCTRL, SAME_CTRL, mBottomOfFile-EDITORKEYS>
        KEYENTRY <'D'-AFTERCTRL, SAME_CTRL, mRightOfLine-EDITORKEYS>
        KEYENTRY <'E'-AFTERCTRL, SAME_CTRL, mTopOfScreen-EDITORKEYS>
        KEYENTRY <'F'-AFTERCTRL, SAME_CTRL, mFindString-EDITORKEYS>
        KEYENTRY <'K'-AFTERCTRL, SAME_CTRL, mMoveToBlockEnd-EDITORKEYS>
ifdef   TC101
        KEYENTRY <'L'-AFTERCTRL, SAME_CTRL, mRestoreLine-EDITORKEYS>
endif
        KEYENTRY <'P'-AFTERCTRL, SAME_CTRL, mMoveToPreviousPos-EDITORKEYS>
        KEYENTRY <'R'-AFTERCTRL, SAME_CTRL, mTopOfFile-EDITORKEYS>
        KEYENTRY <'S'-AFTERCTRL, SAME_CTRL, mLeftOfLine-EDITORKEYS>
        KEYENTRY <'X'-AFTERCTRL, SAME_CTRL, mBottomOfScreen-EDITORKEYS>
        KEYENTRY <'Y'-AFTERCTRL, SAME_CTRL, mDeleteToEndOfLine-EDITORKEYS>
        KEYENTRY <'0', 0, mMoveToMarker0-EDITORKEYS>
        KEYENTRY <'1', 0, mMoveToMarker1-EDITORKEYS>
        KEYENTRY <'2', 0, mMoveToMarker2-EDITORKEYS>
        KEYENTRY <'3', 0, mMoveToMarker3-EDITORKEYS>
        KEYENTRY <'4', 0, mMoveToMarker4-EDITORKEYS>
        KEYENTRY <'5', 0, mMoveToMarker5-EDITORKEYS>
        KEYENTRY <'6', 0, mMoveToMarker6-EDITORKEYS>
        KEYENTRY <'7', 0, mMoveToMarker7-EDITORKEYS>
        KEYENTRY <'8', 0, mMoveToMarker8-EDITORKEYS>
        KEYENTRY <'9', 0, mMoveToMarker9-EDITORKEYS>
        KEYENTRY <'['-AFTERCTRL, SAME_CTRL, mMatchPair-EDITORKEYS>
        KEYENTRY <']'-AFTERCTRL, SAME_CTRL, mMatchPairBackward-EDITORKEYS>

; table 4: the keys after Ctrl-O
Keys4                   label   byte
        KEYENTRY <'F'-AFTERCTRL, SAME_CTRL, mToggleOptimalFill-EDITORKEYS>
        KEYENTRY <'I'-AFTERCTRL, SAME_CTRL, mToggleAutoindent-EDITORKEYS>
        KEYENTRY <'O'-AFTERCTRL, SAME_CTRL, mBreakLine-EDITORKEYS>
        KEYENTRY <'R'-AFTERCTRL, SAME_CTRL, mCursorThroughTabs-EDITORKEYS>
        KEYENTRY <'T'-AFTERCTRL, SAME_CTRL, mToggleTabs-EDITORKEYS>
        KEYENTRY <'U'-AFTERCTRL, SAME_CTRL, mToggleUnindent-EDITORKEYS>

; the macros. TEMC has no name for what mReturn10 and mReturn19 do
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
ifdef   TC101
mRestoreLine            db      RestoreLine, OP_END
endif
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
ifndef  TC101
mUndoCommand            db      UnDo, OP_END
mRedoCommand            db      ReDo, OP_END
endif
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
                        db      128 dup (0)     ; room for a longer table
EDITKEYS_TEXT           ends
        end
