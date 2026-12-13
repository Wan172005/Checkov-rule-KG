# Provider configuration
provider "aws" {
  region = "us-east-1"
}

# Route 53 Hosted Zone
resource "aws_route53_zone" "primary" {
  name = "primary.com"
}

# Route 53 Health Check
resource "aws_route53_health_check" "primary_health_check" {
  fqdn              = "primary.com"
  port              = 80
  type              = "HTTP"
  resource_path     = "/"
  failure_threshold = 3
  request_interval  = 30

  tags = {
    Name = "primary_health_check"
  }
}