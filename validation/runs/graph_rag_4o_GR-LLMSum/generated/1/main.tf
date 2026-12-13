provider "aws" {
  region = "us-east-1"
}

# Create the primary VPC
resource "aws_vpc" "primary" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "PrimaryVPC"
  }
}

# Create the secondary VPC
resource "aws_vpc" "secondary" {
  cidr_block           = "10.1.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "SecondaryVPC"
  }
}

# Create a private Route 53 hosted zone
resource "aws_route53_zone" "private_zone" {
  name = "example.local"

  vpc {
    vpc_id = aws_vpc.primary.id
  }

  comment = "Private hosted zone for example.local"

  tags = {
    Environment = "Development"
  }

  lifecycle {
    ignore_changes = [vpc]
  }
}

# Associate the private hosted zone with the secondary VPC
resource "aws_route53_zone_association" "secondary_vpc_association" {
  zone_id = aws_route53_zone.private_zone.zone_id
  vpc_id  = aws_vpc.secondary.id
}