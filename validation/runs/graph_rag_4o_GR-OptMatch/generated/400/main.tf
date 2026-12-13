provider "aws" {
  region = "us-east-1"
}

# Create a VPC
resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"
  tags = {
    Name = "main-vpc"
  }
}

# Create public subnets
resource "aws_subnet" "public" {
  count             = 2
  vpc_id            = aws_vpc.main.id
  cidr_block        = cidrsubnet(aws_vpc.main.cidr_block, 8, count.index)
  map_public_ip_on_launch = true
  availability_zone = data.aws_availability_zones.available.names[count.index]

  tags = {
    Name = "public-subnet-${count.index}"
  }
}

# Data source for availability zones
data "aws_availability_zones" "available" {
  state = "available"
}

# Create an Internet Gateway
resource "aws_internet_gateway" "gw" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "main-igw"
  }
}

# Create a Gateway Load Balancer
resource "aws_lb" "gateway_lb" {
  name               = "gateway-lb"
  load_balancer_type = "gateway"
  subnets            = aws_subnet.public[*].id

  tags = {
    Name = "gateway-lb"
  }
}

# Create a Target Group for the Gateway Load Balancer
resource "aws_lb_target_group" "gateway_tg" {
  name     = "gateway-tg"
  port     = 6081
  protocol = "GENEVE"
  vpc_id   = aws_vpc.main.id

  health_check {
    port     = "traffic-port"
    protocol = "HTTP"
    path     = "/"
  }

  tags = {
    Name = "gateway-tg"
  }
}

# Create a Listener for the Gateway Load Balancer
resource "aws_lb_listener" "gateway_listener" {
  load_balancer_arn = aws_lb.gateway_lb.arn
  port              = 6081
  protocol          = "GENEVE"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.gateway_tg.arn
  }
}