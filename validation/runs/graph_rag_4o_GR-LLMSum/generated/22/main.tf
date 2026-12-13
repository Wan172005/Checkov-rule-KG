provider "aws" {
  region = "us-east-1"
}

# Create a Route 53 Hosted Zone
resource "aws_route53_zone" "reverse_zone" {
  name = "reverse_zone"
}

# Create a PTR record for reverse DNS
resource "aws_route53_record" "reverse_ptr" {
  zone_id = aws_route53_zone.reverse_zone.zone_id
  name    = "1.2.0.192.in-addr.arpa" # Reverse DNS name for IP 192.0.2.1
  type    = "PTR"
  ttl     = 300
  records = ["host.example53.com"]
}