{ MODEMENU: a menu that is itself the choice of a value, and the test for snow on the screen. }

{$A+,B-,D-,E-,F-,I-,L-,N-,O-,R-,S-,V-}

unit ModeMenu;

interface

uses
  Dos, Crt, FastWr, Globals, Video, Console, MenuWin, Input, Menus;

type
  ValueList    = array[1..255] of Byte;
  ValueListPtr = ^ValueList;

  { a menu whose items stand for the values of an option of one byte }
  ChoiceMenuPtr = ^ChoiceMenu;
  ChoiceMenu = object(Menu)
    Option : ConfigItemPtr;
    Values : ValueListPtr;
    constructor Init(AName : ItemTextPtr; AX, AY : Byte; AHelp : string; AOption : ConfigItemPtr;
      AValues : ValueListPtr; AItems : ItemPtr);
    destructor Done; virtual;
    function Run(Stay : Boolean) : Byte; virtual;
  end;

  { a list that first makes snow on a screen that is prone to it }
  SnowItemPtr = ^SnowItem;
  SnowItem = object(ListItem)
    constructor Init(AName : ItemTextPtr; AOption : ConfigItemPtr; AHelp : string; AValues : ValuePtr;
      ANext : ItemPtr);
    destructor Done; virtual;
    procedure Act; virtual;
    function GetText(Width : Integer) : ItemTextPtr; virtual;
  end;

function NewChoiceMenu(Name : ItemTextPtr; X, Y : Byte; Help : string; Option : ConfigItemPtr;
  Values : ValueListPtr; Items : ItemPtr) : MenuPtr;
function NewSnow(Name : ItemTextPtr; Option : ConfigItemPtr; Help : string; Values : ValuePtr;
  Next : ItemPtr) : ItemPtr;

implementation

constructor ChoiceMenu.Init(AName : ItemTextPtr; AX, AY : Byte; AHelp : string; AOption : ConfigItemPtr;
  AValues : ValueListPtr; AItems : ItemPtr);
begin
  Menu.Init(AName, AX, AY, AHelp, AItems);
  Option := AOption;
  Values := AValues;
end;

destructor ChoiceMenu.Done;
begin
  Menu.Done;
end;

function ChoiceMenu.Run(Stay : Boolean) : Byte;
var
  Key   : {$IFDEF TC101} Byte {$ELSE} Integer {$ENDIF};
  I     : Byte;
  Value : Byte;
begin
  I := 1;
  Value := Option^.Data^[0];
  while Values^[I] <> Value do
    Inc(I);
  Box^.Current := I;
  Key := Menu.Run(False);
  if Key <> Ord(kyEsc) then
    Option^.Data^[0] := Values^[Key];
  Run := Key;
end;

function NewChoiceMenu(Name : ItemTextPtr; X, Y : Byte; Help : string; Option : ConfigItemPtr;
  Values : ValueListPtr; Items : ItemPtr) : MenuPtr;
var
  P : ChoiceMenuPtr;
begin
  if (Option <> nil) and (Items <> nil) then begin
    New(P, Init(Name, X, Y, Help, Option, Values, Items));
    NewChoiceMenu := P;
  end
  else
    NewChoiceMenu := nil;
end;

constructor SnowItem.Init(AName : ItemTextPtr; AOption : ConfigItemPtr; AHelp : string; AValues : ValuePtr;
  ANext : ItemPtr);
begin
  ListItem.Init(AName, AOption, AHelp, AValues, ANext);
end;

destructor SnowItem.Done;
begin
  ListItem.Done;
end;

{ Read and write the screen's memory all the time. The user looks for snow and then chooses }
procedure SnowItem.Act;
var
  Line   : LineBuffer;
  Behind : LineBuffer;
  Buffer : LineBuffer;
  State  : CursorState;
  Msg    : string;
  I      : Word;
begin
  SaveWindow(Behind, 1, 25, 80, 25);
  Cursor(caSave, State);
  Cursor(caHide, State);
  Msg := 'Conducting video test. Is your screen "snowy" now?  Press any key to answer...';
  ShowMessage(Msg, False);
  { what comes after the question blinks }
  SaveWindow(Line, 1, 25, 80, 25);
  for I := Pos('?', Msg) + 1 to 80 do
    with Line[I] do
      Attr := Attr or $80;
  RestoreWindow(Line, 1, 25, 80, 25);
  repeat
    I := 0;
    repeat
      Move(Mem[VideoSegment:I], Buffer, 2);
      Move(Buffer, Mem[VideoSegment:I], 2);
      I := I + 2;
    until (I > 3999) or KeyPressed;
  until KeyPressed;
  I := Ord(ReadMenuKey);
  RestoreWindow(Behind, 1, 25, 80, 25);
  Cursor(caRestore, State);
  ListItem.Act;
end;

{ only the name, without the value }
function SnowItem.GetText(Width : Integer) : ItemTextPtr;
begin
  GetText := Item.GetText(Width);
end;

function NewSnow(Name : ItemTextPtr; Option : ConfigItemPtr; Help : string; Values : ValuePtr;
  Next : ItemPtr) : ItemPtr;
var
  P : SnowItemPtr;
begin
  if Option <> nil then begin
    New(P, Init(Name, Option, Help, Values, Next));
    NewSnow := P;
  end
  else
    NewSnow := Next;
end;

end.
