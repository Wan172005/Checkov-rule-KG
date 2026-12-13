provider "aws" {
  region = "us-east-1"
}

resource "aws_route53_zone" "main" {
  name = "main.example.com"
}

resource "aws_route53_health_check" "primary_health_check" {
  fqdn             = "primary.example.com"
  type             = "HTTPS"
  request_interval = 30
  failure_threshold = 3
  measure_latency  = true
  tags = {
    Name = "Primary Health Check"
  }
}

resource "aws_route53_health_check" "secondary_health_check" {
  fqdn             = "secondary.example.com"
  type             = "HTTPS"
  request_interval = 30
  failure_threshold = 3
  measure_latency  = true
  tags = {
    Name = "Secondary Health Check"
  }
}

resource "aws_route53_record" "primary_record" {
  zone_id = aws_route53_zone.main.zone_id
  name    = "primary"
  type    = "A"
  ttl     = 60
  records = ["192.0.2.1"] # Replace with the actual IP address of the primary endpoint

  set_identifier = "Primary"
  health_check_id = aws_route53_health_check.primary_health_check.id
  routing_policy {
    type = "FAILOVER"
    failover_routing_policy {
      type = "PRIMARY"
    }
  }
}

resource "aws_route53_record" "secondary_record" {
  zone_id = aws_route53_zone.main.zone_id
  name    = "secondary"
  type    = "A"
  ttl     = 60
  records = ["192.0.2.2"] # Replace with the actual IP address of the secondary endpoint

  set_identifier = "Secondary"
  health_check_id = aws_route53_health_check.secondary_health_check.id
  routing_policy {
    type = "FAILOVER"
    failover_routing_policy {
      type = "SECONDARY"
    }
  }
}