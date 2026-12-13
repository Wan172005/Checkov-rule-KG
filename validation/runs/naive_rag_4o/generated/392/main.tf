provider "aws" {
  region = "us-east-1"
}

resource "aws_vpc" "example" {
  cidr_block = "10.0.0.0/16"
  tags = {
    Name = "example-vpc"
  }
}

resource "aws_subnet" "example1" {
  vpc_id            = aws_vpc.example.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "us-east-1a"
  tags = {
    Name = "example-subnet-1"
  }
}

resource "aws_subnet" "example2" {
  vpc_id            = aws_vpc.example.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = "us-east-1b"
  tags = {
    Name = "example-subnet-2"
  }
}

resource "aws_eip" "example1" {
  domain = "vpc"
  tags = {
    Name = "example-eip-1"
  }
}

resource "aws_eip" "example2" {
  domain = "vpc"
  tags = {
    Name = "example-eip-2"
  }
}

resource "aws_lb" "example" {
  name               = "example-nlb"
  load_balancer_type = "network"

  subnet_mapping {
    subnet_id     = aws_subnet.example1.id
    allocation_id = aws_eip.example1.id
  }

  subnet_mapping {
    subnet_id     = aws_subnet.example2.id
    allocation_id = aws_eip.example2.id
  }

  enable_deletion_protection = true

  tags = {
    Environment = "production"
    Name        = "example-nlb"
  }
}