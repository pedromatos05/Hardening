# Hardening do laboratório: nmap, Ansible e Terraform

Parte do Pedro no trabalho de grupo. A ideia em quatro passos: **medir** com o nmap,
**proteger** com o Ansible, **medir outra vez** com os mesmos scans, e **criar** com o
Terraform os servidores de monitorização que faltam.

| Ferramenta | O que faz aqui | Onde está |
|---|---|---|
| Containerlab | Cria a rede e as 8 máquinas (já existia) | `lab/` |
| nmap | Mostra as portas abertas, antes e depois | `scans/` |
| Ansible | Configura e protege as 8 máquinas | `ansible/` |
| Terraform | Cria os servidores Zabbix e Wazuh | `terraform/` |

## Como correr

Tudo dentro da distribuição Containerlab, numa janela que fica aberta:

```bash
cd ~/Hardening
make up               # cria o laboratório, ainda sem proteção
make smoke            # confirma que funciona
make harden           # aplica o hardening
make smoke-hardened   # confirma que continua a funcionar e que os acessos fracos fecharam
make servers          # cria o Zabbix e o Wazuh (pede confirmação)
```

O `make up` recria as máquinas do zero, **sem hardening**. Por isso, a seguir a um
`make up` é sempre preciso um `make harden`. É também a forma de repetir a demonstração.

Se fechares a janela, o WSL desliga tudo. Ao reabrir, repete `make up` e `make harden`; os
servidores do Terraform voltam sozinhos.

## O que estava mal e o que mudou

| Problema (antes) | Risco | Solução (depois) | Ficheiro |
|---|---|---|---|
| SSH aceita a password `netops-lab`, que está no repositório | Qualquer pessoa entra | Só com chave; password anulada | `tasks/ssh.yml` |
| SSH e SNMP respondem em todas as interfaces | Um utilizador normal (client1) chega à gestão dos routers | Só respondem na rede de gestão | `templates/` |
| A conta `netops`, dita "só leitura", podia alterar os routers | Desligar ou desviar a rede | Só aceita comandos `show` | `files/so-leitura` |
| SNMP v2c | A community viaja sem encriptação | SNMPv3 com SHA-256 e AES | `tasks/snmp.yml` |
| Site só em HTTP, visível também na rede de gestão | O tráfego pode ser lido e alterado | HTTPS; a porta 80 só reencaminha | `tasks/https.yml` |
| Routers enviam redirects ICMP | Ajudam a desviar tráfego | Desligados | `tasks/kernel.yml` |

As regras da firewall não foram alteradas. A 443 já estava permitida, só não tinha serviço.

## A prova

- [`scans/comparacao.md`](../scans/comparacao.md): portas abertas antes e depois.
- [`scans/antes/acessos.txt`](../scans/antes/acessos.txt) e
  [`scans/depois/acessos.txt`](../scans/depois/acessos.txt): acessos fracos que funcionavam
  e deixaram de funcionar.

**Como ler o resultado.** Na rede de gestão, as portas 22 e 161 continuam abertas, e é o
esperado: os administradores e o Zabbix precisam delas. O que mudou foi a forma de entrar
(chave e SNMPv3), que um scan de portas não mostra e o `acessos.txt` mostra. A diferença
visível no nmap é a vista do client1, que deixou de ver as portas de gestão.

## Perguntas prováveis na aula

- **Porquê Ansible e não comandos à mão?** Aplica o mesmo às 8 máquinas e pode repetir-se:
  a segunda execução dá `changed=0`, porque só muda o que não está certo.
- **Como entra o Ansible nas máquinas?** Por `docker exec`, como se fosse a consola. Um erro
  no SSH não nos deixa de fora. Em máquinas reais seria por SSH.
- **Porquê Terraform se já há Containerlab?** O Containerlab cria a rede; o Terraform cria os
  servidores à volta dela. `terraform destroy` apaga-os sem tocar no laboratório.
- **Onde estão as passwords?** Em `ansible/segredos/` e no estado do Terraform, criadas
  em cada PC e fora do git.

## A combinar com o grupo

- **Fernando (Zabbix):** o Terraform cria o Zabbix com as imagens e os endereços do branch
  `phases-2-4` do projeto original. Usem um ou outro, nunca os dois: com o docker-compose,
  `criar_zabbix = false`. A leitura das máquinas passa a ser por SNMPv3 (utilizador
  `monitor`, passwords em `ansible/segredos/`). Mudar já a password inicial da página.
- **André (Wazuh):** só está criado o manager (172.20.30.120), que recebe os agentes. Sem o
  indexer e o dashboard não há página web, e os registos mostram avisos por causa disso.
- **Miguel (firewall):** a proteção das próprias máquinas foi feita limitando onde os
  serviços respondem. Falta uma regra de `input` na firewall, que é da parte dele.

## Limites

- O certificado do site é autoassinado, por isso o browser mostra um aviso.
- O OSPF continua sem autenticação entre routers. Seria o próximo passo.
