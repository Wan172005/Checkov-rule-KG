# Provider Configuration
provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# Route 53 Hosted Zone
resource "aws_route53_zone" "example_zone" {
  name = "example53.com"

  tags = {
    Name = "example53.com"
    Environment = "Production"
  }
}