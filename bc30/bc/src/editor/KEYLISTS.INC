; KEYLISTS.INC: the two tables of keys that the editor of 3.0 comes with, in segments of their own: ALTKEYS.ASM has
; the one of 2.0 with what is new, CUAKEYS.ASM (CUA is defined) the one for the keys of Windows. KEYTABLE.INC has the
; layout. bc20/bc/src/editor/EDITKEYS.ASM is the table of 2.0; the macros have the same names here.

        include KEYTABLE.INC

OP_END                  equ     1       ; the end of a macro
OP_TABLE                equ     2       ; + list: read another key, and look it up there
OP_RETURN               equ     3       ; + word: give this number to the IDE, which does it
OP_MOVEMARK             equ     36h     ; + number
OP_SETMARK              equ     37h     ; + number
OP_LITERAL              equ     39h     ; + character

; the commands of the editor, as EDITCMDS.ASM has them. The names are TEMC's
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
UnDo                        equ  94
ReDo                        equ  95
ExtendBlockBeg              equ  101
ExtendBlockEnd              equ  102

; A key that gives a character has its code. The others have the number of the key in Windows (VK_...), and KEY more;
; only some digits and letters have a KEY, when Ctrl, Alt or Shift are down with them
KEY                     equ     36B0h
SHIFTED                 equ     80h
CTRLED                  equ     100h
ALTED                   equ     200h
K_BACK                  equ     KEY+8
K_TAB                   equ     KEY+9
K_PAGEUP                equ     KEY+21h
K_PAGEDOWN              equ     KEY+22h
K_END                   equ     KEY+23h
K_HOME                  equ     KEY+24h
K_LEFT                  equ     KEY+25h
K_UP                    equ     KEY+26h
K_RIGHT                 equ     KEY+27h
K_DOWN                  equ     KEY+28h
K_INS                   equ     KEY+2Dh
K_DEL                   equ     KEY+2Eh
K_STAR                  equ     KEY+6Ah         ; these three on the number pad
K_PLUS                  equ     KEY+6Bh
K_MINUS                 equ     KEY+6Dh
K_F1                    equ     KEY+70h
K_OPEN                  equ     KEY+0DBh        ; [
K_CLOSE                 equ     KEY+0DDh        ; ]

; one entry of a list: key and macro
ON      macro   key, macroName
        KEYENTRY <key, macroName-KeyTableStart>
        endm

; the second key after Ctrl-K, Ctrl-O or Ctrl-Q: the capital, the small letter, or Ctrl and the letter
LETTER  macro   letter, macroName
        ON      <letter>, macroName
        ON      <letter+20h>, macroName
        ON      <letter-40h>, macroName
        endm

; a number that the IDE gets
RETURN  macro   number
        db      OP_RETURN
        dw      0FC00h+number
        endm

; the numbers; those without a name are not known
R_PROMPT                equ     1Eh     ; after a change of the modes (inferred: the line with Insert and Indent)
R_FIND                  equ     2Ch
R_PRINT_BLOCK           equ     43h
R_READ_BLOCK            equ     45h
R_SEARCH_AGAIN          equ     46h
R_REPLACE               equ     47h
R_SAVE                  equ     4Dh
R_WRITE_BLOCK           equ     64h
R_EXIT                  equ     29h     ; to the menu

KEYS_DATA               segment para public 'FAR_DATA'
        assume  cs:KEYS_DATA

KeyTableStart           label   byte
        dw      TableEnd-KeyTableStart
        dw      Pairs-KeyTableStart

; the characters of a word: digits, letters and _, and the letters of Windows. Character 0 is the top bit of the
; first byte
        db      000h, 000h, 000h, 000h, 000h, 000h, 0FFh, 0C0h
        db      07Fh, 0FFh, 0FFh, 0E1h, 07Fh, 0FFh, 0FFh, 0E0h
        db      0FFh, 0FFh, 0FFh, 0E0h, 0FCh, 000h, 004h, 000h
        db      0FFh, 0FFh, 0FEh, 0FFh, 0FFh, 0FFh, 0FEh, 0FFh

