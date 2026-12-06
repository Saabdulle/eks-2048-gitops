variable "zone_id" {
  description = "Cloudflare zone ID for the parent domain."
  type        = string
}

variable "subdomain" {
  description = "Fully qualified subdomain delegated to Route 53."
  type        = string
}

variable "name_servers" {
  description = "The four name servers assigned to the Route 53 hosted zone."
  type        = list(string)
}
