provider "aws" {
  region = "us-west-2"
}

variable "resource_name" {
  description = "Name to tag the resources"
  type        = string
  default     = "my-dedicated-vpc"
}

resource "aws_vpc" "main" {
  cidr_block                     = "10.0.0.0/16"
  enable_dns_support             = true
  enable_dns_hostnames           = true
  instance_tenancy               = "dedicated"

  tags = {
    Name = var.resource_name
  }
}

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = var.resource_name
  }
}

resource "aws_route_table" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = var.resource_name
  }
}

resource "aws_route" "internet_access" {
  route_table_id         = aws_route_table.main.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.igw.id
}

resource "aws_route_table_association" "main" {
  subnet_id      = aws_vpc.main.default_network_acl_id
  route_table_id = aws_route_table.main.id
}