provider "aws" {
  region = "us-east-1"
}

# Create a VPC
resource "aws_vpc" "example" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "example-vpc"
  }
}

# Create a private Route 53 hosted zone
resource "aws_route53_zone" "private_zone" {
  name = "example.com"
  vpc {
    vpc_id = aws_vpc.example.id
  }

  comment = "Private hosted zone for example.com"
  tags = {
    Environment = "Development"
  }
}

# Associate the private hosted zone with the VPC
resource "aws_route53_zone_association" "zone_association" {
  zone_id = aws_route53_zone.private_zone.zone_id
  vpc_id  = aws_vpc.example.id
}