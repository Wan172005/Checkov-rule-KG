provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

resource "aws_route53_zone" "example" {
  name    = "example"
  comment = "Hosted zone for domain ownership verification"
}

resource "aws_route53_record" "txt_verification" {
  zone_id = aws_route53_zone.example.zone_id
  name    = "example"
  type    = "TXT"
  ttl     = 300
  records = ["passwordpassword"]
}