; where the lists of keys are, and how many keys each has
        dw      Keys0-KeyTableStart, (Keys1-Keys0)/size KEYENTRY
        dw      Keys1-KeyTableStart, (Keys2-Keys1)/size KEYENTRY
        dw      Keys2-KeyTableStart, (Keys3-Keys2)/size KEYENTRY
        dw      Keys3-KeyTableStart, (Macros-Keys3)/size KEYENTRY

; list 0: the first key
Keys0                   label   byte
ifdef   CUA
        ON      <27>, mEscape
        ON      <'E'-40h>, mTopOfScreen
        ON      <'K'-40h>, mAfterCtrlK
        ON      <'O'-40h>, mAfterCtrlO
        ON      <'N'-40h>, mInsertLine
        ON      <'P'-40h>, mInsertControlChar
        ON      <'Q'-40h>, mAfterCtrlQ
        ON      <'T'-40h>, mDeleteWord
        ON      <'W'-40h>, mScrollUp
        ON      <'X'-40h>, mBottomOfScreen
        ON      <'Y'-40h>, mDeleteLine
        ON      <'Z'-40h>, mScrollDown
        ON      <K_STAR>, mStar
        ON      <K_MINUS>, mMinus
        ON      <K_PLUS>, mPlus
        ON      <K_BACK>, mDeleteCharLeft
        ON      <KEY+'0'+ALTED>, mReturn5F
        ON      <K_TAB+SHIFTED>, mDeleteCharLeft
        ON      <K_TAB>, mTab
        ON      <K_LEFT>, mCursorLeft
        ON      <K_RIGHT>, mCursorRight
        ON      <K_UP>, mCursorUp
        ON      <K_DOWN>, mCursorDown
        ON      <K_PAGEUP>, mPageUp
        ON      <K_PAGEDOWN>, mPageDown
        ON      <K_END>, mRightOfLine
        ON      <K_HOME>, mLeftOfLine
        ON      <K_INS>, mToggleInsert
        ON      <K_DEL>, mDeleteChar
        ON      <K_LEFT+CTRLED>, mWordLeft
        ON      <K_RIGHT+CTRLED>, mWordRight
        ON      <K_END+CTRLED>, mBottomOfFile
        ON      <K_HOME+CTRLED>, mTopOfFile
        ON      <K_LEFT+SHIFTED>, mExtendLeft
        ON      <K_RIGHT+SHIFTED>, mExtendRight
        ON      <K_UP+SHIFTED>, mExtendUp
        ON      <K_DOWN+SHIFTED>, mExtendDown
        ON      <K_END+SHIFTED>, mExtendRightOfLine
        ON      <K_HOME+SHIFTED>, mExtendLeftOfLine
        ON      <K_LEFT+CTRLED+SHIFTED>, mExtendWordLeft
        ON      <K_RIGHT+CTRLED+SHIFTED>, mExtendWordRight
        ON      <KEY+'E'+CTRLED+SHIFTED>, mExtendTopOfScreen
        ON      <KEY+'X'+CTRLED+SHIFTED>, mExtendBottomOfScreen
        ON      <K_END+CTRLED+SHIFTED>, mExtendBottomOfFile
        ON      <K_HOME+CTRLED+SHIFTED>, mExtendTopOfFile
        ON      <K_PAGEUP+SHIFTED>, mExtendPageUp
        ON      <K_PAGEDOWN+SHIFTED>, mExtendPageDown
        ON      <K_BACK>, mDeleteCharLeft
        ON      <K_BACK+CTRLED>, mDeleteCharLeft
        ON      <K_BACK+SHIFTED>, mDeleteCharLeft
        ON      <K_BACK+CTRLED+SHIFTED>, mDeleteCharLeft
        ON      <K_F1>, mReturn37
        ON      <KEY+'O'+CTRLED>, mReturn26
        ON      <KEY+'Y'+CTRLED+SHIFTED>, mDeleteToEndOfLine
        ON      <KEY+'I'+CTRLED+SHIFTED>, mBlockIndent
        ON      <KEY+'R'+CTRLED+SHIFTED>, mReadBlock
        ON      <KEY+'U'+CTRLED+SHIFTED>, mBlockUnindent
        ON      <KEY+'W'+CTRLED+SHIFTED>, mWriteBlock
        ON      <KEY+'0'+CTRLED+SHIFTED>, mSetMarker0
        ON      <KEY+'1'+CTRLED+SHIFTED>, mSetMarker1
        ON      <KEY+'2'+CTRLED+SHIFTED>, mSetMarker2
        ON      <KEY+'3'+CTRLED+SHIFTED>, mSetMarker3
        ON      <KEY+'4'+CTRLED+SHIFTED>, mSetMarker4
        ON      <KEY+'5'+CTRLED+SHIFTED>, mSetMarker5
        ON      <KEY+'6'+CTRLED+SHIFTED>, mSetMarker6
        ON      <KEY+'7'+CTRLED+SHIFTED>, mSetMarker7
        ON      <KEY+'8'+CTRLED+SHIFTED>, mSetMarker8
        ON      <KEY+'9'+CTRLED+SHIFTED>, mSetMarker9
        ON      <KEY+'0'+CTRLED>, mMoveToMarker0
        ON      <KEY+'1'+CTRLED>, mMoveToMarker1
        ON      <KEY+'2'+CTRLED>, mMoveToMarker2
        ON      <KEY+'3'+CTRLED>, mMoveToMarker3
        ON      <KEY+'4'+CTRLED>, mMoveToMarker4
        ON      <KEY+'5'+CTRLED>, mMoveToMarker5
        ON      <KEY+'6'+CTRLED>, mMoveToMarker6
        ON      <KEY+'7'+CTRLED>, mMoveToMarker7
        ON      <KEY+'8'+CTRLED>, mMoveToMarker8
        ON      <KEY+'9'+CTRLED>, mMoveToMarker9
        ON      <K_OPEN+CTRLED+SHIFTED>, mMatchPair
        ON      <K_CLOSE+CTRLED+SHIFTED>, mMatchPairBackward
