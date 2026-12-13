provider "aws" {
  region = "us-east-1"
}

# Create a Route 53 hosted zone for reverse DNS
resource "aws_route53_zone" "reverse_zone" {
  name = "1.0.0.10.in-addr.arpa" # Reverse DNS zone for the IP 10.0.0.1
}

# Create a PTR record in the reverse DNS zone
resource "aws_route53_record" "reverse_ptr" {
  zone_id = aws_route53_zone.reverse_zone.zone_id
  name    = "1.0.0.10.in-addr.arpa" # Reverse DNS name for the IP 10.0.0.1
  type    = "PTR"
  ttl     = 300
  records = ["host.example53.com"] # Maps the IP to the domain name
}