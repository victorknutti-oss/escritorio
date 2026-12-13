#!/usr/bin/env python3
"""Fila dos Nemos, num comando só.

  ./ferramentas/fila.py              mostra onde cada Nemo está
  ./ferramentas/fila.py libera <N>   libera já o lote [VICTOR] do Nemo N
  ./ferramentas/fila.py segura <N>   segura o lote [VICTOR] avisado (sem isso, ele começa sozinho em 10 min)
  ./ferramentas/fila.py manda <N> "texto"  recado pro Nemo N (entregue quando ele estiver parado)
  ./ferramentas/fila.py novo <N>     Nemo N recomeça o lote atual numa conversa nova
                                     (ex.: depois de interromper); a fila abre quando ele estiver parado

Os lotes ficam em areas/fila-lotes-n<N>.md (um "## Lote k" por lote). O controle fica fora do
projeto, em ~/.local/share/escritorio-fila/, e só a fila mexe nele.
"""

import importlib.util
import json
import sqlite3
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
spec = importlib.util.spec_from_file_location("fila", ROOT / "ferramentas/nemo-loop.py")
fila = importlib.util.module_from_spec(spec)
spec.loader.exec_module(fila)


def status():
    fila.atualiza_sessoes()
    db = sqlite3.connect(f"{fila.DB.as_uri()}?mode=ro", uri=True, timeout=3)
    filas = fila.le_filas()
    try:
        revisoes = json.loads((fila.STORE / "estado.json").read_text())
    except FileNotFoundError:
        revisoes = {}
    for n in fila.COM_FILA:
        sessao = fila.AGENTS[n][0]
        _, texto, k = fila.lote_atual(n)
        marca = filas.get(str(n), {})
        if k is None:
            onde = "fila vazia, parado"
        elif "[VICTOR]" in fila.nome_secao(texto) and marca.get("liberado") != k:
            if marca.get("segurado") == k:
                onde = f"segurado por você: {fila.nome_secao(texto)[3:]}  (fila.py libera {n})"
            else:
                resta = max(0, int((marca.get("avisado_em", 0) + fila.ESPERA_VICTOR - time.time()) / 60))
                onde = f"pede seu ok, começa sozinho em ~{resta} min: {fila.nome_secao(texto)[3:]}  (fila.py segura {n})"
        else:
            if not fila.idle(db, sessao) or fila.running(sessao):
                estado = "trabalhando"
            else:
                vigia = revisoes.get("vigia", {}).get(str(n), {})
                estado = estado_ocioso(db, n, sessao, marca, revisoes.get(str(n), {}), vigia)
            onde = f"{estado} · {fila.nome_secao(texto)[3:]}"
        print(f"Nemo {n}: {onde}")
    for n, motivo in fila.FORA_DA_FILA.items():
        print(f"Nemo {n}: fora da fila ({motivo})")


def estado_ocioso(db, numero, sessao, marca, revisao, vigia):
    if marca.get("recado"):
        return "aguarda recado da fila"
    if marca.get("pendente") or marca.get("abrir"):
        return "aguarda conversa nova"
    if marca.get("escalando") or marca.get("limite_ate"):
        return "aguarda revisão de escalada"

    entrega = fila.report(db, numero, sessao)
    if entrega:
        if entrega[1] == revisao.get("id") and revisao.get("aguarda_pronto"):
            return "aguarda Pronto-Nemo compartilhado"
        if entrega[1] != revisao.get("id") or not revisao.get("done"):
            return "aguarda revisão do gerente"
        resultado = revisao.get("review", {})
        if resultado.get("decisao") == "intervencao":
            motivo = fila.OCULTAR.sub("[redigido]", resultado.get("revisao", ""))
            return f"aguarda intervenção ({motivo})" if motivo else "aguarda intervenção"

    bloqueio = vigia.get("bloqueio")
    if bloqueio and fila.ultima_ordem(db, sessao)[0] == vigia.get("ordem"):
        return f"pausado pelo vigia ({bloqueio})"

    erro = fila.ultimo_erro(db, sessao)
    if fila.COTA.search(erro):
        return "parado por cota ou acesso do provedor"
    if '"status":429' in erro:
        return "parado por limite temporário (429)"
    return "parado"


def main():
    args = sys.argv[1:]
    if not args:
        return status()
    if len(args) >= 2 and args[1] in tuple(map(str, fila.FORA_DA_FILA)):
        sys.exit(f"Nemo {args[1]} fora da fila ({fila.FORA_DA_FILA[int(args[1])]}).")
    ativos = tuple(map(str, fila.COM_FILA))
    if len(args) >= 3 and args[0] == "manda" and args[1] in ativos:
        texto = " ".join(args[2:]).strip()
        fila.marca_fila(int(args[1]), recado=texto)
        fila.diario(f"Victor (pela conversa do Gerente) mandou recado ao Nemo {args[1]}.")
        return print(f"Recado guardado; o Nemo {args[1]} recebe assim que estiver parado.")
    if len(args) != 2 or args[0] not in ("libera", "segura", "novo") or args[1] not in ativos:
        sys.exit(__doc__)
    n = int(args[1])
    if args[0] == "segura":
        k = fila.le_filas().get(str(n), {}).get("avisado")
        if not k:
            sys.exit(f"Nemo {n} não tem lote pedindo permissão.")
        fila.marca_fila(n, segurado=k)
        fila.diario(f"Victor segurou o Lote {k} do Nemo {n}.")
        print(f"Lote {k} do Nemo {n} segurado; só começa com fila.py libera {n}.")
    elif args[0] == "libera":
        k = fila.le_filas().get(str(n), {}).get("avisado")
        if not k:
            sys.exit(f"Nemo {n} não tem lote esperando liberação.")
        fila.marca_fila(n, liberado=k)
        fila.diario(f"Victor liberou o Lote {k} do Nemo {n}.")
        print(f"Lote {k} do Nemo {n} liberado; a fila abre em seguida.")
    else:
        fila.marca_fila(n, abrir=True, next=0)
        fila.diario(f"Victor pediu conversa nova para o Nemo {n} (mesmo lote).")
        print(f"Nemo {n}: a fila abre conversa nova com o lote atual quando ele estiver parado.")


if __name__ == "__main__":
    main()
