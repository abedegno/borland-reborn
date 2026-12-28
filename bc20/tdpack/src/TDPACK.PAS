{ TDPACK: make Turbo Debugger's symbols smaller. Names, types and members that are there more than
  once are kept once. }

{$A+,B-,D-,E-,F-,G-,I-,L-,N-,O-,R-,S-,V-,X-}
{$M 8192,16384,655000}

program TDPACK;

uses
  Dos, HugePtr, QSort, TdInfo, Strs, PackMsg;

const
  BufferSize = $1000;
  MaxBlock   = $FFF0;           { the most that is read or used through one segment }

  MaxTypePairs   = 1024;
  MaxMemberPairs = 256;

  { flags of a type }
  tfDouble    = $01;            { it takes two records }
  tfSecond    = $02;            { the second of two records }
  tfHasRefs   = $04;            { it has the number of a type or member in it }
  tfDuplicate = $40;            { it is the same as another one, and goes }
  tfChecked   = $80;

  { flags of a member }
  mfFirst     = $01;            { the first and the last member of a type }
  mfLast      = $02;
  mfHasType   = $04;            { it has a type, not a value }
  mfDuplicate = $40;
  mfChecked   = $80;

type
  ByteArray    = array[1..65520] of Byte;
  CharArray    = array[1..65520] of Char;
  WordArray    = array[1..32760] of Word;
  LongArray    = array[1..16380] of LongInt;
  TypeArray    = array[1..MaxBlock div SizeOf(TypeHalf)] of TypeHalf;
  MemberArray  = array[1..MaxBlock div SizeOf(MemberRec)] of MemberRec;
  SymbolArray  = array[1..MaxBlock div SizeOf(SymbolRec)] of SymbolRec;
  ModuleArray  = array[1..MaxBlock div SizeOf(ModuleRec)] of ModuleRec;
  SourceArray  = array[1..MaxBlock div SizeOf(SourceRec)] of SourceRec;
  ClassArray   = array[1..MaxBlock div SizeOf(ClassRec)] of ClassRec;

  SegOfs = record
    Ofst, Segm : Word;
  end;

  { two types, or two members, that are the same if all goes well: Second would become First }
  Pair = record
    First, Second : Word;
  end;

  ExeHeader = record
    Signature : Word;
    LastPage  : Word;           { bytes in the last page, or 0 }
    Pages     : Word;
    Rest      : array[1..11] of Word;
  end;

const
  NbMark        : string = 'NB02';      { at the end of a Windows program }
  OutputStarted : Boolean = False;

  { the first flags of each kind of type }
  FlagsOfType : array[0..63] of Byte = (
    $00, $00, $00, $00, $05, $05, $05, $00, $05, $05, $05, $00, $05, $00, $00, $00,     { 00h }
    $00, $00, $00, $00, $00, $04, $04, $04, $04, $04, $04, $05, $05, $00, $04, $04,     { 10h }
    $05, $05, $05, $04, $00, $04, $00, $04, $00, $05, $00, $00, $05, $05, $00, $00,     { 20h }
    $00, $00, $00, $05, $04, $04, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00);

var
  FileName        : string[64];
  DebugFile       : file;
  OldSize         : LongInt;            { of the file, and of the symbols for the report }
  NewSize         : LongInt;
  FileTime        : LongInt;
  NamesChanged    : Boolean;
  TypesChanged    : Boolean;
  MembersChanged  : Boolean;

  Header          : DebugHeader;
  Extension       : DebugExtension;

  Symbols         : ^SymbolArray;
  Modules         : ^ModuleArray;
  Sources         : ^SourceArray;
  Types           : ^TypeArray;
  Members         : ^MemberArray;
  DataBlock       : Pointer;
  Names           : ^CharArray;
  NameOfs         : ^LongArray;         { where each name starts, from 1 }
  Classes         : ^ClassArray;
  Part            : Pointer;            { a part that is copied as it is }

  { Each map has the new number for every old one. }
  NameMap         : ^WordArray;
  NameHome        : ^WordArray;         { for a duplicate, the name that stays }
  NameFlags       : ^ByteArray;
  TypeMap         : ^WordArray;
  TypeOrder       : ^WordArray;         { the types sorted by kind }
  TypeFlags       : ^ByteArray;
  MemberMap       : ^WordArray;
  MemberFlags     : ^ByteArray;

  { the types of each kind, as places in TypeOrder }
  KindRange       : array[0..63] of record
    First, Last : Word;
  end;

  { sizes of the parts of the symbols }
  SymbolsSize, ModulesSize, SourcesSize, LinesSize, ScopesSize, SegmentsSize,
  CorrelationsSize, TypesSize, MembersSize, ClassesSize, ParentsSize, GlobalClassesSize,
  OverloadsSize, ScopeClassesSize, ModuleClassesSize, CoverageOfsSize, CoverageSize : LongInt;

  { and their places in the file }
  HeaderOfs, SymbolsOfs, ModulesOfs, SourcesOfs, LinesOfs, ScopesOfs, SegmentsOfs,
  CorrelationsOfs, TypesOfs, MembersOfs, NamesOfs, ClassesOfs, ParentsOfs, GlobalClassesOfs,
  OverloadsOfs, ScopeClassesOfs, ModuleClassesOfs, CoverageOfsOfs, CoverageOfs, DataOfs : LongInt;

  OldNamesSize    : LongInt;
  OldNames        : Word;
  OldTypes        : Word;
  OldMembers      : Word;
  TypesToCheck    : Word;

  TypePairs       : array[1..MaxTypePairs] of Pair;
  MemberPairs     : array[1..MaxMemberPairs] of Pair;
  TypePairCount   : Word;
  MemberPairCount : Word;

  PivotName       : ^CharArray;
  PivotType       : Word;
  PivotId         : Byte;
  PivotSecond     : Boolean;

  HeapMark        : Pointer;
  HeapBefore      : LongInt;            { HeapLeft at HeapMark }
  Buffer          : ^ByteArray;
  BufferPos       : Word;               { the next free place }

  IsWindows       : Boolean;
  IsExe           : Boolean;
  RelocOfs        : Word;
  Mark2           : Word;
  DebugSize       : LongInt;            { Windows: from the mark before the symbols to the end }
  OverlayMark     : LongInt;
  OverlaySize     : LongInt;
  StartTime       : LongInt;
  EndTime         : LongInt;

{ ---- small routines that are put in place of the call ---- }

{ the pointer with an offset below 16 }
function Normalized(P : Pointer) : Pointer;
inline(
  $58/                  { pop  ax }
  $5A/                  { pop  dx }
  $89/$C3/              { mov  bx,ax }
  $B1/$04/              { mov  cl,4 }
  $D3/$EB/              { shr  bx,cl }
  $01/$DA/              { add  dx,bx }
  $25/$0F/$00);         { and  ax,0Fh }

{ the length of a string that ends with a zero }
function StrLen(var S) : Word;
inline(
  $5F/                  { pop  di }
  $07/                  { pop  es }
  $89/$FB/              { mov  bx,di }
  $B9/$FF/$FF/          { mov  cx,-1 }
  $B0/$00/              { mov  al,0 }
  $FC/                  { cld }
  $F2/$AE/              { repne scasb }
  $29/$DF/              { sub  di,bx }
  $89/$F8/              { mov  ax,di }
  $48);                 { dec  ax }

procedure SwapWords(var A, B : Word);
inline(
  $8C/$DB/              { mov  bx,ds }
  $5E/                  { pop  si }
  $1F/                  { pop  ds }
  $5F/                  { pop  di }
  $07/                  { pop  es }
  $8B/$04/              { mov  ax,[si] }
  $26/$87/$05/          { xchg ax,es:[di] }
  $89/$04/              { mov  [si],ax }
  $8E/$DB);             { mov  ds,bx }

