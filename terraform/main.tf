# Servidores de monitorização, criados em Docker e ligados à rede de gestão do
# laboratório. O Containerlab cria a rede e os routers; o Terraform só cria o
# que falta. A configuração de cada servidor é feita pelos colegas.

terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 4.7"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

provider "docker" {}

# Rede criada pelo Containerlab. "data" quer dizer: ler, não criar.
# Se o laboratório estiver desligado, o Terraform pára aqui com um erro.
data "docker_network" "gestao" {
  name = "ainoc-mgmt"
}
