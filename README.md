# ARA 382 — Desenhos combinatórios em Uiua

![logo](assets/logo.svg)

**Cada par, exatamente um azulejo**

![demo](assets/demo.gif)

Um painel de azulejos portugueses em azul-cobalto sobre branco,
rejunte à vista: cada azulejo azul é uma incidência, e o desenho só
está certo quando cada par de pontos aparece exatamente uma vez. É
assim que este agente passeia pelo plano de Fano, pelos sistemas de
Steiner, pelos BIBD, pelas matrizes de Hadamard e pelos planos
projetivos finitos. Todo o núcleo matemático é escrito em **Uiua**,
a linguagem de arrays de glifos — `⊞` tabela, `≡` linhas, `⍉`
transposta, `⨬` troca.

![print](assets/print.png)

![gráfico](assets/grafico.svg)

## Perguntas e respostas

| Pergunta | Resposta |
|---|---|
| Plano de Fano: pontos, retas, pontos por reta? | **7, 7 e 3**; cada par em exatamente **1** reta |
| Retas do Fano? | transladados de **{0,1,3} mod 7**: 013, 124, 235, 346, 045, 156, 026 |
| NNᵀ da incidência do Fano? | diagonal **3**, fora **1**: NNᵀ = **2I + J** |
| Steiner triplo S(2,3,15) (colegiais de Kirkman)? | **b = 35** blocos, **r = 7** por ponto, 105 pares |
| S(2,3,v) existe quando? | v ≡ **1 ou 3 (mod 6)**, v ≥ 7; b = v(v−1)/6 |
| BIBD (11,5,2) de Paley: b e r? | **b = 11, r = 5** (simétrico, biplano) |
| BIBD (9,3,1), plano afim de ordem 3? | **b = 12, r = 4** |
| Hadamard ordem 8: H·Hᵀ e \|det H\|? | **8I** e **4096** = 8⁴ |
| Hadamard ordem 12 (Paley)? | **12I** e \|det H\| = **2985984** = 12⁶ |
| Plano projetivo de ordem 3? | **13** pontos e retas, **4** pontos por reta |
| Ordem 6? Ordem 10? Ordem 12? | não existe; refutada em 1989; **em aberto** |
| Diferenças de {0,1,3,9} mod 13? | cada diferença não nula **1** vez: (13,4,1) de Singer |

## Como rodar

