# Provider Configuration
provider "aws" {
  region = "us-east-1"
}

# Route 53 Hosted Zone
resource "aws_route53_zone" "primary" {
  name = "primary.example.com"
}

# Route 53 Record for US Geolocation Routing
resource "aws_route53_record" "us_geolocation" {
  zone_id = aws_route53_zone.primary.zone_id
  name    = "us.primary.example.com"
  type    = "A"
  ttl     = 300
  records = ["192.0.2.1"] # Replace with the IP address of the US endpoint

  geolocation_routing_policy {
    continent = "NA" # North America (includes US)
  }

  set_identifier = "us"
}

# Route 53 Record for EU Geolocation Routing
resource "aws_route53_record" "eu_geolocation" {
  zone_id = aws_route53_zone.primary.zone_id
  name    = "eu.primary.example.com"
  type    = "A"
  ttl     = 300
  records = ["192.0.2.2"] # Replace with the IP address of the EU endpoint

  geolocation_routing_policy {
    continent = "EU" # Europe
  }

  set_identifier = "eu"
}