# BEFORE refactor — three independent outputs.
# AFTER refactor — collapse into ONE map output keyed by container name.
#
# Replace the three outputs below with:
#
#   output "urls" {
#     description = "Public URLs of managed containers."
#     value = {
#       for k, c in docker_container.web : k => "http://localhost:${c.ports[0].external}"
#     }
#   }


output "urls" {
  description = "public URLs of managed containers"
  value = {
    for k, c in docker_container.web : k => "http://localhost:${c.ports[0].external}"
  }
}