Requer o Uiua 0.19.1 (release oficial de
[uiua-lang/uiua](https://github.com/uiua-lang/uiua/releases)). O
lançador procura, nesta ordem: `$UIUA_BIN`, `~/uiua-ara382/uiua`,
`./uiua/uiua` e `uiua` no PATH.

```sh
chmod +x bin/ara382
./bin/ara382 --version
./bin/ara382 demo
./bin/ara382 steiner 21
make test
make serve   # http://127.0.0.1:3820
```

Saída real de `./bin/ara382 fano` (trecho):

```text
PAINEL 1 — O plano de Fano, PG(2,2)
Retas (transladados de {0,1,3} mod 7):
[0 1 3]
[1 2 4]
[2 3 5]
[3 4 6]
[0 4 5]
[1 5 6]
[0 2 6]
Incidência (■ = ponto na reta):
■■□■□□□
□■■□■□□
□□■■□■□
□□□■■□■
■□□□■■□
□■□□□■■
■□■□□□■
Pontos: 7  retas: 7  pontos por reta: 3  retas por ponto: 3
Pares de pontos: 21; cada par em exatamente 1 reta (λ=1).
NNᵀ tem diagonal 3 e fora da diagonal 1: NNᵀ = 2I + J.
```

Saída real de `./bin/ara382 steiner 15`:

```text
PAINEL 2 — Sistema de Steiner triplo S(2,3,15)
  v=15  b=35 blocos  r=7 por ponto  pares cobertos=105
Conferência: b×3 = 105 = C(v,2); cada par em exatamente 1 bloco.
Existe se, e somente se, v ≡ 1 ou 3 (mod 6), v ≥ 7 (Kirkman–Steiner).
```

## Comandos

| Comando | O que faz |
|---|---|
| `--version` | `ARA 382 1.0.0` |
| `demo` | demonstração determinística completa (83 linhas) |
| `fano` | plano de Fano: retas e incidência em azulejos |
| `steiner [v]` | sistema triplo S(2,3,v), padrão v=15 |
| `bibd` | parâmetros (v,k,λ) → b, r de exemplos clássicos |
| `hadamard [n]` | matriz de Hadamard, n = 8, 12 ou 16 (padrão 8) |
| `projetivo [q]` | plano projetivo de ordem q (padrão 3) |
| `diferencas` | conjuntos de diferenças e suas contagens |
| `grafico` | SVG do mosaico Fano + Hadamard (stdout) |
| `pagina` | página HTML do painel de azulejos (stdout) |
| `api <rota> [n]` | JSON: `resumo`, `fano`, `steiner`, `bibd`, `hadamard`, `projetivo`, `diferencas` |
| `testes` | 76 verificações internas em Uiua |
| `ajuda` | ajuda |

## Web e API

`make serve` sobe um despachante Python mínimo em **127.0.0.1:3820**
(o núcleo é todo Uiua; o despachante só repassa rotas, porque o Uiua
de linha de comando não expõe um servidor HTTP simples). A página é
o painel de azulejos: grade em azul-cobalto, rejunte, serifada, com
o mosaico SVG gerado pelo núcleo embutido.

- `GET /` — página do painel
- `GET /api/resumo`, `/api/fano`, `/api/bibd`, `/api/diferencas` — JSON
- `GET /api/steiner?v=15` — JSON (`v ≥ 7`, v ≡ 1 ou 3 mod 6; fora
  disso, 400)
- `GET /api/hadamard?n=12` — JSON (`n` = 8, 12 ou 16; fora disso, 400)
- `GET /api/projetivo?q=3` — JSON (`q` potência de primo até 13;
  fora disso, 400)
- rota desconhecida: 404; método diferente de GET: 405

Exemplo real de `GET /api/hadamard?n=12`:

```json
{"n":12,"construcao":"Paley","ortogonalidade":"H*H^T = 12I","det_abs":2985984}
```

## A matemática, painel a painel

**Painel 1 — Fano.** O conjunto de diferenças {0,1,3} módulo 7 gera
as sete retas por translação; a incidência N satisfaz NNᵀ = 2I + J,
que é a assinatura de um BIBD simétrico (7,3,1): cada ponto em 3
retas, cada par em exatamente 1.

**Painel 2 — Steiner.** Um S(2,3,v) reparte os C(v,2) pares em
trios: b = v(v−1)/6 blocos, r = (v−1)/2 por ponto. Existe se, e
somente se, v ≡ 1 ou 3 (mod 6). O caso v=15 é o problema das
colegiais de Kirkman (1847): 35 trios, 7 dias, nenhuma dupla se
repete.

**Painel 3 — BIBD.** As duas equações bk = vr e r(k−1) = λ(v−1)
amarram os parâmetros; Fisher prova b ≥ v, com igualdade só nos
desenhos simétricos (Fano, Paley, projetivos). O núcleo calcula b e
r de oito exemplos clássicos, do plano afim (9,3,1) ao complementar
do Fano (7,4,2).

**Painel 4 — Hadamard.** Sylvester dobra por produto de Kronecker
(ordens 2, 4, 8, 16); Paley usa os resíduos quadráticos {1,3,4,5,9}
módulo 11 para a ordem 12. O núcleo confere H·Hᵀ = nI por produto de
matrizes de verdade, e |det H| = n^(n/2) atinge a cota de Hadamard.
As linhas de H₈ e suas negativas são um código de 16 palavras,
comprimento 8, distância mínima 4.

**Painel 5 — Projetivos.** Ordem q: q²+q+1 pontos e retas, q+1
pontos por reta. Ordens conhecidas são potências de primo; 6 é
impossível (Bruck–Ryser, e os 36 oficiais de Euler), 10 caiu por
busca computacional em 1989 e 12 segue em aberto.

**Painel 6 — Diferenças.** Um conjunto D em Z_v é (v,k,λ) quando
cada diferença não nula aparece λ vezes: {0,1,3} mod 7 (Fano),
{0,1,3,9} mod 13 (Singer), {1,3,4,5,9} mod 11 (Paley) e
{0,1,4,14,16} mod 21 (projetivo de ordem 4). O núcleo conta todas
as diferenças por tabela e confere a regularidade.

## Testes

```sh
make test
```

76 verificações internas em Uiua (incidência e NNᵀ do Fano,
parâmetros de Steiner e BIBD, ortogonalidade de Hadamard nas ordens
4, 8, 12 e 16 por produto de matrizes, contagens de diferenças,
pontos projetivos, gráfico/página) e testes de integração em shell,
incluindo o `grafico.svg` byte-idêntico ao gerado pelo núcleo.

## Estrutura

```text
bin/ara382            lançador (localiza o Uiua)
src/ara382.ua         núcleo completo em Uiua
src/web.py            despachante web mínimo (127.0.0.1:3820)
tests/testes.sh       integração
tools/make_gifs.py    gera demo.gif e print.png da demo real
assets/               logo.svg, grafico.svg, demo.gif, print.png
```

## Ressalvas honestas

- Os parâmetros de BIBD são calculados pelas fórmulas; a existência
  de cada exemplo é clássica, mas o núcleo só constrói de fato o
  Fano, os conjuntos de diferenças e as matrizes de Hadamard — não
  enumera os blocos de um (16,6,2), por exemplo.
- Planos projetivos são tratados pelos parâmetros q²+q+1; a
  construção por coordenadas homogêneas sobre GF(q) não é enumerada
  para q > 2 (o Fano é o caso q=2, via diferenças).
- Hadamard só nas ordens 8, 12 e 16; a conjectura geral (toda ordem
  múltipla de 4, menor desconhecida 668) continua aberta — o agente
  diz isso em vez de fingir uma construção geral.
- Cada invocação relê e interpreta o fonte Uiua (~1 s); é o custo de
  não compilar nada.
- A página e o gráfico são gerados pelo núcleo Uiua, mas o servidor
  HTTP é um despachante Python mínimo documentado em `src/web.py`.

## Licença

MIT © 2026 allyxzs. Veja [LICENSE](LICENSE).
