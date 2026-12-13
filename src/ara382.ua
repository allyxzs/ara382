# ARA 382 — Desenhos combinatórios em Uiua
# "Cada par, exatamente um azulejo"
# 
# Núcleo matemático inteiro em Uiua (uiua 0.19.1): plano de Fano,
# sistemas de Steiner, BIBD, matrizes de Hadamard (Sylvester e Paley),
# planos projetivos finitos e conjuntos de diferenças.
# 
# Glifos usados, para quem lê pela primeira vez:
#   ⇡ intervalo   ⊞ tabela   ≡ linhas   /+ soma   ⍉ transposta
#   ⊂ junta       ⊟ acopla   ♭ achata   ↯ remodela  ⧻ comprimento
#   ⊡ escolhe     ∊ pertence ◴ únicos   ⨬ troca     ⊃ garfo
#   ⊸ por (mantém o argumento)   ˜ inverte   ° desfaz   □ caixa
#   ∧ dobra (fold)   ⊗ índice-em   ⌕ procura   ⋕ interpreta número
# Atenção à ordem: em Uiua, "-a b" calcula b-a, "÷a b" calcula b/a,
# "◿a b" calcula b mod a e "ⁿa b" calcula b elevado a a.

# ---------- ferramentas ----------

# Produto de matrizes: tabela de produtos elemento a elemento,
# somando o último eixo duas vezes.
Mm ← (
  a ←
  b ←
  ≡≡/+⊞× a ⍉b
)

# Pontos de um plano projetivo de ordem q: q²+q+1.
Pontos ← +1+⊸˙×

# Sistema de Steiner triplo S(2,3,v): blocos b=v(v-1)/6, replicação r=(v-1)/2.
BlocosSteiner ← ÷6×⊸-1
RepSteiner    ← ÷2-1
ValidoSteiner ← ×⊃(≥7|∊1_3◿6)

# BIBD (v,k,λ): r=λ(v-1)/(k-1) e b=vr/k, a partir da linha v_k_λ.
BibdR ← ÷⊃(-1⊡1|×⊃(⊡2|-1⊡0))
BibdB ← ÷⊃(⊡1|×⊃(⊡0|BibdR))

# Sinais e azulejos como texto.
Sinal         ← ⨬("-"|"+")÷2+1
LinhaSinais   ← ∧(˜⊂°□)⊙""≡(□Sinal)
Azulejo       ← ⨬("□"|"■")
LinhaAzulejos ← ∧(˜⊂°□)⊙""≡(□Azulejo)

# ---------- plano de Fano: conjunto de diferenças {0,1,3} mod 7 ----------

LinhasFano ← ≡⍆◿7⊞+ ⇡7 0_1_3
IncFano    ← ≡(˜∊⇡7) LinhasFano
NntFano    ← Mm IncFano ⍉IncFano

# ---------- Hadamard de Sylvester por produto de Kronecker ----------

Hdois        ← [1_1 1_¯1]
Hquatro      ← ↯4_4×↯2_1_2_1Hdois ↯1_2_1_2Hdois
Hoito        ← ↯8_8×↯4_1_4_1Hquatro ↯1_2_1_2Hdois
Hdezesseis   ← ↯16_16×↯8_1_8_1Hoito ↯1_2_1_2Hdois
OrtQuatro    ← Mm Hquatro Hquatro
OrtOito      ← Mm Hoito Hoito
OrtDezesseis ← Mm Hdezesseis Hdezesseis

# ---------- Hadamard de Paley, ordem 12 (resíduos quadráticos mod 11) ----------

Residuos   ← 1_3_4_5_9
DifPaley   ← ◿11⊞- ⇡11 ⇡11
Qpaley     ← ×≠0DifPaley -1×2∊Residuos DifPaley
BlocoPaley ← +Qpaley ⊞= ⇡11 ⇡11
CorpoPaley ← ⍉⊂⍉↯11_1[¯1] ⍉BlocoPaley
Hdoze      ← ⊂↯1_12[1] CorpoPaley
OrtDoze    ← Mm Hdoze ⍉Hdoze

# ---------- conjuntos de diferenças: contagem de cada diferença ----------

