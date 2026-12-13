unit Svg;

{ grafico.svg gerado a mao pelo codigo (deterministico, byte a
  byte): a esquerda o retrato de fase do pendulo com a separatriz;
  a direita um disco no espaco de fase do oscilador e sua imagem
  sob cisalhamento simpletico (area conservada, forma distorcida). }

{$mode objfpc}{$H+}

interface

function Grafico: String;

implementation

uses
  SysUtils, Math, Formato, Matrizes, Simpletica;

{ Painel esquerdo: q em [-3.4,3.4], p em [-2.6,2.6]. }
function Ex(Q: Double): Double;
begin
  Result := 40 + (Q + 3.4) / 6.8 * 320;
end;

function Ey(P: Double): Double;
begin
  Result := 380 - (P + 2.6) / 5.2 * 340;
end;

{ Painel direito: q,p em [-2.2,2.2]. }
function Dx(Q: Double): Double;
begin
  Result := 420 + (Q + 2.2) / 4.4 * 300;
end;

function Dy(P: Double): Double;
begin
  Result := 380 - (P + 2.2) / 4.4 * 340;
end;

function CurvaPendulo(Energia: Double; const Cor: String;
  Tracejado: Boolean): String;
var
  I: Integer;
  Q, Resto, P: Double;
  Cima, Baixo, Dash: String;
begin
  Cima := '';
  Baixo := '';
  for I := 0 to 68 do
  begin
    Q := -3.4 + 6.8 * I / 68;
    Resto := 2 * (Energia + Cos(Q));
    if Resto >= 0 then
    begin
      P := Sqrt(Resto);
      Cima := Cima + F2(Ex(Q)) + ',' + F2(Ey(P)) + ' ';
      Baixo := F2(Ex(Q)) + ',' + F2(Ey(-P)) + ' ' + Baixo;
    end;
  end;
  if Tracejado then
    Dash := ' stroke-dasharray="6 4"'
  else
    Dash := '';
  Result := '  <polyline points="' + Trim(Cima) + '" fill="none" stroke="' +
    Cor + '" stroke-width="2"' + Dash + '/>' + LineEnding +
    '  <polyline points="' + Trim(Baixo) + '" fill="none" stroke="' +
    Cor + '" stroke-width="2"' + Dash + '/>' + LineEnding;
end;

function Grafico: String;
var
  S, Circulo, Elipse: String;
  I: Integer;
  Teta: Double;
  Ponto, Imagem: TVetor2;
  Cisalha: TMatriz2;
begin
  S := '<svg xmlns="http://www.w3.org/2000/svg" width="760" height="420" viewBox="0 0 760 420">' + LineEnding;
  S := S + '  <rect width="760" height="420" fill="#0d1117"/>' + LineEnding;
  S := S + '  <text x="200" y="28" fill="#e6edf3" font-family="monospace" font-size="16" text-anchor="middle">pendulo: separatriz e orbitas</text>' + LineEnding;
  S := S + '  <text x="570" y="28" fill="#e6edf3" font-family="monospace" font-size="16" text-anchor="middle">cisalhamento: area conservada</text>' + LineEnding;
  { eixos do painel esquerdo }
  S := S + '  <line x1="' + F2(Ex(-3.4)) + '" y1="' + F2(Ey(0)) +
    '" x2="' + F2(Ex(3.4)) + '" y2="' + F2(Ey(0)) +
    '" stroke="#30363d" stroke-width="1"/>' + LineEnding;
  S := S + '  <line x1="' + F2(Ex(0)) + '" y1="' + F2(Ey(-2.6)) +
    '" x2="' + F2(Ex(0)) + '" y2="' + F2(Ey(2.6)) +
    '" stroke="#30363d" stroke-width="1"/>' + LineEnding;
  S := S + CurvaPendulo(-0.5, '#58a6ff', False);
  S := S + CurvaPendulo(0.5, '#58a6ff', False);
  S := S + CurvaPendulo(1.0, '#d29922', True);
  S := S + CurvaPendulo(1.8, '#3fb950', False);
  S := S + '  <text x="200" y="408" fill="#8b949e" font-family="monospace" font-size="13" text-anchor="middle">libracao dentro, rotacao fora</text>' + LineEnding;
  { painel direito: disco unitario e imagem por cisalhamento t=1 }
  S := S + '  <line x1="' + F2(Dx(-2.2)) + '" y1="' + F2(Dy(0)) +
    '" x2="' + F2(Dx(2.2)) + '" y2="' + F2(Dy(0)) +
    '" stroke="#30363d" stroke-width="1"/>' + LineEnding;
  S := S + '  <line x1="' + F2(Dx(0)) + '" y1="' + F2(Dy(-2.2)) +
    '" x2="' + F2(Dx(0)) + '" y2="' + F2(Dy(2.2)) +
    '" stroke="#30363d" stroke-width="1"/>' + LineEnding;
  Cisalha := Cisalhamento(1);
  Circulo := '';
  Elipse := '';
  for I := 0 to 64 do
  begin
    Teta := 2 * Pi * I / 64;
    Ponto := Vetor(Cos(Teta), Sin(Teta));
    Imagem := Aplicar(Cisalha, Ponto);
    Circulo := Circulo + F2(Dx(Ponto.X)) + ',' + F2(Dy(Ponto.Y)) + ' ';
    Elipse := Elipse + F2(Dx(Imagem.X)) + ',' + F2(Dy(Imagem.Y)) + ' ';
  end;
  S := S + '  <polygon points="' + Trim(Circulo) +
    '" fill="#1f6feb" fill-opacity="0.25" stroke="#58a6ff" stroke-width="2"/>' + LineEnding;
  S := S + '  <polygon points="' + Trim(Elipse) +
    '" fill="#3fb950" fill-opacity="0.20" stroke="#3fb950" stroke-width="2"/>' + LineEnding;
  S := S + '  <text x="570" y="408" fill="#8b949e" font-family="monospace" font-size="13" text-anchor="middle">disco vira elipse, area = pi</text>' + LineEnding;
  S := S + '</svg>' + LineEnding;
  Result := S;
end;

end.
