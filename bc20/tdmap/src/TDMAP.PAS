{ TDMAP: make Turbo Debugger's symbols from the linker's map file, at the end of the .EXE file or
  in a .TDS file of their own }

{$A+,B-,D-,E-,F-,G-,I-,L-,N-,O-,R-,S-,V-,X-}
{$M 4096,0,655360}

program TDMAP;

uses
  Dos, Strs, HugePtr;

const
  MaxFiles = 1024;              { source files whose names are looked up }

  { what LINK's kind of symbol is written as }
  ScStatic   = 0;
  ScAbsolute = 1;

type
  CharArray = array[0..65520] of Char;

  SegOfs = record
    Ofst, Segm : Word;
  end;

  { the parts of a map file }
  Section = (seNone, seSegments, seDetailed, seOverlay, seOrigin, sePublics, seByValue,
             seUnresolved, seLines, seEntry, seDone);
  MapKind = (mkLink, mkPlink);
  SymbolKind = (skNormal, skAbsolute, skOverlay);

  { a segment of the program, from the map }
  SegmentRec = record
    Start : LongInt;            { segment*16+offset; for Windows, segment*65536+offset }
    Len   : Word;
    SegName : Word;
  end;
  SegmentArray = array[1..8000] of SegmentRec;

  { a line number of the map. A source file is a record with Line = 0 and its previous module's
    end (or a mark) in Ofst, and one with the number of its name and its segment. }
  LineRec = record
    Line : Word;
    Ofst : Word;
  end;
  LineRecPtr = ^LineRec;
  LineArray = array[1..16000] of LineRec;

  { the name of a source file, and its number }
  FileRec = record
    FileName : ^CharArray;
    Index    : Word;
  end;

  { ---- the records of Turbo Debugger's symbols ---- }

  { A name is its number in the list of names, and records are numbered from 1. }

  DebugHeader = record
    Magic        : Word;
    Version      : Word;
    NamesSize    : LongInt;
    Names        : Word;
    Types        : Word;
    Members      : Word;
    Symbols      : Word;
    Globals      : Word;
    Modules      : Word;
    Locals       : Word;
    Scopes       : Word;
    Lines        : Word;
    Sources      : Word;
    Segments     : Word;
    Correlations : Word;
    Unused1      : array[1..8] of Byte;
    CaseSense    : Boolean;
    Unused2      : array[1..7] of Byte;
  end;

  SymbolRec = record
    Name  : Word;
    Typ   : Word;
    Addr  : LongInt;            { offset and segment }
    Class : Byte;
  end;
  SymbolRecPtr = ^SymbolRec;

  ModuleRec = record
    Name         : Word;
    Language     : Byte;
    Flags        : Byte;
    Symbols      : Word;
    SymbolCount  : Word;
    Sources      : Word;
    SourceCount  : Word;
    Correlations : Word;
    CorrCount    : Word;
  end;
  ModuleArray = array[1..4000] of ModuleRec;

  SourceRec = record
    Name : Word;
    Time : LongInt;
  end;
  SourceArray = array[1..10000] of SourceRec;

  LineOutRec = record
    Number  : Word;
    CodeOfs : Word;
  end;

  SegRec = record
    Module       : Word;
    CodeSeg      : Word;
    CodeOfs      : Word;
    CodeLen      : Word;
    Scopes       : Word;
    ScopeCount   : Word;
    Correlations : Word;
    CorrCount    : Word;
  end;
  SegArray = array[1..4000] of SegRec;

  { the lines that a source file has in a segment }
  CorrRec = record
    Segment : Word;
    Source  : Word;
    Lines   : Word;
    Count   : Word;
  end;
  CorrArray = array[1..8000] of CorrRec;

  TypeRec = record
    case Byte of
      0 : (Id   : Byte;
           Name : Word;
           Size : Word;
           Rest : array[1..3] of Byte);
      1 : (Lower, Upper : LongInt);
  end;

  { the header of an .EXE file }
  ExeHeader = record
    Signature : Word;
    LastPage  : Word;           { bytes in the last page, or 0 }
    Pages     : Word;
    Rest      : array[1..11] of Word;
  end;

const
  ArrayType : TypeRec = (Id: $1A; Name: 0; Size: 10; Rest: (0, 8, 0));    { type 25h }

  HexDigits        : string[16] = '0123456789ABCDEF';

  { the texts of PLINK's and LINK's map files }
  Plink            : string[5]  = 'PLINK';
  MemoryMap        : string[10] = 'MEMORY MAP';
  Start            : string[5]  = 'START';
  Resident         : string[8]  = 'RESIDENT';
  Overlay          : string[7]  = 'OVERLAY';
  Detailed         : string[8]  = 'DETAILED';
  Origin           : string[6]  = 'ORIGIN';
  Address          : string[7]  = 'ADDRESS';
  Unresolved       : string[10] = 'UNRESOLVED';
  Undefined        : string[9]  = 'UNDEFINED';
  SymbolsTitle     : string[8]  = 'SYMBOLS:';
  NameTitle        : string[5]  = 'NAME ';
  SectionsTitle    : string[9]  = 'SECTIONS:';
  SegmentsTitle    : string[9]  = 'SEGMENTS:';
  ModulesTitle     : string[8]  = 'MODULES:';
  Bell             : string[1]  = ^G;
  AbsMark          : string[5]  = 'ABS  ';
  ResMark          : string[5]  = 'RES  ';
  OvlMark          : string[5]  = 'OVL  ';
  PublicsByValue   : string[16] = 'PUBLICS BY VALUE';
  LineNumbersFor   : string[16] = 'LINE NUMBERS FOR';
  EntryPoint       : string[19] = 'PROGRAM ENTRY POINT';

  InvalidOption    : string[15] = 'invalid option ';
  TooManyNames     : string[28] = 'too many filenames specified';
  CannotOpen       : string[12] = 'cannot open ';
  MapIsOlder       : string[47] = 'Warning: MAP file is older than executable file';
  ReadingMap       : string[16] = 'reading MAP file';
  UnknownMap       : string[23] = 'unknown MAP file format';
  OutOfMemory      : string[13] = 'out of memory';
  IntegerExpected  : string[22] = 'integer value expected';
  AddressExpected  : string[22] = 'address value expected';
  SymbolExpected   : string[20] = 'symbol name expected';
  FileExpected     : string[18] = 'file name expected';
  NotAnExe         : string[15] = 'not an EXE file';
  ReadingExe       : string[18] = 'reading EXE header';
  TruncatingExe    : string[19] = 'truncating EXE file';
  WritingFile      : string[22] = 'writing to output file';
  ClosingFile      : string[19] = 'closing output file';
  UnexpectedData   : string[54] = 'unexpected data at end of EXE file. Specify TDS output';

  ReadingSegments  : string[16] = 'Reading segments';
  ReadingByName    : string[23] = 'Reading publics by name';
  ReadingByValue   : string[24] = 'Reading publics by value';
  SortingPublics   : string[26] = 'Sorting publics by address';
  ReadingLines     : string[20] = 'Reading line numbers';
  CorrelatingLines : string[24] = 'Correlating line numbers';
  WritingDebug     : string[20] = 'Writing debug output';

  { the marks at the start and the end of the symbols of a Windows program }
  NbMark    : Word = $424E;     { 'NB' }
  NbTrailer : string[4]  = 'NB02';
  NbHeader  : string[16] = 'NB02'#$FF#$FF#$FF#$FF#$FF#$FF#$FF#$FF#$FF#$FF#$FF#$FF;

  Release   : string[3]  = '.20';

  { Turbo Debugger's types 1 to 36. A type with a range takes two records. }
  Types : array[1..36] of TypeRec = (
    (Id: $00; Name: 0; Size:   0; Rest: (0, 0, 0)),
    (Id: $04; Name: 0; Size:   1; Rest: (0, 0, 0)), (Lower: -128; Upper: 127),
    (Id: $05; Name: 0; Size:   2; Rest: (0, 0, 0)), (Lower: -32768; Upper: 32767),
    (Id: $06; Name: 0; Size:   4; Rest: (0, 0, 0)), (Lower: $80000000; Upper: $7FFFFFFF),
    (Id: $08; Name: 0; Size:   1; Rest: (0, 0, 0)), (Lower: 0; Upper: $FF),
    (Id: $09; Name: 0; Size:   2; Rest: (0, 0, 0)), (Lower: 0; Upper: $FFFF),
    (Id: $0A; Name: 0; Size:   4; Rest: (0, 0, 0)), (Lower: 0; Upper: $FFFFFFFF),
    (Id: $0D; Name: 0; Size:   4; Rest: (0, 0, 0)),
    (Id: $0F; Name: 0; Size:   8; Rest: (0, 0, 0)),
    (Id: $10; Name: 0; Size:  10; Rest: (0, 0, 0)),
    (Id: $0E; Name: 0; Size:   6; Rest: (0, 0, 0)),
    (Id: $28; Name: 0; Size:   1; Rest: (0, 0, 0)),
    (Id: $0C; Name: 0; Size:   1; Rest: (0, 0, 0)), (Lower: 0; Upper: $FF),
    (Id: $07; Name: 0; Size:   8; Rest: (0, 0, 0)),
    (Id: $0B; Name: 0; Size:   8; Rest: (0, 0, 0)),
    (Id: $2B; Name: 0; Size:  10; Rest: (0, 0, 0)),
    (Id: $26; Name: 0; Size: 256; Rest: (0, 0, 0)),
    (Id: $27; Name: 0; Size: 128; Rest: (0, 1, 0)),
    (Id: $16; Name: 0; Size:   4; Rest: (0, 1, 0)),
    (Id: $03; Name: 0; Size: 256; Rest: (255, 0, 0)),
    (Id: $2C; Name: 0; Size:   4; Rest: ($41, 1, 0)), (Lower: 0; Upper: 0),
    (Id: $2C; Name: 0; Size:   4; Rest: ($45, 1, 0)), (Lower: 0; Upper: 0),
    (Id: $2C; Name: 0; Size:   4; Rest: ($01, 1, 0)), (Lower: 0; Upper: 0),
    (Id: $2C; Name: 0; Size:   4; Rest: ($05, 1, 0)), (Lower: 0; Upper: 0),
    (Id: $23; Name: 0; Size:   0; Rest: ($07, 1, 0)));

  WordType = 10;                { numbers in Types; 37 is ArrayType }
  ByteArrayType = 37;

var
  OutName       : string[80];
  OutFile       : file;
  MapFile       : Text;
  MapBuffer     : array[1..4096] of Byte;
  DefaultExt    : string[3];            { of source files }
  NewFile       : Boolean;              { the output is a .TDS file }
  SymbolType    : Word;
  CaseSensitive : Boolean;
  ShowStatus    : Boolean;
  Column        : Word;                 { characters of status on the screen line }
  LinesSorted   : Boolean;              { the segments of the line numbers are in order }
  RelocOfs      : Word;                 { offset of the relocation table; 40h in a new .EXE }

  NamesMax      : LongInt;
  Names         : Pointer;
  NamePtr       : ^CharArray;
  NamesSize     : LongInt;
  NameCount     : Word;
  SavedPtr      : Pointer;              { the names before the first list of publics }
  SavedSize     : LongInt;
  SavedCount    : Word;

  Segments      : ^SegmentArray;
  SegmentMax    : Word;
  SegmentCount  : Word;

  Symbols       : Pointer;
  SymbolPtr     : SymbolRecPtr;
  SymbolMax     : Word;
  SymbolCount   : Word;
  Pivot         : LongInt;

  Lines         : LineRecPtr;
  LinePtr       : LineRecPtr;
  FilePtr       : LineRecPtr;           { the source file that is read or written }
  LineMax       : Word;
  LineCount     : Word;
  LineSeg       : Word;
  LastLineSeg   : Word;
  LineOutCount  : Word;
  FileCount     : Word;
  FilePartCount : Word;                 { "Line numbers for" lines }
  Files         : array[1..MaxFiles] of FileRec;

  Line          : string;               { the map's line, and the same in capitals }
  UpLine        : string;
  LinePos       : Byte;
  Part          : Section;

  { memory for the output }
  Pool          : Pointer;
  PoolLeft      : LongInt;

  Header        : DebugHeader;
  Modules       : ^ModuleArray;
  Sources       : ^SourceArray;
  LinesOut      : Pointer;
  LineOutPtr    : ^LineOutRec;
  Segs          : ^SegArray;
  Correlations  : ^CorrArray;
  NextSource    : Word;
  FirstSource   : Word;
  NextCorr      : Word;
  FirstCorr     : Word;
  NextLine      : Word;
  FirstLine     : Word;
  Windows       : Boolean;
  HasNbHeader   : Boolean;

procedure WriteTitle;
begin
  { match: an assignment to itself, which keeps the constant in the program }
  Release[0] := Release[0];
  WriteLn('TDMAP Version 2.5 Copyright (c) 1988, 1991 Borland International, Inc.');
end;

procedure WriteHelp;
begin
  WriteLn(^M^J'Syntax:  TDMAP [options] MapName [OutName] [options]'^M^J);
  WriteLn('TDMAP converts mapfile MapName into Turbo Debugger format.'^M^J);
  WriteLn('  -B     Assign a type of byte array to all symbols (default is word)');
  WriteLn('  -C     Treat symbols as case-sensitive');
  WriteLn('  -Exxx  For any source files named in the map file with no');
  WriteLn('         extension, use extension xxx');
  WriteLn('  -W     New Executable ( Microsoft Windows ) map file');
  WriteLn('  -Q     Provide no status output');
  WriteLn(^M^J'Examples:'^M^J);
  WriteLn('  TDMAP MyProg');
  WriteLn('  TDMAP PasProg -Epas');
  WriteLn('  TDMAP -C small.map small.com');
  WriteLn('  TDMAP a.map a.tds -Easm -B');
  Halt(0);
end;

procedure Abort(Msg : string);
begin
  if Column <> 0 then
    WriteLn;
  WriteLn('Error: ', Msg);
  Halt(1);
end;

procedure CheckIO(Action : string; Code : Word);
begin
  if Code <> 0 then begin
    if Column <> 0 then
      WriteLn;
    WriteLn('DOS error ', Code, ': ', Action);
    Halt(1);
  end;
end;

{ stop, and show the place in the map's line }
procedure SyntaxError(Msg : string);
var
  I : Integer;
begin
  if Column <> 0 then
    WriteLn;
  WriteLn('Error: ', Msg);
  WriteLn(Line);
  for I := 1 to LinePos-1 do
    if Line[I] <> ^I then
      Write(' ')
    else
      Write(^I);
  WriteLn('^');
  Halt(1);
end;

procedure Status(Msg : string);
begin
  if ShowStatus then begin
    Write(Msg);
    Inc(Column, Length(Msg));
  end;
end;

procedure EndStatus;
begin
  if ShowStatus then begin
    WriteLn;
    Column := 0;
  end;
end;

procedure IncPtr(var P : Pointer; N : LongInt);
begin
  P := LongToPtr(PtrToLong(P) + N);
end;

procedure DecPtr(var P : Pointer; N : LongInt);
begin
  P := LongToPtr(PtrToLong(P) - N);
end;

{ take bytes off the start of the free heap }
procedure Reserve(N : LongInt);
begin
  IncPtr(HeapPtr, N);
  Dec(HeapLeft, N);
end;

{ memory for the output, from the unused part of the names if there is room }
procedure Allocate(var P : Pointer; N : LongInt);
begin
  if N <= PoolLeft then begin
    P := Pool;
    IncPtr(Pool, N);
    Dec(PoolLeft, N);
  end
  else if N <= HeapLeft then begin
    P := HeapPtr;
    IncPtr(HeapPtr, N);
    Dec(HeapLeft, N);
  end
  else
    Abort(OutOfMemory);
end;

{ how many records fit, at most 65535 }
function RecordsIn(Bytes : LongInt; Size : Word) : Word;
var
  N : LongInt;
begin
  N := Bytes div Size;
  if N > $FFFF then
    RecordsIn := $FFFF
  else
    RecordsIn := N;
end;

function FileExists(Name : string; Mode : Byte) : Boolean;
var
  Ignored : Word;
  OldMode : Byte;
  F       : file;
begin
  OldMode := FileMode;
  FileMode := Mode;
  Assign(F, Name);
  Reset(F, 1);
  if IOResult = 0 then begin
    Close(F);
    Ignored := IOResult;
    FileExists := True;
  end
  else
    FileExists := False;
  FileMode := OldMode;
end;

procedure GetOptions;
var
  I       : Integer;
  MapTime : LongInt;
  ExeTime : LongInt;
  Ext     : string[3];
  Arg     : string[80];
  MapName : string[80];
begin
  DefaultExt := '';
  MapName := '';
  OutName := '';
  SymbolType := WordType;
  CaseSensitive := False;
  LinesSorted := True;
  ShowStatus := True;
  Column := 0;
  Windows := False;
  for I := 1 to ParamCount do begin
    Arg := StUpcase(ParamStr(I));
    if (Arg[1] = '/') or (Arg[1] = '-') then begin
      if Length(Arg) < 2 then
        Abort(InvalidOption + Arg);
      case Arg[2] of
        'B' : SymbolType := ByteArrayType;
        'C' : CaseSensitive := True;
        'E' : DefaultExt := Copy(Arg, 3, 3);
        'Q' : ShowStatus := False;
        'W' : Windows := True;
      else
        Abort(InvalidOption + Arg);
      end;
    end
    else if MapName = '' then
      MapName := DefaultExtension(Arg, 'MAP')
    else if OutName = '' then
      OutName := DefaultExtension(Arg, 'EXE')
    else
      Abort(TooManyNames);
  end;
  if MapName = '' then
    WriteHelp;
  if OutName = '' then
    OutName := ForceExtension(MapName, 'EXE');

  if not FileExists(MapName, 0) then
    Abort(CannotOpen + MapName);
  FileMode := 0;
  Assign(MapFile, MapName);
  Reset(MapFile);
  if IOResult <> 0 then
    Abort(CannotOpen + MapName);
  SetTextBuf(MapFile, MapBuffer);

  Ext := JustExtension(OutName);
  NewFile := Ext <> 'EXE';
  if (Ext = 'COM') or (Ext = 'EXE') then begin
    if FileExists(OutName, 0) then begin
      FileMode := 0;
      Assign(OutFile, OutName);
      Reset(OutFile, 1);
      if IOResult = 0 then begin
        GetFTime(MapFile, MapTime);
        GetFTime(OutFile, ExeTime);
        if (IOResult = 0) and (DosError = 0) and (MapTime < ExeTime) then
          WriteLn(MapIsOlder);
      end;
      Close(OutFile);
      I := IOResult;
    end
    else
      NewFile := True;
    if NewFile then
      OutName := ForceExtension(OutName, 'TDS');
  end;
end;

{ ---- names ---- }

{ half of the heap is for the names }
procedure InitNames;
begin
  NamesMax := HeapLeft shr 1;
  Names := HeapPtr;
  NamePtr := Names;
  Reserve(NamesMax);
  NamesSize := 0;
  NameCount := 0;
end;

{ add a name, and give its number }
function StoreName(Name : string) : Word;
begin
  if Length(Name)+NamesSize > NamesMax then
    SyntaxError(OutOfMemory);
  Move(Name[1], NamePtr^, Length(Name));
  NamePtr^[Length(Name)] := #0;
  Inc(NamesSize, Length(Name)+1);
  IncPtr(Pointer(NamePtr), Length(Name)+1);
  Inc(NameCount);
  StoreName := NameCount;
end;

{ ---- the parts of a line ---- }

procedure SkipBlanks;
begin
  while (LinePos <= Length(UpLine)) and (UpLine[LinePos] <= ' ') do
    Inc(LinePos);
end;

{ a number, which is hexadecimal if Hex or if it ends with H }
function GetNumber(Hex : Boolean) : LongInt;
var
  N    : LongInt;
  Code : Integer;
  S    : string[20];
begin
  SkipBlanks;
  S := '';
  while (LinePos <= Length(UpLine)) and (Pos(UpLine[LinePos], HexDigits) <> 0) do begin
    if Length(S) < 19 then begin
      Inc(S[0]);
      S[Length(S)] := UpLine[LinePos];
    end;
    Inc(LinePos);
  end;
  if S = '' then
    SyntaxError(IntegerExpected);
  if Hex then
    S := '$' + S
  else if (LinePos <= Length(UpLine)) and (UpLine[LinePos] = 'H') then begin
    S := '$' + S;
    Inc(LinePos);
  end;
  Val(S, N, Code);
  if Code <> 0 then
    SyntaxError(IntegerExpected);
  GetNumber := N;
end;

function GetAddress : LongInt;
var
  Segm, Ofst : Word;
begin
  Segm := GetNumber(True);
  if (LinePos > Length(UpLine)) or (UpLine[LinePos] <> ':') then
    SyntaxError(AddressExpected);
  Inc(LinePos);
  Ofst := GetNumber(True);
  GetAddress := LongInt(Ptr(Segm, Ofst));
end;

function GetWord : string;
var
  S : string;
begin
  SkipBlanks;
  S := '';
  while (LinePos <= Length(UpLine)) and (UpLine[LinePos] > ' ') do begin
    Inc(S[0]);
    S[Length(S)] := Line[LinePos];
    Inc(LinePos);
  end;
  if S = '' then
    SyntaxError(SymbolExpected);
  GetWord := S;
end;

function GetName : Word;
begin
  GetName := StoreName(GetWord);
end;

{ a name of PLINK, which can have a star before it }
function GetPlinkName(var Star : Boolean) : Word;
var
  S : string;
begin
  S := GetWord;
  if S[1] = '*' then begin
    Delete(S, 1, 1);
    Star := True;
  end
  else
    Star := False;
  GetPlinkName := StoreName(S);
end;

function IsFileChar(C : Char) : Boolean;
begin
  case C of
    #0..' ', '(', ')' : IsFileChar := False;
  else
    IsFileChar := True;
  end;
end;

{ the length of a string that ends with 0 }
function StrLen(var S) : Word;
inline(
  $5F/                  { pop di }
  $07/                  { pop es }
  $89/$FB/              { mov bx,di }
  $B9/$FF/$FF/          { mov cx,0FFFFh }
  $B0/$00/              { mov al,0 }
  $FC/                  { cld }
  $F2/$AE/              { repne scasb }
  $29/$DF/              { sub di,bx }
  $89/$F8/              { mov ax,di }
  $48);                 { dec ax }

{ the number of a source file's name, or 0 }
function FindFile(Name : string) : Word;
var
  I, Last : Word;
  Len     : Byte;
  S       : string[80];
begin
  if FileCount <= MaxFiles then
    Last := FileCount
  else
    Last := MaxFiles;
  for I := Last downto 1 do
    with Files[I] do begin
      Len := StrLen(FileName^);
      S[0] := Chr(Len);
      Move(FileName^, S[1], Len);
      if S = Name then begin
        FindFile := Index;
        Exit;
      end;
    end;
  FindFile := 0;
end;

function GetFileName : Word;
var
  N : Word;
  P : Pointer;
  S : string[80];
begin
  SkipBlanks;
  S := '';
  while (LinePos <= Length(UpLine)) and IsFileChar(UpLine[LinePos]) do begin
    if Length(S) < 80 then begin
      Inc(S[0]);
      S[Length(S)] := UpLine[LinePos];
    end;
    Inc(LinePos);
  end;
  if S = '' then
    SyntaxError(FileExpected);
  if DefaultExt <> '' then
    S := DefaultExtension(S, DefaultExt);
  N := FindFile(S);
  if N = 0 then begin
    P := NamePtr;
    N := StoreName(S);
    Inc(FileCount);
    if FileCount <= MaxFiles then
      with Files[FileCount] do begin
        FileName := P;
        Index := N;
      end;
  end;
  GetFileName := N;
end;

{ whether the line starts with the text }
function LineIs(var S : string) : Boolean;
begin
  asm
        les     di,S
        mov     si,offset UpLine
        cld
        mov     cl,es:[di]
        lodsb
        cmp     al,cl
        jb      @@no
        inc     di
        xor     ch,ch
        mov     al,1
        repe    cmpsb
        je      @@done
  @@no: xor     al,al
  @@done:
        mov     sp,bp           { the result is in AL, so leave without the function's own end }
        pop     bp
        ret     4
  end;
end;

procedure ReadMapLine;
begin
  ReadLn(MapFile, UpLine);
  CheckIO(ReadingMap, IOResult);
  Line := Trim(UpLine);
  UpLine := StUpcase(Line);
end;

{ ---- segments ---- }

procedure GetSegment;
var
  N : LongInt;
begin
  LinePos := 1;
  if SegmentCount >= SegmentMax then
    SyntaxError(OutOfMemory);
  Inc(SegmentCount);
  with Segments^[SegmentCount] do
    if Windows = True then begin
      Start := GetNumber(True);
      Inc(LinePos);
      N := GetNumber(True);
      Start := Start shl 16 + N;
      Len := GetNumber(False);
      SegName := GetName;
      if Len = 0 then
        Dec(SegmentCount);
    end
    else begin
      Start := GetNumber(False);
      N := GetNumber(False);            { the end }
      Len := GetNumber(False);
      SegName := GetName;
      if Len = 0 then
        Dec(SegmentCount);
    end;
end;

{ find the first part of the map, which shows whose it is }
function FindMapStart : MapKind;
begin
  Part := seNone;
  FindMapStart := mkLink;
  while not Eof(MapFile) do begin
    ReadMapLine;
    if UpLine <> '' then
      if LineIs(Origin) then begin
        Part := seOrigin;
        Exit;
      end
      else if LineIs(Address) then begin
        Part := sePublics;
        Exit;
      end
      else if LineIs(Start) then begin
        Part := seSegments;
        Exit;
      end
      else if LineIs(Plink) then begin
        FindMapStart := mkPlink;
        Exit;
      end;
  end;
  Abort(UnknownMap);
end;

procedure InitSegments;
begin
  Segments := HeapPtr;
  SegmentMax := RecordsIn(HeapLeft, SizeOf(SegmentRec));
  SegmentCount := 0;
end;

procedure ReadSegments;
begin
  InitSegments;
  Status(ReadingSegments);
  while (Part <> sePublics) and not Eof(MapFile) do begin
    ReadMapLine;
    if UpLine <> '' then
      if LineIs(Origin) then
        Part := seOrigin
      else if LineIs(Address) then
        Part := sePublics
      else if LineIs(Resident) then
      else if LineIs(Overlay) then
        Part := seOverlay
      else if LineIs(Detailed) then
        Part := seDetailed
      else if Part = seSegments then
        GetSegment
      else if LineIs(Start) then
        Part := seSegments;
  end;
  Reserve(LongInt(SegmentCount)*SizeOf(SegmentRec));
  EndStatus;
end;

{ ---- public symbols ---- }

{ bug: TLINK 4.0, which came with this program, writes "idle" here for a public that nothing uses.
  That is not known, and becomes the name of the symbol. }
function GetKind : SymbolKind;
var
  S : string[5];
begin
  SkipBlanks;
  S := Copy(UpLine, LinePos, 5);
  GetKind := skNormal;
  if S = AbsMark then begin
    GetKind := skAbsolute;
    Inc(LinePos, 5);
  end
  else if S = ResMark then
    Inc(LinePos, 5)
  else if S = OvlMark then begin
    GetKind := skOverlay;
    Inc(LinePos, 5);
  end;
end;

procedure GetPublic;
begin
  LinePos := 1;
  if SymbolCount >= SymbolMax then
    SyntaxError(OutOfMemory);
  Inc(SymbolCount);
  with SymbolPtr^ do begin
    Addr := GetAddress;
    case GetKind of
      skNormal   : Class := ScStatic;
      skAbsolute : Class := ScAbsolute;
      skOverlay  : Class := ScStatic;
    end;
    Name := GetName;
    Typ := SymbolType;
  end;
  IncPtr(Pointer(SymbolPtr), SizeOf(SymbolRec));
end;

{ read one list of publics }
procedure ReadPublicList;
var
  Done : Boolean;
begin
  Done := False;
  while not Done and not Eof(MapFile) do begin
    ReadMapLine;
    if UpLine <> '' then
      if LineIs(Address) then begin
        Part := seByValue;
        Done := True;
      end
      else if LineIs(LineNumbersFor) then begin
        Part := seLines;
        Done := True;
      end
      else if LineIs(Unresolved) then
        Part := seUnresolved
      else if LineIs(Undefined) then
        Part := seUnresolved
      else if LineIs(EntryPoint) then
        Part := seEntry
      else if Part = sePublics then
        GetPublic;
  end;
end;

procedure SwapSymbols(var S1, S2 : SymbolRec);
begin
  asm
        push    ds
        lds     si,S1
        les     di,S2
        mov     cx,TYPE SymbolRec
  @@1:  mov     al,[si]
        xchg    al,es:[di]
        mov     [si],al
        inc     si
        inc     di
        loop    @@1
        pop     ds
  end;
end;

function SymbolAt(I : Word) : SymbolRecPtr;
begin
  SymbolAt := LongToPtr(PtrToLong(Symbols) + LongInt(I-1)*SizeOf(SymbolRec));
end;

{$S+}
procedure SortSymbols(L, R : Word);
var
  I, J : Word;
begin
  I := L;
  J := R;
  Pivot := SymbolAt((L+R) shr 1)^.Addr;
  repeat
    while SymbolAt(I)^.Addr < Pivot do
      Inc(I);
    while SymbolAt(J)^.Addr > Pivot do
      Dec(J);
    if I <= J then begin
      SwapSymbols(SymbolAt(I)^, SymbolAt(J)^);
      Inc(I);
      Dec(J);
    end;
  until I > J;
  if L < J then
    SortSymbols(L, J);
  if I < R then
    SortSymbols(I, R);
end;
{$S-}

procedure InitSymbols;
begin
  Symbols := HeapPtr;
  SymbolPtr := Symbols;
  SymbolCount := 0;
  SymbolMax := RecordsIn(HeapLeft, SizeOf(SymbolRec));
  SavedPtr := NamePtr;
  SavedSize := NamesSize;
  SavedCount := NameCount;
end;

{ read the publics in the order of their addresses if the map has them, and otherwise sort them }
procedure ReadPublics;
begin
  InitSymbols;
  if Part = sePublics then begin
    if Pos(PublicsByValue, UpLine) = 0 then begin
      Status(ReadingByName);
      ReadPublicList;
      EndStatus;
    end
    else
      Part := seByValue;
    if Part = seByValue then begin
      { forget the first list }
      SymbolPtr := Symbols;
      SymbolCount := 0;
      NamePtr := SavedPtr;
      NamesSize := SavedSize;
      NameCount := SavedCount;
      Part := sePublics;
      Status(ReadingByValue);
      ReadPublicList;
    end
    else if SymbolCount > 1 then begin
      Status(SortingPublics);
      SortSymbols(1, SymbolCount);
    end;
    EndStatus;
  end;
  Reserve(LongInt(SymbolCount)*SizeOf(SymbolRec));
end;

procedure InitLines;
begin
  Lines := HeapPtr;
  LinePtr := Lines;
  LineCount := 0;
  LineMax := RecordsIn(HeapLeft, SizeOf(LineRec));
  LineSeg := 0;
  LineOutCount := 0;
  FileCount := 0;
  FilePartCount := 0;
end;

{ ---- PLINK's map ---- }

{ the next line that is not a title }
procedure ReadPlinkLine;
begin
  repeat
    ReadMapLine;
    if UpLine <> '' then
      if LineIs(MemoryMap) then
      else if LineIs(Plink) then
      else if LineIs(NameTitle) then
      else
        Exit;
  until Eof(MapFile);
end;

procedure ReadPlinkMap;
var
  Done : Boolean;
  Star : Boolean;
begin
  InitSegments;
  InitSymbols;
  while (Part <> sePublics) and not Eof(MapFile) do begin
    ReadMapLine;
    if LineIs(SymbolsTitle) then
      Part := sePublics;
  end;
  if Part = sePublics then begin
    Status(ReadingByName);
    Done := False;
    while not Done and not Eof(MapFile) do begin
      ReadPlinkLine;
      if LineIs(SectionsTitle) then
        Done := True
      else if LineIs(SegmentsTitle) then
        Done := True
      else if LineIs(ModulesTitle) then
        Done := True
      else if LineIs(Bell) then
        Done := True
      else begin
        LinePos := 1;
        while LinePos <= Length(UpLine) do begin
          if SymbolCount >= SymbolMax then
            SyntaxError(OutOfMemory);
          Inc(SymbolCount);
          with SymbolPtr^ do begin
            Name := GetPlinkName(Star);
            Addr := GetAddress;
            Typ := SymbolType;
            if Star then
              Class := ScStatic
            else
              Class := ScStatic;
          end;
          IncPtr(Pointer(SymbolPtr), SizeOf(SymbolRec));
        end;
      end;
    end;
    EndStatus;
    if SymbolCount > 1 then begin
      Status(SortingPublics);
      SortSymbols(1, SymbolCount);
      EndStatus;
    end;
    Reserve(LongInt(SymbolCount)*SizeOf(SymbolRec));
  end;
  InitLines;
end;

{ ---- line numbers ---- }

procedure StoreLine(Number, O : Word);
begin
  if LineCount >= LineMax then
    SyntaxError(OutOfMemory);
  Inc(LineCount);
  with LinePtr^ do begin
    Line := Number;
    Ofst := O;
  end;
  IncPtr(Pointer(LinePtr), SizeOf(LineRec));
end;

{ "Line numbers for module(file) segment name" }
procedure StartFile;
var
  P : Word;
begin
  StoreLine(0, $FFFF);
  Inc(LineOutCount);
  P := Pos('(', UpLine);
  if P = 0 then
    LinePos := Length(LineNumbersFor)+1
  else
    LinePos := P+1;
  FilePtr := LinePtr;
  LastLineSeg := LineSeg;
  StoreLine(GetFileName, 0);
  Inc(LineOutCount);
  Inc(FilePartCount);
end;

procedure ReadLines;
var
  Number : Word;
  Addr   : LongInt;
begin
  InitLines;
  if Part = seLines then begin
    Status(ReadingLines);
    LinePos := 1;
    StartFile;
    while (Part <> seDone) and not Eof(MapFile) do begin
      ReadMapLine;
      if UpLine <> '' then
        if LineIs(EntryPoint) then
          Part := seDone
        else if LineIs(Unresolved) then
          Part := seDone
        else if LineIs(Undefined) then
          Part := seDone
        else if LineIs(LineNumbersFor) then begin
          LinePos := 1;
          StartFile;
        end
        else begin
          LinePos := 1;
          while LinePos <= Length(UpLine) do begin
            Number := GetNumber(False);
            Addr := GetAddress;
            LineSeg := SegOfs(Addr).Segm;
            if LineSeg < LastLineSeg then
              LinesSorted := False;
            FilePtr^.Ofst := LineSeg;
            StoreLine(Number, SegOfs(Addr).Ofst);
            Inc(LineOutCount);
          end;
        end;
    end;
    EndStatus;
  end;
  Reserve(LongInt(LineCount)*SizeOf(LineRec));
end;

procedure SortLines(var A : LineArray; L, R : Word);

  procedure Sort(L, R : Word);
  var
    I, J        : Word;
    Temp, Pivot : LineRec;
  begin
    repeat
      I := L;
      J := R;
      Pivot := A[(L+R) shr 1];
      repeat
        while A[I].Ofst < Pivot.Ofst do
          Inc(I);
        while A[J].Ofst > Pivot.Ofst do
          Dec(J);
        if I <= J then begin
          if I < J then begin
            Temp := A[I];
            A[I] := A[J];
            A[J] := Temp;
          end;
          Inc(I);
          Dec(J);
        end;
      until I > J;
      if L < J then
        Sort(L, J);
      L := I;
    until I >= R;
  end;

begin
  Sort(L, R);
end;

{ sort the lines of every file by their offsets }
procedure SortFiles;
var
  P           : LineRecPtr;
  Last, First : LineRecPtr;
begin
  P := Lines;
  while P <> LinePtr do begin
    First := P;
    IncPtr(Pointer(First), SizeOf(LineRec));
    IncPtr(Pointer(First), SizeOf(LineRec));
    P := First;
    while (P <> LinePtr) and (P^.Line <> 0) do
      IncPtr(Pointer(P), SizeOf(LineRec));
    Last := P;
    DecPtr(Pointer(Last), SizeOf(LineRec));
    if not Windows then
      SortLines(LineArray(Pointer(First)^), 1,
                (PtrToLong(Last) - PtrToLong(First)) div SizeOf(LineRec) + 1);
  end;
end;

{ ---- output ---- }

procedure AllocateOutput;
var
  Ignored : Word;
begin
  Close(MapFile);
  Ignored := IOResult;
  Pool := NamePtr;
  PoolLeft := PtrDiff(Segments, Pool);
  Allocate(Pointer(Modules), LongInt(SegmentCount)*SizeOf(ModuleRec));
  Allocate(Pointer(Sources), LongInt(FileCount)*SizeOf(SourceRec));
  Allocate(LinesOut, LongInt(LineOutCount)*SizeOf(LineOutRec));
  Allocate(Pointer(Segs), LongInt(SegmentCount)*SizeOf(SegRec));
  Allocate(Pointer(Correlations), LongInt(FilePartCount)*SizeOf(CorrRec));
end;

procedure WriteBlock(var Buf; N : LongInt);
var
  P    : Pointer;
  Size : Word;
begin
  P := @Buf;
  while N > 0 do begin
    if N > $FF00 then
      Size := $FF00
    else
      Size := N;
    BlockWrite(OutFile, P^, Size);
    CheckIO(WritingFile, IOResult);
    IncPtr(P, Size);
    Dec(N, Size);
  end;
end;

{ open the output, and in an .EXE go to the end of the program }
procedure OpenOutput;
var
  Magic    : Word;
  ExeSize  : LongInt;
  Exe      : ExeHeader;
  Mark     : Word;
  Distance : LongInt;
begin
  FileMode := 2;
  Assign(OutFile, OutName);
  if NewFile then
    Rewrite(OutFile, 1)
  else
    Reset(OutFile, 1);
  if IOResult <> 0 then
    Abort(CannotOpen + OutName);
  if not NewFile then begin
    if IOResult <> 0 then
      Abort(CannotOpen + OutName);
    BlockRead(OutFile, Exe, SizeOf(Exe));
    CheckIO(ReadingExe, IOResult);
    if Exe.Signature <> $5A4D then
      Abort(NotAnExe)
    else if Exe.LastPage = 0 then
      ExeSize := LongInt(Exe.Pages) shl 9
    else
      ExeSize := LongInt(Exe.Pages-1) shl 9 + Exe.LastPage;

    Seek(OutFile, $18);
    BlockRead(OutFile, RelocOfs, 2);
    if RelocOfs = $40 then begin
      Seek(OutFile, FileSize(OutFile)-8);
      BlockRead(OutFile, Mark, 2);
      if Mark = NbMark then begin
        Seek(OutFile, FileSize(OutFile)-4);
        BlockRead(OutFile, Distance, 4);
        ExeSize := FileSize(OutFile)-Distance;
        Seek(OutFile, ExeSize);
        BlockRead(OutFile, Mark, 2);
        if Mark = NbMark then begin
          HasNbHeader := True;
          ExeSize := ExeSize+16;
        end
        else begin
          HasNbHeader := False;
          ExeSize := FileSize(OutFile);
        end;
      end
      else begin
        ExeSize := FileSize(OutFile);
        HasNbHeader := False;
      end;
    end
    else if Windows then
      Abort('File is not a New Executable');

    Seek(OutFile, ExeSize);
    if FileSize(OutFile) > ExeSize then begin
      BlockRead(OutFile, Magic, 2);
      CheckIO(ReadingExe, IOResult);
      if Magic <> $52FB then
        Abort(UnexpectedData);
      Seek(OutFile, ExeSize);
    end;
    Truncate(OutFile);
    CheckIO(TruncatingExe, IOResult);
  end;
end;

{ the number of a source file in the output, which is added if it is new }
function SourceIndex(NameIndex : Word) : Word;
var
  I : Word;
begin
  for I := NextSource-1 downto 1 do
    if Sources^[I].Name = NameIndex then begin
      SourceIndex := I;
      Exit;
    end;
  with Sources^[NextSource] do begin
    Name := NameIndex;
    Time := 0;
  end;
  SourceIndex := NextSource;
  Inc(NextSource);
end;

{ add the source files and lines of a segment. After a file's lines are written, its first record
  has the number of its correlation, for other segments with the same lines. }
procedure CorrelateSegment(SegNumber, Index : Word);
var
  P, Mark   : LineRecPtr;
  InSegment : Boolean;
  WasIn     : Boolean;
begin
  InSegment := False;
  FirstLine := NextLine;
  P := FilePtr;
  while P <> LinePtr do begin
    if P^.Line = 0 then begin
      if LinesSorted then begin
        WasIn := InSegment;
        if InSegment then
          FilePtr := P;
      end;
      Mark := P;
      IncPtr(Pointer(P), SizeOf(LineRec));
      InSegment := P^.Ofst = SegNumber;
      if NextLine > FirstLine then begin
        Correlations^[NextCorr].Count := NextLine-FirstLine;
        Inc(NextCorr);
        FirstLine := NextLine;
      end;
      if InSegment then
        with Correlations^[NextCorr] do begin
          Segment := Index;
          Source := SourceIndex(P^.Line);
          if Mark^.Ofst <> $FFFF then begin
            Lines := Correlations^[Mark^.Ofst].Lines;
            Count := Correlations^[Mark^.Ofst].Count;
            InSegment := False;
          end
          else begin
            Lines := NextLine;
            Mark^.Ofst := NextCorr;
          end;
        end
      else if LinesSorted and WasIn then
        Exit;
    end
    else if InSegment then begin
      with P^, LineOutPtr^ do begin
        Number := Line;
        CodeOfs := Ofst;
      end;
      Inc(NextLine);
      IncPtr(Pointer(LineOutPtr), SizeOf(LineOutRec));
    end;
    IncPtr(Pointer(P), SizeOf(LineRec));
  end;
  if NextLine > FirstLine then begin
    Correlations^[NextCorr].Count := NextLine-FirstLine;
    Inc(NextCorr);
  end;
end;

procedure WriteOutput;
var
  I           : Word;
  StartColumn : Word;
  StartPos    : LongInt;
begin
  NextSource := 1;
  NextCorr := 1;
  NextLine := 1;
  LineOutPtr := LinesOut;
  FilePtr := Lines;
  if LineOutCount > 0 then
    Status(CorrelatingLines);
  StartColumn := Column;

  for I := 1 to SegmentCount do begin
    if not LinesSorted and ShowStatus then
      Status(': segment ' + LongToStr(I) + ' of ' + LongToStr(SegmentCount));
    with Modules^[I], Segments^[I] do begin
      Name := SegName;
      Language := 0;
      Flags := 0;
      Symbols := 0;
      SymbolCount := 0;
      FirstSource := NextSource;
      FirstCorr := NextCorr;
      if Windows then
        CorrelateSegment(Start shr 16, I)
      else
        CorrelateSegment(Start shr 4, I);
      Sources := FirstSource;
      SourceCount := NextSource-FirstSource;
      Correlations := FirstCorr;
      CorrCount := NextCorr-FirstCorr;
    end;
    with Segs^[I], Segments^[I] do begin
      Module := I;
      CodeLen := Len;
      Scopes := 0;
      ScopeCount := 0;
      Correlations := FirstCorr;
      CorrCount := NextCorr-FirstCorr;
      if Windows then begin
        CodeSeg := Start shr 16;
        CodeOfs := Start and $FFFF;
      end
      else begin
        CodeSeg := Start shr 4;
        CodeOfs := Start and $F;
      end;
    end;
    { take the segment's number off the screen }
    if not LinesSorted and ShowStatus then
      while Column > StartColumn do begin
        Write(^H' '^H);
        Dec(Column);
      end;
  end;
  if LineOutCount > 0 then
    EndStatus;

  FillChar(Header, SizeOf(Header), 0);
  Header.Magic := $52FB;
  Header.Version := $208;
  Header.NamesSize := NamesSize;
  Header.Names := NameCount;
  Header.Types := 37;
  Header.Symbols := SymbolCount;
  Header.Globals := SymbolCount;
  Header.Modules := SegmentCount;
  Header.Lines := NextLine-1;
  Header.Sources := NextSource-1;
  Header.Segments := SegmentCount;
  Header.Correlations := NextCorr-1;
  Header.CaseSense := CaseSensitive;

  if Windows and not HasNbHeader then
    WriteBlock(NbHeader[1], 16);
  StartPos := FilePos(OutFile);
  Status(WritingDebug);
  WriteBlock(Header, SizeOf(Header));
  WriteBlock(Symbols^, LongInt(SymbolCount)*SizeOf(SymbolRec));
  WriteBlock(Modules^, LongInt(SegmentCount)*SizeOf(ModuleRec));
  WriteBlock(Sources^, LongInt(NextSource-1)*SizeOf(SourceRec));
  WriteBlock(LinesOut^, LongInt(NextLine-1)*SizeOf(LineOutRec));
  WriteBlock(Segs^, LongInt(SegmentCount)*SizeOf(SegRec));
  WriteBlock(Correlations^, LongInt(NextCorr-1)*SizeOf(CorrRec));
  WriteBlock(Types, SizeOf(Types));
  WriteBlock(ArrayType, SizeOf(ArrayType));
  WriteBlock(Names^, NamesSize);
  { bug: a .TDS file gets the header, but not the trailer that belongs to it }
  if Windows and not NewFile then begin
    WriteBlock(NbTrailer[1], 4);
    { the distance from the end of the file back to the header with 'NB02' }
    StartPos := FilePos(OutFile)-StartPos+20;
    WriteBlock(StartPos, 4);
  end;
  Close(OutFile);
  CheckIO(ClosingFile, IOResult);
  EndStatus;
end;

begin
  WriteTitle;
  GetOptions;
  InitNames;
  case FindMapStart of
    mkLink :
      begin
        ReadSegments;
        ReadPublics;
        ReadLines;
      end;
    mkPlink :
      ReadPlinkMap;
  end;
  SortFiles;
  AllocateOutput;
  OpenOutput;
  WriteOutput;
end.
