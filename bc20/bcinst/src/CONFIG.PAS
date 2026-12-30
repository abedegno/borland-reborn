{ CONFIG: the options, where they are in a file, and reading and writing them. The IDE keeps the same list of
  its options in its data: for each one a number, a size and an address. A configuration file (.TC) and a
  project file (.PRJ) hold number, size and data one after the other.

  Two of the numbers stand for lists of their own, 8 and 50. What the options in them are is not known; the
  menus change none of them, they are only carried from one file to the other. }

{$A+,B-,D-,E-,F-,I-,L-,N-,O-,R-,S-,V-}

unit Config;

interface

uses
  Dos, Crt, FastWr, Globals, Video, Console;

const
  IsProject : Boolean = False;          { the file that was read is a project }

{ the option with a number, or nil }
function FindItem(ID : Word) : ConfigItemPtr;

{ read or write the options in the program ConfigFile }
procedure ProcessProgram(Read : Boolean);

{ read a configuration or project file. Gives False if it is not one, or not of this version }
function ReadConfigFile(Name : string) : Boolean;

function WriteConfigFile(Name : string) : Boolean;

{ has an option changed since it was read or saved? }
function OptionsChanged : Boolean;

procedure MarkSaved;

implementation

const
{$IFNDEF TC101}
  { what the image of the .OVY file has before its first segment, and the data segment before its data }
  ImageStart  : Integer = $0100;
  DataStart   : Integer = $0010;
{$ENDIF}

  { the program's date, which writing does not change }
  ProgramTime : LongInt = 0;

  LastID      : Word = $FFFF;           { ends a list }

  MaxItems    = 200;
  List8       = 8;                      { the options with a list of their own }
  List50      = 50;

  BlockSize   = 2048;

type
  ItemList    = array[1..MaxItems] of ConfigItem;
  ItemListPtr = ^ItemList;

  WordPtr     = ^Word;
  IntPtr      = ^Integer;
  ShortPtr    = ^ShortInt;

{$IFNDEF TC101}
  { the start of the .OVY file, a program for protected mode (bc20/tools/mz2yo.py makes such a file), and a
    descriptor in its table }
  OvyHeader = record
    Signature   : array[1..2] of Char;  { 'YO' }
    Version     : Word;
    Descriptors : LongInt;              { where the table is in the file }
    Count       : LongInt;
    Image       : LongInt;              { where the segments start }
    ImageSize   : LongInt;              { the overlays follow the image }
    MemorySize  : LongInt;
  end;
  Descriptor = record
    Limit    : Word;
    Base     : Word;
    BaseHigh : Byte;
    Access   : Byte;
    Unused   : Word;
  end;
{$ENDIF}

var
  Items      : ItemListPtr;
  Items8     : ItemListPtr;
  Items50    : ItemListPtr;
  First8,  Last8  : Word;
  First50, Last50 : Word;
  First,   Last   : Word;
  Version    : Word;                    { of the table in the program }
  Reads      : Integer;                 { for the messages about errors }
  Writes     : Integer;
  Seeks      : Integer;
  Unused     : Integer;
  FileVersion : Word;
  FileMark   : string;                  { what the file that was read starts with }

function Find(var ID : Word; var List : ItemList; Low, High : Word) : ConfigItemPtr;
var
  I : Word;
begin
  if High = 0 then
    Find := nil
  else begin
    I := (Low + High) div 2;
    while List[I].ID <> ID do begin
      if List[I].ID > ID then
        High := I - 1
      else
        Low := I + 1;
      if Low > High then begin
        Find := nil;
        Exit;
      end;
      I := (Low + High) div 2;
    end;
    Find := @List[I];
  end;
end;

function FindItem(ID : Word) : ConfigItemPtr;
var
  P : ConfigItemPtr;
begin
  P := Find(ID, Items^, First, Last);
  if P = nil then begin
    P := Find(ID, Items8^, First8, Last8);
    if P = nil then
      P := Find(ID, Items50^, First50, Last50);
  end;
  FindItem := P;
end;

{ Seeks is never counted, so the message always has number 0 }
procedure SeekTo(var F : file; Place : LongInt);
begin
  Seek(F, Place);
  if IOResult <> 0 then
    Fatal('Internal seek error #' + IntToStr(Seeks));
end;

procedure ReadBytes(var F : file; var Data; Count : Word);
var
  Done : Word;
begin
  Inc(Reads);
  BlockRead(F, Data, Count, Done);
  if IOResult <> 0 then
    Fatal('Internal read I/O error #' + IntToStr(Reads));
  if Count <> Done then
    Fatal(ConfigName + ' is not a valid configuration file.');
end;

procedure WriteBytes(var F : file; var Data; Count : Word);
var
  Done : Word;
begin
  Inc(Writes);
  BlockWrite(F, Data, Count, Done);
  if IOResult <> 0 then
    Fatal('Internal write I/O error #' + IntToStr(Writes));
  if Count <> Done then
    Fatal('Internal write count error #' + IntToStr(Writes));
end;

{$IFNDEF TC101}
{ go to the first segment of the .OVY file }
procedure OpenOvy(var Image : LongInt; var Header : OvyHeader);
begin
  ReadBytes(ConfigFile, Header, SizeOf(Header));
  Image := Header.Image;
  SeekTo(ConfigFile, Image);
end;

{ find the segment that holds a place in the .OVY file: the last one that starts before it. Entry only serves
  as a variable }
procedure FindSegment(var Segment : LongInt; Place : LongInt; Header : OvyHeader; Entry : Descriptor);
var
  Next, This : LongInt;
begin
  Next := 0;
  SeekTo(ConfigFile, Header.Descriptors);
  repeat
    This := Next;
    ReadBytes(ConfigFile, Entry, SizeOf(Entry));
    Next := Entry.Base + LongInt(Entry.BaseHigh) shl 16 + Header.Image - ImageStart;
  until Next > Place;
  Segment := This;
end;

{ go to the data segment of the .EXE file. The first word that DOS relocates is the one that loads DS }
procedure OpenExe(var DataSegment, Image : LongInt);
var
  Header     : array[0..BlockSize - 1] of Byte;
  HeaderSize : LongInt;                 { in paragraphs }
  Offset     : LongInt;
  Segment    : LongInt;
  Data       : LongInt;
  Pages      : Word;
  LastPage   : Word;
begin
  HeaderSize := 0;
  Offset := 0;
  Segment := 0;
  Data := 0;
  ReadBytes(ConfigFile, Header, 50);
  Move(Header[8], HeaderSize, 2);
  Move(Header[4], Pages, 2);
  Move(Header[2], LastPage, 2);
  Image := LastPage + LongInt(Pages - 1) * 512 + 16;
  Move(Header[8], HeaderSize, 2);
  Move(Header[$18], Offset, 2);
  Move(Header[$1A], Segment, 2);
  SeekTo(ConfigFile, Segment * 16 + Offset);
  ReadBytes(ConfigFile, Offset, 2);
  ReadBytes(ConfigFile, Segment, 2);
  SeekTo(ConfigFile, HeaderSize * 16 + Segment * 16 + Offset);
  ReadBytes(ConfigFile, Data, 2);
  DataSegment := HeaderSize * 16 + Data * 16;
  SeekTo(ConfigFile, DataSegment);
end;
{$ENDIF}

{ find the list of the options in the program. It follows Mark: a version, the list's own address, its offset,
  and then the options with number, size and address }
procedure FindLists(Mark : Str128);
var
{$IFNDEF TC101}
  Header    : OvyHeader;
{$ENDIF}
  Found     : string;
  Msg       : String80;
  I         : Integer;
  Count     : Integer;
  Unused1   : Integer;
  Block     : array[1..BlockSize] of Char;
  Address   : Pointer;                  { of the list in the program }
{$IFNDEF TC101}
  Entry     : Descriptor;
{$ENDIF}
  P         : Pointer;
  DataAt    : LongInt;                  { where the data segment is }
{$IFNDEF TC101}
  ExeSize   : LongInt;                  { where the overlays start in BC.EXE }
  EntryAt   : LongInt;
{$ENDIF}
  MarkAt    : LongInt;
  AddressAt : LongInt;
  Linear    : LongInt;
  Start     : LongInt;                  { Address as one number }
  List8At   : LongInt;
  List50At  : LongInt;
{$IFDEF TC101}
  { from the header of the .EXE file, as in OpenExe of BC 2.0 }
  HeaderSize : LongInt;                 { in paragraphs }
  Offset     : LongInt;
  Segment    : LongInt;
  Data       : LongInt;
  ExeSize    : LongInt;                 { where the overlays start in TC.EXE }
  Pages      : Word;
  LastPage   : Word;
{$ENDIF}
  Item      : ConfigItem;               { here Place is an address }
  Unused2   : LongInt;
  OneEnd    : Boolean;                  { one end was seen; the list has two }
  At        : LongInt;
{$IFNDEF TC101}
  IsOvy     : Boolean;
{$ENDIF}
begin
{$IFDEF TC101}
  HeaderSize := 0;
  Offset := 0;
  Segment := 0;
  Data := 0;
{$ENDIF}
  Msg := 'Wrong version of ' + ConfigName;
  FillChar(Found, SizeOf(Found), 0);
  Found[0] := Mark[0];
  I := 0;
  Assign(ConfigFile, ConfigName);
  Reset(ConfigFile, 1);
  if IOResult <> 0 then
    Fatal('Can''t find ''' + ConfigName + '''');
{$IFDEF TC101}
  { go to the data segment. The first word that DOS relocates is the one that loads DS }
  ReadBytes(ConfigFile, Block, 50);
  Move(Block[1 + 8], HeaderSize, 2);
  Move(Block[1 + 4], Pages, 2);
  Move(Block[1 + 2], LastPage, 2);
  ExeSize := LastPage + LongInt(Pages - 1) * 512 + 16;
  Move(Block[1 + 8], HeaderSize, 2);
  Move(Block[1 + $18], Offset, 2);
  Move(Block[1 + $1A], Segment, 2);
  SeekTo(ConfigFile, Segment * 16 + Offset);
  ReadBytes(ConfigFile, Offset, 2);
  ReadBytes(ConfigFile, Segment, 2);
  SeekTo(ConfigFile, HeaderSize * 16 + Segment * 16 + Offset);
  ReadBytes(ConfigFile, Data, 2);
  DataAt := HeaderSize * 16 + Data * 16;
  SeekTo(ConfigFile, DataAt);
{$ELSE}
  IsOvy := Pos('.OVY', ConfigName) > 0;
  if IsOvy then
    OpenOvy(DataAt, Header)
  else
    OpenExe(DataAt, ExeSize);
{$ENDIF}
  repeat
    ReadBytes(ConfigFile, Block, BlockSize);
{$IFNDEF TC101}
    Count := BlockSize;
{$ENDIF}
    I := 0;
    repeat
      Inc(I);
      if Mark[1] = Block[I] then
        if BlockSize - I + 1 < Length(Found) then begin
          { it may go on in the next block }
          Move(Block[I], Block, BlockSize - I + 1);
          I := BlockSize - I + 1;
          ReadBytes(ConfigFile, Block[I + 1], BlockSize - I);
          Count := BlockSize;
          I := 0;
        end
        else begin
          Move(Block[I], Found[1], Length(Found));
          if Found = Mark then begin
            MarkAt := I - 1 + (FilePos(ConfigFile) - BlockSize);
{$IFNDEF TC101}
            if IsOvy then
              FindSegment(DataAt, Length(Found) + MarkAt, Header, Entry);
{$ENDIF}
            SeekTo(ConfigFile, Length(Found) + MarkAt);
            ReadBytes(ConfigFile, Version, 2);
            if Hi(Version) <> Hi(TableVersion) then
              Fatal('Incorrect version');
            AddressAt := FilePos(ConfigFile);
            ReadBytes(ConfigFile, Address, SizeOf(Address));
            Start := Ofs(Address^) + LongInt(Seg(Address^)) * 16;
            OneEnd := False;
            At := 0;
            ReadBytes(ConfigFile, At, 2);
            At := At - Ofs(Address^) + AddressAt;
            First := 1;
            Last := 0;
            GetMem(Items, SizeOf(ItemList));
            repeat
              SeekTo(ConfigFile, At);
              ReadBytes(ConfigFile, Item, 8);
              At := FilePos(ConfigFile);
              if Item.ID <> $FFFF then begin
                Inc(Last);
                with Items^[Last] do begin
                  ID := Item.ID;
                  Size := Item.Size;
                  P := Pointer(Item.Place);
                  if (Item.ID in [9, 11]) and (Size = 0) then
                    { a table with its size before it: the address is that of a pointer to it }
{$IFNDEF TC101}
                    if not IsOvy then
{$ENDIF}
                    begin
                      Linear := LongInt(Seg(P^)) * 16;
                      Place := Linear - Start + AddressAt + 4;
                      SeekTo(ConfigFile, Place);
                      ReadBytes(ConfigFile, Place, 4);
                      Place := Place + ExeSize;
                      ReadBytes(ConfigFile, Size, 2);
                    end
{$IFNDEF TC101}
                    else begin
                      Linear := Seg(P^);
                      Linear := Linear shr 3;
                      EntryAt := Linear * SizeOf(Descriptor) + Header.Descriptors;
                      SeekTo(ConfigFile, EntryAt);
                      ReadBytes(ConfigFile, Entry, SizeOf(Entry));
                      Place := Entry.BaseHigh;
                      Place := Entry.Base + Place shl 16 + Header.Image - ImageStart + 4;
                      SeekTo(ConfigFile, Place);
                      ReadBytes(ConfigFile, Place, 4);
                      Place := Place + Header.Image + Header.ImageSize + DataStart;
                      ReadBytes(ConfigFile, Size, 2);
                    end
{$ENDIF}
                  else begin
                    Linear := Ofs(P^) + LongInt(Seg(P^)) * 16;
                    Place := Linear - Start + AddressAt;
                  end;
                  if ID = List8 then begin
                    List8At := Place;
                    Place := 0;
                  end;
                  if ID = List50 then begin
                    List50At := Place;
                    Place := 0;
                  end;
                end;
              end
              else
                OneEnd := not OneEnd;
            until (Item.ID = $FFFF) and not OneEnd;
            First8 := 1;
            Last8 := 0;
            GetMem(Items8, SizeOf(ItemList));
            SeekTo(ConfigFile, List8At);
            repeat
              Item.Place := 0;
              ReadBytes(ConfigFile, Item, 6);
              if Item.ID <> $FFFF then begin
                Inc(Last8);
                with Items8^[Last8] do begin
                  ID := Item.ID;
                  Size := Item.Size;
                  Place := DataAt + Item.Place;
                end;
              end;
            until Item.ID = $FFFF;
            First50 := 1;
            Last50 := 0;
            GetMem(Items50, SizeOf(ItemList));
            SeekTo(ConfigFile, List50At);
            repeat
              Item.Place := 0;
              ReadBytes(ConfigFile, Item, 6);
              if Item.ID <> $FFFF then begin
                Inc(Last50);
                with Items50^[Last50] do begin
                  ID := Item.ID;
                  Size := Item.Size;
                  Place := DataAt + Item.Place;
                end;
              end;
            until Item.ID = $FFFF;
            Exit;
          end;
        end;
    until I = BlockSize;
  until Count = 0;                      { never: ReadBytes ends the program at the end of the file }
  Fatal(Msg);
end;

procedure ReadItem(var Item : ConfigItem);
begin
  if Item.Place = 0 then
    Item.Data := nil
  else
    with Item do begin
      Allocate(Pointer(Data), Size, True);
      Allocate(Pointer(Original), Size + 1, True);
      SeekTo(ConfigFile, Place);
      ReadBytes(ConfigFile, Data^, Size);
      Move(Data^, Original^, Size);
    end;
end;

procedure WriteItem(var Item : ConfigItem);
begin
  if Item.Place <> 0 then
    with Item do begin
      if (ID = 207) or (ID = 208) then
        if WordPtr(Data)^ = 1 then
          WordPtr(Data)^ := $FFFF;
      if ID = 417 then
        IntPtr(Data)^ := ShortPtr(Data)^;
      SeekTo(ConfigFile, Place);
      WriteBytes(ConfigFile, Data^, Size);
    end;
end;

{ sort a list by number, for Find }
procedure SortList(var List : ItemList; First, Last : Word);

  procedure Sort(Low, High : Word);
  var
    I, J  : Word;
    Temp  : ConfigItem;
    Pivot : ConfigItem;
  begin
    repeat
      I := Low;
      J := High;
      Pivot := List[(Low + High) div 2];
      repeat
        while List[I].ID < Pivot.ID do
          Inc(I);
        while List[J].ID > Pivot.ID do
          Dec(J);
        if I <= J then begin
          if I < J then begin
            Temp := List[I];
            List[I] := List[J];
            List[J] := Temp;
          end;
          Inc(I);
          Dec(J);
        end;
      until I > J;
      if Low < J then
        Sort(Low, J);
      Low := I;
    until I >= High;
  end;

begin
  Sort(First, Last);
end;

procedure SortLists;
begin
  SortList(Items^, First, Last);
  SortList(Items8^, First8, Last8);
  SortList(Items50^, First50, Last50);
end;

procedure ProcessProgram(Read : Boolean);
var
  I : Word;
begin
  if Read then begin
    FindLists(ConfigMark);
    SortLists;
  end;
  if Read then
    GetFTime(ConfigFile, ProgramTime);
  for I := First to Last do
    if Read then
      ReadItem(Items^[I])
    else
      WriteItem(Items^[I]);
  for I := First8 to Last8 do
    if Read then
      ReadItem(Items8^[I])
    else
      WriteItem(Items8^[I]);
  for I := First50 to Last50 do
    if Read then
      ReadItem(Items50^[I])
    else
      WriteItem(Items50^[I]);
  if not Read then
    SetFTime(ConfigFile, ProgramTime);
end;

function ReadConfigFile(Name : string) : Boolean;
var
  F       : file;
  I, J    : Word;                       { nothing uses them }
  Text    : string;
  Version : Word;

  { read a list up to its end; gives the number of options }
  function ReadList(List : ItemListPtr) : Word;
  var
    ID   : Word;
    Size : Word;                        { of a list; not used }
    N    : Word;

    procedure ReadData(var Item : ConfigItem);
    begin
      with Item do begin
        ReadBytes(F, Size, 2);
        Allocate(Pointer(Data), Size, True);
        Allocate(Pointer(Original), Size + 1, True);
        ReadBytes(F, Data^, Size);
        Move(Data^, Original^, Size);
      end;
    end;

  begin
    N := 0;
    ReadBytes(F, ID, 2);
    while ID <> LastID do begin
      if ID = List8 then begin
        Inc(N);
        ReadBytes(F, Size, 2);
        List^[N].ID := ID;
        List^[N].Size := 0;
        Last8 := ReadList(Items8);
      end
      else if ID = List50 then begin
        Inc(N);
        ReadBytes(F, Size, 2);
        List^[N].ID := ID;
        List^[N].Size := 0;
        Last50 := ReadList(Items50);
      end
      else begin
        Inc(N);
        List^[N].ID := ID;
        ReadData(List^[N]);
      end;
      ReadBytes(F, ID, 2);
    end;
    ReadBytes(F, Size, 2);
    ReadList := N;
  end;

begin
  ReadConfigFile := False;
  Assign(F, Name);
  Reset(F, 1);
  if IOResult <> 0 then
    Exit;
  ReadBytes(F, Text[1], SizeOf(ConfigMark) - 1);
  Text[0] := Chr(SizeOf(ConfigMark) - 1);
  if Text = ConfigMark then begin
    FileMark := ConfigMark;
    FileVersion := ConfigVersion;
  end
  else begin
    Reset(F, 1);
    ReadBytes(F, Text[1], SizeOf(ProjectMark) - 1);
    Text[0] := Chr(SizeOf(ProjectMark) - 1);
    if Text = ProjectMark then begin
      FileMark := ProjectMark;
      FileVersion := ProjectVersion;
      IsProject := True;
    end
    else
      Exit;
  end;
  ReadBytes(F, Text[1], SizeOf(SectionMark) - 1);
  Text[0] := Chr(SizeOf(SectionMark) - 1);
  if Text <> SectionMark then
    Exit;
  ReadBytes(F, Version, 2);
  if Version <> FileVersion then
    Exit;
  Allocate(Pointer(Items), SizeOf(ItemList), True);
  Allocate(Pointer(Items8), SizeOf(ItemList), True);
  Allocate(Pointer(Items50), SizeOf(ItemList), True);
  Last8 := 0;
  First8 := 1;
  Last50 := 0;
  First50 := 1;
  Last := ReadList(Items);
  First := 1;
  SortLists;
  Close(F);
  ReadConfigFile := True;
end;

function WriteConfigFile(Name : string) : Boolean;
var
  F       : file;
  I, J    : Word;
  EndItem : ConfigItem;
  Size    : LongInt;                    { of a list, and before that where it starts }
  Place   : LongInt;

  function WriteData(var Item : ConfigItem) : Boolean;
  begin
    BlockWrite(F, Item.ID, 2);
    BlockWrite(F, Item.Size, 2);
    if Item.ID <> List8 then
      BlockWrite(F, Item.Data^, Item.Size);
    if IOResult <> 0 then begin
      Close(F);
      Erase(F);
      WriteData := False;
    end
    else
      WriteData := True;
  end;

begin
  WriteConfigFile := False;
  Assign(F, Name);
  Rewrite(F, 1);
  if IOResult <> 0 then
    Exit;
  BlockWrite(F, FileMark[1], Length(FileMark));
  BlockWrite(F, SectionMark[1], SizeOf(SectionMark) - 1);
  BlockWrite(F, FileVersion, 2);
  if IOResult <> 0 then begin
    Close(F);
    Erase(F);
    Exit;
  end;
  EndItem.ID := $FFFF;
  EndItem.Size := 0;
  for I := First to Last do
    if Items^[I].ID = List8 then begin
      with Items^[I] do begin
        BlockWrite(F, ID, 2);
        BlockWrite(F, Size, 2);
      end;
      Size := FilePos(F);
      for J := First8 to Last8 do
        if not WriteData(Items8^[J]) then
          Exit;
      if not WriteData(EndItem) then
        Exit;
      Place := FilePos(F);
      Seek(F, Size - 2);
      Size := Place - Size;
      BlockWrite(F, Size, 2);
      Seek(F, Place);
    end
    else if Items^[I].ID = List50 then begin
      with Items^[I] do begin
        BlockWrite(F, ID, 2);
        BlockWrite(F, Size, 2);
      end;
      Size := FilePos(F);
      for J := First50 to Last50 do
        if not WriteData(Items50^[J]) then
          Exit;
      if not WriteData(EndItem) then
        Exit;
      Place := FilePos(F);
      Seek(F, Size - 2);
      Size := Place - Size;
      BlockWrite(F, Size, 2);
      Seek(F, Place);
    end
    else if not WriteData(Items^[I]) then
      Exit;
  if not WriteData(EndItem) then
    Exit;
  Close(F);
  WriteConfigFile := IOResult = 0;
end;

function OptionsChanged : Boolean;
var
  I : Word;

  function Same(var A, B : Bytes; Size : Word) : Boolean;
  var
    I : Word;
  begin
    Same := False;
    if Size > 0 then
      for I := 0 to Size - 1 do
        if A[I] <> B[I] then
          Exit;
    Same := True;
  end;

begin
  OptionsChanged := True;
  for I := First to Last do
    with Items^[I] do
      if not Same(Data^, Original^, Size) then
        Exit;
  for I := First8 to Last8 do
    with Items8^[I] do
      if not Same(Data^, Original^, Size) then
        Exit;
  for I := First50 to Last50 do
    with Items50^[I] do
      if not Same(Data^, Original^, Size) then
        Exit;
  OptionsChanged := False;
end;

procedure MarkSaved;
var
  I : Word;
begin
  for I := First to Last do
    with Items^[I] do
      Move(Data^, Original^, Size);
  for I := First8 to Last8 do
    with Items8^[I] do
      Move(Data^, Original^, Size);
  for I := First50 to Last50 do
    with Items50^[I] do
      Move(Data^, Original^, Size);
end;

end.
