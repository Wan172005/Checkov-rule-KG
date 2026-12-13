provider "aws" {
  region = "us-east-1"
}

# Route 53 Hosted Zone
resource "aws_route53_zone" "main" {
  name = "main.com"
}

# Primary Health Check
resource "aws_route53_health_check" "primary_health_check" {
  fqdn              = "primary.main.com"
  port              = 80
  type              = "HTTP"
  resource_path     = "/health"
  failure_threshold = 3
  request_interval  = 30

  tags = {
    Name = "primary-health-check"
  }
}

# Secondary Health Check
resource "aws_route53_health_check" "secondary_health_check" {
  fqdn              = "secondary.main.com"
  port              = 80
  type              = "HTTP"
  resource_path     = "/health"
  failure_threshold = 3
  request_interval  = 30

  tags = {
    Name = "secondary-health-check"
  }
}