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

resource "aws_dax_subnet_group" "custom" {
  name        = "custom-dax-subnet-group"
  subnet_ids  = [aws_subnet.example1.id, aws_subnet.example2.id]
  description = "Custom DAX subnet group for the example VPC"
}