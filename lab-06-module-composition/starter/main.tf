# =====================================================================
# Lab 06 — STARTER: đây là MONOLITH cần được refactor thành 2 modules.
#
# Mục tiêu: refactor file này sao cho:
#   1. Network được tạo bởi module "./modules/network".
#   2. 3 service (web/api/worker) được dựng bởi module "./modules/service",
#      gọi 2 lần — module "service_east" và module "service_west" — vì
#      mỗi service được deploy vào 1 region khác nhau qua provider alias.
#
# Sau khi refactor:
#   - File monolith này biến thành ngắn (~50 dòng): chỉ locals + 3 module call.
#   - Không còn docker_network / docker_container / docker_image ở root.
#
# Đọc README "Yêu cầu cụ thể" + HINTS để biết cấu trúc module.
# =====================================================================
locals {

  services = {
    web = {
      region        = "east"
      image         = "nginx:1.27-alpine"
      external_port = 8100
      replicas      = 2
    }
    api = {
      region        = "west"
      image         = "nginx:1.27-alpine"
      external_port = 8102
      replicas      = 1
    }
    worker = {
      region        = "east"
      image         = "nginx:1.27-alpine"
      external_port = 8103
      replicas      = 1
    }
  }

  services_east = { for k, v in local.services : k => v if v.region == "east" }
  services_west = { for k, v in local.services : k => v if v.region == "west" }
}

module "network" {
  source = "./modules/network"

  name = "tflab-06-net"
  labels = {
    env = "dev"
  }
}

module "service_east" {
  source   = "./modules/service"
  for_each = local.services_east

  providers = {
    docker.target = docker.east
  }

  name          = each.key
  image         = each.value.image
  external_port = each.value.external_port
  network_name  = module.network.name
  replicas      = each.value.replicas

  labels = {
    region = "east"
    role   = each.key
  }
}

module "service_west" {
  source   = "./modules/service"
  for_each = local.services_west

  providers = {
    docker.target = docker.west
  }

  name          = each.key
  image         = each.value.image
  external_port = each.value.external_port
  network_name  = module.network.name
  replicas      = each.value.replicas

  labels = {
    region = "west"
    role   = each.key
  }
}
