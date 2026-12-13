provider "aws" {
  region = "us-west-2"
}

# Create a Route 53 Hosted Zone
resource "aws_route53_zone" "primary" {
  name = "example.com"
}

# Create an Elastic IP
resource "aws_eip" "example" {
  vpc = true
}

# Create a Route 53 Record to map the domain name to the Elastic IP
resource "aws_route53_record" "example" {
  zone_id = aws_route53_zone.primary.zone_id
  name    = "www.example.com"
  type    = "A"
  ttl     = 300
  records = [aws_eip.example.public_ip]
}