provider "aws" {
  region = "us-east-1"
}

resource "aws_vpc" "example" {
  cidr_block = "10.0.0.0/16"
}

resource "aws_subnet" "example1" {
  vpc_id            = aws_vpc.example.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "us-east-1a"
}

resource "aws_subnet" "example2" {
  vpc_id            = aws_vpc.example.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = "us-east-1b"
}

resource "aws_lb" "network_lb" {
  name               = "example-nlb"
  load_balancer_type = "network"

  subnet_mapping {
    subnet_id = aws_subnet.example1.id
  }

  subnet_mapping {
    subnet_id = aws_subnet.example2.id
  }
}

resource "aws_lb_target_group" "network_target_group" {
  name     = "example-target-group"
  protocol = "TCP"
  port     = 80
  vpc_id   = aws_vpc.example.id
}

resource "aws_lb_listener" "network_listener" {
  load_balancer_arn = aws_lb.network_lb.arn
  port              = 443
  protocol          = "TLS"
  ssl_policy        = "ELBSecurityPolicy-2016-08"
  certificate_arn   = "arn:aws:iam::123456789012:server-certificate/example-cert" # Replace with your actual certificate ARN

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.network_target_group.arn
  }
}