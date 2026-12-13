provider "aws" {
  region = "us-east-1"
}

resource "aws_route53_zone" "main" {
  name = "example.com"
}

resource "aws_route53_record" "primary" {
  zone_id = aws_route53_zone.main.zone_id
  name     = "primary"
  type     = "A"
  ttl      = 60
  records  = ["192.0.2.1"]  # Replace with the actual IP of the primary DB instance
}

resource "aws_route53_record" "replica_1" {
  zone_id = aws_route53_zone.main.zone_id
  name     = "replica-1"
  type     = "A"
  ttl      = 60
  records  = ["192.0.2.2"]  # Replace with the actual IP of replica-1 DB instance
}

resource "aws_route53_record" "replica_2" {
  zone_id = aws_route53_zone.main.zone_id
  name     = "replica-2"
  type     = "A"
  ttl      = 60
  records  = ["192.0.2.3"]  # Replace with the actual IP of replica-2 DB instance
}

resource "aws_route53_record" "weighted_record" {
  zone_id = aws_route53_zone.main.zone_id
  name     = "db"
  type     = "A"
  ttl      = 60

  weighted_routing_policy {
    weight = 50
    set_identifier = "replica-1"
    records = ["${aws_route53_record.replica_1.fqdn}"]
  }

  weighted_routing_policy {
    weight = 50
    set_identifier = "replica-2"
    records = ["${aws_route53_record.replica_2.fqdn}"]
  }
}