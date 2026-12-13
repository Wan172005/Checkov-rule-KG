# Provider Configuration
provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# Create a VPC
resource "aws_vpc" "main" {
  cidr_block           = "10.0.0.0/16" # Specify the CIDR block for the VPC
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "custom-vpc"
  }
}

# Create a DHCP Options Set
resource "aws_vpc_dhcp_options" "custom_dhcp" {
  domain_name         = "windomain.local"
  domain_name_servers = ["192.168.56.102", "8.8.8.8"]
  netbios_name_servers = ["192.168.56.102"]
  netbios_node_type   = 2

  tags = {
    Name = "custom-dhcp-options"
  }
}

# Associate the DHCP Options Set with the VPC
resource "aws_vpc_dhcp_options_association" "dhcp_association" {
  vpc_id          = aws_vpc.main.id
  dhcp_options_id = aws_vpc_dhcp_options.custom_dhcp.id
}