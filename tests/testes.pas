program Testes;

{ Testes do ARA 352 — harness próprio, sem framework externo.
  Valores conferidos à mão; tolerância padrão 1e-9 (colchetes
  numéricos 1e-6). }

{$mode objfpc}{$H+}

uses
  SysUtils, Classes, Math, Formato, Matrizes, Simpletica, Demo, Svg;

var
  Total: Integer = 0;
  Falhas: Integer = 0;

procedure Check(const Nome: String; Condicao: Boolean);
begin
  Inc(Total);
  if not Condicao then
  begin
    Inc(Falhas);
    WriteLn('FALHOU: ', Nome);
  end;
end;

procedure Aprox(const Nome: String; Obtido, Esperado: Double;
  Tol: Double = 1e-9);
begin
  Check(Nome + ' (obtido=' + F6(Obtido) + ', esperado=' + F6(Esperado) + ')',
    Abs(Obtido - Esperado) <= Tol);
end;

{ Funções para colchetes }
function FQ2(Q, P: Double): Double;
begin
  Result := Q * Q + 0 * P;
end;

function FP2(Q, P: Double): Double;
begin
  Result := P * P + 0 * Q;
end;

function FQP(Q, P: Double): Double;
begin
  Result := Q * P;
end;

function Lx(const X: array of Double): Double;
begin
  Result := X[1] * X[5] - X[2] * X[4];
end;

function Ly(const X: array of Double): Double;
begin
  Result := X[2] * X[3] - X[0] * X[5];
end;

function Lz(const X: array of Double): Double;
begin
  Result := X[0] * X[4] - X[1] * X[3];
end;

var
  J, M, N: TMatriz2;
  U, V: TVetor2;
  Quadrado, Imagem: array[0..3] of TVetor2;
  Disco, DiscoImagem: array[0..63] of TVetor2;
  I: Integer;
  X: array[0..5] of Double;
  TextoSvg, Demo1, Demo2: String;
  Arquivo: TStringList;
  Q, P: Double;

