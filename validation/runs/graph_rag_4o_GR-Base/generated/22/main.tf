provider "aws" {
  region = "us-east-1"
}

resource "aws_route53_zone" "reverse_zone" {
  name = "reverse_zone"
}

resource "aws_route53_record" "ptr_record" {
  zone_id = aws_route53_zone.reverse_zone.zone_id
  name    = "1.2.3.4.in-addr.arpa" # Replace with the actual reverse IP address in the format required for PTR records
  type    = "PTR"
  ttl     = 300
  records = ["host.example53.com"]
}