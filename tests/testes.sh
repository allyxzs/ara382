#!/bin/sh
# Testes de integração do ARA 382.
set -eu
cd "$(dirname "$0")/.."
falhas=0
total=0
conferir() {
    total=$((total + 1))
    if [ "$1" = "$2" ]; then
        :
    else
        falhas=$((falhas + 1))
        echo "FALHOU: $3 (esperado [$2], obtido [$1])"
    fi
}
contem() {
    total=$((total + 1))
    case "$1" in
        *"$2"*) : ;;
        *) falhas=$((falhas + 1)); echo "FALHOU: $3 não contém [$2]" ;;
    esac
}

conferir "$(./bin/ara382 --version)" "ARA 382 1.0.0" "versão"
demo=$(./bin/ara382 demo)
contem "$demo" "Cada par, exatamente um azulejo" "demo slogan"
contem "$demo" "[0 1 3]" "demo Fano reta"
contem "$demo" "NNᵀ = 2I + J" "demo NNt"
contem "$demo" "v=15  b=35 blocos  r=7" "demo Kirkman"
contem "$demo" "v=11 k=5 λ=2  ->  b=11 blocos, r=5" "demo Paley BIBD"
contem "$demo" "H·Hᵀ = 8I" "demo Hadamard"
contem "$demo" "|det H| = 8⁴ = 4096" "demo determinante"
contem "$demo" "q=3  pontos=retas=13" "demo projetivo"
contem "$demo" "{0,1,3,9} mod 13" "demo Singer"
contem "$(./bin/ara382 fano)" "Pares de pontos: 21" "fano"
contem "$(./bin/ara382 steiner 21)" "b=70 blocos  r=10" "steiner 21"
contem "$(./bin/ara382 steiner 14)" "Sem sistema de Steiner" "steiner inválido"
contem "$(./bin/ara382 bibd)" "Desigualdade de Fisher" "bibd"
contem "$(./bin/ara382 hadamard 12)" "H·Hᵀ = 12I" "hadamard 12"
contem "$(./bin/ara382 hadamard 9)" "menor ordem desconhecida é 668" "hadamard inválido"
contem "$(./bin/ara382 projetivo 4)" "pontos=retas=21" "projetivo 4"
contem "$(./bin/ara382 projetivo 6)" "Ordem 6 não existe" "projetivo 6"
contem "$(./bin/ara382 diferencas)" "(11,5,2): Paley" "diferenças"
contem "$(./bin/ara382 api resumo)" '"linguagem":"Uiua"' "api resumo"
contem "$(./bin/ara382 api fano)" '"pares":21' "api fano"
contem "$(./bin/ara382 api steiner 15)" '"b":35' "api steiner"
contem "$(./bin/ara382 api hadamard 12)" '"det_abs":2985984' "api hadamard"
contem "$(./bin/ara382 api projetivo 3)" '"pontos":13' "api projetivo"
contem "$(./bin/ara382 pagina)" "azulejos portugueses" "página"
contem "$(./bin/ara382 ajuda)" "grafico" "ajuda"

# grafico.svg gerado pelo núcleo deve ser byte-idêntico ao versionado
./bin/ara382 grafico > /tmp/ara382-grafico-teste.svg
total=$((total + 1))
if ! cmp -s /tmp/ara382-grafico-teste.svg assets/grafico.svg; then
    falhas=$((falhas + 1)); echo "FALHOU: grafico.svg difere do gerado"
fi

# testes internos em Uiua (76 verificações)
./bin/ara382 testes > /tmp/ara382-testes-teste.txt
contem "$(cat /tmp/ara382-testes-teste.txt)" "76/76" "testes Uiua"

echo "Integração: $((total - falhas))/$total passaram"
[ "$falhas" -eq 0 ]
