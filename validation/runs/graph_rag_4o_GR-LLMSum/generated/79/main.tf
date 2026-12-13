terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 4.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

# Create a Route53 Hosted Zone
resource "aws_route53_zone" "example" {
  name    = "example53.com"
  comment = "Managed by Terraform"
}

# Create a non-alias Route53 Record
resource "aws_route53_record" "www" {
  zone_id = aws_route53_zone.example.zone_id
  name    = "www.example53.com"
  type    = "A"
  ttl     = 300
  records = ["192.0.2.1"]
}