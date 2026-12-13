provider "aws" {
  region = "us-east-1"
}

resource "aws_route53_zone" "example" {
  name = "example.com"
}

resource "aws_route53_record" "ipv6_record" {
  name    = "ipv6.example.com"
  type    = "AAAA"
  zone_id = aws_route53_zone.example.zone_id
  ttl     = 300

  records = [
    "2001:0db8:85a3:0000:0000:8a2e:0370:7334"
  ]
}