{ Number := NameMap^[Number], if it is not 0 }
procedure MapName(var Number : Word);
inline(
  $FC/                  { cld }
  $8C/$D8/              { mov  ax,ds }
  $5F/                  { pop  di }
  $07/                  { pop  es }
  $C5/$36/NameMap/      { lds  si,[NameMap] }
  $26/$8B/$1D/          { mov  bx,es:[di] }
  $09/$DB/              { or   bx,bx }
  $74/$06/              { jz   done }
  $4B/                  { dec  bx }
  $01/$DE/              { add  si,bx }
  $01/$DE/              { add  si,bx }
  $A5/                  { movsw }
  $8E/$D8);             { done: mov ds,ax }

{ the same for a type and for a member }
procedure MapType(var Number : Word);
inline(
  $FC/                  { cld }
  $8C/$D8/              { mov  ax,ds }
  $5F/                  { pop  di }
  $07/                  { pop  es }
  $C5/$36/TypeMap/      { lds  si,[TypeMap] }
  $26/$8B/$1D/          { mov  bx,es:[di] }
  $09/$DB/              { or   bx,bx }
  $74/$06/              { jz   done }
  $4B/                  { dec  bx }
  $01/$DE/              { add  si,bx }
  $01/$DE/              { add  si,bx }
  $A5/                  { movsw }
  $8E/$D8);             { done: mov ds,ax }

procedure MapMember(var Number : Word);
inline(
  $FC/                  { cld }
  $8C/$D8/              { mov  ax,ds }
  $5F/                  { pop  di }
  $07/                  { pop  es }
  $C5/$36/MemberMap/    { lds  si,[MemberMap] }
  $26/$8B/$1D/          { mov  bx,es:[di] }
  $09/$DB/              { or   bx,bx }
  $74/$06/              { jz   done }
  $4B/                  { dec  bx }
  $01/$DE/              { add  si,bx }
  $01/$DE/              { add  si,bx }
  $A5/                  { movsw }
  $8E/$D8);             { done: mov ds,ax }

{ These set a flag of a record or test it. Some take the number 0, for which the answer is fixed. }

procedure SetNameDuplicate(Number : Word);
inline(
  $5B/                  { pop  bx }
  $C4/$3E/NameFlags/    { les  di,[NameFlags] }
  $4B/                  { dec  bx }
  $26/$80/$09/tfDuplicate);     { or   byte ptr es:[bx+di],tfDuplicate }

function NameIsDuplicate(Number : Word) : Boolean;
inline(
  $5B/                  { pop  bx }
  $C4/$3E/NameFlags/    { les  di,[NameFlags] }
  $4B/                  { dec  bx }
  $30/$C0/              { xor  al,al }
  $26/$F6/$01/tfDuplicate/     { test byte ptr es:[bx+di],tfDuplicate }
  $74/$02/              { jz   done }
  $FE/$C0);             { inc  al }

procedure SetTypeDuplicate(Number : Word);
inline(
  $5B/                  { pop  bx }
  $C4/$3E/TypeFlags/    { les  di,[TypeFlags] }
  $4B/                  { dec  bx }
  $26/$80/$09/tfDuplicate);     { or   byte ptr es:[bx+di],tfDuplicate }

procedure SetTypeChecked(Number : Word);
inline(
  $5B/                  { pop  bx }
  $C4/$3E/TypeFlags/    { les  di,[TypeFlags] }
  $4B/                  { dec  bx }
  $26/$80/$09/tfChecked);     { or   byte ptr es:[bx+di],tfChecked }

function TypeIsSecond(Number : Word) : Boolean;
inline(
  $5B/                  { pop  bx }
  $C4/$3E/TypeFlags/    { les  di,[TypeFlags] }
  $4B/                  { dec  bx }
  $30/$C0/              { xor  al,al }
  $26/$F6/$01/tfSecond/     { test byte ptr es:[bx+di],tfSecond }
  $74/$02/              { jz   done }
  $FE/$C0);             { inc  al }

function TypeIsDouble(Number : Word) : Boolean;
inline(
  $5B/                  { pop  bx }
  $C4/$3E/TypeFlags/    { les  di,[TypeFlags] }
  $4B/                  { dec  bx }
  $30/$C0/              { xor  al,al }
  $26/$F6/$01/tfDouble/     { test byte ptr es:[bx+di],tfDouble }
  $74/$02/              { jz   done }
  $FE/$C0);             { inc  al }

{ False for 0 }
function TypeIsDuplicate(Number : Word) : Boolean;
inline(
  $5B/                  { pop  bx }
  $30/$C0/              { xor  al,al }
  $09/$DB/              { or   bx,bx }
  $74/$0D/              { jz   done }
  $C4/$3E/TypeFlags/    { les  di,[TypeFlags] }
  $4B/                  { dec  bx }
  $26/$F6/$01/tfDuplicate/     { test byte ptr es:[bx+di],tfDuplicate }
  $74/$02/              { jz   done }
  $FE/$C0);             { inc  al }

{ True for 0 }
function TypeIsChecked(Number : Word) : Boolean;
inline(
  $5B/                  { pop  bx }
  $30/$C0/              { xor  al,al }
  $09/$DB/              { or   bx,bx }
  $74/$0B/              { jz   yes }
  $C4/$3E/TypeFlags/    { les  di,[TypeFlags] }
  $4B/                  { dec  bx }
  $26/$F6/$01/tfChecked/     { test byte ptr es:[bx+di],tfChecked }
  $74/$02/              { jz   done }
  $FE/$C0);             { yes: inc  al }

procedure SetMemberDuplicate(Number : Word);
inline(
  $5B/                  { pop  bx }
  $C4/$3E/MemberFlags/  { les  di,[MemberFlags] }
  $4B/                  { dec  bx }
  $26/$80/$09/mfDuplicate);     { or   byte ptr es:[bx+di],mfDuplicate }

procedure SetMemberChecked(Number : Word);
inline(
  $5B/                  { pop  bx }
  $C4/$3E/MemberFlags/  { les  di,[MemberFlags] }
  $4B/                  { dec  bx }
  $26/$80/$09/mfChecked);     { or   byte ptr es:[bx+di],mfChecked }

function MemberIsFirst(Number : Word) : Boolean;
inline(
  $5B/                  { pop  bx }
  $C4/$3E/MemberFlags/  { les  di,[MemberFlags] }
  $4B/                  { dec  bx }
  $30/$C0/              { xor  al,al }
  $26/$F6/$01/mfFirst/     { test byte ptr es:[bx+di],mfFirst }
  $74/$02/              { jz   done }
  $FE/$C0);             { inc  al }

function MemberIsLast(Number : Word) : Boolean;
inline(
  $5B/                  { pop  bx }
  $C4/$3E/MemberFlags/  { les  di,[MemberFlags] }
  $4B/                  { dec  bx }
  $30/$C0/              { xor  al,al }
  $26/$F6/$01/mfLast/     { test byte ptr es:[bx+di],mfLast }
  $74/$02/              { jz   done }
  $FE/$C0);             { inc  al }

{ False for 0 }
function MemberHasType(Number : Word) : Boolean;
inline(
  $5B/                  { pop  bx }
  $30/$C0/              { xor  al,al }
  $09/$DB/              { or   bx,bx }
  $74/$0D/              { jz   done }
  $C4/$3E/MemberFlags/  { les  di,[MemberFlags] }
  $4B/                  { dec  bx }
  $26/$F6/$01/mfHasType/     { test byte ptr es:[bx+di],mfHasType }
  $74/$02/              { jz   done }
  $FE/$C0);             { inc  al }