else
        ON      <27>, mEscape
        ON      <'A'-40h>, mWordLeft
        ON      <'C'-40h>, mPageDown
        ON      <'D'-40h>, mCursorRight
        ON      <'E'-40h>, mCursorUp
        ON      <'F'-40h>, mWordRight
        ON      <'G'-40h>, mDeleteChar
        ON      <'H'-40h>, mDeleteCharLeft
        ON      <'I'-40h>, mTab
        ON      <'K'-40h>, mAfterCtrlK
        ON      <'L'-40h>, mSearchAgain
        ON      <'N'-40h>, mInsertLine
        ON      <'O'-40h>, mAfterCtrlO
        ON      <'P'-40h>, mInsertControlChar
        ON      <'Q'-40h>, mAfterCtrlQ
        ON      <'R'-40h>, mPageUp
        ON      <'S'-40h>, mCursorLeft
        ON      <'T'-40h>, mDeleteWord
        ON      <'V'-40h>, mToggleInsert
        ON      <'W'-40h>, mScrollUp
        ON      <'X'-40h>, mCursorDown
        ON      <'Y'-40h>, mDeleteLine
        ON      <'Z'-40h>, mScrollDown
        ON      <K_STAR>, mStar
        ON      <K_MINUS>, mMinus
        ON      <K_PLUS>, mPlus
        ON      <K_BACK>, mDeleteCharLeft
        ON      <K_LEFT>, mCursorLeft
        ON      <K_RIGHT>, mCursorRight
        ON      <K_UP>, mCursorUp
        ON      <K_DOWN>, mCursorDown
        ON      <K_PAGEUP>, mPageUp
        ON      <K_PAGEDOWN>, mPageDown
        ON      <K_END>, mRightOfLine
        ON      <K_HOME>, mLeftOfLine
        ON      <K_INS>, mToggleInsert
        ON      <K_DEL>, mDeleteChar
        ON      <K_LEFT+CTRLED>, mWordLeft
        ON      <K_RIGHT+CTRLED>, mWordRight
        ON      <K_END+CTRLED>, mBottomOfScreen
        ON      <K_HOME+CTRLED>, mTopOfScreen
        ON      <K_PAGEDOWN+CTRLED>, mBottomOfFile
        ON      <K_PAGEUP+CTRLED>, mTopOfFile
        ON      <K_TAB+SHIFTED>, mDeleteCharLeft
        ON      <K_TAB>, mTab
        ON      <K_LEFT+SHIFTED>, mExtendLeft
        ON      <K_RIGHT+SHIFTED>, mExtendRight
        ON      <K_UP+SHIFTED>, mExtendUp
        ON      <K_DOWN+SHIFTED>, mExtendDown
        ON      <K_END+SHIFTED>, mExtendRightOfLine
        ON      <K_HOME+SHIFTED>, mExtendLeftOfLine
        ON      <K_LEFT+CTRLED+SHIFTED>, mExtendWordLeft
        ON      <K_RIGHT+CTRLED+SHIFTED>, mExtendWordRight
        ON      <K_END+CTRLED+SHIFTED>, mExtendBottomOfFile
        ON      <K_HOME+CTRLED+SHIFTED>, mExtendTopOfFile
        ON      <K_PAGEDOWN+CTRLED+SHIFTED>, mExtendBottomOfFile
        ON      <K_PAGEUP+CTRLED+SHIFTED>, mExtendTopOfFile
        ON      <K_PAGEUP+SHIFTED>, mExtendPageUp
        ON      <K_PAGEDOWN+SHIFTED>, mExtendPageDown
