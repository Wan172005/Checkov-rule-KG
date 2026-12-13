# Specify the AWS provider
provider "aws" {
  region = "us-east-1" # Change to your desired region
}

# Variable for resource name
variable "name" {
  default = "my-dedicated-vpc" # Default name for tagging resources
}

# Create a dedicated-tenancy VPC with DNS support and hostnames enabled
resource "aws_vpc" "dedicated_vpc" {
  cidr_block           = "10.0.0.0/16"
  instance_tenancy     = "dedicated"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = var.name
  }
}

# Create an Internet Gateway and attach it to the VPC
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.dedicated_vpc.id

  tags = {
    Name = "${var.name}-igw"
  }
}

# Create a route table for the VPC
resource "aws_route_table" "route_table" {
  vpc_id = aws_vpc.dedicated_vpc.id

  # Add a route for outbound internet access via the Internet Gateway
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = {
    Name = "${var.name}-route-table"
  }
}

# Associate the route table with the VPC's main route table
resource "aws_main_route_table_association" "main_route_table_association" {
  vpc_id         = aws_vpc.dedicated_vpc.id
  route_table_id = aws_route_table.route_table.id
}