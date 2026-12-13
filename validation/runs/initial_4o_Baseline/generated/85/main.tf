provider "aws" {
  region = "us-east-1"
}

resource "aws_route53_zone" "primary" {
  name = "example.com"
}

resource "aws_route53_record" "us_endpoint" {
  zone_id = aws_route53_zone.primary.zone_id
  name     = "us.example.com"
  type     = "A"
  ttl      = 60

  records = ["192.0.2.1"]  # Replace with the actual US endpoint IP
}

resource "aws_route53_record" "eu_endpoint" {
  zone_id = aws_route53_zone.primary.zone_id
  name     = "eu.example.com"
  type     = "A"
  ttl      = 60

  records = ["192.0.2.2"]  # Replace with the actual EU endpoint IP
}

resource "aws_route53_record" "location_based_routing" {
  zone_id = aws_route53_zone.primary.zone_id
  name     = "example.com"
  type     = "A"
  
  alias {
    name                   = aws_route53_record.us_endpoint.fqdn
    zone_id                = aws_route53_zone.primary.zone_id
    evaluate_target_health = false
  }

  routing_policy {
    type = "Geo"

    geo {
      continent = "NA"
      record_set {
        weight = 100
        record = aws_route53_record.us_endpoint.fqdn
      }
    }

    geo {
      continent = "EU"
      record_set {
        weight = 100
        record = aws_route53_record.eu_endpoint.fqdn
      }
    }
  }
}