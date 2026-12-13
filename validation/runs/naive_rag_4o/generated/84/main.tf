provider "aws" {
  region = "us-east-1"
}

resource "aws_route53_zone" "primary" {
  name = "example.com"
}

resource "aws_route53_record" "us_east_1" {
  zone_id = aws_route53_zone.primary.zone_id
  name    = "www.example.com"
  type    = "A"
  ttl     = 300

  latency_routing_policy {
    region = "us-east-1"
  }

  set_identifier = "us-east-1"
  records        = ["192.0.2.1"] # Replace with the actual IP address of the endpoint in us-east-1
}

resource "aws_route53_record" "eu_central_1" {
  zone_id = aws_route53_zone.primary.zone_id
  name    = "www.example.com"
  type    = "A"
  ttl     = 300

  latency_routing_policy {
    region = "eu-central-1"
  }

  set_identifier = "eu-central-1"
  records        = ["192.0.2.2"] # Replace with the actual IP address of the endpoint in eu-central-1
}