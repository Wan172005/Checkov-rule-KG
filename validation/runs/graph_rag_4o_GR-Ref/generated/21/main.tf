provider "aws" {
  region = "us-east-1"
}

# Create a Route 53 Hosted Zone
resource "aws_route53_zone" "example" {
  name = "example.com"
}

# Create a Route 53 Record to map the domain name to an IPv6 address
resource "aws_route53_record" "ipv6_record" {
  name    = "ipv6.example.com" # Subdomain or domain name
  type    = "AAAA"             # Record type for IPv6
  zone_id = aws_route53_zone.example.zone_id
  ttl     = 300                # Time-to-live in seconds

  records = [
    "2001:db8:85a3::8a2e:370:7334" # Example IPv6 address
  ]
}