data "aws_route53_zone" "existing" {
  count = var.create_zone ? 0 : 1

  name         = var.zone_name
  private_zone = false
}

resource "aws_route53_zone" "this" {
  count = var.create_zone ? 1 : 0

  name = var.zone_name
}

resource "aws_route53_record" "eks_ingress" {
  zone_id = var.create_zone ? aws_route53_zone.this[0].zone_id : data.aws_route53_zone.existing[0].zone_id
  name    = var.zone_name
  type    = "A"

  alias {
    name                   = var.ingress_load_balancer_dns_name
    zone_id                = var.ingress_load_balancer_zone_id
    evaluate_target_health = false
  }
}