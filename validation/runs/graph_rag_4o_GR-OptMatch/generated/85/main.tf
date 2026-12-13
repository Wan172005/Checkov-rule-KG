# Provider Configuration
provider "aws" {
  region = "us-east-1"
}

# Route 53 Hosted Zone
resource "aws_route53_zone" "primary" {
  name = "primary.example.com"
  comment = "Hosted zone for geolocation-based routing"
}

# Route 53 Record for US Continent
resource "aws_route53_record" "us_record" {
  zone_id = aws_route53_zone.primary.zone_id
  name    = "us.primary.example.com"
  type    = "A"
  ttl     = 300
  records = ["192.0.2.1"] # Replace with the actual IP address for the US endpoint

  geolocation_routing_policy {
    continent = "US"
  }
}

# Route 53 Record for EU Continent
resource "aws_route53_record" "eu_record" {
  zone_id = aws_route53_zone.primary.zone_id
  name    = "eu.primary.example.com"
  type    = "A"
  ttl     = 300
  records = ["192.0.2.2"] # Replace with the actual IP address for the EU endpoint

  geolocation_routing_policy {
    continent = "EU"
  }
}