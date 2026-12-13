unit Matrizes;

{ Vetores e matrizes 2x2 em double: a algebra linear minima do
  espaco de fase (q,p) de um grau de liberdade. }

{$mode objfpc}{$H+}

interface

type
  TVetor2 = record
    X, Y: Double;
  end;

  TMatriz2 = record
    A, B, C, D: Double; { [[A,B],[C,D]] }
  end;

function Vetor(X, Y: Double): TVetor2;
function Matriz(A, B, C, D: Double): TMatriz2;
function Identidade: TMatriz2;
function Somar(const U, V: TVetor2): TVetor2;
function Escalar(T: Double; const U: TVetor2): TVetor2;
function ProdutoInterno(const U, V: TVetor2): Double;
function Norma(const U: TVetor2): Double;
function Aplicar(const M: TMatriz2; const U: TVetor2): TVetor2;
function Multiplicar(const M, N: TMatriz2): TMatriz2;
function Transposta(const M: TMatriz2): TMatriz2;
function Determinante(const M: TMatriz2): Double;
function Inversa(const M: TMatriz2): TMatriz2;
function Igual(const M, N: TMatriz2; Tol: Double): Boolean;
function Rotacao(Teta: Double): TMatriz2;

implementation

function Vetor(X, Y: Double): TVetor2;
begin
  Result.X := X;
  Result.Y := Y;
end;

function Matriz(A, B, C, D: Double): TMatriz2;
begin
  Result.A := A;
  Result.B := B;
  Result.C := C;
  Result.D := D;
end;

function Identidade: TMatriz2;
begin
  Result := Matriz(1, 0, 0, 1);
end;

function Somar(const U, V: TVetor2): TVetor2;
begin
  Result := Vetor(U.X + V.X, U.Y + V.Y);
end;

function Escalar(T: Double; const U: TVetor2): TVetor2;
begin
  Result := Vetor(T * U.X, T * U.Y);
end;

function ProdutoInterno(const U, V: TVetor2): Double;
begin
  Result := U.X * V.X + U.Y * V.Y;
end;

function Norma(const U: TVetor2): Double;
begin
  Result := Sqrt(ProdutoInterno(U, U));
end;

function Aplicar(const M: TMatriz2; const U: TVetor2): TVetor2;
begin
  Result := Vetor(M.A * U.X + M.B * U.Y, M.C * U.X + M.D * U.Y);
end;

function Multiplicar(const M, N: TMatriz2): TMatriz2;
begin
  Result := Matriz(
    M.A * N.A + M.B * N.C, M.A * N.B + M.B * N.D,
    M.C * N.A + M.D * N.C, M.C * N.B + M.D * N.D);
end;

function Transposta(const M: TMatriz2): TMatriz2;
begin
  Result := Matriz(M.A, M.C, M.B, M.D);
end;

function Determinante(const M: TMatriz2): Double;
begin
  Result := M.A * M.D - M.B * M.C;
end;

function Inversa(const M: TMatriz2): TMatriz2;
var
  Det: Double;
begin
  Det := Determinante(M);
  Result := Matriz(M.D / Det, -M.B / Det, -M.C / Det, M.A / Det);
end;

function Igual(const M, N: TMatriz2; Tol: Double): Boolean;
begin
  Result := (Abs(M.A - N.A) <= Tol) and (Abs(M.B - N.B) <= Tol) and
    (Abs(M.C - N.C) <= Tol) and (Abs(M.D - N.D) <= Tol);
end;

function Rotacao(Teta: Double): TMatriz2;
begin
  Result := Matriz(Cos(Teta), -Sin(Teta), Sin(Teta), Cos(Teta));
end;

end.
