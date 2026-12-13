provider "aws" {
  region = "us-east-1"
}

resource "aws_route53_zone" "reverse_zone" {
  name = "53.0.168.in-addr.arpa"
}

resource "aws_route53_record" "reverse_dns" {
  zone_id = aws_route53_zone.reverse_zone.zone_id
  name     = "3.0.168.in-addr.arpa"
  type     = "PTR"
  ttl      = 300
  records   = ["host.example53.com"]
}