endif

; list 1: the keys after Ctrl-K
Keys1                   label   byte
        LETTER  'B', mSetBlockBegin
        LETTER  'C', mCopyBlock
        LETTER  'D', mExitEditor
        LETTER  'H', mHideBlock
        LETTER  'I', mBlockIndent
        LETTER  'K', mSetBlockEnd
        LETTER  'L', mMarkLine
        LETTER  'P', mPrintBlock
        LETTER  'Q', mExitEditor
        LETTER  'R', mReadBlock
        LETTER  'S', mSaveFile
        LETTER  'T', mMarkWord
        LETTER  'U', mBlockUnindent
        LETTER  'V', mMoveBlock
        LETTER  'W', mWriteBlock
        LETTER  'Y', mDeleteBlock
        ON      <'0'>, mSetMarker0
        ON      <'1'>, mSetMarker1
        ON      <'2'>, mSetMarker2
        ON      <'3'>, mSetMarker3
        ON      <'4'>, mSetMarker4
        ON      <'5'>, mSetMarker5
        ON      <'6'>, mSetMarker6
        ON      <'7'>, mSetMarker7
        ON      <'8'>, mSetMarker8
        ON      <'9'>, mSetMarker9

; list 2: the keys after Ctrl-Q
Keys2                   label   byte
        LETTER  'A', mFindAndReplace
        LETTER  'B', mMoveToBlockBegin
        LETTER  'C', mBottomOfFile
        LETTER  'D', mRightOfLine
        LETTER  'E', mTopOfScreen
        LETTER  'F', mFindString
        LETTER  'K', mMoveToBlockEnd
        LETTER  'P', mMoveToPreviousPos
        LETTER  'R', mTopOfFile
        LETTER  'S', mLeftOfLine
        LETTER  'X', mBottomOfScreen
        LETTER  'Y', mDeleteToEndOfLine
        ON      <'0'>, mMoveToMarker0
        ON      <'1'>, mMoveToMarker1
        ON      <'2'>, mMoveToMarker2
        ON      <'3'>, mMoveToMarker3
        ON      <'4'>, mMoveToMarker4
        ON      <'5'>, mMoveToMarker5
        ON      <'6'>, mMoveToMarker6
        ON      <'7'>, mMoveToMarker7
        ON      <'8'>, mMoveToMarker8
        ON      <'9'>, mMoveToMarker9
        ON      <'['>, mMatchPair
        ON      <'['-40h>, mMatchPair
        ON      <']'>, mMatchPairBackward
        ON      <']'-40h>, mMatchPairBackward

; list 3: the keys after Ctrl-O
Keys3                   label   byte
        LETTER  'F', mToggleOptimalFill
        LETTER  'I', mToggleAutoindent
        LETTER  'O', mBreakLine
        LETTER  'R', mCursorThroughTabs
        LETTER  'T', mToggleTabs
        LETTER  'U', mToggleUnindent

