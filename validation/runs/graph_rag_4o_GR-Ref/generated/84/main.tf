provider "aws" {
  region = "us-east-1"
}

resource "aws_route53_zone" "primary" {
  name = "example.com"
}

resource "aws_route53_health_check" "us_east_1" {
  type              = "HTTP"
  failure_threshold = 3
  measure_latency   = true
  regions           = ["us-east-1"]
  resource_path     = "/health"
  fqdn              = "us-east-1.example.com"
  request_interval  = 30
}

resource "aws_route53_health_check" "eu_central_1" {
  type              = "HTTP"
  failure_threshold = 3
  measure_latency   = true
  regions           = ["eu-central-1"]
  resource_path     = "/health"
  fqdn              = "eu-central-1.example.com"
  request_interval  = 30
}

resource "aws_route53_record" "latency_routing_us_east_1" {
  zone_id           = aws_route53_zone.primary.zone_id
  name              = "example.com"
  type              = "A"
  ttl               = 300
  records           = ["192.0.2.1"] # Replace with the actual IP address of the endpoint in us-east-1
  health_check_id   = aws_route53_health_check.us_east_1.id
  latency_routing_policy {
    region = "us-east-1"
  }
}

resource "aws_route53_record" "latency_routing_eu_central_1" {
  zone_id           = aws_route53_zone.primary.zone_id
  name              = "example.com"
  type              = "A"
  ttl               = 300
  records           = ["192.0.2.2"] # Replace with the actual IP address of the endpoint in eu-central-1
  health_check_id   = aws_route53_health_check.eu_central_1.id
  latency_routing_policy {
    region = "eu-central-1"
  }
}