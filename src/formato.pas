unit Formato;

{ Formatacao deterministica com ponto decimal (Locale POSIX). }

{$mode objfpc}{$H+}

interface

function F6(V: Double): String;
function F2(V: Double): String;

implementation

uses
  SysUtils;

function F6(V: Double): String;
begin
  if V = 0 then
    V := 0;
  Result := FormatFloat('0.000000', V);
  if Result = '-0.000000' then
    Result := '0.000000';
end;

function F2(V: Double): String;
begin
  if V = 0 then
    V := 0;
  Result := FormatFloat('0.00', V);
  if Result = '-0.00' then
    Result := '0.00';
end;

initialization
  DefaultFormatSettings.DecimalSeparator := '.';
  DefaultFormatSettings.ThousandSeparator := #0;
end.
