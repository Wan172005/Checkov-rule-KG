provider "aws" {
  region = "us-east-1" # Lightsail is supported in limited regions; ensure this is a valid region.
}

resource "aws_lightsail_lb" "example_lb" {
  name              = "example-load-balancer"
  health_check_path = "/"
  instance_port     = 80

  tags = {
    Environment = "Production"
  }
}

resource "aws_lightsail_lb_certificate" "example_certificate" {
  name        = "example-load-balancer-certificate"
  lb_name     = aws_lightsail_lb.example_lb.name
  domain_name = "example.com" # Replace with your domain name
}