{ False for 0 }
function MemberIsDuplicate(Number : Word) : Boolean;
inline(
  $5B/                  { pop  bx }
  $30/$C0/              { xor  al,al }
  $09/$DB/              { or   bx,bx }
  $74/$0D/              { jz   done }
  $C4/$3E/MemberFlags/  { les  di,[MemberFlags] }
  $4B/                  { dec  bx }
  $26/$F6/$01/mfDuplicate/     { test byte ptr es:[bx+di],mfDuplicate }
  $74/$02/              { jz   done }
  $FE/$C0);             { inc  al }

{ True for 0 }
function MemberIsChecked(Number : Word) : Boolean;
inline(
  $5B/                  { pop  bx }
  $30/$C0/              { xor  al,al }
  $09/$DB/              { or   bx,bx }
  $74/$0B/              { jz   yes }
  $C4/$3E/MemberFlags/  { les  di,[MemberFlags] }
  $4B/                  { dec  bx }
  $26/$F6/$01/mfChecked/     { test byte ptr es:[bx+di],mfChecked }
  $74/$02/              { jz   done }
  $FE/$C0);             { yes: inc  al }

{ ---- errors, memory and files ---- }

procedure Fatal(Msg : string);
begin
  if OutputStarted then
    Msg := Msg + MayBeCorrupt;
  WriteLn(Msg);
  Halt(1);
end;

procedure FileFatal(Msg : string);
begin
  Fatal(JustFilename(FileName) + ' ' + Msg);
end;

procedure OutOfMemory(Missing : LongInt);
begin
  WriteLn('Insufficient memory. At least ', Missing, ' more bytes are needed.');
  Halt(1);
end;

{ a block of memory, or the end of the program }
procedure GetBlock(var P : Pointer; Size : LongInt);
begin
  if Size = 0 then
    P := nil
  else begin
    GetHuge(P, Size);
    if P = nil then
      OutOfMemory(Size - HeapLeft);
  end;
end;

{ bug: this opens the file for reading and writing, so a file that is read-only is "not found" }
function FileExists(Name : string) : Boolean;
var
  F : file;
begin
  Assign(F, Name);
  Reset(F, 1);
  if IOResult = 0 then begin
    FileExists := True;
    Close(F);
  end
  else
    FileExists := False;
end;

procedure ReadFile(var Data; Count : Word);
begin
  BlockRead(DebugFile, Data, Count);
  if IOResult <> 0 then
    Fatal(ReadError);
end;

procedure FlushBuffer;
begin
  if BufferPos > 1 then begin
    BlockWrite(DebugFile, Buffer^, BufferPos - 1);
    if IOResult <> 0 then
      Fatal(WriteError);
    BufferPos := 1;
  end;
end;

{ write through the buffer }
procedure WriteFile(var Data; Count : Word);
begin
  if Count >= BufferSize then begin
    FlushBuffer;
    BlockWrite(DebugFile, Data, Count);
    if IOResult <> 0 then
      Fatal(WriteError);
  end
  else begin
    if BufferSize - BufferPos + 1 < Count then
      FlushBuffer;
    Move(Data, Buffer^[BufferPos], Count);
    Inc(BufferPos, Count);
  end;
end;

{ write a block of any size at a place in the file. What is in the buffer goes before it. }
procedure WriteBlock(Ofs, Size : LongInt; P : Pointer);
var
  Count : Word;
begin
  Seek(DebugFile, Ofs);
  if IOResult <> 0 then
    Fatal(SeekError);
  while Size > 0 do begin
    if Size > MaxBlock then begin
      Count := MaxBlock;
      Dec(Size, MaxBlock);
    end
    else begin
      Count := Size;
      Size := 0;
    end;
    WriteFile(P^, Count);
    Inc(SegOfs(P).Ofst, Count);
    P := Normalized(P);
  end;
  FlushBuffer;
end;

{ read a part of the file into memory of its own }
function ReadBlock(Ofs, Size : LongInt) : Pointer;
var
  P     : Pointer;
  Count : LongInt;
begin
  if Size = 0 then
    ReadBlock := nil
  else begin
    GetBlock(P, Size);
    ReadBlock := P;
    Seek(DebugFile, Ofs);
    if IOResult <> 0 then
      Fatal(SeekError);
    while Size > 0 do begin
      if Size > MaxBlock then begin
        Count := MaxBlock;
        Dec(Size, MaxBlock);
      end
      else begin
        Count := Size;
        Size := 0;
      end;
      ReadFile(P^, Count);
      Inc(SegOfs(P).Ofst, Count);
      P := Normalized(P);
    end;
  end;
end;

{ ---- the records ---- }

{ These find a record by its number, also in a table of more than 64 KB. }

function NameAt(Number : Word) : Pointer;
var
  Start : LongInt;
begin
  Start := NameOfs^[Number];
  if Start <= MaxBlock - 256 then
    NameAt := @Names^[Start]
  else
    NameAt := LongToPtr(PtrToLong(Names) + (Start - 1));
end;

{ a name by its place in NameMap }
function SortedName(Index : Word) : Pointer;
begin
  SortedName := NameAt(NameMap^[Index]);
end;

function TypeAt(Number : Word) : TypePtr;
var
  Start : LongInt;
begin
  if Number <= MaxBlock div SizeOf(TypeHalf) then
    TypeAt := @Types^[Number]
  else begin
    Start := LongInt(Number - 1) * SizeOf(TypeHalf);
    TypeAt := LongToPtr(PtrToLong(Types) + Start);
  end;
end;

function MemberAt(Number : Word) : MemberPtr;
var
  Start : LongInt;
begin
  if Number <= MaxBlock div SizeOf(MemberRec) then
    MemberAt := @Members^[Number]
  else begin
    Start := LongInt(Number - 1) * SizeOf(MemberRec);
    MemberAt := LongToPtr(PtrToLong(Members) + Start);
  end;
end;

function SymbolAt(Number : Word) : SymbolPtr;
var
  Start : LongInt;
begin
  if Number <= MaxBlock div SizeOf(SymbolRec) then
    SymbolAt := @Symbols^[Number]
  else begin
    Start := LongInt(Number - 1) * SizeOf(SymbolRec);
    SymbolAt := LongToPtr(PtrToLong(Symbols) + Start);
  end;
end;

{ ---- names that are there twice ---- }

{$F+}

{ the routines for Sort. While it sorts, NameMap has the numbers of the names in order. }

procedure SetPivotName(Index : Word);
begin
  MapName(Index);
  PivotName := NameAt(Index);
end;

procedure SwapNames(I, J : Word);
begin
  SwapWords(NameMap^[I], NameMap^[J]);
end;

function NameLess(Index : Word; PivotFirst : Boolean) : Boolean;
begin
  MapName(Index);
  if PivotFirst then
    NameLess := CompareNames(PivotName^, NameAt(Index)^) = cmLess
  else
    NameLess := CompareNames(NameAt(Index)^, PivotName^) = cmLess;
end;

{$F-}

{ find the names, and make NameMap, which has the new number of each }
procedure PackNames;
var
  Removed : Word;
  I, J    : Word;
  Name    : Word;
  Len     : Word;
  Other   : Word;
  Ofs     : LongInt;
  P       : ^CharArray;
