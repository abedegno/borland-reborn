{ COLORMNU: the menus that change the colors of the IDE. Next to the menu is a picture of a part of the IDE's
  screen, which shows the new colors at once. }

{$A+,B-,D-,E-,F-,I-,L-,N-,O-,R-,S-,V-}

unit ColorMnu;

interface

uses
  Dos, Crt, FastWr, Globals, Video, Console, MenuWin, Input, Menus;

const
  PictureWidth  = 48;
  PictureHeight = 19;

  { the color of the arrow behind a field: that of a button, and in 1.00 of a selected one }
  ArrowButton   = {$IFDEF TC100} 214 {$ELSE} 218 {$ENDIF};

type
  PictureLine = string[PictureWidth];

  { a picture of the IDE: its text and, for each character, the number of its color }
  Picture = record
    Text   : array[1..PictureHeight] of PictureLine;
    Colors : array[1..PictureHeight, 0..PictureWidth] of Byte;   { 0 is not used }
  end;
  PicturePtr = ^Picture;

  OffsetFunc = function : Integer;

  { a menu with a picture }
  ColorMenuPtr = ^ColorMenu;
  ColorMenu = object(Menu)
    Example : PicturePtr;
    Option  : ConfigItemPtr;
    Offset  : OffsetFunc;               { where the colors for the present screen are in the option }
    constructor Init(AName : ItemTextPtr; AX, AY : Byte; AHelp : string; AExample : PicturePtr;
      AOption : ConfigItemPtr; AOffset : OffsetFunc; AItems : ItemPtr);
    function Run(Stay : Boolean) : Byte; virtual;
  end;

  { one of the colors }
  ColorItemPtr = ^ColorItem;
  ColorItem = object(Item)
    Example : PicturePtr;
    Index   : Byte;
    constructor Init(AName : ItemTextPtr; AExample : PicturePtr; AIndex : Byte; ANext : ItemPtr);
    procedure Act; virtual;
  end;

function NewColorMenu(Name : ItemTextPtr; X, Y : Byte; Help : string; Example : PicturePtr;
  Option : ConfigItemPtr; Offset : OffsetFunc; Items : ItemPtr) : MenuPtr;
function NewColor(Name : ItemTextPtr; Example : PicturePtr; Index : Byte; Next : ItemPtr) : ItemPtr;

implementation

type
  ColorTable = array[0..255] of Byte;

