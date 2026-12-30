#!/usr/bin/env bash
# Scans nmap do laboratório.  Uso: scans/scan.sh antes|depois
# Só toca nos endereços do laboratório e nunca substitui resultados existentes.
set -euo pipefail
cd "$(dirname "$0")"
pasta=${1:?"Uso: scans/scan.sh antes|depois"}
[ -e "$pasta/tcp.nmap" ] && { echo "Já existe scans/$pasta: apaga-o ou escolhe outro nome." >&2; exit 1; }
mkdir -p "$pasta"

GESTAO="172.20.30.11-14,21,31,32,41"
ROUTERS="10.10.0.1 10.255.0.2 10.255.0.3 10.255.0.4"   # r1, r2, r3 e fw1, vistos pelo client1
SERVIDORES="10.20.10.53 10.20.20.80"                   # dns1 e web1, atrás da firewall

# Corre o nmap dentro da rede do client1, sem instalar nada nele.
pid=$(docker inspect -f '{{.State.Pid}}' clab-ainoc-client1)
cliente() { sudo nsenter -t "$pid" -n nmap -n -Pn "$@"; }

echo "A correr 5 scans em paralelo (2 a 3 minutos)..."
{
    sudo nmap -n -sS -sV -p- -oA "$pasta/tcp" $GESTAO &
    sudo nmap -n -sU -sV -p 53,161,514 -oA "$pasta/udp" $GESTAO &
    cliente -sS -p- -oA "$pasta/firewall" $SERVIDORES &
    cliente -sS -p- -oA "$pasta/cliente-tcp" $ROUTERS &
    cliente -sU -p 161 -oA "$pasta/cliente-udp" $ROUTERS &
    wait
} >/dev/null
sudo chown -R "$(id -u):$(id -g)" "$pasta"
echo "Resultados em scans/$pasta"
