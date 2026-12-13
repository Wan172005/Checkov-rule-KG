provider "aws" {
  region = "us-west-2"
}

resource "aws_route53_zone" "my_zone" {
  name = "example.com"
}

resource "aws_route53_record" "my_ipv6_record" {
  zone_id = aws_route53_zone.my_zone.zone_id
  name    = "myrecord.example.com"
  type    = "AAAA"
  ttl     = 300
  records = ["2001:0db8:85a3:0000:0000:8a2e:0370:7334"]
}