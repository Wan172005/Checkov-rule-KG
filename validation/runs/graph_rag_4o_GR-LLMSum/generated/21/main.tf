provider "aws" {
  region = "us-east-1"
}

# Create a Route 53 hosted zone
resource "aws_route53_zone" "example" {
  name = "example.com"
}

# Create an AAAA record to map the domain name to an IPv6 address
resource "aws_route53_record" "ipv6_record" {
  name    = "www.example.com" # Subdomain to map
  type    = "AAAA"            # Record type for IPv6
  zone_id = aws_route53_zone.example.zone_id
  ttl     = 300               # Time-to-live in seconds

  records = [
    "2001:db8::ff00:42:8329" # IPv6 address
  ]
}