begin
  { ---------- matriz J e forma omega ---------- }
  J := MatrizJ;
  Check('J^2 = -I', Igual(Multiplicar(J, J), Matriz(-1, 0, 0, -1), Tol));
  Check('J^T = -J', Igual(Transposta(J), Matriz(0, -1, 1, 0), Tol));
  Aprox('det J = 1', Determinante(J), 1);
  Aprox('omega(e_q,e_p) = 1', Omega(Vetor(1, 0), Vetor(0, 1)), 1);
  Aprox('omega(e_p,e_q) = -1', Omega(Vetor(0, 1), Vetor(1, 0)), -1);
  U := Vetor(1, 2);
  V := Vetor(3, 4);
  Aprox('omega(u,v) = -2', Omega(U, V), -2);
  Aprox('omega antissimétrica', Omega(U, V), -Omega(V, U));
  Aprox('omega(u,u) = 0', Omega(U, U), 0);
  Aprox('omega bilinear', Omega(Somar(U, V), Vetor(1, 0)),
    Omega(U, Vetor(1, 0)) + Omega(V, Vetor(1, 0)));
  Check('omega não-degenerada: u != 0 tem parceiro',
    Abs(Omega(U, Vetor(0, 1))) > 0);

  { ---------- matrizes simpléticas ---------- }
  Check('identidade simplética', EhSimpletica(Identidade));
  Check('rotação pi/3 simplética', EhSimpletica(Rotacao(Pi / 3)));
  Check('rotação qualquer simplética', EhSimpletica(Rotacao(2.7)));
  Check('cisalhamento t=2 simplético', EhSimpletica(Cisalhamento(2)));
  Check('cisalhamento t=-0.5 simplético', EhSimpletica(Cisalhamento(-0.5)));
  Check('aperto lambda=3 simplético', EhSimpletica(Aperto(3)));
  Check('aperto lambda=0.25 simplético', EhSimpletica(Aperto(0.25)));
  Check('troca canônica simplética', EhSimpletica(TrocaCanonica));
  Check('dilatação 2I não simplética', not EhSimpletica(Matriz(2, 0, 0, 2)));
  Check('reflexão não simplética', not EhSimpletica(Matriz(1, 0, 0, -1)));
  Aprox('det cisalhamento = 1', Determinante(Cisalhamento(5)), 1);
  Aprox('det aperto = 1', Determinante(Aperto(7)), 1);
  Aprox('det rotação = 1', Determinante(Rotacao(1.1)), 1);
  M := Multiplicar(Cisalhamento(2), Aperto(3));
  Check('composição de simpléticas é simplética', EhSimpletica(M));
  Check('inversa de simplética é simplética', EhSimpletica(Inversa(M)));
  Check('M * M^-1 = I', Igual(Multiplicar(M, Inversa(M)), Identidade, Tol));
  N := Multiplicar(Rotacao(0.4), Cisalhamento(-1));
  Aprox('omega preservada por simplética',
    Omega(Aplicar(N, U), Aplicar(N, V)), Omega(U, V));
  Check('omega não preservada por dilatação',
    Abs(Omega(Aplicar(Matriz(2, 0, 0, 2), U),
      Aplicar(Matriz(2, 0, 0, 2), V)) - Omega(U, V)) > 1);

  { ---------- Hamiltoniano ---------- }
  Aprox('energia oscilador (1,0) = 1/2', EnergiaOscilador(1, 0, 1), 0.5);
  Aprox('energia oscilador (0,2) omega=1 = 2', EnergiaOscilador(0, 2, 1), 2);
  Aprox('energia oscilador omega=2 (1,0) = 2', EnergiaOscilador(1, 0, 2), 2);
  Aprox('campo oscilador q'' em (1,0) = 0', CampoOscilador(1, 0, 1).X, 0);
  Aprox('campo oscilador p'' em (1,0) = -1', CampoOscilador(1, 0, 1).Y, -1);
  Aprox('campo oscilador em (0,3): q'' = 3', CampoOscilador(0, 3, 1).X, 3);
  Aprox('energia pêndulo (0,0) = -1', EnergiaPendulo(0, 0), -1);
  Aprox('energia pêndulo (pi,0) = 1 (separatriz)', EnergiaPendulo(Pi, 0), 1);
  Aprox('separatriz p em q=0 = 2', Sqrt(2 * (1 + Cos(0))), 2);

  { ---------- colchetes de Poisson ---------- }
  Aprox('{q,p} = 1', Colchete(@FuncaoQ, @FuncaoP, 0.7, -1.2), 1, 1e-6);
  Aprox('{p,q} = -1', Colchete(@FuncaoP, @FuncaoQ, 0.7, -1.2), -1, 1e-6);
  Aprox('{q,q} = 0', Colchete(@FuncaoQ, @FuncaoQ, 1, 2), 0, 1e-6);
  Aprox('{H,H} = 0', Colchete(@FuncaoH, @FuncaoH, 1, 0.5), 0, 1e-6);
  Aprox('{q^2,p^2} = 4qp', Colchete(@FQ2, @FP2, 0.5, 2), 4, 1e-6);
  Aprox('{qp,q} = -q', Colchete(@FQP, @FuncaoQ, 3, 2), -3, 1e-6);
  Aprox('{qp,p} = p', Colchete(@FQP, @FuncaoP, 3, 2), 2, 1e-6);
  { Leibniz: {q^2, p} = 2q {q,p} }
  Aprox('Leibniz {q^2,p} = 2q', Colchete(@FQ2, @FuncaoP, 1.5, 0), 3, 1e-6);
  { valores conferidos a mao: 4qp - 2p^2 - 2q^2 em (0.5,2) = -4.5 }
  Aprox('colchetes somados (valores a mao)',
    Colchete(@FQ2, @FP2, 0.5, 2) + Colchete(@FP2, @FQP, 0.5, 2) +
    Colchete(@FQP, @FQ2, 0.5, 2), -4.5, 1e-5);
  { momento angular: {Lx,Ly} = Lz }
  X[0] := 1; X[1] := 2; X[2] := 3;
  X[3] := 0.5; X[4] := -1; X[5] := 2;
  Aprox('{Lx,Ly} = Lz', Colchete6(@Lx, @Ly, X), Lz(X), 1e-6);
  Aprox('{Ly,Lz} = Lx', Colchete6(@Ly, @Lz, X), Lx(X), 1e-6);
  Aprox('{Lz,Lx} = Ly', Colchete6(@Lz, @Lx, X), Ly(X), 1e-6);
  Aprox('Lz no ponto = -2', Lz(X), -2);

  { ---------- fluxo e Liouville ---------- }
  Aprox('fluxo (1,0) t=pi/2: q = 0', FluxoOscilador(1, 0, Pi / 2).X, 0);
  Aprox('fluxo (1,0) t=pi/2: p = -1', FluxoOscilador(1, 0, Pi / 2).Y, -1);
  Aprox('fluxo (1,0) t=2pi volta', FluxoOscilador(1, 0, 2 * Pi).X, 1);
  Aprox('fluxo preserva energia',
    EnergiaOscilador(FluxoOscilador(1, 2, 0.9).X,
      FluxoOscilador(1, 2, 0.9).Y, 1), EnergiaOscilador(1, 2, 1));
  Aprox('jacobiano do fluxo t=1.3 det = 1', JacobianoFluxo(1.3), 1, 1e-6);
  Aprox('jacobiano do fluxo t=-2 det = 1', JacobianoFluxo(-2), 1, 1e-6);
  Quadrado[0] := Vetor(0, 0);
  Quadrado[1] := Vetor(1, 0);
  Quadrado[2] := Vetor(1, 1);
  Quadrado[3] := Vetor(0, 1);
  for I := 0 to 3 do
    Imagem[I] := Aplicar(Cisalhamento(2), Quadrado[I]);
  Aprox('área quadrado = 1', Abs(AreaPoligono(Quadrado)), 1);
  Aprox('área sob cisalhamento = 1', Abs(AreaPoligono(Imagem)), 1);
  for I := 0 to 63 do
  begin
    Disco[I] := Vetor(Cos(2 * Pi * I / 64), Sin(2 * Pi * I / 64));
    DiscoImagem[I] := Aplicar(Cisalhamento(1), Disco[I]);
  end;
  Aprox('área disco (64-gono) ~ pi', Abs(AreaPoligono(Disco)), Pi, 0.01);
  Aprox('área disco cisalhado = área disco',
    Abs(AreaPoligono(DiscoImagem)), Abs(AreaPoligono(Disco)), 1e-9);

  { ---------- integradores ---------- }
  Check('leapfrog desvio de energia pequeno (h=0.1, 10000)',
    DesvioMaximoEnergia(True, 1, 0, 0.1, 10000) < 0.01);
  Check('Euler energia explode (h=0.1, 1000)',
    EnergiaAposPassos(False, 1, 0, 0.1, 1000) > 100);
  Check('leapfrog energia final perto de 1/2',
    Abs(EnergiaAposPassos(True, 1, 0, 0.1, 10000) - 0.5) < 0.01);
  Q := 1; P := 0;
  PassoLeapfrog(Q, P, 0.1);
  Aprox('um passo leapfrog q', Q, 0.995);
  Aprox('um passo leapfrog p', P, -0.09975);
  Q := 1; P := 0;
  PassoEuler(Q, P, 0.1);
  Aprox('um passo Euler q = 1', Q, 1);
  Aprox('um passo Euler p = -0.1', P, -0.1);
  Check('leapfrog pêndulo conserva energia (h=0.05, 20000)',
    Abs(EnergiaPenduloApos(1, 0, 0.05, 20000) - EnergiaPendulo(1, 0)) < 0.01);
  Check('leapfrog reversível no oscilador',
    Abs(EnergiaAposPassos(True, 1, 0, -0.1, 100) - 0.5) < 0.01);

  { ---------- ação-ângulo ---------- }
  Aprox('ação (1,0) omega=2: I = 1', Acao(1, 0, 2), 1);
  Aprox('ação (0,2) omega=2: I = 1', Acao(0, 2, 2), 1);
  Aprox('ângulo (1,0) = 0', Angulo(1, 0, 2), 0);
  Aprox('ângulo (0,2) omega=2 = -pi/2', Angulo(0, 2, 2), -Pi / 2);
  Aprox('I = E/omega', Acao(3, 4, 2), EnergiaOscilador(3, 4, 2) / 2);

  { ---------- grafico e demo ---------- }
  TextoSvg := Grafico;
  Check('grafico termina com quebra de linha',
    Copy(TextoSvg, Length(TextoSvg), 1) = #10);
  Check('grafico determinístico', TextoSvg = Grafico);
  Check('assets/grafico.svg existe', FileExists('assets/grafico.svg'));
  if FileExists('assets/grafico.svg') then
  begin
    Arquivo := TStringList.Create;
    try
      Arquivo.LoadFromFile('assets/grafico.svg');
      Check('assets/grafico.svg confere com o gerador',
        Arquivo.Text = TextoSvg);
    finally
      Arquivo.Free;
    end;
  end;
  Demo1 := Demo.Executar;
  Demo2 := Demo.Executar;
  Check('demo determinístico', Demo1 = Demo2);
  Check('demo menciona ARA 352', Pos('ARA 352', Demo1) > 0);
  Check('demo menciona leapfrog', Pos('leapfrog', Demo1) > 0);

  WriteLn(Total - Falhas, '/', Total, ' testes passaram');
  if Falhas > 0 then
    Halt(1);
end.
