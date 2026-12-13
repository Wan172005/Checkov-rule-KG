provider "aws" {
  region = "us-east-1"
}

resource "aws_route53_zone" "main" {
  name = "example.com"
}

resource "aws_route53_health_check" "primary_health_check" {
  fqdn              = "primary.example.com"
  type              = "HTTP"
  resource_path     = "/"
  request_interval  = 30
  failure_threshold = 3
}

resource "aws_route53_health_check" "secondary_health_check" {
  fqdn              = "secondary.example.com"
  type              = "HTTP"
  resource_path     = "/"
  request_interval  = 30
  failure_threshold = 3
}

resource "aws_route53_record" "primary" {
  zone_id = aws_route53_zone.main.zone_id
  name     = "primary"
  type     = "A"
  ttl      = 60
  records  = ["1.1.1.1"]
  health_check_id = aws_route53_health_check.primary_health_check.id
}

resource "aws_route53_record" "secondary" {
  zone_id = aws_route53_zone.main.zone_id
  name     = "secondary"
  type     = "A"
  ttl      = 60
  records  = ["2.2.2.2"]
  health_check_id = aws_route53_health_check.secondary_health_check.id
}

resource "aws_route53_record" "failover" {
  zone_id         = aws_route53_zone.main.zone_id
  name            = "www"
  type            = "A"
  ttl             = 60
  records         = ["${aws_route53_record.primary.fqdn}"]
  health_check_id = aws_route53_health_check.primary_health_check.id
  set_identifier  = "primary"
  failover_routing_policy {
    type = "PRIMARY"
  }
}

resource "aws_route53_record" "failover_secondary" {
  zone_id         = aws_route53_zone.main.zone_id
  name            = "www"
  type            = "A"
  ttl             = 60
  records         = ["${aws_route53_record.secondary.fqdn}"]
  health_check_id = aws_route53_health_check.secondary_health_check.id
  set_identifier  = "secondary"
  failover_routing_policy {
    type = "SECONDARY"
  }
}