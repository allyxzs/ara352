unit Web;

{ Servidor web minimo via sockets da RTL, so em 127.0.0.1.
  Rotas: /, /api/forma, /api/poisson, /api/integrador,
  /api/grafico.svg. 400 parametros invalidos, 404 rota
  desconhecida, 405 metodo diferente de GET. }

{$mode objfpc}{$H+}

interface

procedure Servir(Porta: Integer);

implementation

uses
  SysUtils, Classes, Math, Sockets, BaseUnix,
  Formato, Json, Matrizes, Simpletica, Demo, Svg;

procedure Responder(Cliente: LongInt; Codigo: Integer;
  const Tipo, Corpo: String);
var
  TextoCodigo, Cabecalho, Tudo: String;
begin
  case Codigo of
    200: TextoCodigo := 'OK';
    400: TextoCodigo := 'Bad Request';
    404: TextoCodigo := 'Not Found';
    405: TextoCodigo := 'Method Not Allowed';
  else
    TextoCodigo := 'OK';
  end;
  Cabecalho := 'HTTP/1.1 ' + IntToStr(Codigo) + ' ' + TextoCodigo + #13#10 +
    'Content-Type: ' + Tipo + #13#10 +
    'Content-Length: ' + IntToStr(Length(Corpo)) + #13#10 +
    'Connection: close' + #13#10#13#10;
  Tudo := Cabecalho + Corpo;
  fpSend(Cliente, PChar(Tudo), Length(Tudo), 0);
end;

procedure Erro400(Cliente: LongInt; const Mensagem: String);
begin
  Responder(Cliente, 400, 'application/json; charset=utf-8',
    '{"erro": ' + Texto(Mensagem) + '}');
end;

function Param(const Consulta, Nome: String; out Valor: String): Boolean;
var
  Partes, Par: TStringList;
  I: Integer;
begin
  Result := False;
  Valor := '';
  Partes := TStringList.Create;
  try
    Partes.Delimiter := '&';
    Partes.StrictDelimiter := True;
    Partes.DelimitedText := Consulta;
    for I := 0 to Partes.Count - 1 do
    begin
      Par := TStringList.Create;
      try
        Par.Delimiter := '=';
        Par.StrictDelimiter := True;
        Par.DelimitedText := Partes[I];
        if (Par.Count = 2) and (Par[0] = Nome) then
        begin
          Valor := Par[1];
          Result := True;
        end;
      finally
        Par.Free;
      end;
    end;
  finally
    Partes.Free;
  end;
end;

function ParamNumero(const Consulta, Nome: String;
  out Valor: Double): Boolean;
var
  S: String;
  Codigo: Integer;
begin
  Result := Param(Consulta, Nome, S);
  if Result then
  begin
    Val(S, Valor, Codigo);
    Result := (Codigo = 0) and not IsNan(Valor) and not IsInfinite(Valor);
  end;
end;

function PaginaInicial: String;
begin
  Result := '<!DOCTYPE html>' + LineEnding +
    '<html lang="pt-BR">' + LineEnding +
    '<head><meta charset="utf-8"><title>ARA 352 — Geometria Simplética em Pascal</title></head>' + LineEnding +
    '<body style="font-family:monospace;background:#0d1117;color:#e6edf3;padding:2em">' + LineEnding +
    '<h1>ARA 352 — Geometria Simplética em Pascal</h1>' + LineEnding +
    '<p><em>"A área que se conserva."</em></p>' + LineEnding +
    '<img src="/api/grafico.svg" alt="Retrato de fase do pêndulo e cisalhamento" width="760">' + LineEnding +
    '<ul>' + LineEnding +
    '<li><a style="color:#58a6ff" href="/api/forma?t=2">/api/forma?t=2</a></li>' + LineEnding +
    '<li><a style="color:#58a6ff" href="/api/poisson?q=0.7&amp;p=-1.2">/api/poisson?q=0.7&amp;p=-1.2</a></li>' + LineEnding +
    '<li><a style="color:#58a6ff" href="/api/integrador?h=0.1&amp;n=10000">/api/integrador?h=0.1&amp;n=10000</a></li>' + LineEnding +
    '<li><a style="color:#58a6ff" href="/api/grafico.svg">/api/grafico.svg</a></li>' + LineEnding +
    '</ul>' + LineEnding +
    '</body>' + LineEnding +
    '</html>' + LineEnding;
end;

procedure ApiForma(Cliente: LongInt; const Consulta: String);
var
  T: Double;
  M: TMatriz2;
begin
  if not ParamNumero(Consulta, 't', T) then
  begin
    Erro400(Cliente, 'parametro obrigatorio: t (cisalhamento)');
    Exit;
  end;
  M := Cisalhamento(T);
  Responder(Cliente, 200, 'application/json; charset=utf-8',
    '{"cisalhamento_t": ' + Numero(T) +
    ', "determinante": ' + Numero(Determinante(M)) +
    ', "simpletica": ' + Logico(EhSimpletica(M)) +
    ', "omega_eq_ep": ' + Numero(Omega(Vetor(1, 0), Vetor(0, 1))) + '}');
end;

procedure ApiPoisson(Cliente: LongInt; const Consulta: String);
var
  Q, P: Double;
