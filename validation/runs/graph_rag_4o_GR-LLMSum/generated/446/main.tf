provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# Create a VPC
resource "aws_vpc" "main" {
  cidr_block           = "10.0.0.0/16" # Define the CIDR block for the VPC
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "MainVPC"
  }
}

# Create a custom DHCP options set
resource "aws_vpc_dhcp_options" "custom_dhcp" {
  domain_name         = "windomain.local" # Set the domain name
  domain_name_servers = ["192.168.56.102", "8.8.8.8"] # Custom and Google's DNS servers
  netbios_name_servers = ["192.168.56.102"] # NetBIOS name server
  netbios_node_type    = 2 # Recommended NetBIOS node type

  tags = {
    Name = "CustomDHCPOptions"
  }
}

# Associate the DHCP options set with the VPC
resource "aws_vpc_dhcp_options_association" "dhcp_association" {
  vpc_id          = aws_vpc.main.id
  dhcp_options_id = aws_vpc_dhcp_options.custom_dhcp.id
}