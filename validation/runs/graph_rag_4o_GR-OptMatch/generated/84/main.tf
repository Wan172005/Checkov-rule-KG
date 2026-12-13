provider "aws" {
  region = "us-east-1"
}

# Create the Route 53 Hosted Zone
resource "aws_route53_zone" "primary" {
  name = "primary.example.com"
}

# Create a latency-based record for us-east-1
resource "aws_route53_record" "us_east_1" {
  zone_id = aws_route53_zone.primary.zone_id
  name    = "primary.example.com"
  type    = "A"
  ttl     = 300
  records = ["192.0.2.1"] # Replace with the actual IP or DNS of the endpoint in us-east-1

  latency_routing_policy {
    region = "us-east-1"
  }
}

# Create a latency-based record for eu-central-1
resource "aws_route53_record" "eu_central_1" {
  zone_id = aws_route53_zone.primary.zone_id
  name    = "primary.example.com"
  type    = "A"
  ttl     = 300
  records = ["192.0.2.2"] # Replace with the actual IP or DNS of the endpoint in eu-central-1

  latency_routing_policy {
    region = "eu-central-1"
  }
}

# Optional: Health check for us-east-1 endpoint
resource "aws_route53_health_check" "us_east_1" {
  type              = "HTTP"
  fqdn              = "192.0.2.1" # Replace with the actual IP or DNS of the endpoint in us-east-1
  resource_path     = "/"
  request_interval  = 30
  failure_threshold = 3
}

# Optional: Health check for eu-central-1 endpoint
resource "aws_route53_health_check" "eu_central_1" {
  type              = "HTTP"
  fqdn              = "192.0.2.2" # Replace with the actual IP or DNS of the endpoint in eu-central-1
  resource_path     = "/"
  request_interval  = 30
  failure_threshold = 3
}