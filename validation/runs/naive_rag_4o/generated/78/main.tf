provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

resource "aws_route53_zone" "example" {
  name    = "example53.com"
  comment = "Managed by Terraform"
}