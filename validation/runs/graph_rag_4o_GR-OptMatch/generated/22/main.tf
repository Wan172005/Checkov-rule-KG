provider "aws" {
  region = "us-east-1"
}

# Create a Route 53 hosted zone named "reverse_zone"
resource "aws_route53_zone" "reverse_zone" {
  name    = "reverse_zone"
  comment = "Hosted zone for reverse DNS"
}

# Create a PTR record for reverse DNS
resource "aws_route53_record" "reverse_ptr_record" {
  zone_id = aws_route53_zone.reverse_zone.zone_id
  name    = "1.0.0.127.in-addr.arpa" # Example reverse DNS name for IP 127.0.0.1
  type    = "PTR"
  ttl     = 300
  records = ["host.example53.com"]
}