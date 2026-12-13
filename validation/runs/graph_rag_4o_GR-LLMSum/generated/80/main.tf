provider "aws" {
  region = "us-east-1"
}

# Create the main VPC
resource "aws_vpc" "main" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true
}

# Create the private Route53 hosted zone
resource "aws_route53_zone" "private_zone" {
  name = "internal.example53.com"

  vpc {
    vpc_id = aws_vpc.main.id
  }

  # Prevent changes to VPC associations after creation
  lifecycle {
    ignore_changes = [vpc]
  }
}

# Create a non-alias Route53 record in the private hosted zone
resource "aws_route53_record" "example_record" {
  zone_id = aws_route53_zone.private_zone.zone_id
  name    = "app.internal.example53.com"
  type    = "A"
  ttl     = 300
  records = ["192.168.1.1"] # Example IP address
}