variable "dns_zone_name" {
  type = string
}

variable "cloudflare_zone_id" {
  type = string
}
variable "cloudflare_api_token" {
  description = "API token scoped to DNS edits on the Cloudflare parent zone."
  type        = string
  sensitive   = true
  ephemeral   = true
}