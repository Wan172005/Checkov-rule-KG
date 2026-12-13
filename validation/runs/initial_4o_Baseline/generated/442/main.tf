provider "aws" {
  region = "us-east-1"
}

resource "aws_vpc" "example" {
  cidr_block = "10.0.0.0/16"
}

resource "aws_ec2_client_vpn_authentication_directory_id" "example" {
  directory_id = aws_vpc.example.id
}

resource "aws_vpc_dhcp_options" "pike" {
  domain_name          = "example.com"
  domain_name_servers  = ["8.8.8.8", "8.8.4.4"]
  
  tags = {
    Name        = "pike"
    permissions = "true"
  }
}

resource "aws_vpc_dhcp_options_association" "example" {
  dhcp_options_id = aws_vpc_dhcp_options.pike.id
  vpc_id          = aws_vpc.example.id
  
  tags = {
    permissions = "true"
  }
}