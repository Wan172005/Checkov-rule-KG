# Provider Configuration
provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# Create an AWS VPC with IPv6 enabled
resource "aws_vpc" "example" {
  cidr_block                       = "10.0.0.0/16" # Example IPv4 CIDR block
  assign_generated_ipv6_cidr_block = true          # Enable IPv6 for the VPC

  tags = {
    Name = "example-vpc"
  }
}