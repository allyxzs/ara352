unit Json;

{ JSON montado a mao, deterministico. }

{$mode objfpc}{$H+}

interface

function Numero(V: Double): String;
function Texto(const S: String): String;
function Logico(B: Boolean): String;

implementation

uses
  Formato, SysUtils;

function Numero(V: Double): String;
begin
  Result := F6(V);
end;

function Texto(const S: String): String;
var
  I: Integer;
begin
  Result := '"';
  for I := 1 to Length(S) do
    if S[I] = '"' then
      Result := Result + '\"'
    else if S[I] = '\' then
      Result := Result + '\\'
    else
      Result := Result + S[I];
  Result := Result + '"';
end;

function Logico(B: Boolean): String;
begin
  if B then
    Result := 'true'
  else
    Result := 'false';
end;

end.
