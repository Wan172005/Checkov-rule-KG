provider "aws" {
  region = "us-east-1"
}

resource "aws_route53_zone" "primary" {
  name = "example.com"
}

resource "aws_route53_record" "us_endpoint" {
  zone_id = aws_route53_zone.primary.zone_id
  name    = "www.example.com"
  type    = "A"
  ttl     = 300
  records = ["192.0.2.1"] # Replace with the actual IP address of the US endpoint

  geolocation_routing_policy {
    continent = "NA" # North America (US continent code)
  }

  set_identifier = "us-endpoint"
}

resource "aws_route53_record" "eu_endpoint" {
  zone_id = aws_route53_zone.primary.zone_id
  name    = "www.example.com"
  type    = "A"
  ttl     = 300
  records = ["198.51.100.1"] # Replace with the actual IP address of the EU endpoint

  geolocation_routing_policy {
    continent = "EU" # Europe (EU continent code)
  }

  set_identifier = "eu-endpoint"
}

resource "aws_route53_record" "default_endpoint" {
  zone_id = aws_route53_zone.primary.zone_id
  name    = "www.example.com"
  type    = "A"
  ttl     = 300
  records = ["203.0.113.1"] # Replace with the actual IP address of the default endpoint

  geolocation_routing_policy {
    country = "*" # Default record for users outside specified continents
  }

  set_identifier = "default-endpoint"
}