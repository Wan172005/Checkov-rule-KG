# Configure the AWS provider
provider "aws" {
  region = "us-east-1"
}

# Define a Route 53 hosted zone (for demonstration purposes)
resource "aws_route53_zone" "example" {
  name = "example.com"
}

# Create a Route 53 A record to map a domain name to an IPv4 address
resource "aws_route53_record" "a_record" {
  zone_id = aws_route53_zone.example.zone_id
  name    = "www.example.com" # Subdomain to map
  type    = "A"               # Record type for IPv4
  ttl     = 300               # Time-to-live in seconds
  records = ["192.0.2.1"]     # IPv4 address to map to
}