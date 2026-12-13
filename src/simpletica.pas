unit Simpletica;

{ Geometria simpletica de um grau de liberdade (e colchetes em
  R^6 para o momento angular): forma omega = dq ^ dp, matriz J,
  matrizes simpleticas, Hamiltoniano, colchetes de Poisson, fluxo
  que preserva area (Liouville), integradores leapfrog vs Euler e
  coordenadas acao-angulo. Double, tolerancia padrao 1e-9. }

{$mode objfpc}{$H+}

interface

uses
  Matrizes;

const
  Tol = 1e-9;

type
  { Funcao no espaco de fase (q,p). }
  TFuncao2 = function(Q, P: Double): Double;
  { Funcao em R^6: (q1,q2,q3,p1,p2,p3). }
  TFuncao6 = function(const X: array of Double): Double;

{ Matriz J = [[0,1],[-1,0]]: J^2 = -I, J^T = -J. }
function MatrizJ: TMatriz2;
{ Forma simpletica omega(u,v) = u^T J v. }
function Omega(const U, V: TVetor2): Double;
{ M simpletica sse M^T J M = J (em 2D equivale a det M = 1). }
function EhSimpletica(const M: TMatriz2): Boolean;
function Cisalhamento(T: Double): TMatriz2; { q' = q + t p, p' = p }
function Aperto(Lambda: Double): TMatriz2; { q' = lambda q, p' = p/lambda }
function TrocaCanonica: TMatriz2; { (Q,P) = (p,-q) }

{ Hamiltoniano do oscilador: H = (p^2 + omega^2 q^2)/2. }
function EnergiaOscilador(Q, P, OmegaFreq: Double): Double;
{ Campo hamiltoniano X_H = J grad H do oscilador. }
function CampoOscilador(Q, P, OmegaFreq: Double): TVetor2;
{ Hamiltoniano do pendulo: H = p^2/2 - cos q. }
function EnergiaPendulo(Q, P: Double): Double;

{ Colchete de Poisson {f,g} = f_q g_p - f_p g_q (gradiente numerico). }
function Colchete(F, G: TFuncao2; Q, P: Double): Double;
{ Colchete em R^6: soma_i f_qi g_pi - f_pi g_qi. }
function Colchete6(F, G: TFuncao6; const X: array of Double): Double;

{ Fluxo exato do oscilador (omega=1) no tempo T: rotacao. }
function FluxoOscilador(Q, P, T: Double): TVetor2;
{ Determinante do jacobiano numerico de um mapa (q,p)->(q',p'). }
function JacobianoFluxo(T: Double): Double;
{ Area de um poligono (cadarco, com sinal). }
function AreaPoligono(const Pontos: array of TVetor2): Double;

{ Um passo leapfrog (Stormer-Verlet) do oscilador omega=1. }
procedure PassoLeapfrog(var Q, P: Double; H: Double);
{ Um passo de Euler explicito do oscilador omega=1. }
procedure PassoEuler(var Q, P: Double; H: Double);
{ Energia apos N passos; Simpletico=True usa leapfrog. }
function EnergiaAposPassos(Simpletico: Boolean; Q, P, H: Double;
  N: Integer): Double;
{ Maior desvio de energia ao longo de N passos. }
function DesvioMaximoEnergia(Simpletico: Boolean; Q, P, H: Double;
  N: Integer): Double;
{ Leapfrog do pendulo: devolve energia apos N passos. }
function EnergiaPenduloApos(Q, P, H: Double; N: Integer): Double;

{ Acao I = E/omega e angulo do oscilador. }
function Acao(Q, P, OmegaFreq: Double): Double;
function Angulo(Q, P, OmegaFreq: Double): Double;

implementation

uses
  Math;

function MatrizJ: TMatriz2;
begin
  Result := Matriz(0, 1, -1, 0);
end;

function Omega(const U, V: TVetor2): Double;
begin
  Result := U.X * V.Y - U.Y * V.X;
end;

function EhSimpletica(const M: TMatriz2): Boolean;
var
  Produto: TMatriz2;
begin
  Produto := Multiplicar(Transposta(M), Multiplicar(MatrizJ, M));
  Result := Igual(Produto, MatrizJ, 1e-9);
end;

function Cisalhamento(T: Double): TMatriz2;
begin
  Result := Matriz(1, T, 0, 1);
end;

function Aperto(Lambda: Double): TMatriz2;
begin
  Result := Matriz(Lambda, 0, 0, 1 / Lambda);
end;

function TrocaCanonica: TMatriz2;
begin
  Result := Matriz(0, 1, -1, 0);
end;

function EnergiaOscilador(Q, P, OmegaFreq: Double): Double;
begin
  Result := (P * P + OmegaFreq * OmegaFreq * Q * Q) / 2;
end;

function CampoOscilador(Q, P, OmegaFreq: Double): TVetor2;
begin
  { q' = dH/dp = p; p' = -dH/dq = -omega^2 q }
  Result := Vetor(P, -OmegaFreq * OmegaFreq * Q);
