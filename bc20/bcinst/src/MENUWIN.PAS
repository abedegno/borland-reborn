{ MENUWIN: frames, and the window of a menu: showing it, choosing from it and taking it away. }

{$A+,B-,D-,E-,F-,I-,L-,N-,O-,R-,S-,V-}

unit MenuWin;

interface

uses
  Dos, Crt, FastWr, Globals, Video, Console;

const
  MaxItems = 19;

type
{$IFDEF TC101}
  ItemText    = string[62];
{$ELSE}
  ItemText    = string[75];
{$ENDIF}
  ItemTextPtr = ^ItemText;

  SavedScreen = array[0..65520] of Byte;

  { a menu on the screen }
  MenuBox = record
    Text      : array[0..MaxItems] of ItemTextPtr;      { 0 is the title }
    Flags     : Word;                   { set to $0FFF; nothing reads it }
    Help      : Str128;                 { the last line of the screen; without it, the line is blank }
    Lock      : Byte;                   { 2: the menu cannot be used }
    Keys      : string[MaxItems];       { the letter of each item }
    KeyPos    : array[0..MaxItems] of Byte;             { and its place in the text }
    Current   : Integer;
    Count     : Integer;
    X, Y      : Integer;                { the first character inside the frame }
    Height    : Integer;
    Width     : Integer;
    BarWidth  : Integer;
    Level     : Byte;                   { 1 for the main menu }
    Behind    : ^SavedScreen;           { from level 2 on: the last line, then what the menu covers }
  end;
  MenuBoxPtr = ^MenuBox;

{ X and Y are the first character inside the frame, Width and Height the size inside }
procedure DrawFrame(X, Y, Width, Height : Integer; Title : Str128; FrameAttr, TitleAttr : Integer);

{ write S, with HotCount characters from HotPos on in the color Attr. HotPos counts from the ~ in S if
  there is one }
procedure WriteHot(S : Str128; HotCount : Integer; HotPos : Byte; Attr, X, Y : Integer);