begin
  WriteLn('Eliminating duplicate names...');
  if Header.Names = 0 then
    Fatal(NoNames);
  GetBlock(Pointer(NameOfs), LongInt(Header.Names) * SizeOf(LongInt));
  GetBlock(Pointer(NameMap), LongInt(Header.Names) * SizeOf(Word));
  GetBlock(Pointer(NameFlags), Header.Names);
  FillChar(NameFlags^, Header.Names, 0);
  Names := ReadBlock(NamesOfs, Header.NamesSize);
  GetBlock(Pointer(NameHome), LongInt(Header.Names) * SizeOf(Word));

  Ofs := 1;
  P := Pointer(Names);
  for I := 1 to Header.Names do begin
    NameOfs^[I] := Ofs;
    NameMap^[I] := I;
    Len := StrLen(P^) + 1;
    Inc(Ofs, Len);
    Inc(SegOfs(P).Ofst, Len);
    P := Normalized(P);
  end;

  Swap := SwapNames;
  SetPivot := SetPivotName;
  Less := NameLess;
  Sort(1, Header.Names);

  { of equal names the last one stays }
  OldNames := Header.Names;
  OldNamesSize := Header.NamesSize;
  Move(NameMap^, NameHome^, LongInt(OldNames) * SizeOf(Word));
  I := Header.Names;
  while I > 1 do begin
    Name := NameMap^[I];
    P := NameAt(Name);
    Len := StrLen(P^) + 1;
    J := I - 1;
    while (J > 0) and (CompareNames(P^, SortedName(J)^) = cmEqual) do begin
      Other := NameMap^[J];
      SetNameDuplicate(Other);
      NameHome^[Other] := Name;
      Dec(Header.Names);
      Dec(Header.NamesSize, Len);
      Dec(J);
    end;
    I := J;
  end;

  NamesChanged := OldNames <> Header.Names;
  if NamesChanged then begin
    Move(NameHome^, NameMap^, LongInt(OldNames) * SizeOf(Word));
    Removed := 0;
    for I := 1 to OldNames do
      if NameIsDuplicate(I) then
        Inc(Removed)
      else
        NameMap^[I] := I - Removed;
    for I := 1 to OldNames do
      if NameIsDuplicate(I) then
        MapName(NameMap^[I]);
    ReleaseHuge(Names);
  end
  else
    ReleaseHuge(NameOfs);
end;

{ ---- types and members ---- }

{ The names of the members of classes.
  bug: the last record of a C++ struct has both flags, mkNewOffset and mkLast. So it passes the test,
  and the size of the struct is changed as if it were the number of a name. }
procedure MapClassMembers;
var
  I      : Word;
  Member : MemberPtr;
  Last   : Boolean;
begin
  if Extension.Classes > 0 then begin
    Classes := ReadBlock(ClassesOfs, ClassesSize);
    for I := 1 to Extension.Classes do
      with Classes^[I] do begin
        MapMember(Members);
        if NamesChanged then begin
          Member := Normalized(MemberAt(Members));
          Last := False;
          repeat
            with Member^ do
              if Kind <> mkNewOffset then begin
                MapName(Name);
                if Kind and mkLast <> 0 then
                  Last := True;
              end;
            Inc(SegOfs(Member).Ofst, SizeOf(MemberRec));
          until Last;
        end;
      end;
    ReleaseHuge(Classes);
  end;
end;

{ Read the types and members, give them their new names, and set their flags.
  bug: the record that ends a C++ struct has mkNewOffset, and the loops for structs do not look for
  mkLast in such a record. They go on after the last member and through the memory behind the table,
  up to a byte that looks like a last member, and set flags in other tables on the way. }
procedure LoadTypes;
var
  I        : Word;
  MemberNo : Word;
  Records  : Word;
  Member   : MemberPtr;
  Last     : Boolean;
  Flags    : Byte;
begin
  MarkHuge(HeapMark);
  HeapBefore := HeapLeft;

  { bug: a product of two words, which is wrong for more than 32,767 types or members }
  I := Header.Members * SizeOf(Word);
  GetBlock(Pointer(MemberMap), I);
  GetBlock(Pointer(MemberFlags), Header.Members);
  FillChar(MemberFlags^, Header.Members, 0);
  I := Header.Types * SizeOf(Word);
  GetBlock(Pointer(TypeMap), I);
  GetBlock(Pointer(TypeFlags), Header.Types);
  FillChar(TypeFlags^, Header.Types, 0);
  OldTypes := Header.Types;
  OldMembers := Header.Members;
  Types := ReadBlock(TypesOfs, TypesSize);
  Members := ReadBlock(MembersOfs, MembersSize);
  GetBlock(Pointer(TypeOrder), I);

  for I := 1 to Header.Members do
    MemberMap^[I] := I;

  I := 1;
  while I <= Header.Types do begin
    with TypeAt(I)^ do begin
      Records := RecordsPerType[Id];
      if NamesChanged then
        MapName(Name);
      TypeFlags^[I] := FlagsOfType[Id];
      TypeMap^[I] := I;
      TypeOrder^[I] := I;
      case Id of
        tidStruct, tidUnion :
          begin
            Last := False;
            Flags := mfFirst + mfHasType;
            MemberNo := Members;
            Member := Normalized(MemberAt(MemberNo));
            repeat
              with Member^ do
                if Kind and mkNewOffset = 0 then begin
                  if NamesChanged then
                    MapName(Name);
                  if Kind and mkLast <> 0 then begin
                    Last := True;
                    Flags := Flags or mfLast;
                  end;
                  MemberFlags^[MemberNo] := Flags;
                end
                else
                  MemberFlags^[MemberNo] := 0;
              Flags := Flags and not mfFirst;
              Inc(MemberNo);
              Inc(SegOfs(Member).Ofst, SizeOf(MemberRec));
            until Last;
          end;
        tidLargeStruct, tidLargeUnion :
          begin
            Last := False;
            Flags := mfFirst + mfHasType;
            MemberNo := LargeMembers;
            Member := Normalized(MemberAt(MemberNo));
            repeat
              with Member^ do
                if Kind and mkNewOffset = 0 then begin
                  if NamesChanged then
                    MapName(Name);
                  if Kind and mkLast <> 0 then begin
                    Last := True;
                    Flags := Flags or mfLast;
                  end;
                  MemberFlags^[MemberNo] := Flags;
                end
                else
                  MemberFlags^[MemberNo] := 0;
              Flags := Flags and not mfFirst;
              Inc(MemberNo);
              Inc(SegOfs(Member).Ofst, SizeOf(MemberRec));
            until Last;
          end;
        tidEnum, tidPEnum :
          begin
            Last := False;
            Flags := mfFirst;
            MemberNo := EnumMembers;
            Member := Normalized(MemberAt(MemberNo));
            repeat
              with Member^ do begin
                if NamesChanged then
                  MapName(Name);
                if Kind and mkLast <> 0 then begin
                  Last := True;
                  Flags := Flags or mfLast;
                end;
                MemberFlags^[MemberNo] := Flags;
              end;
              Flags := Flags and not mfFirst;
              Inc(MemberNo);
              Inc(SegOfs(Member).Ofst, SizeOf(MemberRec));
            until Last;
          end;
        tidMethod :
          if MethodMembers <> 0 then begin
            Last := False;
            Flags := mfFirst + mfHasType;
            MemberNo := MethodMembers;
            Member := Normalized(MemberAt(MemberNo));
            repeat
              with Member^ do begin
                if NamesChanged then
                  MapName(Name);
                if Kind and mkLast <> 0 then begin
                  Last := True;
                  Flags := Flags or mfLast;
                end;
                MemberFlags^[MemberNo] := Flags;
              end;
              Flags := Flags and not mfFirst;
              Inc(MemberNo);
              Inc(SegOfs(Member).Ofst, SizeOf(MemberRec));
            until Last;
          end;
      end;
      if Records = 2 then begin
        Inc(I);
        TypeMap^[I] := I;
        TypeFlags^[I] := tfSecond;
        TypeOrder^[I] := I;
      end;
    end;
    Inc(I);
  end;
end;

{$F+}

{ the routines for Sort, which puts the types in order by kind and then by number, and all second
  records at the end }

procedure SetPivotType(Index : Word);
begin
  PivotType := TypeOrder^[Index];
  PivotSecond := TypeIsSecond(PivotType);
  PivotId := TypeAt(PivotType)^.Id;
