{ MENUS: the items of a menu as objects. A menu is written as one expression: each New... function takes the
  next item as its last parameter and gives the item, or just the next one if the file has no such option. }

{$A+,B-,D-,E-,F-,I-,L-,N-,O-,R-,S-,V-}

unit Menus;

interface

uses
  Dos, Crt, FastWr, Globals, Video, Console, MenuWin, Input;

type
  StringPtr = ^string;
  WordPtr   = ^Word;
  LongPtr   = ^LongInt;

  { what the menus compare: an option's value. In 1.01 the high byte is lost }
{$IFDEF TC101}
  ItemValue = Byte;
{$ELSE}
  ItemValue = Word;
{$ENDIF}

  { a value that an option can have }
  ValuePtr = ^ValueRec;
  ValueRec = record
    Text  : ItemTextPtr;
    Value : ItemValue;
    Next  : ValuePtr;
  end;

  { a line of a menu. This one only shows its name }
  ItemPtr = ^Item;
  Item = object
    Name : ItemTextPtr;
    Next : ItemPtr;
    constructor Init(AName : ItemTextPtr; ANext : ItemPtr);
    destructor Done; virtual;
    { the text for the menu, on the heap; at least Width characters }
    function GetText(Width : Integer) : ItemTextPtr; virtual;
    { the user has chosen the item }
    procedure Act; virtual;
  end;

  MenuPtr = ^Menu;
  Menu = object
    Box   : MenuBoxPtr;
    Items : ItemPtr;
    { with X or Y 0, Run puts the menu a bit to the right of or below the last one. If the name starts with
      a character and a colon, the title leaves out three characters }
    constructor Init(AName : ItemTextPtr; AX, AY : Byte; AHelp : string; AItems : ItemPtr);
    destructor Done; virtual;
    { show the menu until Esc or, without Stay, until an item was chosen. Gives its number, or Esc }
    function Run(Stay : Boolean) : Byte; virtual;
  end;

  { an option that takes its next value each time }
  ChoiceItemPtr = ^ChoiceItem;
  ChoiceItem = object(Item)
    Option  : ConfigItemPtr;
    Values  : ValuePtr;
    Current : ValuePtr;
    constructor Init(AName : ItemTextPtr; AOption : ConfigItemPtr; AValues : ValuePtr; ANext : ItemPtr);
    destructor Done; virtual;
    function GetText(Width : Integer) : ItemTextPtr; virtual;
    procedure Act; virtual;
  end;

  { a number to type }
  NumberItemPtr = ^NumberItem;
  NumberItem = object(Item)
    Option   : ConfigItemPtr;
    Min, Max : LongInt;
    Title    : string;
    constructor Init(AName : ItemTextPtr; AOption : ConfigItemPtr; AMin, AMax : LongInt; ATitle : string;
      ANext : ItemPtr);
    destructor Done; virtual;
    function GetText(Width : Integer) : ItemTextPtr; virtual;
    procedure Act; virtual;
  end;

  { an option with a menu of its values }
  ListItemPtr = ^ListItem;
  ListItem = object(ChoiceItem)
    List : MenuPtr;
    constructor Init(AName : ItemTextPtr; AOption : ConfigItemPtr; AHelp : string; AValues : ValuePtr;
      ANext : ItemPtr);
    destructor Done; virtual;
    procedure Act; virtual;
  end;

  { a text to type }
  TextItem = object(Item)
    Option : ConfigItemPtr;
    Title  : string;
    Upper  : Boolean;
    constructor Init(AName : ItemTextPtr; AOption : ConfigItemPtr; ATitle : string; AUpper : Boolean;
      ANext : ItemPtr);
    destructor Done; virtual;
    procedure Act; virtual;
  end;

  { the same, and the menu shows how the text starts }
  ShownTextItemPtr = ^ShownTextItem;
  ShownTextItem = object(TextItem)
    constructor Init(AName : ItemTextPtr; AOption : ConfigItemPtr; ATitle : string; AUpper : Boolean;
      ANext : ItemPtr);
    function GetText(Width : Integer) : ItemTextPtr; virtual;
  end;

  ItemProc = procedure;

  { calls a procedure }
  ProcItemPtr = ^ProcItem;
  ProcItem = object(Item)
    Redraw : Boolean;                   { the procedure has used the screen }
    Proc   : ItemProc;
    constructor Init(AName : ItemTextPtr; AProc : ItemProc; ARedraw : Boolean; ANext : ItemPtr);
    destructor Done; virtual;
    procedure Act; virtual;
  end;

  { opens another menu }
  SubMenuItemPtr = ^SubMenuItem;
  SubMenuItem = object(Item)
    SubMenu : MenuPtr;
    constructor Init(AName : ItemTextPtr; ASubMenu : MenuPtr; ANext : ItemPtr);
    function GetText(Width : Integer) : ItemTextPtr; virtual;
    procedure Act; virtual;
  end;

  { a choice that is only some bits of the option }
  BitsItemPtr = ^BitsItem;
  BitsItem = object(ChoiceItem)
    Shift, Count : Byte;
    constructor Init(AName : ItemTextPtr; AOption : ConfigItemPtr; AShift, ACount : Byte;
      AValues : ValuePtr; ANext : ItemPtr);
    function GetText(Width : Integer) : ItemTextPtr; virtual;
    procedure Act; virtual;
  end;

{$IFDEF TC101}
  { a number that the file has twice, the second time as a text }
  NumberTextItemPtr = ^NumberTextItem;
  NumberTextItem = object(NumberItem)
    TextOption : ConfigItemPtr;
    constructor Init(AName : ItemTextPtr; AOption, ATextOption : ConfigItemPtr; AMin, AMax : LongInt;
      ATitle : string; ANext : ItemPtr);
    procedure Act; virtual;
  end;
{$ENDIF}

function NewItem(Name : ItemTextPtr; Next : ItemPtr) : ItemPtr;
function NewMenu(Name : ItemTextPtr; X, Y : Byte; Help : string; Items : ItemPtr) : MenuPtr;
function NewSubMenu(Name : ItemTextPtr; SubMenu : MenuPtr; Next : ItemPtr) : ItemPtr;
function NewChoice(Name : ItemTextPtr; Option : ConfigItemPtr; Values : ValuePtr; Next : ItemPtr) : ItemPtr;
function NewValue(AText : ItemTextPtr; AValue : ItemValue; ANext : ValuePtr) : ValuePtr;
function NewNumber(Name : ItemTextPtr; Option : ConfigItemPtr; Min, Max : LongInt; Title : string;
  Next : ItemPtr) : ItemPtr;
function NewText(Name : ItemTextPtr; Option : ConfigItemPtr; Title : string; Upper : Boolean;
  Next : ItemPtr) : ItemPtr;
{ without Show the item is left out }
function NewProc(Name : ItemTextPtr; Proc : ItemProc; Redraw, Show : Boolean; Next : ItemPtr) : ItemPtr;
function NewList(Name : ItemTextPtr; Option : ConfigItemPtr; Help : string; Values : ValuePtr;
  Next : ItemPtr) : ItemPtr;
function NewBits(Name : ItemTextPtr; Option : ConfigItemPtr; Shift, Count : Byte; Values : ValuePtr;
  Next : ItemPtr) : ItemPtr;
{$IFDEF TC101}
function NewNumberText(Name : ItemTextPtr; Option, TextOption : ConfigItemPtr; Min, Max : LongInt;
  Title : string; Next : ItemPtr) : ItemPtr;
{$ENDIF}

implementation

const
  Dots : string[3] = '...';

var
  LastX, LastY : Byte;                  { where the last menu is }
  Depth        : Byte;                  { how many are open }
  ChosenY      : Byte;

procedure Nothing;
begin
end;

function Max(A, B : Integer) : Integer;
begin
  if A > B then
    Max := A
  else
    Max := B;
end;

function GetValue(Option : ConfigItemPtr) : LongInt;
begin
  case Option^.Size of
    1: GetValue := Option^.Data^[0];
    2: GetValue := WordPtr(Option^.Data)^;
    4: GetValue := LongPtr(Option^.Data)^;
  end;
end;

procedure PutValue(Option : ConfigItemPtr; Value : LongInt);
begin
  case Option^.Size of
    1: Option^.Data^[0] := Value;
    2: WordPtr(Option^.Data)^ := Value;
    4: LongPtr(Option^.Data)^ := Value;
  end;
end;

{ S without the blanks at its end }
function TrimRight(S : string) : string;
var
  I : Integer;
  T : string;
begin
  I := Length(S);
  T := S;
  while T[I] = ' ' do
    I := I - 1;
  T[0] := Chr(I);
  TrimRight := T;
end;

function Blanks(Count : Integer) : string;
begin
  if Count > 0 then
    if Count < 256 then
      BlankLine[0] := Chr(Count)
    else
      BlankLine[0] := #255
  else
    BlankLine[0] := #0;
  Blanks := BlankLine;
end;

constructor Item.Init(AName : ItemTextPtr; ANext : ItemPtr);
begin
  Name := AName;
  Next := ANext;
end;

{ bug: this calls the next item without a test for nil, so the last one jumps to a random address. Nothing
  calls Done (only read, not run) }
destructor Item.Done;
begin
  Next^.Done;
end;

function Item.GetText(Width : Integer) : ItemTextPtr;
var
  P : ItemTextPtr;
begin
  New(P);
  P^ := Name^ + Blanks(Width - Length(Name^));
  GetText := P;
end;

procedure Item.Act;
begin
end;

function NewItem(Name : ItemTextPtr; Next : ItemPtr) : ItemPtr;
var
  P : ItemPtr;
begin
  New(P, Init(Name, Next));
  NewItem := P;
end;

constructor Menu.Init(AName : ItemTextPtr; AX, AY : Byte; AHelp : string; AItems : ItemPtr);
var
  P     : ItemPtr;
  N     : Byte;
  At    : Integer;
  S     : ItemTextPtr;
  Wide  : Integer;
begin
  Items := AItems;
  New(Box);
  P := Items;
  Wide := Length(AName^) + 2;
  while P <> nil do begin
    S := P^.GetText(0);
    Wide := Max(Wide, Length(S^) + 1);
    Dispose(S);
    P := P^.Next;
  end;
  with Box^ do begin
    if AName^[2] = ':' then begin
      New(S);
      S^ := Copy(AName^, 4, Length(AName^));
      Text[0] := S;
    end
    else
      Text[0] := AName;
    Width := Wide + 1;
    P := Items;
    N := 1;
    Keys := '';
    while P <> nil do begin
      Text[N] := P^.GetText(Wide - 1);
      Width := Max(Width, Length(Text[N]^) + 2);
      { the letter behind the ~, or the next one that is still free }
      At := Pos('~', Text[N]^);
      repeat
        Inc(At);
      until (Pos(UpCase(Text[N]^[At]), Keys) = 0) and (Text[N]^[At] <> ' ');
      Keys := Keys + UpCase(Text[N]^[At]);
      KeyPos[N] := At;
      P := P^.Next;
      N := Succ(N);
    end;
    Height := Succ(N);
    BarWidth := Width;
    X := AX;
    Y := AY;
    Level := 3;
    Count := Pred(N);
    Current := 1;
    Lock := 0;
    Flags := $0FFF;
    Help := AHelp;
  end;
end;

destructor Menu.Done;
begin
  Dispose(Box);
  Items^.Done;
end;

function Menu.Run(Stay : Boolean) : Byte;
var
  State      : CursorState;
  Key        : Byte;
  N          : Byte;
  P          : ItemPtr;
  OldX, OldY : Byte;
begin
  Inc(Depth);
  Cursor(caSave, State);
  Cursor(caHide, State);
  OldX := LastX;
  OldY := LastY;
  with Box^ do begin
    if X = 0 then begin
      X := LastX + 2;
      if X + Width + 1 > 80 then
        X := 80 - Width - 1;
    end;
    if Y = 0 then begin
      Y := LastY + 2;
      if Y + Height + 1 > 25 then
        Y := 25 - Height - 1;
    end;
    LastX := X;
    LastY := Y;
    if Depth > 1 then
      GetMem(Behind, (Height + 4) * (Width + 4) * 2 + 160);
    Level := Depth;
  end;
  ShowMenu(Box^);
  Window(1, 1, 80, 25);
  Nothing;
  while True do begin
    with Box^ do
      Window(X, Y, Width - 1 + X, Height - 1 + Y);
    Key := Choose(Box^);
    if Key <> Ord(kyEsc) then begin
      N := Key;
      ChosenY := Key + Box^.Y;
      P := Items;
      while N > 1 do begin
        N := Pred(N);
        P := P^.Next;
      end;
      Cursor(caRestore, State);
      P^.Act;
    end;
    if (Key = Ord(kyEsc)) or not Stay then begin
      Cursor(caRestore, State);
      HideMenu(Box^);
      if Depth > 1 then
        with Box^ do
          FreeMem(Behind, (Height + 4) * (Width + 4) * 2 + 160);
      Dec(Depth);
      Window(1, 1, 80, 25);
      Nothing;
      Run := Key;
      LastX := OldX;
      LastY := OldY;
      Exit;
    end;
    if (TypeOf(P^) = TypeOf(ProcItem)) and ProcItemPtr(P)^.Redraw then
      ShowMenu(Box^);
    Cursor(caRestore, State);
    Cursor(caHide, State);
    P := Items;
    Key := 1;
    while P <> nil do begin
      Dispose(Box^.Text[Key]);
      Box^.Text[Key] := P^.GetText(Box^.Width - 4);
      P := P^.Next;
      Inc(Key);
    end;
    with Box^ do
      Window(X, Y, Width - 1 + X, Height - 1 + Y);
    ShowItems(Box^);
    Window(1, 1, 80, 25);
    Nothing;
  end;
end;

function NewMenu(Name : ItemTextPtr; X, Y : Byte; Help : string; Items : ItemPtr) : MenuPtr;
var
  P : MenuPtr;
begin
  if Items <> nil then begin
    New(P, Init(Name, X, Y, Help, Items));
    NewMenu := P;
  end
  else
    NewMenu := nil;
end;

constructor SubMenuItem.Init(AName : ItemTextPtr; ASubMenu : MenuPtr; ANext : ItemPtr);
begin
  Name := AName;
  SubMenu := ASubMenu;
  Next := ANext;
end;

function SubMenuItem.GetText(Width : Integer) : ItemTextPtr;
var
  P : ItemTextPtr;
begin
  P := Item.GetText(Width);
  P^ := P^ + ' '#16;
  GetText := P;
end;

procedure SubMenuItem.Act;
var
  Key : {$IFDEF TC101} Byte {$ELSE} Integer {$ENDIF};
begin
  Key := SubMenu^.Run(True);
end;

function NewSubMenu(Name : ItemTextPtr; SubMenu : MenuPtr; Next : ItemPtr) : ItemPtr;
var
  P : SubMenuItemPtr;
begin
  if SubMenu <> nil then begin
    New(P, Init(Name, SubMenu, Next));
    NewSubMenu := P;
  end
  else
    NewSubMenu := Next;
end;

constructor ChoiceItem.Init(AName : ItemTextPtr; AOption : ConfigItemPtr; AValues : ValuePtr;
  ANext : ItemPtr);
var
  Value : LongInt;
begin
  Name := AName;
  Option := AOption;
  Values := AValues;
  Next := ANext;
  Current := Values;
  Value := GetValue(Option);
  while (Current^.Value <> Value) and (Current <> nil) do
    Current := Current^.Next;
  if Current = nil then
    Current := Values;
end;

destructor ChoiceItem.Done;
begin
  Item.Done;
end;

function ChoiceItem.GetText(Width : Integer) : ItemTextPtr;
var
  P     : ItemTextPtr;
  Value : LongInt;
begin
  Value := GetValue(Option);
{$IFDEF TC101}
  while (Byte(Value) <> Current^.Value) and (Current <> nil) do
{$ELSE}
  while (Current^.Value <> Value) and (Current <> nil) do
{$ENDIF}
    Current := Current^.Next;
  if Current = nil then
    Current := Values;
  New(P);
  P^ := Current^.Text^;
  while Pos('~', P^) <> 0 do
    Delete(P^, Pos('~', P^), 1);
  P^ := Name^ + P^;
  GetText := P;
end;

procedure ChoiceItem.Act;
begin
  if Current^.Next <> nil then
    Current := Current^.Next
  else
    Current := Values;
  PutValue(Option, Current^.Value);
end;

function NewChoice(Name : ItemTextPtr; Option : ConfigItemPtr; Values : ValuePtr; Next : ItemPtr) : ItemPtr;
var
  P : ChoiceItemPtr;
begin
  if Option <> nil then begin
    New(P, Init(Name, Option, Values, Next));
    NewChoice := P;
  end
  else
    NewChoice := Next;
end;

function NewValue(AText : ItemTextPtr; AValue : ItemValue; ANext : ValuePtr) : ValuePtr;
var
  P : ValuePtr;
begin
  New(P);
  with P^ do begin
    Text := AText;
    Value := AValue;
    Next := ANext;
  end;
  NewValue := P;
end;

constructor NumberItem.Init(AName : ItemTextPtr; AOption : ConfigItemPtr; AMin, AMax : LongInt;
  ATitle : string; ANext : ItemPtr);
begin
  Name := AName;
  Option := AOption;
  Min := AMin;
  Max := AMax;
  Title := ATitle;
  Next := ANext;
end;

destructor NumberItem.Done;
begin
  Item.Done;
end;

function NumberItem.GetText(Width : Integer) : ItemTextPtr;
var
  P     : ItemTextPtr;
  S     : string;
  Value : LongInt;
begin
  New(P);
  Value := GetValue(Option);
  Str(Value, S);
  { as wide as the largest number }
  if (Value < 10) and (Max >= 10) then
    S := S + ' ';
  if (Value < 100) and (Max >= 100) then
    S := S + ' ';
  if (Value < 1000) and (Max >= 1000) then
    S := S + ' ';
  if (Value < 10000) and (Max >= 10000) then
    S := S + ' ';
  P^ := Name^ + S;
  GetText := P;
end;

procedure NumberItem.Act;
var
  Changed : Boolean;                    { bug: not set before InputNumber reads it; nothing uses the result }
  Value   : LongInt;
begin
  Value := GetValue(Option);
  InputNumber(Value, Min, Max, Title, Changed);
  PutValue(Option, Value);
end;

function NewNumber(Name : ItemTextPtr; Option : ConfigItemPtr; Min, Max : LongInt; Title : string;
  Next : ItemPtr) : ItemPtr;
var
  P : NumberItemPtr;
begin
  if Option <> nil then begin
    New(P, Init(Name, Option, Min, Max, Title, Next));
    NewNumber := P;
  end
  else
    NewNumber := Next;
end;

{ bug: the length goes into the byte before the option's data, which is not the option's (only read, not run) }
constructor TextItem.Init(AName : ItemTextPtr; AOption : ConfigItemPtr; ATitle : string; AUpper : Boolean;
  ANext : ItemPtr);
var
  S : StringPtr;
begin
  Name := AName;
  Option := AOption;
  S := StringPtr(Option^.Data);
  S := Ptr(Seg(S^), Ofs(S^) - 1);
  S^[0] := Chr(Option^.Size + 1);
  S^[0] := Chr(Pos(#0, S^) - 1);
  Title := ATitle;
  Upper := AUpper;
  Next := ANext;
end;

destructor TextItem.Done;
begin
  Item.Done;
end;

{ the option's text on the heap, with its zero }
function LoadText(Option : ConfigItemPtr) : StringPtr;
var
  S : StringPtr;
begin
  New(S);
  S^[0] := Chr(Option^.Size);
  Move(Option^.Data^, S^[1], Option^.Size);
  S^[0] := Chr(Pos(#0, S^));
  LoadText := S;
end;

procedure StoreText(S : StringPtr; Option : ConfigItemPtr);
begin
  Move(S^[1], Option^.Data^, Option^.Size);
end;

procedure TextItem.Act;
var
  Changed : Boolean;
  S       : StringPtr;
begin
  S := LoadText(Option);
  InputText(S^, TrimRight(Title), Option^.Size - 1, ChosenY + 2, Upper, Changed);
  StoreText(S, Option);
  Dispose(S);
end;

constructor ShownTextItem.Init(AName : ItemTextPtr; AOption : ConfigItemPtr; ATitle : string;
  AUpper : Boolean; ANext : ItemPtr);
begin
  TextItem.Init(AName, AOption, ATitle, AUpper, ANext);
end;

function ShownTextItem.GetText(Width : Integer) : ItemTextPtr;
var
  P   : ItemTextPtr;
  Len : Byte;
  S   : StringPtr;
  I   : Word;
begin
  New(P);
  S := LoadText(Option);
  Len := Length(S^);
  if Len > 20 then
    S^[0] := #20;
  P^ := Name^ + S^ + Blanks(20 - Len);
  { dots where the text is cut off }
  I := 2;
  while (P^[I] <> ' ') or (P^[I + 1] <> ' ') or (P^[I + 2] <> ' ') do
    Inc(I);
  if Length(P^) > I then
    Move(Dots[1], P^[I], 3);
  GetText := P;
  S^[0] := Chr(Len);
  Dispose(S);
end;

function NewText(Name : ItemTextPtr; Option : ConfigItemPtr; Title : string; Upper : Boolean;
  Next : ItemPtr) : ItemPtr;
var
  P : ShownTextItemPtr;
begin
  if Option <> nil then begin
    New(P, Init(Name, Option, Title, Upper, Next));
    NewText := P;
  end
  else
    NewText := Next;
end;

constructor ProcItem.Init(AName : ItemTextPtr; AProc : ItemProc; ARedraw : Boolean; ANext : ItemPtr);
begin
  Redraw := ARedraw;
  Name := AName;
  Proc := AProc;
  Next := ANext;
end;

destructor ProcItem.Done;
begin
  Item.Done;
end;

procedure ProcItem.Act;
begin
  Proc;
end;

function NewProc(Name : ItemTextPtr; Proc : ItemProc; Redraw, Show : Boolean; Next : ItemPtr) : ItemPtr;
var
  P : ProcItemPtr;
begin
  if Show then begin
    New(P, Init(Name, Proc, Redraw, Next));
    NewProc := P;
  end
  else
    NewProc := Next;
end;

constructor ListItem.Init(AName : ItemTextPtr; AOption : ConfigItemPtr; AHelp : string; AValues : ValuePtr;
  ANext : ItemPtr);
var
  First, Last : ItemPtr;
  Title       : ItemTextPtr;
begin
  ChoiceItem.Init(AName, AOption, AValues, ANext);
  First := NewItem(AValues^.Text, nil);
  Last := First;
  AValues := AValues^.Next;
  while AValues <> nil do begin
    Last^.Next := NewItem(AValues^.Text, nil);
    Last := Last^.Next;
    AValues := AValues^.Next;
  end;
  New(Title);
  Title^ := TrimRight(AName^);
  List := NewMenu(Title, 0, 0, AHelp, First);
end;

destructor ListItem.Done;
begin
  ChoiceItem.Done;
end;

procedure ListItem.Act;
var
  N     : Byte;
  Value : ItemValue;
begin
  Value := GetValue(Option);
  Current := Values;
  N := 1;
  while (Value <> Current^.Value) and (Current <> nil) do begin
    Current := Current^.Next;
    Inc(N);
  end;
  if Current = nil then begin
    Current := Values;
    N := 1;
  end;
  List^.Box^.Current := N;
  N := List^.Run(False);
  if N <> Ord(kyEsc) then begin
    Current := Values;
    while N <> 1 do begin
      Current := Current^.Next;
      Dec(N);
    end;
    if Current = nil then
      Current := Values;
  end;
  PutValue(Option, Current^.Value);
end;

function NewList(Name : ItemTextPtr; Option : ConfigItemPtr; Help : string; Values : ValuePtr;
  Next : ItemPtr) : ItemPtr;
var
  P : ListItemPtr;
begin
  if Option <> nil then begin
    New(P, Init(Name, Option, Help, Values, Next));
    NewList := P;
  end
  else
    NewList := Next;
end;

{ Count bits of Value, from bit Shift on }
function GetBits(Value : LongInt; Shift, Count : Byte) : LongInt;
var
  Mask : LongInt;
begin
  Mask := not (-1 shr Count shl Count) shl Shift;
  GetBits := (Value and Mask) shr Shift;
end;

function PutBits(Value, Part : LongInt; Shift, Count : Byte) : LongInt;
var
  Mask : LongInt;
begin
  Mask := not (-1 shr Count shl Count) shl Shift;
  PutBits := Value and not Mask or Part shl Shift;
end;

{ While the option holds only the bits, ChoiceItem's methods find the value in the list.
  bug: Shift and Count are set too late for the first GetBits. It does no harm, because GetText looks for the
  value again (only read, not run) }
constructor BitsItem.Init(AName : ItemTextPtr; AOption : ConfigItemPtr; AShift, ACount : Byte;
  AValues : ValuePtr; ANext : ItemPtr);
var
  Value : LongInt;
begin
  Value := GetValue(AOption);
  PutValue(AOption, GetBits(Value, Shift, Count));
  ChoiceItem.Init(AName, AOption, AValues, ANext);
  PutValue(Option, Value);
  Shift := AShift;
  Count := ACount;
end;

function BitsItem.GetText(Width : Integer) : ItemTextPtr;
var
  P      : ItemTextPtr;
  Value  : LongInt;
  Unused : LongInt;
begin
  Value := GetValue(Option);
  PutValue(Option, GetBits(Value, Shift, Count));
  P := ChoiceItem.GetText(Width);
  PutValue(Option, Value);
  GetText := P;
end;

procedure BitsItem.Act;
var
  Value  : LongInt;
  Unused : LongInt;
begin
  Value := GetValue(Option);
  PutValue(Option, GetBits(Value, Shift, Count));
  ChoiceItem.Act;
  PutValue(Option, PutBits(Value, GetValue(Option), Shift, Count));
end;

function NewBits(Name : ItemTextPtr; Option : ConfigItemPtr; Shift, Count : Byte; Values : ValuePtr;
  Next : ItemPtr) : ItemPtr;
var
  P : BitsItemPtr;
begin
  if Option <> nil then begin
    New(P, Init(Name, Option, Shift, Count, Values, Next));
    NewBits := P;
  end
  else
    NewBits := Next;
end;

{$IFDEF TC101}
constructor NumberTextItem.Init(AName : ItemTextPtr; AOption, ATextOption : ConfigItemPtr;
  AMin, AMax : LongInt; ATitle : string; ANext : ItemPtr);
begin
  TextOption := ATextOption;
  NumberItem.Init(AName, AOption, AMin, AMax, ATitle, ANext);
end;

procedure NumberTextItem.Act;
var
  S : string;
begin
  NumberItem.Act;
  Str(GetValue(Option), S);
  Move(S[1], TextOption^.Data^, Length(S));
  TextOption^.Data^[Length(S)] := 0;
end;

function NewNumberText(Name : ItemTextPtr; Option, TextOption : ConfigItemPtr; Min, Max : LongInt;
  Title : string; Next : ItemPtr) : ItemPtr;
var
  P : NumberTextItemPtr;
begin
  if (Option <> nil) and (TextOption <> nil) then begin
    New(P, Init(Name, Option, TextOption, Min, Max, Title, Next));
    NewNumberText := P;
  end
  else
    NewNumberText := Next;
end;
{$ENDIF}

begin
  Depth := 0;
end.
