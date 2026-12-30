output "zabbix" {
  value = var.criar_zabbix ? "http://localhost:8080 (servidor em 172.20.30.100)" : "não criado"
}

output "wazuh" {
  value = var.criar_wazuh ? "manager em 172.20.30.120 (agentes: portas 1514 e 1515)" : "não criado"
}
