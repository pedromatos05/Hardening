variable "criar_zabbix" {
  description = "Criar o Zabbix (Fernando). Pôr a false se o grupo usar o docker-compose do branch phases-2-4."
  type        = bool
  default     = true
}

variable "criar_wazuh" {
  description = "Criar o servidor Wazuh (André)."
  type        = bool
  default     = true
}
