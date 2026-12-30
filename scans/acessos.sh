#!/usr/bin/env bash
# O nmap mostra que portas estão abertas. Este script mostra se os acessos
# fracos funcionam mesmo.  Uso: scans/acessos.sh | tee scans/antes/acessos.txt
set -uo pipefail
cd "$(dirname "$0")/.."
no() { docker exec "clab-ainoc-$1" "${@:2}" 2>/dev/null; }
SSH="sshpass -p netops-lab ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=5"

teste() {   # teste <descrição> <comando...>: diz SIM se o comando funcionar
    local nome=$1; shift
    if "$@" >/dev/null 2>&1; then r=SIM; else r=NÃO; fi
    printf '%-4s %s\n' "$r" "$nome"
}
ssh_password() { no "$1" $SSH "netops@$2" 'show version' | grep -q FRRouting; }
# Entra no modo de configuração sem alterar nada. Usa a chave, se já existir acesso
# por chave, ou a password conhecida.
netops_configura() {
    local o="-T -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=5"
    { echo 'configure terminal' | ssh $o -o BatchMode=yes -i ansible/segredos/netops netops@172.20.30.12 ||
      echo 'configure terminal' | sshpass -p netops-lab ssh $o -o PubkeyAuthentication=no netops@172.20.30.12
    } 2>/dev/null | grep -q '(config)#'
}
snmp_v2c()     { no r1 snmpget -v2c -c ainoc-ro -t 2 -r 0 172.20.30.12 1.3.6.1.2.1.1.5.0 | grep -q r2; }
http_claro()   { no client1 curl -s -m 3 http://10.20.20.80/ | grep -q 'web1 OK'; }
https_ok()     { no client1 curl -sk -m 3 https://10.20.20.80/ | grep -q 'web1 OK'; }

echo "Acessos fracos (depois do hardening devem dar NÃO)"
teste "SSH com a password conhecida, de client1 para r1"        ssh_password client1 10.10.0.1
teste "SSH com a password conhecida, na rede de gestão"         ssh_password r1 172.20.30.12
teste "client1 chega à porta SSH do r1"                         no client1 nc -z -w 2 10.10.0.1 22
teste "Conta \"só leitura\" netops pode alterar um router"      netops_configura
teste "SNMP v2c com a community conhecida"                      snmp_v2c
teste "Site entregue sem encriptação (HTTP)"                    http_claro
teste "Site também acessível pela rede de gestão"               no r1 nc -z -w 2 172.20.30.32 80
echo
echo "Acessos corretos (depois do hardening deve dar SIM)"
teste "Site por HTTPS"                                          https_ok
