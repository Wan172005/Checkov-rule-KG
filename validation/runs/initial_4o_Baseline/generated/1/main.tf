provider "aws" {
  region = "us-east-1"
}

resource "aws_route53_zone" "example" {
  name = "example.com"
}

resource "aws_route53_record" "www" {
  zone_id = aws_route53_zone.example.zone_id
  name    = "www"
  type    = "A"
  ttl     = 300
  records = ["192.0.2.1"]
}

resource "aws_route53_resolver_rule" "example_rule" {
  name                     = "example-rule"
  rule_action             = "ALLOWS"
  rule_type               = "FORWARD"
  domain_name             = "example.com."
  resolver_endpoint_id    = "rslvr-endpoint-01234567890abcdef"
  rule_action             = "FORWARD"
  name                     = "example-rule"

  depends_on = [aws_route53_zone.example]
}