{ the last line of the screen: the menu's Help }
procedure ShowHelp(var Menu : MenuBox);

procedure ShowMenu(var Menu : MenuBox);

{ write the items again, after their values changed }
procedure ShowItems(var Menu : MenuBox);

procedure HideMenu(var Menu : MenuBox);

{ let the user choose: gives the number of the item, or the key that ended it }
function Choose(var Menu : MenuBox) : Byte;

{ put the bar on a line of a menu or list, or put back what was there }
procedure ShowBar(On : Boolean; X, Y, Count, Attr : Integer);

implementation

const
  { match: ShowMenu and HideMenu each have an empty string in the code that nothing refers to. Turbo Pascal
    leaves that behind for a statement that a constant switches off; which statement it was is a guess }
  ClearMessage = False;

var
  UnderBar : LineBuffer;

procedure DrawFrame(X, Y, Width, Height : Integer; Title : Str128; FrameAttr, TitleAttr : Integer);
var
  I    : Integer;
  Line : String80;
  Attr : Integer;
begin
  Window(1, 1, 80, 25);
  Attr := TextAttr;
  FillChar(Line, SizeOf(Line), Frame.Horizontal);
  Line[0] := Chr(Width);
  Dec(X);
  Dec(Y);
  Inc(Width);
  Inc(Height);
  TextAttr := FrameAttr;
  GotoXY(X, Y);
  Write(Frame.TopLeft, Line, Frame.TopRight);
  for I := 1 to Height do begin
    GotoXY(X, Y + I);
    Write(Frame.Vertical);
    GotoXY(X + Width, Y + I);
    Write(Frame.Vertical);
  end;
  GotoXY(X, Y + Height);
  Write(Frame.BottomLeft, Line, Frame.BottomRight);
  if Length(Title) <> 0 then begin
    I := Pos('~', Title);
    if I <> 0 then
      Delete(Title, I, 1);
    GotoXY((Width - Length(Title) - 1) shr 1 + X, Y);
    TextAttr := TitleAttr;
    Write(' ', Title, ' ');
  end;
  TextAttr := Attr;
end;

procedure WriteHot(S : Str128; HotCount : Integer; HotPos : Byte; Attr, X, Y : Integer);
var
  OldAttr : Byte;
  T       : Str128;
  At      : Byte;
begin
  T := S;
  At := Pos('~', S);
  if At <> 0 then begin
    { without the ~ the text is a character shorter: put a blank behind its words }
    Delete(T, At, 1);
    At := Length(T);
    if T[At] <> ' ' then
      repeat
        Dec(At);
      until (T[At] = ' ') and (T[At-1] = ' ') or (At < 2);
    if At > 1 then
      Insert(' ', T, At)
    else
      T := T + ' ';
    At := 1;
  end;
  OldAttr := TextAttr;
  GotoXY(X, Y);
  TextAttr := atMenuText;
  if HotPos - At > 1 then
    Write(Copy(T, 1, HotPos - At - 1));
  TextAttr := Attr;
  Write(Copy(T, HotPos - At, HotCount));
  TextAttr := atMenuText;
  Write(Copy(T, HotPos - At + HotCount, 255));
  TextAttr := OldAttr;
end;

procedure ShowHelp(var Menu : MenuBox);
var
  Attr : Integer;
  S    : Str128;
begin
  Window(1, 1, 80, 25);
  S := Menu.Help;
  if Length(S) <> 0 then begin
    Attr := TextAttr;
    TextAttr := atMessage;
    ClearLine(1, 25, atMessage);
    if Length(S) > 60 then
      FastWrite(Copy(S, 1, 69), 25, 2, TextAttr)
    else
      CenterText(25, TextAttr, S);
    WriteHot('ESC-exit', 3, 1, atMessageKey, 71, 25);
    TextAttr := Attr;
  end
  else
    ClearLine(1, 25, atScreen);
end;

procedure ShowMenu(var Menu : MenuBox);
var
  I    : Integer;
  Attr : Integer;
begin
  with Menu do begin
    if Level > 1 then begin
      SaveWindow(Behind^, 1, 25, 80, 25);
      SaveWindow(Mem[Seg(Behind^):Ofs(Behind^) + 160], X-1, Y-1, X+Width+1, Y+Height+1);
    end;
    if ClearMessage then
      ShowMessage('', False);
    TextAttr := atMenuText;
    Window(1, 1, 80, 25);
    ShowHelp(Menu);
    DrawFrame(X, Y, Width, Height, Text[0]^, atFrame, atTitle);
    Window(X, Y, Width - 1 + X, Height - 1 + Y);
    ClrScr;
    for I := 1 to Count do begin
      Attr := atMenuHot;
      WriteHot(Text[I]^, 1, KeyPos[I], Attr, 2, I - 1 + 2);
    end;
    GotoXY(2, Height);
  end;
end;

procedure ShowItems(var Menu : MenuBox);
var
  I    : Integer;
  Attr : Integer;
begin
  with Menu do
    for I := 1 to Count do begin
      Attr := atMenuHot;
      WriteHot(Text[I]^, 1, KeyPos[I], Attr, 2, I - 1 + 2);
    end;
end;

procedure HideMenu(var Menu : MenuBox);
var
  Attr : Integer;
begin
  Attr := TextAttr;
  with Menu do
    if Level > 1 then begin
      RestoreWindow(Behind^, 1, 25, 80, 25);
      RestoreWindow(Mem[Seg(Behind^):Ofs(Behind^) + 160], X-1, Y-1, X+Width+1, Y+Height+1);
    end
    else begin
      TextAttr := atScreen;
      Window(X-1, Y-1, X+Width, Y+Height);
      ClrScr;
      Window(1, 25, 80, 25);
      ClrScr;
    end;
  if ClearMessage then
    ShowMessage('', False);
  Window(1, 1, 80, 25);
  TextAttr := Attr;
end;

procedure ShowBar(On : Boolean; X, Y, Count, Attr : Integer);
var
  I   : Integer;
  Bar : LineBuffer;
begin
  SetPlace(X, Y);
  if On then begin
    ReadScreen(UnderBar, Count);
    Move(UnderBar, Bar, SizeOf(Bar));
    for I := 1 to Count do
      Bar[I].Attr := Attr;
    WriteScreen(Bar, Count);
  end
  else
    WriteScreen(UnderBar, Count);
end;

function Choose(var Menu : MenuBox) : Byte;
var
  State : CursorState;
  I     : Integer;
  Key   : Char;
  Msg   : String80;
begin
  Msg := 'Wrong installation version: menu not available';
  Cursor(caSave, State);
  Cursor(caHide, State);
  with Menu do
    if Lock = 2 then begin
      ShowMessage(Msg, True);
      Choose := Ord(kyEsc);
    end
    else begin
      repeat
        ShowBar(True, X, Y + 1 + (Current - 1), BarWidth, atMenuBar);
        Key := ReadMenuKey;
        ShowBar(False, X, Y + 1 + (Current - 1), BarWidth, atMenuBar);
        if Key in LeaveKeys then begin
          Choose := Ord(Key);
          Cursor(caRestore, State);
          Exit;
        end;
        case Key of
          kyEsc: ;
          kyEnter: ;
          kyUp:
            begin
              Dec(Current);
              if Current < 1 then
                Current := Count;
            end;
          kyDown:
            begin
              Inc(Current);
              if Current > Count then
                Current := 1;
            end;
          else begin
            I := Pos(Key, Keys);
            if I = 0 then
              Key := #0
            else begin
              Current := I;
              Key := kyEnter;
            end;
          end;
        end;
      until (Key <> #0) and ((Key = kyEnter) or (Key = kyEsc));
      if Key = kyEnter then
        Choose := Current
      else
        Choose := Ord(Key);
    end;
  Cursor(caRestore, State);
end;

end.
