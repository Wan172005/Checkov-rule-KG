provider "aws" {
  region = "us-east-1"
}

resource "aws_route53_zone" "reverse_zone" {
  name = "reverse_zone"
  comment = "Reverse DNS zone for PTR records"
}

resource "aws_route53_record" "reverse_ptr" {
  zone_id = aws_route53_zone.reverse_zone.zone_id
  name    = "1.2.3.4.in-addr.arpa" # Replace with the actual IP address in reverse notation
  type    = "PTR"
  ttl     = 300
  records = ["host.example53.com"]
}