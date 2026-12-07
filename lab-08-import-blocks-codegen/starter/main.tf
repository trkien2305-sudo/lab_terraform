# =====================================================================
# Lab 08 — STARTER: declarative bulk import via `import {}` blocks.
#
# Workflow (xem README "Hướng dẫn làm" để biết chi tiết):
#   1. `bash setup.sh` ở root lab — tạo legacy stack ngoài Terraform.
#   2. Khai báo `import {}` block trong `imports.tf`.
#   3. `terraform plan -generate-config-out=generated.tf`
#      → Terraform sinh khung resource block "thô".
#   4. Refactor generated.tf → main.tf (gộp for_each, locals, đặt tên đẹp).
#      Update `to = ...` trong imports.tf cho khớp address mới.
#   5. `terraform apply` — 6 resource vào state, hạ tầng không thay đổi.
#   6. `terraform plan` → 0 changes.
#   7. (Tuỳ chọn) xoá imports.tf — hoặc giữ làm audit log.
# =====================================================================

# TODO M1: locals.apps   = map(name → { port, volume })
# TODO M2: locals.volumes = toset(["data1", "data2"])
# TODO M3: docker_image "nginx"   (declared bình thường, không import)
# TODO M4: docker_network "main"
# TODO M5: docker_volume "this"   với for_each = local.volumes
# TODO M6: docker_container "app" với for_each = local.apps
#          - networks_advanced { name = docker_network.main.name }
#          - ports { internal = 80, external = each.value.port }
#          - dynamic "volumes" chỉ render khi each.value.volume != null
#          - các attribute để zero-diff: restart, must_run, network_mode,
#            log_driver, … (đọc state show sau import).
#          - lifecycle { ignore_changes = [log_opts] }
#            (log_opts là host-default; xem README "Đào sâu" — Lab 07.)
locals {
  apps = {
    app1 = {
      port   = 8111
      volume = "data1"
    }
    app2 = {
      port   = 8112
      volume = "data2"
    }
    app3 = {
      port   = 8113
      volume = null
    }
  }
  volumes = toset(["data1", "data2"])
}
resource "docker_image" "nginx" {
  name         = "nginx:1.27-alpine"
  keep_locally = true
}
resource "docker_network" "main" {
  name   = "tflab-08-net"
  driver = "bridge"
}
resource "docker_volume" "this" {
  for_each = local.volumes
  name     = "tflab-08-${each.key}"
}
resource "docker_container" "app" {
  for_each = local.apps
  name     = "tflab-08-${each.key}"
  image    = docker_image.nginx.image_id
  networks_advanced {
    name = docker_network.main.name
  }
  ports {
    internal = 80
    external = each.value.port
  }
  dynamic "volumes" {
    for_each = each.value.volume == null ? [] : [each.value.volume]
    content {
      volume_name    = docker_volume.this[volumes.value].name
      container_path = "/var/data"
    }
  }
  restart      = "unless-stopped"
  must_run     = true
  network_mode = "default"
  log_driver   = "json-file"
  lifecycle {
    ignore_changes = [log_opts]
  }
}