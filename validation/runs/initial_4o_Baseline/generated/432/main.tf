provider "aws" {
  region = "us-east-1"
}

variable "vpc_name" {
  description = "Name of the VPC"
  default     = "DedicatedTenancyVPC"
}

resource "aws_vpc" "dedicated_tenancy_vpc" {
  cidr_block                = "10.0.0.0/16"
  enable_dedicated_tenancy  = true
  enable_dns_support        = true
  enable_dns_hostnames      = true
  tags = {
    Name = var.vpc_name
  }
}

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.dedicated_tenancy_vpc.id
  tags = {
    Name = "${var.vpc_name}-igw"
  }
}

resource "aws_route_table" "route_table" {
  vpc_id = aws_vpc.dedicated_tenancy_vpc.id
  tags = {
    Name = "${var.vpc_name}-route-table"
  }
}

resource "aws_route" "internet_access" {
  route_table_id         = aws_route_table.route_table.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.igw.id
}