# Get the hosted zone for your domain
data "aws_route53_zone" "domain_zone" {
  name = var.domain_name
}

# Create an A record pointing to the ALB
resource "aws_route53_record" "webapp_dns" {
  zone_id = data.aws_route53_zone.domain_zone.zone_id
  name    = var.domain_name
  type    = "A"

  alias {
    name                   = aws_lb.webapp_lb.dns_name
    zone_id                = aws_lb.webapp_lb.zone_id
    evaluate_target_health = true
  }
}