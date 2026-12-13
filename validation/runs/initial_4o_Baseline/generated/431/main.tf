provider "aws" {
  region = "us-west-2" # Change to your preferred region
}

variable "vpc_name" {
  description = "The name to assign to the VPC and related resources."
  type        = string
  default     = "DedicatedTenancyVPC"
}

resource "aws_vpc" "dedicated_tenancy_vpc" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true
  instance_tenancy    = "dedicated"
  
  tags = {
    Name = var.vpc_name
  }
}

resource "aws_internet_gateway" "ig" {
  vpc_id = aws_vpc.dedicated_tenancy_vpc.id

  tags = {
    Name = "${var.vpc_name}-ig"
  }
}

resource "aws_route_table" "public_route_table" {
  vpc_id = aws_vpc.dedicated_tenancy_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.ig.id
  }

  tags = {
    Name = "${var.vpc_name}-route-table"
  }
}

resource "aws_route_table_association" "public_route_table_association" {
  subnet_id      = aws_subnet.public_subnet.id
  route_table_id = aws_route_table.public_route_table.id
}

resource "aws_subnet" "public_subnet" {
  vpc_id            = aws_vpc.dedicated_tenancy_vpc.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "us-west-2a" # Change based on preferred AZ

  tags = {
    Name = "${var.vpc_name}-public-subnet"
  }
}