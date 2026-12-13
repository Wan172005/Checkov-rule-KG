provider "aws" {
  region = "us-east-1"
}

resource "aws_route53_zone" "primary" {
  name = "example.com"
}

resource "aws_route53_record" "us_endpoint" {
  zone_id = aws_route53_zone.primary.zone_id
  name     = "us.example.com"
  type     = "A"
  ttl      = 60

  weighted_routing_policy {
    weight = 100
  }

  records = ["192.0.2.1"]
}

resource "aws_route53_record" "eu_endpoint" {
  zone_id = aws_route53_zone.primary.zone_id
  name     = "eu.example.com"
  type     = "A"
  ttl      = 60

  weighted_routing_policy {
    weight = 100
  }

  records = ["192.0.2.2"]
}

resource "aws_route53_record" "leverage_cdn" {
  zone_id = aws_route53_zone.primary.zone_id
  name     = "cdn.example.com"
  type     = "A"
  ttl      = 60

  latency_routing_policy {
    region = "us-east-1"
  }

  records = ["192.0.2.3"]
}

resource "aws_route53_record" "leverage_eu_cdn" {
  zone_id = aws_route53_zone.primary.zone_id
  name     = "eu-cdn.example.com"
  type     = "A"
  ttl      = 60

  latency_routing_policy {
    region = "eu-central-1"
  }

  records = ["192.0.2.4"]
}