end;

procedure SwapTypes(I, J : Word);
begin
  SwapWords(TypeOrder^[I], TypeOrder^[J]);
end;

function TypeLess(Index : Word; PivotFirst : Boolean) : Boolean;
const
  { not on the stack, though nothing needs them later }
  Typ    : Integer = 0;
  TypId  : Byte    = 0;
  Second : Boolean = False;
begin
  Typ := TypeOrder^[Index];
  Second := TypeIsSecond(Typ);
  if PivotFirst then
    if PivotSecond <> Second then
      TypeLess := Second
    else if PivotSecond then
      TypeLess := False
    else begin
      TypId := TypeAt(Typ)^.Id;
      if PivotId = TypId then
        TypeLess := PivotType < Typ
      else
        TypeLess := PivotId < TypId;
    end
  else
    if Second <> PivotSecond then
      TypeLess := PivotSecond
    else if Second then
      TypeLess := False
    else begin
      TypId := TypeAt(Typ)^.Id;
      if TypId = PivotId then
        TypeLess := Typ < PivotType
      else
        TypeLess := TypId < PivotId;
    end;
end;

{$F-}

{ Give the types and members in a type their new numbers.
  bug: a type that is alone of its kind is marked as checked in FindDuplicates, so this skips it at the
  end, and it keeps the old numbers. }
procedure MapTypeRefs(Number : Word);
begin
  if TypeFlags^[Number] and (tfChecked + tfHasRefs + tfSecond) = tfHasRefs then
    with TypeAt(Number)^ do
      case Id of
        tidSChar..tidSLong, tidUChar..tidULong, tidPChar :
          MapType(Base);
        tidNear..tidFar386, tidNearRef..tidFarRef :
          MapType(Base);
        tidCArray :
          MapType(Base);
        tidLargeArray :
          MapType(LargeBase);
        tidPArray :
          begin
            MapType(Base);
            MapType(Index);
          end;
        tidStruct..tidUnion :
          MapMember(Members);
        tidLargeStruct..tidLargeUnion :
          MapMember(LargeMembers);
        tidEnum, tidPEnum :
          begin
            MapType(Base);
            MapMember(EnumMembers);
          end;
        tidFunction :
          MapType(Base);
        tidMethod :
          begin
            MapType(Base);
            MapMember(MethodMembers);
          end;
        tidSet :
          MapType(Base);
        tidBinaryFile :
          MapType(Base);
        tidClass :
          MapType(Base);
        tidMemberPtr :
          MapType(Base);
      end;
end;

procedure MapMemberType(Number : Word);
begin
  MapType(MemberAt(Number)^.Typ);
end;

{ the last member of the type that Number is in }
function LastMember(Number : Word) : Word;
var
  Last : Word;
begin
  Last := Number;
  while not MemberIsLast(Last) do
    Inc(Last);
  LastMember := Last;
end;

{ set the flags of all members of a type like those of the first, and go to the last }
procedure FlagMembers(var Number : Word);
var
  I         : Word;
  Last      : Word;
  Duplicate : Boolean;
begin
  Duplicate := MemberIsDuplicate(Number);
  Last := LastMember(Number);
  for I := Number to Last do begin
    SetMemberChecked(I);
    if Duplicate then
      SetMemberDuplicate(I);
  end;
  Number := Last;
end;

{ look for an earlier enumeration with the same members }
function FindSameEnum(Number : Word) : Boolean;
var
  Count      : Word;
  OtherCount : Word;
  Other      : Word;
begin
  FindSameEnum := False;
  if Number = 1 then
    Exit;
  Other := 1;
  while Other < Number do
    if MemberIsFirst(Other) and not MemberHasType(Other) then begin
      Count := LastMember(Number) - Number + 1;
      OtherCount := LastMember(Other) - Other + 1;
      if (OtherCount = Count) and
         (CompareBlocks(MemberAt(Number)^, MemberAt(Other)^, Count * SizeOf(MemberRec)) = cmEqual) then begin
        MemberMap^[Number] := Other;
        FindSameEnum := True;
        Exit;
      end;
      Inc(Other, OtherCount);
    end
    else
      Inc(Other);
end;

{ no more work for this type }
procedure FinishType(Number : Word);
begin
  if TypeIsChecked(Number) then
    Exit;
  SetTypeChecked(Number);
  if TypeIsDouble(Number) then begin
    SetTypeChecked(Number + 1);
    if TypeIsDuplicate(Number) then
      SetTypeDuplicate(Number + 1);
  end;
end;

{ whether no other type can be the same: there is one of this kind, or it is a range of itself }
function IsAlone(Number, Place : Word) : Boolean;
begin
  IsAlone := False;
  with TypeAt(Number)^ do begin
    with KindRange[Id] do
      if (First = Place) and (Last = Place) then begin
        IsAlone := True;
        Exit;
      end;
    case Id of
      tidSChar..tidSLong, tidUChar..tidULong, tidPChar :
        if Base = Number then
          IsAlone := True;
    end;
  end;
end;

{ ---- the pairs that are taken as the same while two types are compared ---- }

function KnownTypePair(P : Pair) : Boolean;
var
  I : Word;
begin
  KnownTypePair := False;
  for I := 1 to TypePairCount do
    if LongInt(TypePairs[I]) = LongInt(P) then begin
      KnownTypePair := True;
      Exit;
    end;
end;

{ False if the pair is there already }
function AddTypePair(A, B : Word) : Boolean;
var
  P : Pair;
begin
  P.First := A;
  P.Second := B;
  if KnownTypePair(P) then
    AddTypePair := False
  else begin
    Inc(TypePairCount);
    if TypePairCount > MaxTypePairs then
      Fatal(TooComplex);
    TypePairs[TypePairCount] := P;
    AddTypePair := True;
  end;
end;

function KnownMemberPair(P : Pair) : Boolean;
var
  I : Word;
begin
  KnownMemberPair := False;
  for I := 1 to MemberPairCount do
    if LongInt(MemberPairs[I]) = LongInt(P) then begin
      KnownMemberPair := True;
      Exit;
    end;
end;

function AddMemberPair(A, B : Word) : Boolean;
var
  P : Pair;
begin
  P.First := A;
  P.Second := B;
  if KnownMemberPair(P) then
    AddMemberPair := False
  else begin
    Inc(MemberPairCount);
    if MemberPairCount > MaxMemberPairs then
      Fatal(TooComplex);
    MemberPairs[MemberPairCount] := P;
    AddMemberPair := True;
  end;
end;

function SameType(A, B : Word) : Boolean; forward;

{ compare the members of two types }
function SameMembers(A, B : Word) : Boolean;
var
  I        : Word;
  CountA   : Word;
  CountB   : Word;
  MemberA  : MemberPtr;
  MemberB  : MemberPtr;
begin
  MapMember(A);
  MapMember(B);
  SameMembers := True;
  if A = B then
    Exit;
  if not AddMemberPair(A, B) then
    Exit;
  SameMembers := False;
  if (A = 0) or (B = 0) then
    Exit;
  if MemberIsChecked(A) and MemberIsChecked(B) then
    Exit;
  if not (MemberHasType(A) and MemberHasType(B)) then
    Exit;
  CountA := LastMember(A) - A + 1;
  CountB := LastMember(B) - B + 1;
  if CountA <> CountB then
    Exit;
  for I := 1 to CountA do begin
    if MemberHasType(A) <> MemberHasType(B) then
      Exit;
    MemberA := MemberAt(A);
    MemberB := MemberAt(B);
    if MemberA^.Kind <> MemberB^.Kind then
      Exit;
    if not MemberHasType(A) then begin
      if MemberA^.Both <> MemberB^.Both then
        Exit;
    end
    else begin
      if MemberA^.Name <> MemberB^.Name then
        Exit;
      if not SameType(MemberA^.Typ, MemberB^.Typ) then
        Exit;
    end;
    Inc(A);
    Inc(B);
  end;
  SameMembers := True;
