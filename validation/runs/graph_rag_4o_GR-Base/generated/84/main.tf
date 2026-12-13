provider "aws" {
  region = "us-east-1"
}

resource "aws_route53_zone" "primary" {
  name = "example.com"
}

resource "aws_route53_health_check" "us_east_1" {
  fqdn              = "us-east-1.example.com"
  port              = 80
  type              = "HTTP"
  resource_path     = "/"
  failure_threshold = 3
  request_interval  = 30

  tags = {
    Name = "us-east-1-health-check"
  }
}

resource "aws_route53_health_check" "eu_central_1" {
  fqdn              = "eu-central-1.example.com"
  port              = 80
  type              = "HTTP"
  resource_path     = "/"
  failure_threshold = 3
  request_interval  = 30

  tags = {
    Name = "eu-central-1-health-check"
  }
}

resource "aws_route53_record" "us_east_1" {
  zone_id           = aws_route53_zone.primary.zone_id
  name              = "example.com"
  type              = "A"
  ttl               = 300
  records           = ["192.0.2.1"] # Replace with the actual IP address of the endpoint in us-east-1
  health_check_id   = aws_route53_health_check.us_east_1.id
  set_identifier    = "us-east-1"
  multivalue_answer_routing_policy = false
}

resource "aws_route53_record" "eu_central_1" {
  zone_id           = aws_route53_zone.primary.zone_id
  name              = "example.com"
  type              = "A"
  ttl               = 300
  records           = ["192.0.2.2"] # Replace with the actual IP address of the endpoint in eu-central-1
  health_check_id   = aws_route53_health_check.eu_central_1.id
  set_identifier    = "eu-central-1"
  multivalue_answer_routing_policy = false
}