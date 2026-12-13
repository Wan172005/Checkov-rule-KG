provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# Create a VPC
resource "aws_vpc" "main" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "main-vpc"
  }
}

# Create DHCP options named "pike"
resource "aws_vpc_dhcp_options" "pike" {
  domain_name_servers = ["8.8.8.8", "8.8.4.4"]

  tags = {
    Name        = "pike"
    permissions = "true"
  }
}

# Associate the DHCP options with the VPC
resource "aws_vpc_dhcp_options_association" "pike_association" {
  vpc_id          = aws_vpc.main.id
  dhcp_options_id = aws_vpc_dhcp_options.pike.id

  tags = {
    permissions = "true"
  }
}