ContFano    ← ≡/+⊞= ⇡7 ♭◿7˙⊞-0_1_3
ContSinger  ← ≡/+⊞= ⇡13 ♭◿13˙⊞-0_1_3_9
ContPaley   ← ≡/+⊞= ⇡11 ♭◿11˙⊞-1_3_4_5_9
ContVinteUm ← ≡/+⊞= ⇡21 ♭◿21˙⊞-0_1_4_14_16

# ---------- exemplos de BIBD: linhas v_k_λ ----------

ExemplosBibd   ← [7_3_1 9_3_1 13_4_1 11_5_2 16_6_2 21_5_1 15_3_1 7_4_2]
LinhaBibd      ← $"  v=_ k=_ λ=_  ->  b=_ blocos, r=_ por ponto"⊃(⊡0|⊡1|⊡2|BibdB|BibdR)
LinhaProjetivo ← $"  q=_  pontos=retas=_  pontos por reta=_"⊃(∘|Pontos|+1)
LinhaSteiner   ← $"  v=_  b=_ blocos  r=_ por ponto  pares cobertos=_"⊃(∘|BlocosSteiner|RepSteiner|×3BlocosSteiner)

# ---------- gráfico SVG: mosaico de azulejos gerado pelo núcleo ----------

TileFano        ← $"<rect x=\"_\" y=\"_\" width=\"34\" height=\"34\" fill=\"_\" stroke=\"#d8d2c4\" stroke-width=\"2\"/>"⊃(+60×37⊡1|+96×37⊡0|⨬("#fdfcf8"|"#1d4e89")⊡2)
TileHadamard    ← $"<rect x=\"_\" y=\"_\" width=\"30\" height=\"30\" fill=\"_\" stroke=\"#d8d2c4\" stroke-width=\"2\"/>"⊃(+452×33⊡1|+96×33⊡0|⨬("#fdfcf8"|"#1d4e89")÷2+1⊡2)
CelulasFano     ← ≡⊂ ↯49_2♭⊞⊟ ⇡7 ⇡7 ↯49_1♭IncFano
CelulasHadamard ← ≡⊂ ↯64_2♭⊞⊟ ⇡8 ⇡8 ↯64_1♭Hoito
TilesFano       ← ∧(˜⊂°□)≡(□TileFano)CelulasFano ""
TilesHadamard   ← ∧(˜⊂°□)≡(□TileHadamard)CelulasHadamard ""
CabecalhoSvg    ← "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 820 460\" width=\"820\" height=\"460\">\n<rect x=\"0\" y=\"0\" width=\"820\" height=\"460\" fill=\"#f7f3e8\"/>\n<rect x=\"18\" y=\"18\" width=\"784\" height=\"424\" fill=\"none\" stroke=\"#1d4e89\" stroke-width=\"3\"/>\n<rect x=\"28\" y=\"28\" width=\"764\" height=\"404\" fill=\"none\" stroke=\"#1d4e89\" stroke-width=\"1\"/>\n<text x=\"410\" y=\"64\" text-anchor=\"middle\" font-family=\"Georgia, serif\" font-size=\"26\" fill=\"#14365e\">ARA 382 · Desenhos combinatórios</text>\n<text x=\"189\" y=\"86\" text-anchor=\"middle\" font-family=\"Georgia, serif\" font-size=\"15\" fill=\"#14365e\">incidência do plano de Fano (7×7)</text>\n<text x=\"580\" y=\"86\" text-anchor=\"middle\" font-family=\"Georgia, serif\" font-size=\"15\" fill=\"#14365e\">Hadamard de Sylvester, ordem 8</text>\n"
RodapeSvg       ← "\n<text x=\"189\" y=\"392\" text-anchor=\"middle\" font-family=\"Georgia, serif\" font-size=\"14\" fill=\"#14365e\">cada linha e coluna tem 3 azulejos azuis</text>\n<text x=\"580\" y=\"392\" text-anchor=\"middle\" font-family=\"Georgia, serif\" font-size=\"14\" fill=\"#14365e\">linhas ortogonais: H·Hᵀ = 8I</text>\n<text x=\"410\" y=\"422\" text-anchor=\"middle\" font-family=\"Georgia, serif\" font-size=\"15\" font-style=\"italic\" fill=\"#1d4e89\">Cada par, exatamente um azulejo</text>\n</svg>"
GraficoSvg      ← ⊂⊂CabecalhoSvg ⊂TilesFano TilesHadamard RodapeSvg

