provider "aws" {
  region = "us-east-1"
}

resource "aws_vpc" "example" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "example-vpc"
  }
}

resource "aws_subnet" "example" {
  vpc_id            = aws_vpc.example.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "us-east-1a"

  tags = {
    Name = "example-subnet"
  }
}

resource "aws_internet_gateway" "example" {
  vpc_id = aws_vpc.example.id

  tags = {
    Name = "example-internet-gateway"
  }
}

resource "aws_lb" "gateway_lb" {
  name               = "example-gateway-lb"
  load_balancer_type = "gateway"

  subnet_mapping {
    subnet_id = aws_subnet.example.id
  }

  tags = {
    Name = "example-gateway-lb"
  }
}

resource "aws_lb_target_group" "gateway_tg" {
  name     = "example-gateway-tg"
  port     = 6081
  protocol = "GENEVE"
  vpc_id   = aws_vpc.example.id

  health_check {
    port     = 80
    protocol = "HTTP"
  }

  tags = {
    Name = "example-gateway-tg"
  }
}

resource "aws_lb_listener" "gateway_listener" {
  load_balancer_arn = aws_lb.gateway_lb.arn

  default_action {
    target_group_arn = aws_lb_target_group.gateway_tg.arn
    type             = "forward"
  }
}