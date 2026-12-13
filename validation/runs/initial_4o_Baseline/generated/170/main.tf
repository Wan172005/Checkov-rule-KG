provider "aws" {
  region = "us-west-2"
}

resource "aws_subnet" "dax_subnet" {
  for_each      = toset(["1", "2"])
  vpc_id       = aws_vpc.main.id
  cidr_block   = "10.0.${each.key}.0/24"
  availability_zone = "us-west-2${each.key}"

  tags = {
    Name = "dax-subnet-${each.key}"
  }
}

resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "main-vpc"
  }
}

resource "aws_dax_subnet_group" "dax_subnet_group" {
  subnet_ids = [for subnet in aws_subnet.dax_subnet : subnet.id]

  tags = {
    Name = "custom-dax-subnet-group"
  }
}