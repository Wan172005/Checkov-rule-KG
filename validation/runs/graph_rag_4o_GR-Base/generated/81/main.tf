provider "aws" {
  region = "us-east-1"
}

resource "aws_route53_health_check" "primary_health_check" {
  fqdn              = "primary.example.com"
  port              = 80
  type              = "HTTP"
  resource_path     = "/"
  failure_threshold = 3
  request_interval  = 30

  tags = {
    Name = "primary_health_check"
  }
}

resource "aws_route53_zone" "primary" {
  name = "primary.example.com"
}

resource "aws_route53_record" "primary_record" {
  zone_id = aws_route53_zone.primary.id
  name    = "primary"
  type    = "A"
  ttl     = 60
  records = ["192.0.2.1"]

  set_identifier = "Primary"
  health_check_id = aws_route53_health_check.primary_health_check.id
}

resource "aws_route53_record" "secondary_record" {
  zone_id = aws_route53_zone.primary.id
  name    = "primary"
  type    = "A"
  ttl     = 60
  records = ["192.0.2.2"]

  set_identifier = "Secondary"
  failover_routing_policy {
    type = "SECONDARY"
  }
}