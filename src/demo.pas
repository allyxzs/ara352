unit Demo;

{ Demo deterministico do ARA 352 (valores conferidos nos testes). }

{$mode objfpc}{$H+}

interface

function Executar: String;
function FuncaoQ(Q, P: Double): Double;
function FuncaoP(Q, P: Double): Double;
function FuncaoH(Q, P: Double): Double;

implementation

uses
  SysUtils, Math, Formato, Matrizes, Simpletica;

function FuncaoQ(Q, P: Double): Double;
begin
  Result := Q + 0 * P;
end;

function FuncaoP(Q, P: Double): Double;
begin
  Result := P + 0 * Q;
end;

function FuncaoH(Q, P: Double): Double;
begin
  Result := EnergiaOscilador(Q, P, 1);
end;

function Executar: String;
var
  S: String;
  Rot, Cis, Aper, Contra: TMatriz2;
  Quadrado, Imagem: array[0..3] of TVetor2;
  I: Integer;
  E0: Double;
begin
  Rot := Rotacao(Pi / 3);
  Cis := Cisalhamento(2);
  Aper := Aperto(3);
  Contra := Matriz(2, 0, 0, 2);
  Quadrado[0] := Vetor(0, 0);
  Quadrado[1] := Vetor(1, 0);
  Quadrado[2] := Vetor(1, 1);
  Quadrado[3] := Vetor(0, 1);
  for I := 0 to 3 do
    Imagem[I] := Aplicar(Cis, Quadrado[I]);
  E0 := EnergiaOscilador(1, 0, 1);

  S := 'ARA 352 — Geometria Simplética em Pascal' + LineEnding;
  S := S + '"A área que se conserva."' + LineEnding;
  S := S + LineEnding;
  S := S + '== Forma simplética e matrizes ==' + LineEnding;
  S := S + '  omega(e_q, e_p) = ' + F6(Omega(Vetor(1, 0), Vetor(0, 1))) +
    '; omega(u,u) = ' + F6(Omega(Vetor(3, 4), Vetor(3, 4))) + LineEnding;
  S := S + '  rotação, cisalhamento e aperto são simpléticos (det = 1): ' +
    LowerCase(BoolToStr(EhSimpletica(Rot), True)) + ', ' +
    LowerCase(BoolToStr(EhSimpletica(Cis), True)) + ', ' +
    LowerCase(BoolToStr(EhSimpletica(Aper), True)) + LineEnding;
  S := S + '  dilatação 2I não é simplética (det = ' +
    F6(Determinante(Contra)) + '): ' +
    LowerCase(BoolToStr(EhSimpletica(Contra), True)) + LineEnding;
  S := S + LineEnding;
  S := S + '== Colchetes de Poisson ==' + LineEnding;
  S := S + '  {q,p} = ' + F6(Colchete(@FuncaoQ, @FuncaoP, 0.7, -1.2)) +
    '; {p,q} = ' + F6(Colchete(@FuncaoP, @FuncaoQ, 0.7, -1.2)) +
    '; {H,H} = ' + F6(Colchete(@FuncaoH, @FuncaoH, 1, 0.5)) + LineEnding;
  S := S + '  oscilador: campo em (1,0) = (' +
    F6(CampoOscilador(1, 0, 1).X) + ', ' + F6(CampoOscilador(1, 0, 1).Y) +
    '), energia = ' + F6(E0) + LineEnding;
  S := S + LineEnding;
  S := S + '== Fluxo e Liouville ==' + LineEnding;
  S := S + '  jacobiano do fluxo do oscilador em t=1.3: det = ' +
    F6(JacobianoFluxo(1.3)) + LineEnding;
  S := S + '  quadrado unitário sob cisalhamento: área ' +
    F6(Abs(AreaPoligono(Quadrado))) + ' -> ' +
    F6(Abs(AreaPoligono(Imagem))) + LineEnding;
  S := S + '  pêndulo: separatriz em q=0 tem p = ' +
    F6(Sqrt(2 * (1 + Cos(0)))) + ' (energia 1)' + LineEnding;
  S := S + LineEnding;
  S := S + '== Integradores ==' + LineEnding;
  S := S + '  leapfrog (h=0.1, 1000 passos): desvio máximo de energia = ' +
    F6(DesvioMaximoEnergia(True, 1, 0, 0.1, 1000)) + LineEnding;
  S := S + '  Euler    (h=0.1, 1000 passos): energia final = ' +
    F6(EnergiaAposPassos(False, 1, 0, 0.1, 1000)) +
    ' (inicial ' + F6(E0) + ')' + LineEnding;
  S := S + '  leapfrog do pêndulo (h=0.05, 20000 passos): energia = ' +
    F6(EnergiaPenduloApos(1, 0, 0.05, 20000)) +
    ' (inicial ' + F6(EnergiaPendulo(1, 0)) + ')' + LineEnding;
  S := S + LineEnding;
  S := S + '== Transformações canônicas ==' + LineEnding;
  S := S + '  troca (Q,P) = (p,-q) é simplética: ' +
    LowerCase(BoolToStr(EhSimpletica(TrocaCanonica), True)) + LineEnding;
  S := S + '  ação-ângulo do oscilador em (1,0), omega=2: I = ' +
    F6(Acao(1, 0, 2)) + ', ângulo = ' + F6(Angulo(1, 0, 2)) + LineEnding;
  Result := S;
end;

end.