# ---------- página HTML: painel de azulejos portugueses ----------

CabecalhoHtml ← "<!DOCTYPE html>\n<html lang=\"pt-BR\">\n<head>\n<meta charset=\"utf-8\">\n<title>ARA 382 — Desenhos combinatórios</title>\n<style>\nbody{margin:0;background:#e9e2d2;color:#22303f;font-family:Georgia,'Times New Roman',serif}\n.painel{max-width:880px;margin:24px auto;background:#fdfcf8;border:3px solid #1d4e89;outline:1px solid #1d4e89;outline-offset:6px;padding:28px 36px 36px}\nh1{color:#14365e;text-align:center;margin:6px 0 2px;font-size:32px}\n.slogan{text-align:center;font-style:italic;color:#1d4e89;margin:0 0 18px;font-size:18px}\nh2{color:#14365e;border-bottom:2px solid #1d4e89;padding-bottom:4px;margin-top:30px}\ntable{border-collapse:collapse;margin:12px auto;background:#fdfcf8}\nth,td{border:2px solid #d8d2c4;padding:6px 14px;text-align:center}\nth{background:#1d4e89;color:#fdfcf8;font-weight:normal}\ntd.azul{background:#1d4e89;color:#fdfcf8}\n.mono{font-family:'DejaVu Sans Mono',monospace;font-size:17px;line-height:1.35;text-align:center;color:#14365e}\n.faixa{border-collapse:separate;border-spacing:3px;margin:0 auto}\n.faixa td{width:26px;height:26px;padding:0;border:1px solid #d8d2c4}\n.faixa td.a{background:#1d4e89}\n.faixa td.b{background:#fdfcf8}\n.rodape{text-align:center;color:#5a6a7a;font-size:14px;margin-top:28px}\na{color:#1d4e89}\n</style>\n</head>\n<body>\n<div class=\"painel\">\n<table class=\"faixa\"><tr><td class=\"a\"></td><td class=\"b\"></td><td class=\"a\"></td><td class=\"b\"></td><td class=\"a\"></td><td class=\"b\"></td><td class=\"a\"></td><td class=\"b\"></td><td class=\"a\"></td><td class=\"b\"></td><td class=\"a\"></td><td class=\"b\"></td><td class=\"a\"></td><td class=\"b\"></td></tr></table>\n<h1>ARA 382 · Desenhos combinatórios</h1>\n<p class=\"slogan\">Cada par, exatamente um azulejo</p>\n<p>Um painel de azulejos portugueses em azul-cobalto sobre branco, rejunte à vista: é assim que este agente desenha o plano de Fano, os sistemas de Steiner, os BIBD, as matrizes de Hadamard e os planos projetivos finitos. Todo o núcleo é escrito em <b>Uiua</b>, a linguagem de arrays de glifos.</p>\n"
MeioHtml      ← "<h2>O plano de Fano</h2>\n<p>Sete pontos, sete retas, três pontos por reta, três retas por ponto — e cada par de pontos em exatamente uma reta. As retas são os transladados de {0,1,3} módulo 7. A incidência, azulejo a azulejo:</p>\n<p class=\"mono\">■ ■ □ ■ □ □ □<br>□ ■ ■ □ ■ □ □<br>□ □ ■ ■ □ ■ □<br>□ □ □ ■ ■ □ ■<br>■ □ □ □ ■ ■ □<br>□ ■ □ □ □ ■ ■<br>■ □ ■ □ □ □ ■</p>\n<p>NNᵀ = 2I + J: diagonal 3 (grau de cada ponto), fora da diagonal 1 (o par, uma única vez).</p>\n<h2>Steiner e BIBD</h2>\n<p>Um BIBD (v,k,λ) reparte pares com regularidade perfeita: bk = vr e r(k−1) = λ(v−1). Fisher garante b ≥ v. Exemplos que o núcleo confere:</p>\n<table><tr><th>v</th><th>k</th><th>λ</th><th>b</th><th>r</th><th>quem é</th></tr>\n<tr><td>7</td><td>3</td><td>1</td><td>7</td><td>3</td><td>plano de Fano</td></tr>\n<tr><td>9</td><td>3</td><td>1</td><td>12</td><td>4</td><td>plano afim de ordem 3</td></tr>\n<tr><td>13</td><td>4</td><td>1</td><td>13</td><td>4</td><td>plano projetivo de ordem 3</td></tr>\n<tr><td>11</td><td>5</td><td>2</td><td>11</td><td>5</td><td>biplano de Paley</td></tr>\n<tr><td>16</td><td>6</td><td>2</td><td>16</td><td>6</td><td>biplano de Hadamard</td></tr>\n<tr><td>15</td><td>3</td><td>1</td><td>35</td><td>7</td><td>colegiais de Kirkman</td></tr></table>\n<h2>Hadamard</h2>\n<p>Matrizes de ±1 com linhas ortogonais: Sylvester dobra por Kronecker (ordens 2, 4, 8, 16), Paley usa resíduos quadráticos módulo 11 para a ordem 12. H·Hᵀ = nI, e |det H| = n<sup>n/2</sup>: 4096 na ordem 8, 2985984 na ordem 12.</p>\n<h2>Planos projetivos finitos</h2>\n<table><tr><th>ordem q</th><th>pontos = retas</th><th>pontos por reta</th></tr>\n<tr><td>2</td><td>7</td><td>3</td></tr>\n<tr><td>3</td><td>13</td><td>4</td></tr>\n<tr><td>4</td><td>21</td><td>5</td></tr>\n<tr><td>5</td><td>31</td><td>6</td></tr>\n<tr><td>7</td><td>57</td><td>8</td></tr>\n<tr><td>8</td><td>73</td><td>9</td></tr>\n<tr><td>9</td><td>91</td><td>10</td></tr></table>\n<p>Ordem 6 não existe (Bruck–Ryser; os 36 oficiais de Euler), ordem 10 caiu por busca computacional em 1989, ordem 12 segue em aberto.</p>\n<h2>API</h2>\n<p class=\"mono\"><a href=\"/api/resumo\">/api/resumo</a> · <a href=\"/api/fano\">/api/fano</a> · <a href=\"/api/steiner?v=15\">/api/steiner?v=15</a> · <a href=\"/api/bibd\">/api/bibd</a> · <a href=\"/api/hadamard?n=12\">/api/hadamard?n=12</a> · <a href=\"/api/projetivo?q=3\">/api/projetivo?q=3</a> · <a href=\"/api/diferencas\">/api/diferencas</a></p>\n<p class=\"rodape\">ARA 382 · núcleo em Uiua · MIT © 2026 allyxzs</p>\n</div>\n</body>\n</html>"
Pagina        ← ⊂⊂CabecalhoHtml GraficoSvg MeioHtml

