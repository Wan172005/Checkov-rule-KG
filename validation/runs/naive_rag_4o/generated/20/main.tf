# Configure the AWS provider
provider "aws" {
  region = "us-east-1"
}

# Create a Route 53 hosted zone
resource "aws_route53_zone" "example" {
  name = "example.com"
}

# Create an A record to map the domain name to an IPv4 address
resource "aws_route53_record" "example_a_record" {
  zone_id = aws_route53_zone.example.zone_id
  name    = "www.example.com"
  type    = "A"
  ttl     = 300
  records = ["192.0.2.1"] # Replace with your desired IPv4 address
}