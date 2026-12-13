provider "aws" {
  region = "us-east-1"
}

resource "aws_route53_zone" "primary" {
  name = "example.com"
}

resource "aws_route53_health_check" "primary_health_check" {
  fqdn              = "primary.example.com"
  type              = "HTTP"
  request_interval  = 30
  failure_threshold = 3

  tags = {
    Name = "Primary Health Check"
  }
}

resource "aws_route53_record" "primary_record" {
  zone_id = aws_route53_zone.primary.zone_id
  name     = "primary"
  type     = "A"
  ttl      = 60
  records  = ["192.0.2.1"]

  health_check_id = aws_route53_health_check.primary_health_check.id
}

resource "aws_route53_record" "secondary_record" {
  zone_id = aws_route53_zone.primary.zone_id
  name     = "secondary"
  type     = "A"
  ttl      = 60
  records  = ["192.0.2.2"]

  health_check_id = null
}