GrauFano         ← ⊡0≡/+IncFano
ParesFano        ← ÷2×6 7
DiagNnt          ← ⊡0_0NntFano
ForaNnt          ← ⊡0_1NntFano
OrtOitoZero      ← ⊡0_0OrtOito
OrtDozeZero      ← ⊡0_0OrtDoze
OrtDezesseisZero ← ⊡0_0OrtDezesseis
DetOito          ← ⁿ4 8
DetDoze          ← ⁿ6 12
DetDezesseis     ← ⁿ8 16

# ---------- argumentos ----------

Args                ← &args
Cmd                 ← ⍣(°□⊡1Args)⋅"demo"
NumArg              ← ⍣(⋕°□⊡2Args)⋅¯1
Rota                ← ⍣(°□⊡2Args)⋅"resumo"
NumApi              ← ⍣(⋕°□⊡3Args)⋅¯1
Vsteiner            ← ⨬(NumArg|15)=¯1NumArg
Vhadamard           ← ⨬(NumArg|8)=¯1NumArg
Vprojetivo          ← ⨬(NumArg|3)=¯1NumArg
VapiSteiner         ← ⨬(NumApi|15)=¯1NumApi
VapiHadamard        ← ⨬(NumApi|8)=¯1NumApi
VapiProjetivo       ← ⨬(NumApi|3)=¯1NumApi
ConstrucaoHadamard  ← ⨬("Sylvester"|"Paley"|"Sylvester")◿3⊗8_12_16VapiHadamard
DetHadamard         ← ⨬(DetOito|DetDoze|DetDezesseis)◿3⊗8_12_16VapiHadamard
PontosApiProjetivo  ← Pontos VapiProjetivo
PorRetaApiProjetivo ← +1VapiProjetivo
NumLinhasFano       ← ⧻LinhasFano
NumIncFano          ← ⧻IncFano
JsonFano            ← $"{\"pontos\":_,\"retas\":_,\"pontos\_por\_reta\":_,\"retas\_por\_ponto\":_,\"lambda\":1,\"pares\":_}" NumLinhasFano NumIncFano GrauFano GrauFano ParesFano
JsonProjetivo       ← $"{\"q\":_,\"pontos\":_,\"retas\":_,\"pontos\_por\_reta\":_,\"retas\_por\_ponto\":_}" VapiProjetivo PontosApiProjetivo PontosApiProjetivo PorRetaApiProjetivo PorRetaApiProjetivo

