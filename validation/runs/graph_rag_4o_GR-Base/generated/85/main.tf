provider "aws" {
  region = "us-east-1"
}

# Create a Route 53 Hosted Zone
resource "aws_route53_zone" "primary" {
  name = "example.com"
}

# Create Elastic IPs to simulate endpoints for US and EU regions
resource "aws_eip" "us_endpoint" {
  instance = null
}

resource "aws_eip" "eu_endpoint" {
  instance = null
}

# Create Route 53 Record for US region
resource "aws_route53_record" "us_record" {
  zone_id = aws_route53_zone.primary.zone_id
  name    = "www.example.com"
  type    = "A"
  ttl     = 300
  records = [aws_eip.us_endpoint.public_ip]

  # Geolocation routing policy for US
  set_identifier = "US"
  geolocation_routing_policy {
    location = "US"
  }
}

# Create Route 53 Record for EU region
resource "aws_route53_record" "eu_record" {
  zone_id = aws_route53_zone.primary.zone_id
  name    = "www.example.com"
  type    = "A"
  ttl     = 300
  records = [aws_eip.eu_endpoint.public_ip]

  # Geolocation routing policy for EU
  set_identifier = "EU"
  geolocation_routing_policy {
    location = "EU"
  }
}