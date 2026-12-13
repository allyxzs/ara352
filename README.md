<p align="center">
  <img src="assets/logo.svg" alt="Logo do ARA 352" width="180">
</p>

<h1 align="center">ARA 352 — Geometria Simplética em Pascal</h1>

<p align="center"><em>"A área que se conserva."</em></p>

<p align="center">
  <img src="assets/print.png" alt="Terminal executando o demo do ARA 352" width="820">
</p>

<p align="center">
  <img src="assets/demo.gif" alt="Animação do demo do ARA 352" width="820">
</p>

Agente de **geometria simplética** da família ARA, de **allyxzs**,
escrito em **Pascal** (Free Pascal 3.2.2), com **zero dependências
externas** — só a RTL do FPC e um harness de testes próprio.

No espaço de fase (q,p), a geometria certa não mede distâncias:
mede **áreas orientadas**. A forma simplética ω = dq ∧ dp é
preservada pelo fluxo de qualquer sistema hamiltoniano — é o
teorema de Liouville — e é essa preservação que separa os
integradores que respeitam a física dos que a destroem aos poucos.

## O que ele calcula

- **Forma simplética**: ω(u,v) = uᵀJv com J = [[0,1],[−1,0]],
  J² = −I, Jᵀ = −J; antissimetria, bilinearidade e
  não-degenerescência verificadas.
- **Matrizes simpléticas**: MᵀJM = J (em 2D, Sp(2) = SL(2,R),
  determinante 1) — rotação no plano q-p, cisalhamento
  q' = q + tp, aperto q' = λq, p' = p/λ; composição e inversa
  simpléticas, e a dilatação 2I detectada como não-simplética.
- **Hamiltoniano e equações de Hamilton**: campo X_H = J∇H do
  oscilador harmônico e energia do pêndulo, com a separatriz
  (energia 1, p = 2 em q = 0) separando libração de rotação.
- **Colchetes de Poisson**: {q,p} = 1, {p,q} = −1, {H,H} = 0
  (energia se conserva), regra de Leibniz e o momento angular
  {Lx,Ly} = Lz em R⁶.
- **Fluxo e Liouville**: determinante do jacobiano do fluxo do
  oscilador igual a 1; quadrado e disco no espaço de fase sob
  cisalhamento conservam a área enquanto a forma distorce.
- **Integradores**: leapfrog/Störmer-Verlet simplético contra
  Euler explícito — com h = 0.1 e 1000 passos no oscilador, o
  desvio máximo de energia do leapfrog é 0.001250, enquanto o
  Euler leva a energia de 0.5 para 10479.577819.
- **Transformações canônicas**: a troca (Q,P) = (p,−q) é
  simplética e as coordenadas ação-ângulo do oscilador dão
  I = E/ω (I = 1 em (1,0) com ω = 2).

Tudo é **determinístico**: os valores do demo são conferidos nos
testes contra os valores conhecidos, com tolerância de `1e-9`
(colchetes numéricos, `1e-6`).

<p align="center">
  <img src="assets/grafico.svg" alt="Retrato de fase do pêndulo e disco sob cisalhamento" width="760">
</p>

## Demonstração

```
$ ./bin/ara352 demo
ARA 352 — Geometria Simplética em Pascal
"A área que se conserva."

== Forma simplética e matrizes ==
  omega(e_q, e_p) = 1.000000; omega(u,u) = 0.000000
  rotação, cisalhamento e aperto são simpléticos (det = 1): true, true, true
  dilatação 2I não é simplética (det = 4.000000): false

== Colchetes de Poisson ==
  {q,p} = 1.000000; {p,q} = -1.000000; {H,H} = 0.000000
  oscilador: campo em (1,0) = (0.000000, -1.000000), energia = 0.500000

== Fluxo e Liouville ==
  jacobiano do fluxo do oscilador em t=1.3: det = 1.000000
  quadrado unitário sob cisalhamento: área 1.000000 -> 1.000000
  pêndulo: separatriz em q=0 tem p = 2.000000 (energia 1)

== Integradores ==
  leapfrog (h=0.1, 1000 passos): desvio máximo de energia = 0.001250
  Euler    (h=0.1, 1000 passos): energia final = 10479.577819 (inicial 0.500000)
  leapfrog do pêndulo (h=0.05, 20000 passos): energia = -0.540562 (inicial -0.540302)

== Transformações canônicas ==
  troca (Q,P) = (p,-q) é simplética: true
  ação-ângulo do oscilador em (1,0), omega=2: I = 1.000000, ângulo = 0.000000
```

## Comandos

```
./bin/ara352 --version        # ARA 352 1.0.0
./bin/ara352 demo             # demonstração completa
./bin/ara352 forma            # forma simplética e matrizes
./bin/ara352 poisson          # colchetes {q,p} e {H,H}
./bin/ara352 fluxo            # fluxo hamiltoniano e Liouville
./bin/ara352 integrador       # leapfrog simplético vs Euler
./bin/ara352 canonica         # troca canônica e ação-ângulo
./bin/ara352 serve            # web local em http://127.0.0.1:3520/
./bin/ara352 ajuda            # ajuda completa
```

## Interface web

`./bin/ara352 serve [--port 3520]` sobe um servidor mínimo
(sockets da RTL) ouvindo **só em 127.0.0.1**:

- `/` — página inicial com o gráfico;
- `/api/forma?t=2` — cisalhamento: determinante, é simplética?,
  ω(e_q,e_p);
- `/api/poisson?q=0.7&p=-1.2` — colchete {q,p}, energia e ação;
- `/api/integrador?h=0.1&n=1000` — desvio do leapfrog e energia
  final do Euler;
- `/api/grafico.svg` — o gráfico acima.

Parâmetros inválidos respondem **400**, rotas desconhecidas **404**
e métodos diferentes de GET **405**. O JSON é montado à mão.

## Como rodar

Requer **Free Pascal 3.2.2**. O lançador procura `$FPC`,
`~/fpc/bin/fpc` ou `fpc` no PATH, e compila na primeira execução.
Para instalar em home sem apt, baixe o tarball oficial
`fpc-3.2.2.x86_64-linux.tar` (SourceForge), extraia
`binary.x86_64-linux.tar` e os sub-pacotes `base`,
`units-rtl-extra`, `units-rtl-objpas` e `units-fcl-base` em
`~/fpc` (o Makefile e o lançador passam os `-Fu` das units):

```
./bin/ara352 demo
make test      # compila e roda os testes
make grafico   # regenera assets/grafico.svg
make clean
```

## Estrutura

```
bin/ara352            lançador (compila na 1ª execução)
src/ara352.pas        programa principal
src/matrizes.pas      vetores e matrizes 2x2
src/simpletica.pas    forma ω, Poisson, fluxo, integradores
src/formato.pas       formatação de números (ponto decimal)
src/json.pas          JSON determinístico
src/svg.pas           grafico.svg gerado à mão pelo código
src/demo.pas          demonstração determinística
src/cli.pas           comandos da linha de comando
src/web.pas           servidor local e API JSON
tests/testes.pas      harness próprio de testes
tools/gerar_svg.pas   regenera assets/grafico.svg
tools/make_gifs.py    gera assets/demo.gif e assets/print.png
assets/               logo.svg, grafico.svg, demo.gif, print.png
```

## Licença

MIT — veja [LICENSE](LICENSE). Projeto de **allyxzs**, família ARA.
