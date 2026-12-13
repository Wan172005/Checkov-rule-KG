terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  required_version = ">= 1.3.0"
}

provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

resource "aws_route53_zone" "example" {
  name = "example53.com"

  tags = {
    Environment = "Production"
    Project     = "Route53Setup"
  }
}