# ---------- comandos de impressão ----------

CmdVersao ← (
  &p "ARA 382 1.0.0"
)

CmdFano ← (
  &p "PAINEL 1 — O plano de Fano, PG(2,2)"
  &p "Retas (transladados de {0,1,3} mod 7):"
  ≡(&p) LinhasFano
  &p "Incidência (■ = ponto na reta):"
  ≡(&p LinhaAzulejos) IncFano
  &p $"Pontos: _  retas: _  pontos por reta: _  retas por ponto: _" NumLinhasFano NumIncFano GrauFano GrauFano
  &p $"Pares de pontos: _; cada par em exatamente 1 reta (λ=1)." ParesFano
  &p $"NNᵀ tem diagonal _ e fora da diagonal _: NNᵀ = 2I + J." DiagNnt ForaNnt
  &p "Duas retas quaisquer se encontram em exatamente 1 ponto."
)

SteinerValido ← (
  &p $"PAINEL 2 — Sistema de Steiner triplo S(2,3,_)" Vsteiner
  &p LinhaSteiner Vsteiner
  &p $"Conferência: b×3 = _ = C(v,2); cada par em exatamente 1 bloco." ×3BlocosSteiner Vsteiner
  &p "Existe se, e somente se, v ≡ 1 ou 3 (mod 6), v ≥ 7 (Kirkman–Steiner)."
)

SteinerInvalido ← (
  &p $"Sem sistema de Steiner triplo para v=_: é preciso v ≥ 7 e v ≡ 1 ou 3 (mod 6)." Vsteiner
  &p "Experimente v = 7, 9, 13, 15, 19, 21, 25."
)

CmdSteiner ← ⨬(SteinerInvalido|SteinerValido)ValidoSteiner Vsteiner

CmdBibd ← (
  &p "PAINEL 3 — BIBD: bk = vr e r(k-1) = λ(v-1)"
  ≡(&p LinhaBibd) ExemplosBibd
  &p "Quem é quem: (7,3,1) Fano; (9,3,1) plano afim de ordem 3;"
  &p "(13,4,1) projetivo de ordem 3; (11,5,2) biplano de Paley;"
  &p "(16,6,2) biplano de Hadamard; (21,5,1) projetivo de ordem 4;"
  &p "(15,3,1) colegiais de Kirkman; (7,4,2) complementar do Fano."
  &p "Desigualdade de Fisher: b ≥ v, com igualdade só nos simétricos."
)

HadamardOito ← (
  &p "PAINEL 4 — Hadamard de Sylvester, ordem 8"
  ≡(&p LinhaSinais) Hoito
  &p $"Ortogonalidade: (H·Hᵀ)₀₀ = _ e fora da diagonal 0; H·Hᵀ = 8I." OrtOitoZero
  &p $"|det H| = 8⁴ = _ (máximo possível, desigualdade de Hadamard)." DetOito
  &p "As 8 linhas e suas negativas formam código de 16 palavras,"
  &p "comprimento 8 e distância mínima 4."
)

