#!/usr/bin/env python3
"""Compara os scans de scans/antes e scans/depois e escreve uma tabela Markdown.

Uso: python3 scans/comparar.py > scans/comparacao.md
"""
import xml.etree.ElementTree as ET
from pathlib import Path

PASTA = Path(__file__).parent
NOMES = {
    "172.20.30.11": "r1", "172.20.30.12": "r2", "172.20.30.13": "r3",
    "172.20.30.14": "fw1", "172.20.30.21": "sw1", "172.20.30.31": "dns1",
    "172.20.30.32": "web1", "172.20.30.41": "client1",
    "10.10.0.1": "r1", "10.255.0.2": "r2", "10.255.0.3": "r3", "10.255.0.4": "fw1",
    "10.20.10.53": "dns1", "10.20.20.80": "web1",
}
VISTAS = [
    ("Rede de gestão", ["tcp", "udp"]),
    ("Do client1 para os routers e a firewall", ["cliente-tcp", "cliente-udp"]),
    ("Do client1 para os servidores, através da firewall", ["firewall"]),
]


def portas_abertas(momento, scans):
    """Devolve {ip: {'22/tcp', ...}} só com as portas no estado 'open'."""
    resultado = {}
    for scan in scans:
        for host in ET.parse(PASTA / momento / f"{scan}.xml").iter("host"):
            ip = host.find("address[@addrtype='ipv4']").get("addr")
            portas = resultado.setdefault(ip, set())
            for porta in host.iter("port"):
                if porta.find("state").get("state") == "open":
                    portas.add(f"{porta.get('portid')}/{porta.get('protocol')}")
    return resultado


def texto(portas):
    return ", ".join(sorted(portas, key=lambda p: int(p.split("/")[0]))) or "nenhuma"


print("# Portas abertas antes e depois do hardening")
for titulo, scans in VISTAS:
    antes, depois = portas_abertas("antes", scans), portas_abertas("depois", scans)
    print(f"\n## {titulo}\n\n| Máquina | Endereço | Antes | Depois |\n|---|---|---|---|")
    for ip in antes:
        print(f"| {NOMES[ip]} | {ip} | {texto(antes[ip])} | {texto(depois.get(ip, set()))} |")
