# Provider configuration
provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# Create a Route 53 hosted zone named "primary"
resource "aws_route53_zone" "primary" {
  name = "primary.example.com"
}

# Create a Route 53 record for US geolocation routing
resource "aws_route53_record" "us_record" {
  zone_id = aws_route53_zone.primary.zone_id
  name    = "primary.example.com"
  type    = "A"
  ttl     = 300

  geolocation_routing_policy {
    continent = "NA" # North America (includes US)
  }

  set_identifier = "us"
  records        = ["192.0.2.1"] # Replace with the IP address of the US endpoint
}

# Create a Route 53 record for EU geolocation routing
resource "aws_route53_record" "eu_record" {
  zone_id = aws_route53_zone.primary.zone_id
  name    = "primary.example.com"
  type    = "A"
  ttl     = 300

  geolocation_routing_policy {
    continent = "EU" # Europe
  }

  set_identifier = "eu"
  records        = ["192.0.2.2"] # Replace with the IP address of the EU endpoint
}