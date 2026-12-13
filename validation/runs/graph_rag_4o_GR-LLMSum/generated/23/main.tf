provider "aws" {
  region = "us-east-1"
}

resource "aws_route53_zone" "example" {
  name = "example"
}

resource "aws_route53_record" "txt_record" {
  name    = "example"
  type    = "TXT"
  zone_id = aws_route53_zone.example.zone_id
  ttl     = 300

  records = [
    "passwordpassword"
  ]
}