end;

{ Compare two types. A pair that is being compared already counts as the same, so that a struct
  with pointers to itself comes to an end. }
function SameType(A, B : Word) : Boolean;
var
  TypeA, TypeB : TypeRec;
begin
  MapType(A);
  MapType(B);
  SameType := True;
  if A = B then
    Exit;
  if not AddTypePair(A, B) then
    Exit;
  SameType := False;
  if (A = 0) or (B = 0) then
    Exit;
  if TypeIsChecked(A) and TypeIsChecked(B) then
    Exit;
  TypeA := TypeAt(A)^;
  TypeB := TypeAt(B)^;
  if CompareBlocks(TypeA, TypeB, 5) <> cmEqual then         { Id, Name and Size }
    Exit;
  { bug: nothing is compared for tidNearRef, tidFarRef and tidMemberPtr, though they have the number
    of a type in them. So all references of a size are taken as the same type. }
  case TypeA.Id of
    tidPString :
      if TypeA.Detail <> TypeB.Detail then
        Exit;
    tidSChar..tidSLong, tidUChar..tidULong, tidPChar :
      begin
        if TypeA.Lower <> TypeB.Lower then
          Exit;
        if TypeA.Upper <> TypeB.Upper then
          Exit;
        if not SameType(TypeA.Base, TypeB.Base) then
          Exit;
      end;
    tidBcdCobol :
      if TypeA.Detail <> TypeB.Detail then
        Exit;
    tidLabel :
      if TypeA.Detail <> TypeB.Detail then
        Exit;
    tidNear..tidFar386 :
      begin
        if TypeA.Detail <> TypeB.Detail then
          Exit;
        if not SameType(TypeA.Base, TypeB.Base) then
          Exit;
      end;
    tidCArray :
      if not SameType(TypeA.Base, TypeB.Base) then
        Exit;
    tidLargeArray :
      begin
        if TypeA.SizeHigh <> TypeB.SizeHigh then
          Exit;
        if not SameType(TypeA.LargeBase, TypeB.LargeBase) then
          Exit;
      end;
    tidPArray :
      begin
        if not SameType(TypeA.Base, TypeB.Base) then
          Exit;
        if not SameType(TypeA.Index, TypeB.Index) then
          Exit;
      end;
    tidStruct, tidUnion :
      if not SameMembers(TypeA.Members, TypeB.Members) then
        Exit;
    tidLargeStruct, tidLargeUnion :
      begin
        if TypeA.SizeHigh <> TypeB.SizeHigh then
          Exit;
        if not SameMembers(TypeA.LargeMembers, TypeB.LargeMembers) then
          Exit;
      end;
    tidEnum, tidPEnum :
      begin
        if TypeA.LowValue <> TypeB.LowValue then
          Exit;
        if TypeA.HighValue <> TypeB.HighValue then
          Exit;
        if not SameType(TypeA.Base, TypeB.Base) then
          Exit;
        if not SameMembers(TypeA.EnumMembers, TypeB.EnumMembers) then
          Exit;
      end;
    tidFunction :
      begin
        if TypeA.Detail <> TypeB.Detail then
          Exit;
        if not SameType(TypeA.Base, TypeB.Base) then
          Exit;
      end;
    tidMethod :
      begin
        if TypeA.Detail <> TypeB.Detail then
          Exit;
        if not SameType(TypeA.Base, TypeB.Base) then
          Exit;
        if not SameMembers(TypeA.MethodMembers, TypeB.MethodMembers) then
          Exit;
      end;
    tidSet :
      if not SameType(TypeA.Base, TypeB.Base) then
        Exit;
    tidBinaryFile :
      if not SameType(TypeA.Base, TypeB.Base) then
        Exit;
    tidClass :
      Exit;
    tid2E :
      Exit;
  end;
  SameType := True;
end;

{ Look for a type before this one in TypeOrder that is the same. The pairs then say what is equal
  to what. }
function FindSameType(Number, Index : Word) : Boolean;
var
  I     : Word;
  Other : Word;
begin
  FindSameType := False;
  I := KindRange[TypeAt(Number)^.Id].First;
  while I <> Index do begin
    TypePairCount := 0;
    MemberPairCount := 0;
    Other := TypeOrder^[I];
    MapTypeRefs(Other);
    if not TypeIsDuplicate(Other) and SameType(Other, Number) then begin
      FindSameType := True;
      Exit;
    end;
    Inc(I);
  end;
end;

{ make the second of every pair a duplicate of the first }
procedure MergePairs;
begin
  while TypePairCount > 0 do begin
    with TypePairs[TypePairCount] do begin
      SetTypeDuplicate(Second);
      TypeMap^[Second] := First;
      FinishType(Second);
    end;
    Dec(TypePairCount);
  end;
  while MemberPairCount > 0 do begin
    with MemberPairs[MemberPairCount] do begin
      SetMemberDuplicate(Second);
      MemberMap^[Second] := First;
      FlagMembers(Second);
    end;
    Dec(MemberPairCount);
  end;
end;

procedure FindDuplicates;
var
  Number : Word;
  I      : Word;
begin
  WriteLn('Eliminating other duplicates...');
  Number := 1;
  while Number <= Header.Members do begin
    if MemberIsFirst(Number) and not MemberHasType(Number) then begin
      if FindSameEnum(Number) then
        SetMemberDuplicate(Number);
      FlagMembers(Number);
    end;
    Inc(Number);
  end;

  I := 1;
  WriteLn('Possible duplicates to check: ', TypesToCheck);
  while I <= TypesToCheck do begin
    if I and $F = 0 then
      Write(^M, I);
    Number := TypeOrder^[I];
    TypePairCount := 0;
    MemberPairCount := 0;
    if not TypeIsChecked(Number) then begin
      MapTypeRefs(Number);
      if IsAlone(Number, I) then
        FinishType(Number)
      else if FindSameType(Number, I) then
        MergePairs;
    end;
    Inc(I);
  end;
  WriteLn(^M, I - 1);
end;

{ find the types and members that are there twice, and make TypeMap and MemberMap }
procedure PackTypes;
var
  I       : Word;
  Removed : Word;
  Kind    : Byte;
begin
  Swap := SwapTypes;
  SetPivot := SetPivotType;
  Less := TypeLess;
  Sort(1, Header.Types);
  TypesToCheck := Header.Types;
  while TypeIsSecond(TypeOrder^[TypesToCheck]) do
    Dec(TypesToCheck);

  FillChar(KindRange, SizeOf(KindRange), 0);
  I := 1;
  while I <= TypesToCheck do begin
    Kind := TypeAt(TypeOrder^[I])^.Id;
    KindRange[Kind].First := I;
    while (I < TypesToCheck) and (TypeAt(TypeOrder^[I+1])^.Id = Kind) do
      Inc(I);
    KindRange[Kind].Last := I;
    Inc(I);
  end;

  FindDuplicates;
  ReleaseHuge(TypeOrder);

  { from a duplicate of a duplicate to the one that stays }
  for I := 1 to Header.Types do
    if not TypeIsSecond(I) then
      while TypeIsDuplicate(TypeMap^[I]) do
        MapType(TypeMap^[I]);
  for I := 1 to Header.Members do
    if MemberIsFirst(I) then
      while MemberIsDuplicate(MemberMap^[I]) do
        MapMember(MemberMap^[I]);

  { and to the new numbers }
  Removed := 0;
  for I := 1 to Header.Types do
    if TypeIsDuplicate(I) then
      Inc(Removed)
    else
      Dec(TypeMap^[I], Removed);
  for I := 1 to Header.Types do
    if TypeIsDuplicate(I) then
      MapType(TypeMap^[I]);
  Dec(Header.Types, Removed);
  TypesChanged := Removed <> 0;

  Removed := 0;
  for I := 1 to Header.Members do
    if MemberIsDuplicate(I) then
      Inc(Removed)
    else begin
      Dec(MemberMap^[I], Removed);
      if TypesChanged then
        MapMemberType(I);
    end;
  for I := 1 to Header.Members do
    if MemberIsDuplicate(I) then
      MapMember(MemberMap^[I]);
  Dec(Header.Members, Removed);
  MembersChanged := Removed <> 0;

  if MembersChanged or TypesChanged then
    for I := 1 to OldTypes do
      MapTypeRefs(I);
