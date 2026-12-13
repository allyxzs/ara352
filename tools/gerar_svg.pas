program GerarSvg;

{ Linguagem principal: Pascal.
  Regenera assets/grafico.svg a partir do codigo.
  Rode com `make grafico`; o CI regenera e confere com git diff. }

{$mode objfpc}{$H+}

uses
  SysUtils, Classes, Svg;

var
  Arquivo: TStringList;
begin
  ForceDirectories('assets');
  Arquivo := TStringList.Create;
  try
    Arquivo.Text := Grafico;
    Arquivo.SaveToFile('assets/grafico.svg');
  finally
    Arquivo.Free;
  end;
  WriteLn('assets/grafico.svg regenerado.');
end.
