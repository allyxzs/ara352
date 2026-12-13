unit Cli;

{ Interface de linha de comando do ARA 352. }

{$mode objfpc}{$H+}

interface

function Executar: Integer;

implementation

uses
  SysUtils, Math, Formato, Matrizes, Simpletica, Demo, Web;

const
  Versao = 'ARA 352 1.0.0';

function Ajuda: String;
begin
  Result := 'Uso: ara352 <comando> [argumentos]' + LineEnding +
    LineEnding +
    'Comandos:' + LineEnding +
    '  --version            mostra a versão' + LineEnding +
    '  demo                 demonstração completa e determinística' + LineEnding +
    '  forma                forma simplética e matrizes simpléticas' + LineEnding +
    '  poisson              colchetes de Poisson {q,p} e {H,H}' + LineEnding +
    '  fluxo                fluxo hamiltoniano e área (Liouville)' + LineEnding +
    '  integrador           leapfrog simplético vs Euler' + LineEnding +
    '  canonica             troca canônica e ação-ângulo' + LineEnding +
    '  serve [--port N]     servidor web local (padrão 3520, só 127.0.0.1)' + LineEnding +
    '  ajuda                esta ajuda' + LineEnding;
end;

function SimNao(B: Boolean): String;
begin
  Result := LowerCase(BoolToStr(B, True));
end;

function Forma: Integer;
begin
  WriteLn('Forma simplética omega = dq ^ dp, J = [[0,1],[-1,0]]');
  WriteLn('  omega(e_q,e_p) = ', F6(Omega(Vetor(1, 0), Vetor(0, 1))));
  WriteLn('  omega(u,v) = -omega(v,u): ',
    F6(Omega(Vetor(1, 2), Vetor(3, 4))), ' = ',
    F6(-Omega(Vetor(3, 4), Vetor(1, 2))));
  WriteLn('  rotação pi/3 simplética: ', SimNao(EhSimpletica(Rotacao(Pi / 3))));
  WriteLn('  cisalhamento t=2 simplético: ', SimNao(EhSimpletica(Cisalhamento(2))));
  WriteLn('  aperto lambda=3 simplético: ', SimNao(EhSimpletica(Aperto(3))));
  WriteLn('  dilatação 2I simplética: ', SimNao(EhSimpletica(Matriz(2, 0, 0, 2))),
    ' (det = ', F6(Determinante(Matriz(2, 0, 0, 2))), ')');
  Result := 0;
end;

function Poisson: Integer;
begin
  WriteLn('Colchetes de Poisson {f,g} = f_q g_p - f_p g_q');
  WriteLn('  {q,p} = ', F6(Colchete(@FuncaoQ, @FuncaoP, 0.7, -1.2)));
  WriteLn('  {p,q} = ', F6(Colchete(@FuncaoP, @FuncaoQ, 0.7, -1.2)));
  WriteLn('  {H,H} = ', F6(Colchete(@FuncaoH, @FuncaoH, 1, 0.5)),
    ' (energia se conserva)');
  Result := 0;
end;

function Fluxo: Integer;
var
  Quadrado, Imagem: array[0..3] of TVetor2;
  I: Integer;
begin
  Quadrado[0] := Vetor(0, 0);
  Quadrado[1] := Vetor(1, 0);
  Quadrado[2] := Vetor(1, 1);
  Quadrado[3] := Vetor(0, 1);
  for I := 0 to 3 do
    Imagem[I] := Aplicar(Cisalhamento(2), Quadrado[I]);
  WriteLn('Fluxo hamiltoniano preserva área (Liouville)');
  WriteLn('  jacobiano do oscilador em t=1.3: det = ', F6(JacobianoFluxo(1.3)));
  WriteLn('  quadrado sob cisalhamento: área ',
    F6(Abs(AreaPoligono(Quadrado))), ' -> ', F6(Abs(AreaPoligono(Imagem))));
  WriteLn('  fluxo do oscilador (1,0) em t=pi/2: (',
    F6(FluxoOscilador(1, 0, Pi / 2).X), ', ',
    F6(FluxoOscilador(1, 0, Pi / 2).Y), ')');
  Result := 0;
end;

function Integrador: Integer;
begin
  WriteLn('Oscilador omega=1, (q,p)=(1,0), h=0.1, 1000 passos');
  WriteLn('  energia inicial = ', F6(EnergiaOscilador(1, 0, 1)));
  WriteLn('  leapfrog: desvio máximo = ',
    F6(DesvioMaximoEnergia(True, 1, 0, 0.1, 1000)));
  WriteLn('  Euler: energia final = ',
    F6(EnergiaAposPassos(False, 1, 0, 0.1, 1000)));
  WriteLn('Pêndulo leapfrog h=0.05, 20000 passos: energia ',
    F6(EnergiaPendulo(1, 0)), ' -> ', F6(EnergiaPenduloApos(1, 0, 0.05, 20000)));
  Result := 0;
end;

function Canonica: Integer;
begin
  WriteLn('Transformações canônicas preservam omega');
  WriteLn('  troca (Q,P) = (p,-q) simplética: ', SimNao(EhSimpletica(TrocaCanonica)));
  WriteLn('  ação-ângulo em (1,0), omega=2: I = ', F6(Acao(1, 0, 2)),
    ', ângulo = ', F6(Angulo(1, 0, 2)));
  WriteLn('  ação-ângulo em (0,2), omega=2: I = ', F6(Acao(0, 2, 2)),
    ', ângulo = ', F6(Angulo(0, 2, 2)));
  Result := 0;
end;

function Serve: Integer;
var
  Porta, I, Codigo: Integer;
begin
  Porta := 3520;
  I := 2;
  while I <= ParamCount do
  begin
    if (ParamStr(I) = '--port') and (I < ParamCount) then
    begin
      Val(ParamStr(I + 1), Porta, Codigo);
      if Codigo <> 0 then
      begin
        WriteLn(StdErr, 'Porta inválida: ', ParamStr(I + 1));
        Exit(1);
      end;
      I := I + 2;
    end
    else
    begin
      WriteLn(StdErr, 'Argumento desconhecido para serve: ', ParamStr(I));
      Exit(1);
    end;
  end;
  if (Porta < 1) or (Porta > 65535) then
  begin
    WriteLn(StdErr, 'Porta fora do intervalo 1..65535: ', Porta);
    Exit(1);
  end;
  Web.Servir(Porta);
  Result := 0;
end;

function Executar: Integer;
var
  Comando: String;
begin
  if ParamCount = 0 then
  begin
    Write(StdErr, Ajuda);
    Exit(1);
  end;
  Comando := ParamStr(1);
  if (Comando = '--version') or (Comando = 'versao') then
  begin
    WriteLn(Versao);
    Result := 0;
  end
  else if Comando = 'demo' then
  begin
    Write(Demo.Executar);
    Result := 0;
  end
  else if (Comando = 'ajuda') or (Comando = '--help') or (Comando = '-h') then
  begin
    Write(Ajuda);
    Result := 0;
  end
  else if Comando = 'forma' then
    Result := Forma
  else if Comando = 'poisson' then
    Result := Poisson
  else if Comando = 'fluxo' then
    Result := Fluxo
  else if Comando = 'integrador' then
    Result := Integrador
  else if Comando = 'canonica' then
    Result := Canonica
  else if Comando = 'serve' then
    Result := Serve
  else
  begin
    WriteLn(StdErr, 'Comando desconhecido: ', Comando);
    Write(StdErr, Ajuda);
    Result := 1;
  end;
end;

end.
