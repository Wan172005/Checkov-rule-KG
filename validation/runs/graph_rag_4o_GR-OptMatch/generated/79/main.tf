# Configure the AWS provider
provider "aws" {
  region = "us-east-1"
}

# Create a Route53 hosted zone for the domain example53.com
resource "aws_route53_zone" "example_zone" {
  name = "example53.com"
  comment = "Managed by Terraform"
}

# Create a non-alias Route53 record for www.example53.com
resource "aws_route53_record" "example_record" {
  zone_id = aws_route53_zone.example_zone.zone_id
  name    = "www.example53.com"
  type    = "A"
  ttl     = 300
  records = ["192.0.2.1"] # Replace with the desired IP address
}