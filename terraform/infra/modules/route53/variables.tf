variable "zone_name" {
  description = "Public DNS zone that will contain the 2048 hostname."
  type        = string
}

variable "create_zone" {
  description = "Create a public hosted zone instead of looking up an existing one."
  type        = bool
  default     = false
}
variable "ingress_load_balancer_dns_name" {
  description = "DNS name of the ingress load balancer."
  type        = string
}
variable "ingress_load_balancer_zone_id" {
  description = "Zone ID of the ingress load balancer."
  type        = string
}