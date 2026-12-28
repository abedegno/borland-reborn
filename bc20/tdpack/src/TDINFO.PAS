{ TDINFO: the records of Turbo Debugger's symbols }

{ A name is its number in the list of names. Records are numbered from 1, and 0 means none. The
  parts of the file, in order: header, extension, symbols, modules, source files, line numbers,
  scopes, segments, correlations, types, members, the C++ parts, a block of data, names. }

{$A+,B-,D-,E-,F-,G-,I-,L-,N-,O-,R-,S-,V-,X-}

unit TdInfo;

interface

const
  DebugMagic = $52FB;

  { kinds of type }
  tidPString    = $03;
  tidSChar      = $04;          { signed char, int, long }
  tidSInt       = $05;
  tidSLong      = $06;
  tidUChar      = $08;          { unsigned char, int, long }
  tidUInt       = $09;
  tidULong      = $0A;
  tidPChar      = $0C;          { Pascal's Char }
  tidBcdCobol   = $14;
  tidNear       = $15;          { pointers: near, far, segment, near and far of the 80386 }
  tidFar        = $16;
  tidSeg        = $17;
  tidNear386    = $18;
  tidFar386     = $19;
  tidCArray     = $1A;
  tidLargeArray = $1B;
  tidPArray     = $1C;
  tidStruct     = $1E;
  tidUnion      = $1F;
  tidLargeStruct = $20;
  tidLargeUnion = $21;
  tidEnum       = $22;
  tidFunction   = $23;
  tidLabel      = $24;
  tidSet        = $25;
  tidBinaryFile = $27;
  tidPEnum      = $29;          { Pascal's enumeration }
  tidMethod     = $2C;          { a function with members, as those of an object }
  tidClass      = $2D;
  tid2E         = $2E;
  tidMemberPtr  = $33;
  tidNearRef    = $34;
  tidFarRef     = $35;

  { MemberRec.Kind }
  mkNewOffset = $40;            { not a member: Both is the offset of the next one. C++ structs end
                                  with such a record, with mkLast, and it has the size. }
  mkLast = $80;                 { the last member of the type }

type
  DebugHeader = record
    Magic         : Word;
    Version       : Word;
    NamesSize     : LongInt;
    Names         : Word;               { from here on, the number of records of each part }
    Types         : Word;
    Members       : Word;
    Symbols       : Word;
    Globals       : Word;
    Modules       : Word;
    Locals        : Word;
    Scopes        : Word;
    Lines         : Word;
    Sources       : Word;
    Segments      : Word;
    Correlations  : Word;
    Unused1       : array[1..11] of Byte;
    DataSize      : Word;               { bytes in the block of data before the names }
    Unused2       : Byte;
    ExtensionSize : Word;               { 0 if there is no DebugExtension after the header }
  end;

  { the numbers of records of the C++ parts. TDUMP names these parts, and the order is a guess. }
  DebugExtension = record
    Classes       : Word;
    Parents       : Word;
    GlobalClasses : Word;
    Overloads     : Word;
    ScopeClasses  : Word;
    ModuleClasses : Word;
    Coverage      : Word;
    NamesOfs      : LongInt;            { version 3: from the first symbol to the names }
    Unused        : array[1..14] of Byte;
  end;

  SymbolRec = record
    Name  : Word;
    Typ   : Word;
    Addr  : LongInt;
    Class : Byte;
  end;
  SymbolPtr = ^SymbolRec;

  ModuleRec = record
    Name : Word;
    Rest : array[1..14] of Byte;
  end;

  SourceRec = record
    Name : Word;
    Time : LongInt;
  end;

  { A type takes one record of 8 bytes or two. }
  TypeHalf = array[1..8] of Byte;

  TypeRec = record
    Id   : Byte;
    Name : Word;
    Size : Word;
    case Byte of
      0 : (Detail : Byte;               { a length, a digit count, near or far, ... }
           Base   : Word;               { the type that this one is made of }
           case Byte of
             0 : (Lower, Upper : LongInt);
             1 : (Index : Word);                    { type of the index }
             2 : (MethodMembers : Word);
             3 : (LowValue, HighValue : Word;
                  EnumMembers : Word));
      1 : (Unused  : Byte;
           Members : Word);             { the first member of a struct }
      2 : (SizeHigh  : Word;            { for more than 64 KB }
           LargeBase : Word);
      3 : (SizeHigh2    : Word;
           LargeMembers : Word);
  end;
  TypePtr = ^TypeRec;

  MemberRec = record
    Kind : Byte;                        { mkLast and others }
    case Byte of
      0 : (Name : Word;
           Typ  : Word);
      1 : (Both : LongInt);             { an enumeration has a value in place of the type }
  end;
  MemberPtr = ^MemberRec;

  ClassRec = record
    Unknown1 : array[1..4] of Byte;
    Members  : Word;
    Name     : Word;
    Unknown2 : array[1..3] of Byte;
  end;

const
  MaxVersion = 3;
  Versions : array[1..MaxVersion] of Integer = ($208, $209, $300);

  { the number of records of each kind of type }
  RecordsPerType : array[0..63] of Byte = (
    1, 1, 1, 1, 2, 2, 2, 1, 2, 2, 2, 1, 2, 1, 1, 1,     { 00h }
    1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 2, 1, 1, 1,     { 10h }
    2, 2, 2, 1, 1, 1, 1, 1, 1, 2, 1, 1, 2, 2, 1, 1,     { 20h }
    1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1);

implementation

end.
