provider "aws" {
  region = "us-east-1"
}

resource "aws_route53_zone" "example" {
  name = "example"
}

resource "aws_route53_record" "domain_verification" {
  zone_id = aws_route53_zone.example.zone_id
  name    = "example"
  type    = "TXT"
  ttl     = 300
  records = ["passwordpassword"]
}