HadamardDoze ← (
  &p "PAINEL 4 — Hadamard de Paley, ordem 12"
  &p "Resíduos quadráticos mod 11: {1,3,4,5,9}."
  ≡(&p LinhaSinais) Hdoze
  &p $"Ortogonalidade: (H·Hᵀ)₀₀ = _ e fora da diagonal 0; H·Hᵀ = 12I." OrtDozeZero
  &p $"|det H| = 12⁶ = _." DetDoze
  &p "Normalizada e sem a primeira linha/coluna, os +1 desenham"
  &p "o biplano (11,5,2): 11 blocos de 5, cada par em 2 blocos."
)

HadamardDezesseis ← (
  &p "PAINEL 4 — Hadamard de Sylvester, ordem 16"
  ≡(&p LinhaSinais) Hdezesseis
  &p $"Ortogonalidade: (H·Hᵀ)₀₀ = _ e fora da diagonal 0; H·Hᵀ = 16I." OrtDezesseisZero
  &p $"|det H| = 16⁸ = _." DetDezesseis
)

HadamardInvalido ← (
  &p $"Ordem _ não está no painel: este agente constrói 8 e 16 (Sylvester) e 12 (Paley)." Vhadamard
  &p "Hadamard só pode existir em ordem 1, 2 ou múltiplo de 4;"
  &p "a menor ordem desconhecida é 668 (conjectura de Hadamard)."
)

CmdHadamard ← ⨬(HadamardInvalido|⨬(HadamardOito|HadamardDoze|HadamardDezesseis)⊗8_12_16Vhadamard)∊8_12_16Vhadamard

ProjetivoValido ← (
  &p $"PAINEL 5 — Plano projetivo finito de ordem _" Vprojetivo
  &p LinhaProjetivo Vprojetivo
  &p $"Cada ponto está em _ retas; duas retas se encontram em 1 ponto." +1Vprojetivo
  &p "Ordens conhecidas são potências de primo: 2, 3, 4, 5, 7, 8, 9, 11, 13..."
)

ProjetivoInvalido ← (
  &p $"Ordem _ fora do painel: ordens conhecidas são potências de primo (2, 3, 4, 5, 7, 8, 9, 11, 13)." Vprojetivo
  &p "Ordem 6 não existe (Bruck–Ryser); ordem 10 foi refutada por"
  &p "busca computacional (1989); ordem 12 segue em aberto."
)

CmdProjetivo ← ⨬(ProjetivoInvalido|ProjetivoValido)∊2_3_4_5_7_8_9_11_13Vprojetivo

CmdDiferencas ← (
  &p "PAINEL 6 — Conjuntos de diferenças (v,k,λ)"
  &p $"{0,1,3} mod 7, contagem de diferenças: _" ContFano
  &p "  -> (7,3,1): cada diferença não nula aparece 1 vez: o Fano."
  &p $"{0,1,3,9} mod 13: _" ContSinger
  &p "  -> (13,4,1): Singer, o plano projetivo de ordem 3."
  &p $"{1,3,4,5,9} mod 11: _" ContPaley
  &p "  -> (11,5,2): Paley, o biplano; também gera Hadamard 12."
  &p $"{0,1,4,14,16} mod 21: _" ContVinteUm
  &p "  -> (21,5,1): o plano projetivo de ordem 4."
  &p "A primeira contagem é k (diferença 0); as demais são λ."
)

CmdDemo ← (
  &p "ARA 382 — Desenhos combinatórios em Uiua"
  &p "Cada par, exatamente um azulejo"
  &p ""
  CmdFano
  &p ""
  &p "PAINEL 2 — Sistemas de Steiner triplos S(2,3,v)"
  ≡(&p LinhaSteiner) 7_9_13_15_19_21
  &p "v=15 é o problema das colegiais de Kirkman: 35 trios, 7 dias."
  &p ""
  CmdBibd
  &p ""
  HadamardOito
  &p ""
  &p "PAINEL 5 — Planos projetivos finitos: pontos = q²+q+1"
  ≡(&p LinhaProjetivo) 2_3_4_5_7_8_9
  &p "Ordem 6 não existe; ordem 10 caiu em 1989; ordem 12, em aberto."
  &p ""
  CmdDiferencas
)

CmdGrafico ← (
  &p GraficoSvg
)

CmdPagina ← (
  &p Pagina
)

