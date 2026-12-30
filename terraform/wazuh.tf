# Wazuh: só o "manager", que recebe os agentes e gera os alertas.
# O indexer e o dashboard ficam por decidir com o André (precisam de
# certificados e de bastante mais memória).

resource "docker_image" "wazuh" {
  count        = var.criar_wazuh ? 1 : 0
  name         = "wazuh/wazuh-manager:4.14.12"
  keep_locally = true
}

resource "docker_volume" "wazuh" {
  for_each = var.criar_wazuh ? {
    etc  = "/var/ossec/etc"
    logs = "/var/ossec/logs"
  } : {}
  name = "ainoc-wazuh-${each.key}"
}

resource "docker_container" "wazuh" {
  count    = var.criar_wazuh ? 1 : 0
  name     = "ainoc-wazuh"
  hostname = "wazuh"
  image    = docker_image.wazuh[0].image_id
  restart  = "unless-stopped"

  volumes {
    volume_name    = docker_volume.wazuh["etc"].name
    container_path = "/var/ossec/etc"
  }
  volumes {
    volume_name    = docker_volume.wazuh["logs"].name
    container_path = "/var/ossec/logs"
  }
  networks_advanced {
    name         = data.docker_network.gestao.name
    ipv4_address = "172.20.30.120"
  }
}
