terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

resource "aws_route53_health_check" "primary_health_check" {
  reference_name   = "primary_health_check"
  fqdn             = "primary.example.com"
  type             = "HTTPS"
  request_interval = 30
  failure_threshold = 3
  measure_latency  = true
  tags = {
    Name = "PrimaryHealthCheck"
  }
}

resource "aws_route53_zone" "primary" {
  name = "primary.example.com"
  tags = {
    Name = "PrimaryZone"
  }
}

resource "aws_route53_record" "primary_record" {
  zone_id = aws_route53_zone.primary.zone_id
  name    = "primary.example.com"
  type    = "A"
  ttl     = 60
  health_check_id = aws_route53_health_check.primary_health_check.id
  records = ["192.0.2.1"] # Replace with the IP address of the primary endpoint
}

resource "aws_route53_record" "secondary_record" {
  zone_id = aws_route53_zone.primary.zone_id
  name    = "primary.example.com"
  type    = "A"
  ttl     = 60
  records = ["192.0.2.2"] # Replace with the IP address of the secondary endpoint
  set_identifier = "Secondary"
  failover_routing_policy {
    type = "SECONDARY"
  }
}