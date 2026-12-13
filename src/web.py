#!/usr/bin/env python3
"""Despachante web mínimo do ARA 382.

O núcleo matemático é todo em Uiua (src/ara382.ua); este arquivo só
escuta em 127.0.0.1:3820 e repassa as rotas para o executável,
porque o Uiua de linha de comando não expõe um servidor HTTP simples.
"""
import json
import subprocess
import sys
from http.server import BaseHTTPRequestHandler, HTTPServer
from pathlib import Path
from urllib.parse import parse_qs, urlparse

RAIZ = Path(__file__).resolve().parent.parent
BIN = RAIZ / "bin" / "ara382"
ROTAS_API = {"resumo", "fano", "steiner", "bibd", "hadamard",
             "projetivo", "diferencas"}
# parâmetro de consulta e validação de cada rota com número
PARAMETROS = {
    "steiner": ("v", lambda v: v >= 7 and v % 6 in (1, 3),
                "v deve ser >= 7 e congruente a 1 ou 3 mod 6"),
    "hadamard": ("n", lambda n: n in (8, 12, 16),
                 "n deve ser 8, 12 ou 16"),
    "projetivo": ("q", lambda q: q in (2, 3, 4, 5, 7, 8, 9, 11, 13),
                  "q deve ser potencia de primo entre 2 e 13"),
}


def rodar(*args):
    r = subprocess.run([str(BIN), *args], capture_output=True, text=True,
                       timeout=120)
    return r.stdout


class Manipulador(BaseHTTPRequestHandler):
    def responder(self, codigo, corpo, tipo="application/json; charset=utf-8"):
        dados = corpo.encode("utf-8")
        self.send_response(codigo)
        self.send_header("Content-Type", tipo)
        self.send_header("Content-Length", str(len(dados)))
        self.end_headers()
        self.wfile.write(dados)

    def do_GET(self):
        url = urlparse(self.path)
        if url.path == "/":
            self.responder(200, rodar("pagina"), "text/html; charset=utf-8")
            return
        if url.path.startswith("/api/"):
            rota = url.path[len("/api/"):]
            if rota not in ROTAS_API:
                self.responder(404, json.dumps({"erro": "rota desconhecida"}))
                return
            if rota in PARAMETROS:
                nome, valido, mensagem = PARAMETROS[rota]
                bruto = parse_qs(url.query).get(nome, [None])[0]
                if bruto is not None:
                    if not bruto.isdigit() or not valido(int(bruto)):
                        self.responder(400, json.dumps({"erro": mensagem}))
                        return
                    self.responder(200, rodar("api", rota, bruto).strip())
                    return
            self.responder(200, rodar("api", rota).strip())
            return
        self.responder(404, json.dumps({"erro": "rota desconhecida"}))

    def do_POST(self):
        self.responder(405, json.dumps({"erro": "método não permitido"}))

    do_PUT = do_POST
    do_DELETE = do_POST

    def log_message(self, *args):
        pass


if __name__ == "__main__":
    porta = int(sys.argv[1]) if len(sys.argv) > 1 else 3820
    HTTPServer(("127.0.0.1", porta), Manipulador).serve_forever()