; the macros
Macros                  label   byte
mEscape                 db      OP_END
mAfterCtrlK             db      OP_TABLE, 1, OP_END
mAfterCtrlQ             db      OP_TABLE, 2, OP_END
mAfterCtrlO             db      OP_TABLE, 3, OP_END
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
mPageUp                 db      SetPrevPos, FixScreenPos, PageUp, FixCursorPos, OP_END
mPageDown               db      SetPrevPos, FixScreenPos, PageDown, FixCursorPos, OP_END
mWordLeft               db      SetPrevPos, WordLeft, OP_END
mWordRight              db      SetPrevPos, WordRight, OP_END
mDeleteCharLeft         db      BackspaceDelete, OP_END
mDeleteChar             db      DeleteChar, OP_END
mDeleteLine             db      DeleteLine, OP_END
mDeleteToEndOfLine      db      DeleteToEOL, OP_END
mDeleteWord             db      DeleteWord, OP_END
mLeftOfLine             db      SetPrevPos, LeftOfLine, OP_END
mRightOfLine            db      SetPrevPos, RightOfLine, OP_END
mTopOfScreen            db      SetPrevPos, TopOfScreen, OP_END
mBottomOfScreen         db      SetPrevPos, BottomOfScreen, OP_END
mTopOfFile              db      SetPrevPos, HomeCursor, OP_END
mBottomOfFile           db      SetPrevPos, EndCursor, OP_END
mBreakLine              db      SetPrevPos, RightOfLine, OP_LITERAL, 13, OP_END
mStar                   db      OP_LITERAL, '*', OP_END
mMinus                  db      OP_LITERAL, '-', OP_END
mPlus                   db      OP_LITERAL, '+', OP_END
mExtendRight            db      ExtendBlockBeg, CursorSwitchedRight, ExtendBlockEnd, HighlightBlock, OP_END
mExtendLeft             db      ExtendBlockBeg, CursorSwitchedLeft, ExtendBlockEnd, HighlightBlock, OP_END
mExtendUp               db      ExtendBlockBeg, CursorUp, ExtendBlockEnd, HighlightBlock, OP_END
mExtendDown             db      ExtendBlockBeg, CursorDown, ExtendBlockEnd, HighlightBlock, OP_END
mExtendPageUp           db      ExtendBlockBeg, PageUp, FixCursorPos, ExtendBlockEnd, HighlightBlock, OP_END
mExtendPageDown         db      ExtendBlockBeg, PageDown, FixCursorPos, ExtendBlockEnd, HighlightBlock, OP_END
mExtendWordLeft         db      ExtendBlockBeg, WordLeft, ExtendBlockEnd, HighlightBlock, OP_END
mExtendWordRight        db      ExtendBlockBeg, WordRight, ExtendBlockEnd, HighlightBlock, OP_END
mExtendLeftOfLine       db      ExtendBlockBeg, LeftOfLine, ExtendBlockEnd, HighlightBlock, OP_END
mExtendRightOfLine      db      ExtendBlockBeg, RightOfLine, ExtendBlockEnd, HighlightBlock, OP_END
mExtendTopOfScreen      db      ExtendBlockBeg, TopOfScreen, ExtendBlockEnd, HighlightBlock, OP_END
mExtendBottomOfScreen   db      ExtendBlockBeg, BottomOfScreen, ExtendBlockEnd, HighlightBlock, OP_END
mExtendTopOfFile        db      ExtendBlockBeg, HomeCursor, ExtendBlockEnd, HighlightBlock, OP_END
mExtendBottomOfFile     db      ExtendBlockBeg, EndCursor, ExtendBlockEnd, HighlightBlock, OP_END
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
mDeleteBlock            db      DeleteBlock, CenterFixScreenPos, OP_END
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
mMoveToMarker0          db      SetPrevPos, OP_MOVEMARK, 0, CenterFixScreenPos, OP_END
mMoveToMarker1          db      SetPrevPos, OP_MOVEMARK, 1, CenterFixScreenPos, OP_END
mMoveToMarker2          db      SetPrevPos, OP_MOVEMARK, 2, CenterFixScreenPos, OP_END
mMoveToMarker3          db      SetPrevPos, OP_MOVEMARK, 3, CenterFixScreenPos, OP_END
mMoveToMarker4          db      SetPrevPos, OP_MOVEMARK, 4, CenterFixScreenPos, OP_END
mMoveToMarker5          db      SetPrevPos, OP_MOVEMARK, 5, CenterFixScreenPos, OP_END
mMoveToMarker6          db      SetPrevPos, OP_MOVEMARK, 6, CenterFixScreenPos, OP_END
mMoveToMarker7          db      SetPrevPos, OP_MOVEMARK, 7, CenterFixScreenPos, OP_END
mMoveToMarker8          db      SetPrevPos, OP_MOVEMARK, 8, CenterFixScreenPos, OP_END
mMoveToMarker9          db      SetPrevPos, OP_MOVEMARK, 9, CenterFixScreenPos, OP_END
mMatchPair              db      SetPrevPos, MatchPairForward, OP_END
mMatchPairBackward      db      SetPrevPos, MatchPairBackward, OP_END
mInsertControlChar      db      OP_LITERAL, OP_END
mExitEditor             label   byte
                        RETURN  R_EXIT
                        db      OP_END