CmdAjuda ← (
  &p "ARA 382 — Desenhos combinatórios em Uiua"
  &p "Cada par, exatamente um azulejo"
  &p ""
  &p "Uso: ./bin/ara382 <comando> [número]"
  &p "  --version      ARA 382 1.0.0"
  &p "  demo           demonstração determinística completa"
  &p "  fano           plano de Fano: retas e incidência em azulejos"
  &p "  steiner [v]    sistema triplo S(2,3,v), padrão v=15"
  &p "  bibd           parâmetros (v,k,λ) -> b, r de exemplos clássicos"
  &p "  hadamard [n]   matriz de Hadamard, n = 8, 12 ou 16 (padrão 8)"
  &p "  projetivo [q]  plano projetivo de ordem q (padrão 3)"
  &p "  diferencas     conjuntos de diferenças e suas contagens"
  &p "  grafico        SVG do mosaico (stdout)"
  &p "  pagina         página HTML do painel (stdout)"
  &p "  api <rota> [n] JSON: resumo, fano, steiner, bibd, hadamard,"
  &p "                 projetivo, diferencas"
  &p "  testes         verificações internas em Uiua"
  &p "  ajuda          esta ajuda"
  &p ""
  &p "Web: make serve  ->  http://127.0.0.1:3820"
)

CmdDesconhecido ← (
  &p $"Comando desconhecido: _" Cmd
  &p ""
  CmdAjuda
)

# ---------- API JSON ----------

ApiResumo ← (
  &p "{\"projeto\":\"ARA 382\",\"linguagem\":\"Uiua\",\"slogan\":\"Cada par, exatamente um azulejo\",\"porta\":3820,\"fano_pontos\":7,\"fano_retas\":7,\"hadamard_ordens\":[8,12,16]}"
)

ApiFano ← (
  &p JsonFano
)

ApiSteiner ← (
  ⨬(&p $"{\"erro\":\"v deve ser >= 7 e congruente a 1 ou 3 mod 6\",\"v\":_}" VapiSteiner
  | &p $"{\"v\":_,\"k\":3,\"lambda\":1,\"b\":_,\"r\":_,\"pares\":_}" VapiSteiner BlocosSteiner VapiSteiner RepSteiner VapiSteiner ×3BlocosSteiner VapiSteiner
  )ValidoSteiner VapiSteiner
)

ApiBibd ← (
  &p "{\"exemplos\":8,\"fano\":{\"v\":7,\"k\":3,\"lambda\":1,\"b\":7,\"r\":3},\"afim_ordem_3\":{\"v\":9,\"k\":3,\"lambda\":1,\"b\":12,\"r\":4},\"paley\":{\"v\":11,\"k\":5,\"lambda\":2,\"b\":11,\"r\":5},\"kirkman\":{\"v\":15,\"k\":3,\"lambda\":1,\"b\":35,\"r\":7},\"fisher\":\"b >= v\"}"
)

ApiHadamard ← (
  ⨬(&p $"{\"erro\":\"n deve ser 8, 12 ou 16\",\"n\":_}" VapiHadamard
  | &p $"{\"n\":_,\"construcao\":\"_\",\"ortogonalidade\":\"H*H^T = _I\",\"det\_abs\":_}" VapiHadamard ConstrucaoHadamard VapiHadamard DetHadamard
  )∊8_12_16VapiHadamard
)

ApiProjetivo ← (
  ⨬(&p $"{\"erro\":\"q deve ser potencia de primo entre 2 e 13\",\"q\":_}" VapiProjetivo
  | &p JsonProjetivo
  )∊2_3_4_5_7_8_9_11_13VapiProjetivo
)

ApiDiferencas ← (
  &p "{\"fano\":{\"v\":7,\"k\":3,\"lambda\":1},\"singer\":{\"v\":13,\"k\":4,\"lambda\":1},\"paley\":{\"v\":11,\"k\":5,\"lambda\":2},\"projetivo_4\":{\"v\":21,\"k\":5,\"lambda\":1}}"
)

ApiDesconhecida ← (
  &p $"{\"erro\":\"rota desconhecida\",\"rota\":\"_\"}" Rota
)

