provider "aws" {
  region = "us-east-1"
}

resource "aws_route53_zone" "example" {
  name    = "example53.com"
  comment = "Managed by Terraform"
}

resource "aws_route53_record" "example_record" {
  name    = "www.example53.com"
  type    = "A"
  ttl     = 300
  zone_id = aws_route53_zone.example.zone_id

  records = [
    "192.0.2.1" # Replace with the desired IP address
  ]
}