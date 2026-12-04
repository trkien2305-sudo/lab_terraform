# =====================================================================
# Lab 03 — TODO: hoàn thiện biến `services`.
#
# Khung dưới đã validate, nhưng default đang là MAP RỖNG. Bạn phải điền
# 3 service ví dụ theo README (alpha:8083, bravo:8084, charlie:8085).
# =====================================================================

variable "services" {
  description = "Map of services to deploy."
  type = map(object({
    image              = string
    external_port      = number
    env                = optional(map(string), {})
    enable_healthcheck = optional(bool, true)
  }))

  # TODO 1: thêm 3 service alpha/bravo/charlie với env phù hợp.
  default = {

    alpha = {
      image         = "nginx:1.27-alpine"
      external_port = 8083
      env           = { ROLE = "frontend", TEAM = "alpha" }
    }
    bravo = {
      image         = "nginx:1.27-alpine"
      external_port = 8084
      env           = { ROLE = "api", TEAM = "bravo" }
    }
    charlie = {
      image              = "nginx:1.27-alpine"
      external_port      = 8085
      env                = { ROLE = "worker", TEAM = "charlie" }
      enable_healthcheck = false
    }
  }

  validation {
    condition     = length(var.services) >= 1 && length(var.services) <= 10
    error_message = "services map must have 1..10 entries, got ${length(var.services)}."
  }
}

variable "global_labels" {
  description = "Labels merged into every container."
  type        = map(string)
  default = {
    managed_by = "terraform"
    lab        = "tflab-03"
  }
}
