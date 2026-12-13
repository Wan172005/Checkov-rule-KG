provider "aws" {
  region = "us-east-1"
}

# Create a Route 53 Hosted Zone named "primary"
resource "aws_route53_zone" "primary" {
  name = "primary.example.com"
}

# Create a Route 53 Health Check named "primary_health_check"
resource "aws_route53_health_check" "primary_health_check" {
  fqdn              = "primary.example.com"
  port              = 80
  type              = "HTTP"
  resource_path     = "/"
  failure_threshold = 3
  request_interval  = 30

  tags = {
    Name = "primary_health_check"
  }
}