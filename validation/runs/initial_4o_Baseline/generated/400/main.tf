provider "aws" {
  region = "us-east-1"
}

resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "main_vpc"
  }
}

resource "aws_subnet" "main" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "us-east-1a"

  tags = {
    Name = "main_subnet"
  }
}

resource "aws_security_group" "example" {
  vpc_id = aws_vpc.main.id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "load_balancer_sg"
  }
}

resource "aws_lb" "gateway_lb" {
  name               = "gateway-load-balancer"
  internal           = false
  load_balancer_type = "gateway"
  security_groups    = [aws_security_group.example.id]
  subnets            = [aws_subnet.main.id]

  enable_deletion_protection = false

  tags = {
    Name = "gateway_lb"
  }
}

resource "aws_lb_target_group" "target_group" {
  name     = "gateway-target-group"
  port     = 80
  protocol = "TCP"
  vpc_id   = aws_vpc.main.id

  health_check {
    healthy_threshold   = 2
    interval            = 30
    timeout             = 5
    unhealthy_threshold = 2
    path                = "/"
    port                = "80"
    protocol            = "HTTP"
  }

  tags = {
    Name = "gateway_target_group"
  }
}

resource "aws_lb_listener" "listener" {
  load_balancer_arn = aws_lb.gateway_lb.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type = "forward"

    forward {
      target_group_arn = aws_lb_target_group.target_group.arn
    }
  }
}