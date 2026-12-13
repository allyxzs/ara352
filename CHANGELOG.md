# Changelog

## 1.0.0 — 2026-12-12

- Lançamento inicial do ARA 352, agente de geometria simplética em Pascal.
- Forma simplética ω = dq ∧ dp, matriz J, matrizes simpléticas
  (rotação, cisalhamento, aperto) e contraexemplo não-simplético.
- Hamiltoniano do oscilador e do pêndulo, campo hamiltoniano e
  colchetes de Poisson ({q,p} = 1, {H,H} = 0, {Lx,Ly} = Lz).
- Fluxo hamiltoniano e teorema de Liouville: jacobiano com
  determinante 1 e área conservada sob cisalhamento.
- Integrador leapfrog/Störmer-Verlet simplético contra Euler
  explícito: erro de energia limitado contra crescimento.
- Transformações canônicas e coordenadas ação-ângulo do oscilador.
- CLI, demo determinístico, interface web local e API JSON.
- Zero dependências externas: só Free Pascal e sua RTL.