mWriteBlock             label   byte
                        RETURN  R_WRITE_BLOCK
                        db      OP_END
mReadBlock              label   byte
                        RETURN  R_READ_BLOCK
                        db      OP_END
mFindString             db      SetPrevPos
                        RETURN  R_FIND
                        db      OP_END
mSearchAgain            db      SetPrevPos
                        RETURN  R_SEARCH_AGAIN
                        db      OP_END
mFindAndReplace         db      SetPrevPos
                        RETURN  R_REPLACE
                        db      OP_END
mPrintBlock             label   byte
                        RETURN  R_PRINT_BLOCK
                        db      OP_END
mReturn40               label   byte
                        RETURN  40h
                        db      OP_END
mSaveFile               label   byte
                        RETURN  R_SAVE
                        db      OP_END
mReturn2D               db      SetPrevPos
                        RETURN  2Dh
                        db      OP_END
mToggleInsert           db      ToggleInsert
                        RETURN  R_PROMPT
                        db      OP_END
mToggleAutoindent       db      ToggleAutoIndent
                        RETURN  R_PROMPT
                        db      OP_END
mToggleUnindent         db      ToggleAutoOutdent
                        RETURN  R_PROMPT
                        db      OP_END
mToggleOptimalFill      db      ToggleOptimalFillMode
                        RETURN  R_PROMPT
                        db      OP_END
mToggleTabs             db      ToggleTabbingMode
                        RETURN  R_PROMPT
                        db      OP_END
mCursorThroughTabs      db      ToggleCursorThroughTabMode
                        RETURN  R_PROMPT
                        db      OP_END
mReturn26               label   byte
                        RETURN  26h
                        db      OP_END
mReturn20               label   byte
                        RETURN  20h
                        db      OP_END
mReturn1F               label   byte
                        RETURN  1Fh
                        db      OP_END
mReturn21               label   byte
                        RETURN  21h
                        db      OP_END
mReturn38               label   byte
                        RETURN  38h
                        db      OP_END
mReturn63               label   byte
                        RETURN  63h
                        db      OP_END
mReturn42               db      SetPrevPos
                        RETURN  42h
                        db      OP_END
mReturn3E               db      SetPrevPos
                        RETURN  3Eh
                        db      OP_END
mReturn4A               label   byte
                        RETURN  4Ah
                        db      OP_END
mReturn24               label   byte
                        RETURN  24h
                        db      OP_END
mReturn3C               label   byte
                        RETURN  3Ch
                        db      OP_END
mReturn5F               label   byte
                        RETURN  5Fh
                        db      OP_END
mReturn61               label   byte
                        RETURN  61h
                        db      OP_END
mReturn62               label   byte
                        RETURN  62h
                        db      OP_END
mReturn37               label   byte
                        RETURN  37h
                        db      OP_END
mReturn2A               label   byte
                        RETURN  2Ah
                        db      OP_END

; the characters that go together
Pairs                   label   byte
        PAIR    <0, '/', '*', '*', '/'>
        PAIR    <NESTED, '(', 0, ')', 0>
        PAIR    <NESTED, '[', 0, ']', 0>
        PAIR    <NESTED, '{', 0, '}', 0>
        PAIR    <NESTED, '<', 0, '>', 0>
        PAIR    <0, '"', 0, '"', 0>
        PAIR    <0, "'", 0, "'", 0>
        PAIR    <LAST_PAIR, 0, 0, 0, 0>
TableEnd                label   byte
                        db      4096 dup (0)    ; room for a longer table
KEYS_DATA               ends
        end
