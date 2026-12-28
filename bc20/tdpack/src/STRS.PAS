{ STRS: strings and file names. TDMAP has an older or younger copy of this unit, with other routines
  in assembler. }

{$A+,B-,D-,E-,F-,G-,I-,L-,N-,O-,R-,S+,V-,X-}

unit Strs;

interface

type
  { what the two compare functions give }
  Comparison = (cmLess, cmEqual, cmGreater);

{ Name with the extension, if it has none }
function DefaultExtension(Name, Ext : string) : string;

{ Name with the extension in place of its own }
function ForceExtension(Name, Ext : string) : string;

function JustExtension(Name : string) : string;

{ Name without the drive and the directories }
function JustFilename(Name : string) : string;

{ Name with every part of the path cut to eight characters and an extension of three, as DOS does }
function CleanPath(Name : string) : string;

{ two strings that end with a zero }
function CompareNames(var A, B) : Comparison;

function StUpcase(S : string) : string;

{ two blocks of memory }
function CompareBlocks(var A, B; Size : Word) : Comparison;

implementation

const
  { the length byte of an empty string is a zero, and it ends the search }
  PathChars : set of Char = [#0, ':', '\'];

{$L STRASM}
function CompareNames(var A, B) : Comparison; external;
function StUpcase(S : string) : string; external;
function CompareBlocks(var A, B; Size : Word) : Comparison; external;

{ whether the file name has an extension, and the place of its dot }
function HasExtension(Name : string; var Dot : Word) : Boolean;
var
  I : Word;
begin
  Dot := 0;
  for I := Length(Name) downto 1 do
    if (Name[I] = '.') and (Dot = 0) then
      Dot := I;
  HasExtension := (Dot > 0) and (Pos('\', Copy(Name, Dot+1, 64)) = 0);
end;

function DefaultExtension(Name, Ext : string) : string;
var
  Dot : Word;
begin
  if HasExtension(Name, Dot) then
    DefaultExtension := Name
  else
    DefaultExtension := Name + '.' + Ext;
end;

function ForceExtension(Name, Ext : string) : string;
var
  Dot : Word;
begin
  if HasExtension(Name, Dot) then
    ForceExtension := Copy(Name, 1, Dot) + Ext
  else
    ForceExtension := Name + '.' + Ext;
end;

function JustExtension(Name : string) : string;
var
  Dot : Word;
begin
  if HasExtension(Name, Dot) then
    JustExtension := Copy(Name, Dot+1, 3)
  else
    JustExtension := '';
end;

function JustFilename(Name : string) : string;
var
  I : Word;
begin
  I := Length(Name) + 1;
  repeat
    Dec(I);
  until (Name[I] in PathChars) or (I = 0);
  JustFilename := Copy(Name, I+1, 64);
end;

{ a file name of 8.3 characters }
function ShortName(Name : string) : string;
var
  Dot : Word;
  Len : Word;
begin
  if HasExtension(Name, Dot) then begin
    Len := Dot - 1;
    if Len > 8 then
      Len := 8;
    ShortName := Copy(Name, 1, Len) + Copy(Name, Dot, 4);
  end
  else
    ShortName := Copy(Name, 1, 8);
end;

function CleanPath(Name : string) : string;
var
  I : Word;
  Path : string;
begin
  Path := '';
  I := Length(Name) + 1;
  repeat
    repeat
      Dec(I);
    until (Name[I] in PathChars) or (I = 0);
    Path := ShortName(Copy(Name, I+1, 64)) + Path;
    if I > 0 then begin
      Path := Name[I] + Path;
      Delete(Name, I, 255);
    end;
  until I <= 0;
  CleanPath := Path;
end;

end.