end;

{ ---- output ---- }

{ whether there is memory for every part that is read while the file is written }
procedure CheckMemory;
var
  Lowest : LongInt;
  Left   : LongInt;
begin
  Left := HeapLeft;
  Dec(Left, SymbolsSize);
  Lowest := Left;
  Inc(Left, SymbolsSize);
  if NamesChanged then begin
    Dec(Left, ModulesSize);
    if Left < Lowest then
      Lowest := Left;
    Inc(Left, ModulesSize);
    Dec(Left, SourcesSize);
    if Left < Lowest then
      Lowest := Left;
    Inc(Left, SourcesSize);
  end;
  Left := HeapBefore;
  if Header.DataSize <> 0 then begin
    Dec(Left, Header.DataSize);
    if Left < Lowest then
      Lowest := Left;
    Inc(Left, Header.DataSize);
  end;
  Dec(Left, OldNamesSize);
  if Left < Lowest then
    Lowest := Left;
  if Lowest < 0 then
    OutOfMemory(-Lowest);
end;

{ Write the symbols over the old ones. Every part is read from its old place before it is written to
  its new one, which is never after it. }
procedure WriteDebugInfo;
var
  P       : ^CharArray;
  I       : Word;
  Ofs     : LongInt;
  Unused1 : LongInt;                    { only their room on the stack shows }
  Unused2 : Word;
begin
  WriteLn('Writing new debug info...');
  OutputStarted := True;
  WriteBlock(HeaderOfs, SizeOf(Header), @Header);

  Symbols := ReadBlock(SymbolsOfs, SymbolsSize);
  for I := 1 to Header.Symbols do
    with SymbolAt(I)^ do begin
      if NamesChanged then
        MapName(Name);
      MapType(Typ);
    end;
  WriteBlock(SymbolsOfs, SymbolsSize, Symbols);
  ReleaseHuge(Symbols);

  if NamesChanged then begin
    Modules := ReadBlock(ModulesOfs, ModulesSize);
    for I := 1 to Header.Modules do
      MapName(Modules^[I].Name);
    WriteBlock(ModulesOfs, ModulesSize, Modules);
    ReleaseHuge(Modules);

    Sources := ReadBlock(SourcesOfs, SourcesSize);
    for I := 1 to Header.Sources do
      MapName(Sources^[I].Name);
    WriteBlock(SourcesOfs, SourcesSize, Sources);
    ReleaseHuge(Sources);
  end;

  Seek(DebugFile, TypesOfs);
  if IOResult <> 0 then
    Fatal(SeekError);
  for I := 1 to OldTypes do
    if not TypeIsDuplicate(I) then
      WriteFile(TypeAt(I)^, SizeOf(TypeHalf));
  for I := 1 to OldMembers do
    if not MemberIsDuplicate(I) then
      WriteFile(MemberAt(I)^, SizeOf(MemberRec));

  { The end of the members can still be in the buffer. WriteBlock comes back to Ofs, and writes the
    buffer first. }
  if Extension.Classes > 0 then begin
    Ofs := FilePos(DebugFile);
    Classes := ReadBlock(ClassesOfs, ClassesSize);
    for I := 1 to Extension.Classes do
      with Classes^[I] do begin
        if NamesChanged then
          MapName(Name);
        MapMember(Members);
      end;
    WriteBlock(Ofs, ClassesSize, Classes);
    ReleaseHuge(Classes);
  end;

  if Extension.Parents > 0 then begin
    Ofs := FilePos(DebugFile);
    Part := ReadBlock(ParentsOfs, ParentsSize);
    WriteBlock(Ofs, ParentsSize, Part);
    ReleaseHuge(Part);
  end;
  if Extension.GlobalClasses > 0 then begin
    Ofs := FilePos(DebugFile);
    Part := ReadBlock(GlobalClassesOfs, GlobalClassesSize);
    WriteBlock(Ofs, GlobalClassesSize, Part);
    ReleaseHuge(Part);
  end;
  if Extension.Overloads > 0 then begin
    Ofs := FilePos(DebugFile);
    Part := ReadBlock(OverloadsOfs, OverloadsSize);
    WriteBlock(Ofs, OverloadsSize, Part);
    ReleaseHuge(Part);
  end;
  if Extension.ScopeClasses > 0 then begin
    Ofs := FilePos(DebugFile);
    Part := ReadBlock(ScopeClassesOfs, ScopeClassesSize);
    WriteBlock(Ofs, ScopeClassesSize, Part);
    ReleaseHuge(Part);
  end;
  if Extension.ModuleClasses > 0 then begin
    Ofs := FilePos(DebugFile);
    Part := ReadBlock(ModuleClassesOfs, ModuleClassesSize);
    WriteBlock(Ofs, ModuleClassesSize, Part);
    ReleaseHuge(Part);
  end;
  if (Header.Version >= $300) and (Extension.Coverage > 0) then begin
    Ofs := FilePos(DebugFile);
    Part := ReadBlock(CoverageOfsOfs, CoverageOfsSize);
    WriteBlock(Ofs, CoverageOfsSize, Part);
    ReleaseHuge(Part);
    Ofs := FilePos(DebugFile);
    Part := ReadBlock(CoverageOfs, CoverageSize);
    WriteBlock(Ofs, CoverageSize, Part);
    ReleaseHuge(Part);
  end;
  FlushBuffer;
  ReleaseHuge(HeapMark);

  if Header.DataSize <> 0 then begin
    Ofs := FilePos(DebugFile);
    DataBlock := ReadBlock(DataOfs, Header.DataSize);
    WriteBlock(Ofs, Header.DataSize, DataBlock);
    ReleaseHuge(DataBlock);
  end;

  Ofs := FilePos(DebugFile);
  if Header.Version >= $300 then begin
    Extension.NamesOfs := Ofs - SymbolsOfs;
    Seek(DebugFile, HeaderOfs + SizeOf(Header));
    WriteFile(Extension, SizeOf(Extension));
    FlushBuffer;
    Seek(DebugFile, Ofs);
  end;
  Names := ReadBlock(NamesOfs, OldNamesSize);
  if NamesChanged then begin
    Seek(DebugFile, Ofs);
    if IOResult <> 0 then
      Fatal(SeekError);
    for I := 1 to OldNames do
      if not NameIsDuplicate(I) then begin
        P := NameAt(I);
        WriteFile(P^, StrLen(P^) + 1);
      end;
    FlushBuffer;
  end
  else
    WriteBlock(Ofs, OldNamesSize, Names);

  if IsExe and IsWindows then begin
    FlushBuffer;
    DebugSize := FilePos(DebugFile) - HeaderOfs + 24;       { with the two marks }
    WriteFile(NbMark[1], 4);
    WriteFile(DebugSize, SizeOf(DebugSize));
  end;
  FlushBuffer;
  Truncate(DebugFile);
end;

{ ---- input ---- }

