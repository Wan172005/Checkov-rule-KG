provider "aws" {
  region = "us-east-1"
}

# Create a VPC
resource "aws_vpc" "main" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags = {
    Name = "main-vpc"
  }
}

# Create a private Route 53 hosted zone
resource "aws_route53_zone" "private_zone" {
  name = "internal.example53.com"

  vpc {
    vpc_id = aws_vpc.main.id
  }

  comment = "Private hosted zone for internal.example53.com"
  tags = {
    Environment = "Development"
  }
}

# Create a non-alias Route 53 record
resource "aws_route53_record" "example_record" {
  zone_id = aws_route53_zone.private_zone.zone_id
  name    = "app.internal.example53.com"
  type    = "A"
  ttl     = 300
  records = ["192.168.1.1"] # Replace with the desired IP address
}