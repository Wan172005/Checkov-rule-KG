provider "aws" {
  region = "us-east-1"
}

# Create a VPC
resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"

  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "MainVPC"
  }
}

# Create two subnets in different availability zones
resource "aws_subnet" "subnet_a" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "us-east-1a"

  tags = {
    Name = "SubnetA"
  }
}

resource "aws_subnet" "subnet_b" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = "us-east-1b"

  tags = {
    Name = "SubnetB"
  }
}

# Create an Internet Gateway
resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "MainInternetGateway"
  }
}

# Create a Gateway Load Balancer
resource "aws_lb" "gwlb" {
  name               = "gateway-load-balancer"
  load_balancer_type = "gateway"

  subnet_mapping {
    subnet_id = aws_subnet.subnet_a.id
  }

  subnet_mapping {
    subnet_id = aws_subnet.subnet_b.id
  }

  enable_deletion_protection = false

  tags = {
    Name = "GatewayLoadBalancer"
  }
}

# Create a Target Group for the Gateway Load Balancer
resource "aws_lb_target_group" "gwlb_target_group" {
  name     = "gwlb-target-group"
  port     = 6081
  protocol = "GENEVE"
  vpc_id   = aws_vpc.main.id

  health_check {
    port     = 80
    protocol = "HTTP"
  }

  tags = {
    Name = "GWLBTargetGroup"
  }
}

# Create a Listener for the Gateway Load Balancer
resource "aws_lb_listener" "gwlb_listener" {
  load_balancer_arn = aws_lb.gwlb.arn
  port              = 6081
  protocol          = "GENEVE"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.gwlb_target_group.arn
  }

  tags = {
    Name = "GWLBListener"
  }
}