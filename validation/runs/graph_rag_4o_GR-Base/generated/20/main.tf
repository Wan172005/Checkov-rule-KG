provider "aws" {
  region = "us-east-1"
}

# Create a Route 53 hosted zone (if not already existing)
resource "aws_route53_zone" "primary" {
  name = "example.com"
}

# Create an Elastic IP to simulate the IPv4 address
resource "aws_eip" "web_server" {
  instance = null
}

# Create a Route 53 record to map the domain name to the IPv4 address
resource "aws_route53_record" "www" {
  zone_id = aws_route53_zone.primary.zone_id
  name    = "www.example.com"
  type    = "A"
  ttl     = 300
  records = [aws_eip.web_server.public_ip]
}