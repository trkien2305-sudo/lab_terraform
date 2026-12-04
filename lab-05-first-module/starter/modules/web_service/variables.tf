# =====================================================================
# Lab 05 — module web_service — TODO: hoàn thiện file này.
#
# Khung dưới validate được, nhưng:
#   - Thiếu validation cho `name` (regex + length).
#   - Thiếu validation cho `image` (chặn :latest).
#   - Thiếu validation cho `external_port` (1..65535).
#   - Thiếu các biến optional `index_content`, `enable_log_volume`.
# =====================================================================

variable "name" {
  description = "Logical service name. Used as the container suffix."
  type        = string

  # TODO V1: thêm 2 validation:
  #   - khớp regex ^[a-z0-9-]+$
  #   - length trong [2, 32]
  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.name))
    error_message = "name must match ^[a-z0-9-]+$ (lowercase, digits, dashes), got '${var.name}'."

  }
  validation {
    condition     = length(var.name) >= 2 && length(var.name) <= 32
    error_message = "name length must be in [2, 32], got ${length(var.name)}."
  }
}

variable "image" {
  description = "Container image including the tag."
  type        = string

  # TODO V2: validation — KHÔNG cho tag == "latest".
  # Gợi ý: !endswith(var.image, ":latest")
  validation {
    condition     = !endswith(var.image, ":latest") && length(regexall(":", var.image)) >= 1
    error_message = "image must include a non-'latest' tag (e.g. 'nginx:1.27-alpine'), got '${var.image}'."
  }
}

variable "external_port" {
  description = "Host port to bind the container's port 80 to."
  type        = number

  # TODO V3: validation 1 <= x <= 65535.
  validation {
    condition     = var.external_port >= 1 && var.external_port <= 65535
    error_message = "external_port must be in [1, 65535], got ${var.external_port}."
  }
}

variable "labels" {
  description = "Free-form labels merged into the container's label set."
  type        = map(string)
  default     = {}
}

# TODO V4: thêm variable "index_content" — type string, default null.
# Mô tả: optional HTML để serve làm /index.html.
variable "index_content" {
  description = "Optional HTML to serve as /index.html. When null, the image's default page is kept."
  type        = string
  default     = null
}

# TODO V5: thêm variable "enable_log_volume" — type bool, default false.
# Mô tả: nếu true → tạo named docker volume mount vào /var/log/nginx.
variable "enable_log_volume" {
  description = "When true, create a named Docker volume and mount it at /var/log/nginx for log persistence."
  type        = bool
  default     = false
}