const
  ColorCount = 241;

  { the mark around the chosen color }
  MarkLines : array[1..3] of string[5] = (
    #218#196#196#196#191,
    #179' x '#179,
    #192#196#196#196#217);

var
  PictureX, PictureY : Byte;            { inside the frame }
  Cells      : array[1..PictureHeight, 1..PictureWidth] of ScreenCell;
  Behind     : array[1..PictureHeight + 4, 1..PictureWidth + 4] of ScreenCell;
  Colors     : ColorTable;              { those that the menu changes }
  SavedColor : Byte;

{ Color $B9 is not one of the option's: the IDE makes it from two others, and so does the picture }
procedure SetMixedColor(var Colors : ColorTable);
begin
  SavedColor := Colors[$B9];
  Colors[$B9] := Colors[$BE] shr 4 or Colors[ArrowButton] and $F0;
end;

procedure ResetMixedColor(var Colors : ColorTable);
begin
  Colors[$B9] := SavedColor;
end;

procedure ShowPicture(var Example : Picture; var Colors : ColorTable);
var
  X, Y : Word;
begin
  SetMixedColor(Colors);
  for Y := 1 to PictureHeight do
    for X := 1 to PictureWidth do
      with Cells[Y, X] do begin
        Ch := Example.Text[Y][X];
        Attr := Colors[Example.Colors[Y, X]];
      end;
  ResetMixedColor(Colors);
  RestoreWindow(Cells, PictureX + 1, PictureY + 1, PictureX + PictureWidth, PictureY + PictureHeight);
end;

procedure OpenPicture(Title : string; X, Y : Byte);
var
  Attr : Byte;
begin
  PictureX := X;
  PictureY := Y;
  SaveWindow(Behind, PictureX - 1, PictureY - 1, PictureX + PictureWidth + 2, PictureY + PictureHeight + 2);
  DrawFrame(PictureX, PictureY, PictureWidth + 2, PictureHeight + 2, Title, atFrame, atTitle);
  Window(PictureX, PictureY, PictureX + PictureWidth + 1, PictureY + PictureHeight + 1);
  Attr := TextAttr;
  TextAttr := $07;
  ClrScr;
  TextAttr := Attr;
  Window(1, 1, 80, 25);
end;

procedure ClosePicture;
begin
  RestoreWindow(Behind, PictureX - 1, PictureY - 1, PictureX + PictureWidth + 2,
    PictureY + PictureHeight + 2);
end;

procedure LoadColors(Option : ConfigItemPtr; Offset : Word);
begin
  Move(Option^.Data^[Offset], Colors, ColorCount);
end;

procedure StoreColors(Option : ConfigItemPtr; Offset : Word);
begin
  Move(Colors, Option^.Data^[Offset], ColorCount);
end;

constructor ColorMenu.Init(AName : ItemTextPtr; AX, AY : Byte; AHelp : string; AExample : PicturePtr;
  AOption : ConfigItemPtr; AOffset : OffsetFunc; AItems : ItemPtr);
begin
  Example := AExample;
  Option := AOption;
  Offset := AOffset;
  Menu.Init(AName, AX, AY, AHelp, AItems);
end;

function ColorMenu.Run(Stay : Boolean) : Byte;
begin
  LoadColors(Option, Offset);
  OpenPicture(Box^.Text[0]^, 30, 2);
  ShowPicture(Example^, Colors);
  Run := Menu.Run(Stay);
  ClosePicture;
  StoreColors(Option, Offset);
end;

function NewColorMenu(Name : ItemTextPtr; X, Y : Byte; Help : string; Example : PicturePtr;
  Option : ConfigItemPtr; Offset : OffsetFunc; Items : ItemPtr) : MenuPtr;
var
  P : ColorMenuPtr;
begin
  if (Items <> nil) and (Option <> nil) then begin
    New(P, Init(Name, X, Y, Help, Example, Option, Offset, Items));
    NewColorMenu := P;
  end
  else
    NewColorMenu := nil;
end;

constructor ColorItem.Init(AName : ItemTextPtr; AExample : PicturePtr; AIndex : Byte; ANext : ItemPtr);
begin
  Example := AExample;
  Index := AIndex;
  Item.Init(AName, ANext);
end;

{ a table of all colors: the cursor keys move a mark in it }
procedure ColorItem.Act;
const
  ScreenSize = 26 * 19 * 3;             { more than the 28 * 21 * 2 that it takes }
var
  Screen     : Pointer;
  MarkX      : Byte;
  MarkY      : Byte;
  Back, Fore : Byte;
  I, J       : Byte;
  Attr       : Byte;
  Mark       : array[1..3, 1..5] of ScreenCell;
  Under      : array[1..3, 1..5] of ScreenCell;
  Key        : Char;
  State      : CursorState;
begin
  GetMem(Screen, ScreenSize);
  SaveWindow(Screen^, 1, 2, 28, 22);
  Cursor(caSave, State);
  Cursor(caHide, State);
  DrawFrame(2, 3, 26, 19, Name^, atFrame, atTitle);
  Window(2, 3, 27, 21);
  TextAttr := $07;
  ClrScr;
  Window(1, 1, 80, 25);
  Attr := TextAttr;
  for J := 0 to 15 do
    for I := 0 to 7 do begin
      GotoXY(I * 3 + 2 + 1, J + 3 + 1);
      TextAttr := I shl 4 or J;
      Write(' x ');
    end;
  TextAttr := Attr;
  Attr := Colors[Index];
  Back := Attr shr 4;
  Fore := Attr and $0F;
  Key := ' ';
  while (Key <> kyEsc) and (Key <> kyEnter) do begin
    MarkX := Back * 3 + 2;
    MarkY := Fore + 3;
    SaveWindow(Mark, MarkX, MarkY, MarkX + 4, MarkY + 2);
    Move(Mark, Under, SizeOf(Under));
    for I := 1 to 3 do
      for J := 1 to 5 do begin
        Mark[I, J].Ch := MarkLines[I][J];
        if (I <> 2) or (J = 1) or (J = 5) then
          Mark[I, J].Attr := Mark[I, J].Attr or $0F;
      end;
    RestoreWindow(Mark, MarkX, MarkY, MarkX + 4, MarkY + 2);
    Colors[Index] := Back shl 4 or Fore;
    ShowPicture(Example^, Colors);
    Key := ReadMenuKey;
    case Key of
      kyLeft:
        if Back > 0 then
          Dec(Back)
        else
          Back := 7;
      kyRight:
        if Back < 7 then
          Inc(Back)
        else
          Back := 0;
      kyUp:
        if Fore > 0 then
          Dec(Fore)
        else
          Fore := 15;
      kyDown:
        if Fore < 15 then
          Inc(Fore)
        else
          Fore := 0;
    end;
    RestoreWindow(Under, MarkX, MarkY, MarkX + 4, MarkY + 2);
  end;
  if Key = kyEsc then begin
    Colors[Index] := Attr;
    ShowPicture(Example^, Colors);
  end;
  Cursor(caRestore, State);
  RestoreWindow(Screen^, 1, 2, 28, 22);
  FreeMem(Screen, ScreenSize);
end;

function NewColor(Name : ItemTextPtr; Example : PicturePtr; Index : Byte; Next : ItemPtr) : ItemPtr;
var
  P : ColorItemPtr;
begin
  New(P, Init(Name, Example, Index, Next));
  NewColor := P;
end;

end.
