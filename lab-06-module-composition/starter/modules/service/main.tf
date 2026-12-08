locals {
  replica_keys = toset([for i in range(var.replicas) : tostring(i)])

  effective_labels = merge(
    { managed_by = "terraform", service = var.name },
    var.labels,
  )
}


resource "docker_image" "this" {
  provider = docker.target

  name         = var.image
  keep_locally = true
}


resource "docker_container" "this" {
  provider = docker.target
  for_each = local.replica_keys

  name  = "tflab-06-${var.name}-${each.key}"
  image = docker_image.this.image_id


  networks_advanced {
    name    = var.network_name
    aliases = [var.name]
  }


  ports {
    internal = 80
    external = var.external_port + tonumber(each.key)
  }


  dynamic "healthcheck" {
    for_each = var.healthcheck.enabled ? [1] : []
    content {
      test     = ["CMD", "wget", "--spider", "-q", "http://localhost/"]
      interval = var.healthcheck.interval
      timeout  = "3s"
      retries  = 3
    }
  }

  dynamic "labels" {
    for_each = local.effective_labels
    content {
      label = labels.key
      value = labels.value
    }
  }

  restart = "unless-stopped"
}