{ the sizes and places of the parts }
procedure ComputeLayout;
begin
  SymbolsSize := LongInt(Header.Symbols) * SizeOf(SymbolRec);
  ModulesSize := LongInt(Header.Modules) * SizeOf(ModuleRec);
  SourcesSize := LongInt(Header.Sources) * SizeOf(SourceRec);
  LinesSize := LongInt(Header.Lines) * 4;
  ScopesSize := LongInt(Header.Scopes) * 12;
  SegmentsSize := LongInt(Header.Segments) * 16;
  CorrelationsSize := LongInt(Header.Correlations) * 8;
  TypesSize := LongInt(Header.Types) * SizeOf(TypeHalf);
  MembersSize := LongInt(Header.Members) * SizeOf(MemberRec);
  ClassesSize := LongInt(Extension.Classes) * SizeOf(ClassRec);
  ParentsSize := LongInt(Extension.Parents) * 2;
  GlobalClassesSize := LongInt(Extension.GlobalClasses) * 2;
  OverloadsSize := LongInt(Extension.Overloads) * 6;
  ScopeClassesSize := LongInt(Extension.ScopeClasses) * 4;
  ModuleClassesSize := LongInt(Extension.ModuleClasses) * 8;
  CoverageOfsSize := LongInt(Header.Segments) * 2;
  CoverageSize := LongInt(Extension.Coverage) * 2;

  SymbolsOfs := HeaderOfs + SizeOf(Header) + Header.ExtensionSize;
  ModulesOfs := SymbolsOfs + SymbolsSize;
  SourcesOfs := ModulesOfs + ModulesSize;
  LinesOfs := SourcesOfs + SourcesSize;
  ScopesOfs := LinesOfs + LinesSize;
  SegmentsOfs := ScopesOfs + ScopesSize;
  CorrelationsOfs := SegmentsOfs + SegmentsSize;
  TypesOfs := CorrelationsOfs + CorrelationsSize;
  MembersOfs := TypesOfs + TypesSize;
  ClassesOfs := MembersOfs + MembersSize;
  ParentsOfs := ClassesOfs + ClassesSize;
  GlobalClassesOfs := ParentsOfs + ParentsSize;
  OverloadsOfs := GlobalClassesOfs + GlobalClassesSize;
  ScopeClassesOfs := OverloadsOfs + OverloadsSize;
  ModuleClassesOfs := ScopeClassesOfs + ScopeClassesSize;
  if (Header.Version >= $300) and (Extension.Coverage > 0) then begin
    CoverageOfsOfs := ModuleClassesOfs + ModuleClassesSize;
    CoverageOfs := CoverageOfsOfs + CoverageOfsSize;
    DataOfs := CoverageOfs + CoverageSize;
  end
  else
    DataOfs := ModuleClassesOfs + ModuleClassesSize;
  if Header.Version >= $300 then
    NamesOfs := SymbolsOfs + Extension.NamesOfs
  else
    NamesOfs := Header.DataSize + DataOfs;
end;

procedure ReadHeader;
var
  I     : Integer;
  Found : Boolean;
begin
  ReadFile(Header, SizeOf(Header));
  if Header.Magic <> DebugMagic then
    FileFatal(NoDebugInfo);
  Found := False;
  for I := 1 to MaxVersion do
    if Header.Version = Versions[I] then
      Found := True;
  if not Found then
    Fatal(VersionMismatch);
  if Header.ExtensionSize > 0 then
    ReadFile(Extension, SizeOf(Extension))
  else
    FillChar(Extension, SizeOf(Extension), 0);
end;

{ open the file of the command line, and find the symbols in it }
procedure OpenDebugFile;
var
  Exe  : ExeHeader;
  Ext  : string[3];
  Name : string[64];
begin
  if ParamCount <> 1 then
    WriteHelp;
  Name := StUpcase(CleanPath(ParamStr(1)));
  Ext := JustExtension(Name);
  if Ext = 'COM' then begin
    Ext := 'TDS';
    FileName := ForceExtension(Name, Ext);
  end
  else
    FileName := DefaultExtension(Name, 'EXE');
  if not FileExists(FileName) then
    if Length(Ext) <> 0 then
      FileFatal(NotFound)
    else begin
      FileName := ForceExtension(FileName, 'TDS');
      if not FileExists(FileName) then begin
        FileName := Name;
        FileFatal(NotFound);
      end;
    end;

  Assign(DebugFile, FileName);
  Reset(DebugFile, 1);
  GetFTime(DebugFile, FileTime);
  OldSize := FileSize(DebugFile);
  if JustExtension(FileName) = 'EXE' then begin
    IsExe := True;
    ReadFile(Exe, SizeOf(Exe));
    if Exe.Signature <> $5A4D then                          { 'MZ' }
      FileFatal(NotAnExe);
    Seek(DebugFile, $18);
    ReadFile(RelocOfs, SizeOf(RelocOfs));
    if RelocOfs = $40 then
      IsWindows := True
    else
      IsWindows := False;
    if IsWindows then begin
      Seek(DebugFile, OldSize - 8);
      ReadFile(Mark2, SizeOf(Mark2));
      if Mark2 <> $424E then                                { 'NB' }
        FileFatal(NoDebugInfo);
      Seek(DebugFile, OldSize - 4);
      ReadFile(DebugSize, SizeOf(DebugSize));
      HeaderOfs := OldSize - DebugSize + 16;
    end
    else begin
      if Exe.LastPage = 0 then
        HeaderOfs := LongInt(Exe.Pages) shl 9
      else
        HeaderOfs := LongInt(Exe.Pages - 1) shl 9 + Exe.LastPage;
      Seek(DebugFile, HeaderOfs);
      ReadFile(OverlayMark, SizeOf(OverlayMark));
      if OverlayMark = $564F4246 then begin                 { 'FBOV' }
        Seek(DebugFile, HeaderOfs + 4);
        ReadFile(OverlaySize, SizeOf(OverlaySize));
        HeaderOfs := HeaderOfs + OverlaySize + 16;
      end;
    end;
    if HeaderOfs >= OldSize then
      FileFatal(NoDebugInfo);
    Seek(DebugFile, HeaderOfs);
  end
  else begin
    HeaderOfs := 0;
    IsExe := False;
  end;
  GetBlock(Pointer(Buffer), BufferSize);
  BufferPos := 1;
end;

{ ---- the program ---- }

{ thousandths of a second since midnight }
function TimeOfDay : LongInt;
var
  Regs : Registers;
begin
  Regs.AH := $2C;
  MsDos(Regs);
  with Regs do
    TimeOfDay := ((LongInt(CH) * 60 + CL) * 60 + DH) * 1000 + LongInt(DL) * 10;
end;

procedure WriteReport;
var
  Unused  : LongInt;
  Removed : LongInt;
  Percent : Real;
begin
  Dec(OldSize, HeaderOfs);
  Dec(NewSize, HeaderOfs);
  Removed := OldSize - NewSize;
  Percent := Removed / OldSize * 100;
  Write(Removed, ' bytes removed, ', Percent:0:2, '% of total (', OldSize, ') ');
  WriteLn('in ', (EndTime - StartTime) / 1000:0:1, ' seconds');
end;

begin
  StartTime := TimeOfDay;
  WriteLn(Title);
  OpenDebugFile;
  ReadHeader;
  ComputeLayout;
  PackNames;
  LoadTypes;
  MapClassMembers;
  PackTypes;
  if not (NamesChanged or TypesChanged or MembersChanged) then
    Fatal(NothingToPack);
  CheckMemory;
  WriteDebugInfo;
  NewSize := FileSize(DebugFile);
  SetFTime(DebugFile, FileTime);
  Close(DebugFile);
  EndTime := TimeOfDay;
  WriteReport;
end.
