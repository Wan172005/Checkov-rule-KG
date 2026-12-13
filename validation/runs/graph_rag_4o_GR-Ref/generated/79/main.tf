provider "aws" {
  region = "us-west-2"
}

# Create a Route53 hosted zone
resource "aws_route53_zone" "example_zone" {
  name = "example53.com"

  tags = {
    Name = "example53.com"
  }
}

# Create an Elastic IP to use in the Route53 record
resource "aws_eip" "example_eip" {
  domain = "vpc"

  tags = {
    Name = "example-eip"
  }
}

# Create a non-alias Route53 record
resource "aws_route53_record" "example_record" {
  zone_id = aws_route53_zone.example_zone.zone_id
  name    = "www.example53.com"
  type    = "A"
  ttl     = 300
  records = [aws_eip.example_eip.public_ip]
}