begin
  if not (ParamNumero(Consulta, 'q', Q) and ParamNumero(Consulta, 'p', P)) then
  begin
    Erro400(Cliente, 'parametros obrigatorios: q, p');
    Exit;
  end;
  Responder(Cliente, 200, 'application/json; charset=utf-8',
    '{"q": ' + Numero(Q) + ', "p": ' + Numero(P) +
    ', "colchete_q_p": ' + Numero(Colchete(@FuncaoQ, @FuncaoP, Q, P)) +
    ', "energia_oscilador": ' + Numero(EnergiaOscilador(Q, P, 1)) +
    ', "acao": ' + Numero(Acao(Q, P, 1)) + '}');
end;

procedure ApiIntegrador(Cliente: LongInt; const Consulta: String);
var
  H, ND: Double;
  N: Integer;
begin
  if not (ParamNumero(Consulta, 'h', H) and ParamNumero(Consulta, 'n', ND)) then
  begin
    Erro400(Cliente, 'parametros obrigatorios: h, n');
    Exit;
  end;
  N := Round(ND);
  if (H <= 0) or (H > 1) or (N < 1) or (N > 1000000) then
  begin
    Erro400(Cliente, 'h em (0,1] e n em [1,1000000]');
    Exit;
  end;
  Responder(Cliente, 200, 'application/json; charset=utf-8',
    '{"h": ' + Numero(H) + ', "n": ' + IntToStr(N) +
    ', "energia_inicial": ' + Numero(EnergiaOscilador(1, 0, 1)) +
    ', "leapfrog_desvio_maximo": ' +
    Numero(DesvioMaximoEnergia(True, 1, 0, H, N)) +
    ', "euler_energia_final": ' +
    Numero(EnergiaAposPassos(False, 1, 0, H, N)) + '}');
end;

procedure Atender(Cliente: LongInt);
var
  Buffer: array[0..8191] of Char;
  Lidos: LongInt;
  Requisicao, Linha, Metodo, Alvo, Caminho, Consulta: String;
  Partes: TStringList;
  Posicao: Integer;
begin
  Lidos := fpRecv(Cliente, @Buffer, SizeOf(Buffer) - 1, 0);
  if Lidos <= 0 then
    Exit;
  Buffer[Lidos] := #0;
  Requisicao := StrPas(Buffer);
  Linha := Copy(Requisicao, 1, Pos(#10, Requisicao) - 1);
  Partes := TStringList.Create;
  try
    Partes.Delimiter := ' ';
    Partes.StrictDelimiter := True;
    Partes.DelimitedText := Trim(Linha);
    if Partes.Count < 2 then
    begin
      Erro400(Cliente, 'requisicao malformada');
      Exit;
    end;
    Metodo := Partes[0];
    Alvo := Partes[1];
  finally
    Partes.Free;
  end;
  if Metodo <> 'GET' then
  begin
    Responder(Cliente, 405, 'application/json; charset=utf-8',
      '{"erro": ' + Texto('metodo nao permitido: ' + Metodo) + '}');
    Exit;
  end;
  Caminho := Alvo;
  Consulta := '';
  Posicao := Pos('?', Alvo);
  if Posicao > 0 then
  begin
    Caminho := Copy(Alvo, 1, Posicao - 1);
    Consulta := Copy(Alvo, Posicao + 1, Length(Alvo));
  end;
  if Caminho = '/' then
    Responder(Cliente, 200, 'text/html; charset=utf-8', PaginaInicial)
  else if Caminho = '/api/forma' then
    ApiForma(Cliente, Consulta)
  else if Caminho = '/api/poisson' then
    ApiPoisson(Cliente, Consulta)
  else if Caminho = '/api/integrador' then
    ApiIntegrador(Cliente, Consulta)
  else if Caminho = '/api/grafico.svg' then
    Responder(Cliente, 200, 'image/svg+xml; charset=utf-8', Grafico)
  else
    Responder(Cliente, 404, 'application/json; charset=utf-8',
      '{"erro": ' + Texto('rota nao encontrada: ' + Caminho) + '}');
end;

procedure Servir(Porta: Integer);
var
  Servidor, Cliente: LongInt;
  Endereco: TInetSockAddr;
  Reusar: LongInt;
begin
  Servidor := fpSocket(AF_INET, SOCK_STREAM, 0);
  if Servidor < 0 then
  begin
    WriteLn(StdErr, 'Erro ao criar socket.');
    Halt(1);
  end;
  Reusar := 1;
  fpSetSockOpt(Servidor, SOL_SOCKET, SO_REUSEADDR, @Reusar, SizeOf(Reusar));
  FillChar(Endereco, SizeOf(Endereco), 0);
  Endereco.sin_family := AF_INET;
  Endereco.sin_port := htons(Word(Porta));
  Endereco.sin_addr := StrToNetAddr('127.0.0.1');
  if fpBind(Servidor, @Endereco, SizeOf(Endereco)) <> 0 then
  begin
    WriteLn(StdErr, 'Erro ao ligar em 127.0.0.1:', Porta);
    Halt(1);
  end;
  if fpListen(Servidor, 5) <> 0 then
  begin
    WriteLn(StdErr, 'Erro ao ouvir.');
    Halt(1);
  end;
  WriteLn('ARA 352 ouvindo em http://127.0.0.1:', Porta,
    '/ (Ctrl+C para parar)');
  Flush(Output);
  while True do
  begin
    Cliente := fpAccept(Servidor, nil, nil);
    if Cliente >= 0 then
    begin
      Atender(Cliente);
      fpClose(Cliente);
    end;
  end;
end;

end.
