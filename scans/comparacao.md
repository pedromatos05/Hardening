# Portas abertas antes e depois do hardening

## Rede de gestão

| Máquina | Endereço | Antes | Depois |
|---|---|---|---|
| r1 | 172.20.30.11 | 22/tcp, 161/udp | 22/tcp, 161/udp |
| r2 | 172.20.30.12 | 22/tcp, 161/udp | 22/tcp, 161/udp |
| r3 | 172.20.30.13 | 22/tcp, 161/udp | 22/tcp, 161/udp |
| fw1 | 172.20.30.14 | 22/tcp, 161/udp | 22/tcp, 161/udp |
| sw1 | 172.20.30.21 | 22/tcp, 161/udp | 22/tcp, 161/udp |
| dns1 | 172.20.30.31 | 22/tcp, 161/udp | 22/tcp, 161/udp |
| web1 | 172.20.30.32 | 22/tcp, 80/tcp, 161/udp | 22/tcp, 161/udp |
| client1 | 172.20.30.41 | 22/tcp, 161/udp | 22/tcp, 161/udp |

## Do client1 para os routers e a firewall

| Máquina | Endereço | Antes | Depois |
|---|---|---|---|
| r1 | 10.10.0.1 | 22/tcp, 161/udp | nenhuma |
| r2 | 10.255.0.2 | 22/tcp, 161/udp | nenhuma |
| r3 | 10.255.0.3 | 22/tcp, 161/udp | nenhuma |
| fw1 | 10.255.0.4 | 22/tcp, 161/udp | nenhuma |

## Do client1 para os servidores, através da firewall

| Máquina | Endereço | Antes | Depois |
|---|---|---|---|
| dns1 | 10.20.10.53 | 53/tcp | 53/tcp |
| web1 | 10.20.20.80 | 80/tcp | 80/tcp, 443/tcp |
