provider "aws" {
  region = "us-east-1"
}

resource "aws_route53_zone" "example" {
  name = "example.com"
}

resource "aws_route53_record" "ipv6_record" {
  zone_id = aws_route53_zone.example.zone_id
  name    = "www.example.com"
  type    = "AAAA"
  ttl     = 300
  records = ["2001:db8:85a3::8a2e:370:7334"] # Replace with your actual IPv6 address
}