end;

function EnergiaPendulo(Q, P: Double): Double;
begin
  Result := P * P / 2 - Cos(Q);
end;

function Colchete(F, G: TFuncao2; Q, P: Double): Double;
const
  H = 1e-6;
var
  Fq, Fp, Gq, Gp: Double;
begin
  Fq := (F(Q + H, P) - F(Q - H, P)) / (2 * H);
  Fp := (F(Q, P + H) - F(Q, P - H)) / (2 * H);
  Gq := (G(Q + H, P) - G(Q - H, P)) / (2 * H);
  Gp := (G(Q, P + H) - G(Q, P - H)) / (2 * H);
  Result := Fq * Gp - Fp * Gq;
end;

function Colchete6(F, G: TFuncao6; const X: array of Double): Double;
const
  H = 1e-6;
var
  I: Integer;
  Mais, Menos: array[0..5] of Double;
  Df, Dg: array[0..5] of Double;
begin
  for I := 0 to 5 do
  begin
    Move(X[0], Mais[0], 6 * SizeOf(Double));
    Move(X[0], Menos[0], 6 * SizeOf(Double));
    Mais[I] := Mais[I] + H;
    Menos[I] := Menos[I] - H;
    Df[I] := (F(Mais) - F(Menos)) / (2 * H);
    Dg[I] := (G(Mais) - G(Menos)) / (2 * H);
  end;
  Result := 0;
  for I := 0 to 2 do
    Result := Result + Df[I] * Dg[I + 3] - Df[I + 3] * Dg[I];
end;

function FluxoOscilador(Q, P, T: Double): TVetor2;
begin
  Result := Vetor(Q * Cos(T) + P * Sin(T), -Q * Sin(T) + P * Cos(T));
end;

function JacobianoFluxo(T: Double): Double;
const
  H = 1e-6;
var
  A, B, C, D: TVetor2;
  J: TMatriz2;
begin
  A := FluxoOscilador(H, 0, T);
  B := FluxoOscilador(-H, 0, T);
  C := FluxoOscilador(0, H, T);
  D := FluxoOscilador(0, -H, T);
  J := Matriz((A.X - B.X) / (2 * H), (C.X - D.X) / (2 * H),
    (A.Y - B.Y) / (2 * H), (C.Y - D.Y) / (2 * H));
  Result := Determinante(J);
end;

function AreaPoligono(const Pontos: array of TVetor2): Double;
var
  I, N: Integer;
  S: Double;
begin
  N := Length(Pontos);
  S := 0;
  for I := 0 to N - 1 do
    S := S + Pontos[I].X * Pontos[(I + 1) mod N].Y -
      Pontos[(I + 1) mod N].X * Pontos[I].Y;
  Result := S / 2;
end;

procedure PassoLeapfrog(var Q, P: Double; H: Double);
begin
  P := P - (H / 2) * Q;
  Q := Q + H * P;
  P := P - (H / 2) * Q;
end;

procedure PassoEuler(var Q, P: Double; H: Double);
var
  Qnovo: Double;
begin
  Qnovo := Q + H * P;
  P := P - H * Q;
  Q := Qnovo;
end;

function EnergiaAposPassos(Simpletico: Boolean; Q, P, H: Double;
  N: Integer): Double;
var
  I: Integer;
begin
  for I := 1 to N do
    if Simpletico then
      PassoLeapfrog(Q, P, H)
    else
      PassoEuler(Q, P, H);
  Result := EnergiaOscilador(Q, P, 1);
end;

function DesvioMaximoEnergia(Simpletico: Boolean; Q, P, H: Double;
  N: Integer): Double;
var
  I: Integer;
  E0, Desvio: Double;
begin
  E0 := EnergiaOscilador(Q, P, 1);
  Result := 0;
  for I := 1 to N do
  begin
    if Simpletico then
      PassoLeapfrog(Q, P, H)
    else
      PassoEuler(Q, P, H);
    Desvio := Abs(EnergiaOscilador(Q, P, 1) - E0);
    if Desvio > Result then
      Result := Desvio;
  end;
end;

function EnergiaPenduloApos(Q, P, H: Double; N: Integer): Double;
var
  I: Integer;
begin
  for I := 1 to N do
  begin
    P := P - (H / 2) * Sin(Q);
    Q := Q + H * P;
    P := P - (H / 2) * Sin(Q);
  end;
  Result := EnergiaPendulo(Q, P);
end;

function Acao(Q, P, OmegaFreq: Double): Double;
begin
  Result := EnergiaOscilador(Q, P, OmegaFreq) / OmegaFreq;
end;

function Angulo(Q, P, OmegaFreq: Double): Double;
begin
  { q = sqrt(2I/omega) cos(teta), p = -sqrt(2I omega) sin(teta) }
  Result := ArcTan2(-P / OmegaFreq, Q);
end;

end.
