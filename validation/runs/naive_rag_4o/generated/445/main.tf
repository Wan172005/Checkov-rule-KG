terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

# Create a VPC
resource "aws_vpc" "main_vpc" {
  cidr_block           = "192.168.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "MainVPC"
  }
}

# Create a DHCP Options Set
resource "aws_vpc_dhcp_options" "custom_dhcp_options" {
  domain_name         = "windomain.local"
  domain_name_servers = ["192.168.56.102", "8.8.8.8"]
  netbios_name_servers = ["192.168.56.102"]
  netbios_node_type    = 2

  tags = {
    Name = "CustomDHCPOptions"
  }
}

# Associate the DHCP Options Set with the VPC
resource "aws_vpc_dhcp_options_association" "dhcp_options_association" {
  vpc_id          = aws_vpc.main_vpc.id
  dhcp_options_id = aws_vpc_dhcp_options.custom_dhcp_options.id
}