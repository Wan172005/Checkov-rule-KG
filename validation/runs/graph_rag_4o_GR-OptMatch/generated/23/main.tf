provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

resource "aws_route53_zone" "example" {
  name = "example.com"
}

resource "aws_route53_record" "txt_record" {
  name    = "example.com"
  type    = "TXT"
  zone_id = aws_route53_zone.example.zone_id
  ttl     = 300

  records = [
    "passwordpassword"
  ]
}