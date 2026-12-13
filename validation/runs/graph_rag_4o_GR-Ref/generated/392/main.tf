provider "aws" {
  region = "us-east-1"
}

resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "MainVPC"
  }
}

resource "aws_subnet" "subnet1" {
  vpc_id     = aws_vpc.main.id
  cidr_block = "10.0.1.0/24"
  availability_zone = "us-east-1a"

  tags = {
    Name = "Subnet1"
  }
}

resource "aws_subnet" "subnet2" {
  vpc_id     = aws_vpc.main.id
  cidr_block = "10.0.2.0/24"
  availability_zone = "us-east-1b"

  tags = {
    Name = "Subnet2"
  }
}

resource "aws_eip" "eip1" {
  vpc = true

  tags = {
    Name = "EIP1"
  }
}

resource "aws_eip" "eip2" {
  vpc = true

  tags = {
    Name = "EIP2"
  }
}

resource "aws_lb" "example" {
  name               = "example-lb"
  load_balancer_type = "network"

  subnet_mapping {
    subnet_id     = aws_subnet.subnet1.id
    allocation_id = aws_eip.eip1.id
  }

  subnet_mapping {
    subnet_id     = aws_subnet.subnet2.id
    allocation_id = aws_eip.eip2.id
  }

  tags = {
    Name = "ExampleLB"
  }
}