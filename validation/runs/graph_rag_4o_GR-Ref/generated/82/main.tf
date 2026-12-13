provider "aws" {
  region = "us-east-1"
}

# Route 53 Hosted Zone
resource "aws_route53_zone" "main" {
  name = "main.example.com"
}

# Primary Health Check
resource "aws_route53_health_check" "primary_health_check" {
  fqdn              = "primary.example.com"
  port              = 80
  type              = "HTTP"
  resource_path     = "/"
  failure_threshold = 3
  request_interval  = 30

  tags = {
    Name = "primary-health-check"
  }
}

# Secondary Health Check
resource "aws_route53_health_check" "secondary_health_check" {
  fqdn              = "secondary.example.com"
  port              = 80
  type              = "HTTP"
  resource_path     = "/"
  failure_threshold = 3
  request_interval  = 30

  tags = {
    Name = "secondary-health-check"
  }
}

# DNS Records for Active-Active Failover
resource "aws_route53_record" "primary_record" {
  zone_id = aws_route53_zone.main.id
  name    = "primary.main.example.com"
  type    = "A"
  ttl     = 60
  records = ["192.0.2.1"]

  health_check_id = aws_route53_health_check.primary_health_check.id
}

resource "aws_route53_record" "secondary_record" {
  zone_id = aws_route53_zone.main.id
  name    = "secondary.main.example.com"
  type    = "A"
  ttl     = 60
  records = ["192.0.2.2"]

  health_check_id = aws_route53_health_check.secondary_health_check.id
}