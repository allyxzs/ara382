# Makefile do ARA 382 — Desenhos combinatórios em Uiua.

.PHONY: build test demo grafico serve clean

build:
	./bin/ara382 --version

test:
	sh tests/testes.sh

demo:
	./bin/ara382 demo

grafico:
	./bin/ara382 grafico > assets/grafico.svg

serve:
	python3 src/web.py 3820

clean:
	rm -rf build
