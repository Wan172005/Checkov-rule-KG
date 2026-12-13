provider "aws" {
  region = "us-east-1"
}

provider "aws" {
  alias  = "alternate"
  region = "us-west-2"
}

resource "aws_vpc" "primary" {
  cidr_block           = "10.6.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true
}

resource "aws_vpc" "secondary" {
  provider             = aws.alternate
  cidr_block           = "10.7.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true
}

resource "aws_route53_zone" "example" {
  name = "example.com"

  vpc {
    vpc_id = aws_vpc.primary.id
  }

  lifecycle {
    ignore_changes = [vpc]
  }
}

resource "aws_route53_vpc_association_authorization" "secondary" {
  provider = aws.alternate

  vpc_id  = aws_vpc.secondary.id
  zone_id = aws_route53_zone.example.id
}

resource "aws_route53_zone_association" "secondary" {
  provider = aws.alternate

  vpc_id  = aws_vpc.secondary.id
  zone_id = aws_route53_zone.example.id
}