CmdApi ← (
  ⨬(ApiResumo|ApiFano|ApiSteiner|ApiBibd|ApiHadamard|ApiProjetivo|ApiDiferencas|ApiDesconhecida)⊗[□"resumo" □"fano" □"steiner" □"bibd" □"hadamard" □"projetivo" □"diferencas"]□Rota
)

# ---------- testes internos ----------

Verificacoes ← [
  =7⧻LinhasFano
  =7⧻IncFano
  ≍3_3_3_3_3_3_3≡/+IncFano
  ≍3_3_3_3_3_3_3/+IncFano
  =21/+/+IncFano
  =3⊡0_0NntFano
  =3⊡6_6NntFano
  =1⊡0_1NntFano
  =1⊡3_5NntFano
  =1⊡6_0NntFano
  ≍0_1_3⊡0LinhasFano
  ≍0_2_6⊡6LinhasFano
  =21÷2×6 7
  =7BlocosSteiner 7
  =12BlocosSteiner 9
  =26BlocosSteiner 13
  =35BlocosSteiner 15
  =57BlocosSteiner 19
  =70BlocosSteiner 21
  =100BlocosSteiner 25
  =3RepSteiner 7
  =7RepSteiner 15
  =6RepSteiner 13
  =1ValidoSteiner 15
  =1ValidoSteiner 9
  =1ValidoSteiner 21
  =0ValidoSteiner 14
  =0ValidoSteiner 8
  =0ValidoSteiner 6
  =3BibdR 7_3_1
  =7BibdB 7_3_1
  =4BibdR 9_3_1
  =12BibdB 9_3_1
  =4BibdR 13_4_1
  =13BibdB 13_4_1
  =5BibdR 11_5_2
  =11BibdB 11_5_2
  =6BibdR 16_6_2
  =16BibdB 16_6_2
  =21BibdB 21_5_1
  =4BibdR 7_4_2
  =7BibdB 7_4_2
  ≥9BibdB 9_3_1
  ≍×4⊞=⇡4⇡4 OrtQuatro
  ≍×8⊞=⇡8⇡8 OrtOito
  ≍×12⊞=⇡12⇡12 OrtDoze
  ≍×16⊞=⇡16⇡16 OrtDezesseis
  ≍8_0_0_0_0_0_0_0≡/+Hoito
  ≍12_0_0_0_0_0_0_0_0_0_0_0≡/+Hdoze
  =1/↥♭Hoito
  =¯1/↧♭Hoito
  =1/↥♭Hdoze
  =¯1/↧♭Hdoze
  =4096ⁿ4 8
  =2985984ⁿ6 12
  =4294967296ⁿ8 16
  =0/+/+Qpaley
  ≍↯11_11[0]+Qpaley ⍉Qpaley
  ≍3_1_1_1_1_1_1ContFano
  ≍4_1_1_1_1_1_1_1_1_1_1_1_1ContSinger
  ≍5_2_2_2_2_2_2_2_2_2_2ContPaley
  ≍5_1_1_1_1_1_1_1_1_1_1_1_1_1_1_1_1_1_1_1_1ContVinteUm
  =7Pontos 2
  =13Pontos 3
  =21Pontos 4
  =31Pontos 5
  =57Pontos 7
  =73Pontos 8
  =91Pontos 9
  =133Pontos 11
  =183Pontos 13
  >0⧻GraficoSvg
  >0⧻Pagina
  =@<⊡0GraficoSvg
  >0/+⌕"azulejo"Pagina
  >0/+⌕"Fano"GraficoSvg
]

CmdTestes ← (
  &p $"Testes internos em Uiua: _/_ verificações passaram." /+Verificacoes ⧻Verificacoes
  ⍤"falha nos testes internos do ARA 382" =⧻Verificacoes /+Verificacoes
)

# ---------- despacho ----------

Comandos ← [□"--version" □"demo" □"fano" □"steiner" □"bibd" □"hadamard" □"projetivo" □"diferencas" □"grafico" □"pagina" □"api" □"testes" □"ajuda"]
⨬(CmdVersao|CmdDemo|CmdFano|CmdSteiner|CmdBibd|CmdHadamard|CmdProjetivo|CmdDiferencas|CmdGrafico|CmdPagina|CmdApi|CmdTestes|CmdAjuda|CmdDesconhecido)⊗Comandos □Cmd
