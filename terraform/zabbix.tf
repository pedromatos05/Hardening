# Zabbix: base de dados, servidor e página web.
# Usa as mesmas imagens e endereços do branch phases-2-4 do projeto original.

locals {
  zabbix = var.criar_zabbix ? 1 : 0
  zabbix_db = [
    "DB_SERVER_HOST=ainoc-postgres",
    "POSTGRES_USER=zabbix",
    "POSTGRES_DB=zabbix",
    "POSTGRES_PASSWORD=${random_password.zabbix_db.result}",
  ]
}

resource "random_password" "zabbix_db" {
  length  = 24
  special = false
}

# Rede só para a base de dados, que assim não fica visível no laboratório.
resource "docker_network" "interna" {
  count = local.zabbix
  name  = "ainoc-monitorizacao"
}

resource "docker_volume" "zabbix_db" {
  count = local.zabbix
  name  = "ainoc-zabbix-db"
}

resource "docker_image" "postgres" {
  count        = local.zabbix
  name         = "postgres:16-alpine"
  keep_locally = true
}

resource "docker_image" "zabbix_server" {
  count        = local.zabbix
  name         = "zabbix/zabbix-server-pgsql:alpine-7.4-latest"
  keep_locally = true
}

resource "docker_image" "zabbix_web" {
  count        = local.zabbix
  name         = "zabbix/zabbix-web-nginx-pgsql:alpine-7.4-latest"
  keep_locally = true
}

resource "docker_container" "postgres" {
  count   = local.zabbix
  name    = "ainoc-postgres"
  image   = docker_image.postgres[0].image_id
  restart = "unless-stopped"
  env     = local.zabbix_db

  volumes {
    volume_name    = docker_volume.zabbix_db[0].name
    container_path = "/var/lib/postgresql/data"
  }
  networks_advanced {
    name = docker_network.interna[0].name
  }
}

resource "docker_container" "zabbix_server" {
  count   = local.zabbix
  name    = "ainoc-zabbix-server"
  image   = docker_image.zabbix_server[0].image_id
  restart = "unless-stopped"
  env     = local.zabbix_db

  networks_advanced {
    name = docker_network.interna[0].name
  }
  networks_advanced {
    name         = data.docker_network.gestao.name
    ipv4_address = "172.20.30.100"
  }
  depends_on = [docker_container.postgres]
}

resource "docker_container" "zabbix_web" {
  count   = local.zabbix
  name    = "ainoc-zabbix-web"
  image   = docker_image.zabbix_web[0].image_id
  restart = "unless-stopped"
  env     = concat(local.zabbix_db, ["ZBX_SERVER_HOST=ainoc-zabbix-server", "PHP_TZ=Europe/Lisbon"])

  # Só acessível a partir deste PC.
  ports {
    internal = 8080
    external = 8080
    ip       = "127.0.0.1"
  }
  networks_advanced {
    name = docker_network.interna[0].name
  }
  networks_advanced {
    name         = data.docker_network.gestao.name
    ipv4_address = "172.20.30.101"
  }
  depends_on = [docker_container.zabbix_server]
}
