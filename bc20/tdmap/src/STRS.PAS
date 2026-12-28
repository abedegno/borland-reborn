{ STRS: strings and file names }

{$A+,B-,D-,E-,F-,G-,I-,L-,N-,O-,R-,S-,V-,X-}

unit Strs;

interface

function LongToStr(L : LongInt) : string;

{ Name with the extension, if it has none }
function DefaultExtension(Name, Ext : string) : string;

{ Name with the extension in place of its own }
function ForceExtension(Name, Ext : string) : string;

function JustExtension(Name : string) : string;

function StUpcase(S : string) : string;
function StLocase(S : string) : string;

{ S without the blanks at both ends }
function Trim(S : string) : string;

implementation

{$L STRASM}
function StUpcase(S : string) : string; external;
function StLocase(S : string) : string; external;
function Trim(S : string) : string; external;

function LongToStr(L : LongInt) : string;
var
  S : string;
begin
  Str(L, S);
  LongToStr := S;
end;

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

end.
