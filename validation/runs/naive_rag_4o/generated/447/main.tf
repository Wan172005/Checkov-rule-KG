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

resource "aws_vpc" "main" {
  cidr_block           = "192.168.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "main-vpc"
  }
}

resource "aws_vpc_dhcp_options" "custom_dhcp" {
  domain_name         = "windomain.local"
  domain_name_servers = ["192.168.56.101", "8.8.8.8", "8.8.4.4"]
  netbios_name_servers = ["192.168.56.102"]
  netbios_node_type    = 2

  tags = {
    Name = "custom-dhcp-options"
  }
}

resource "aws_vpc_dhcp_options_association" "dhcp_association" {
  vpc_id          = aws_vpc.main.id
  dhcp_options_id = aws_vpc_dhcp_options.custom_dhcp.id
}