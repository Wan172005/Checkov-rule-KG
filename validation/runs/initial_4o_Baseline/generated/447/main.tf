provider "aws" {
  region = "us-east-1"
}

resource "aws_vpc" "main" {
  cidr_block = "192.168.0.0/16"
  enable_dns_support = true
  enable_dns_hostnames = true

  tags = {
    Name = "main_vpc"
  }
}

resource "aws_db_subnet_group" "example" {
  name       = "example"
  subnet_ids = [aws_subnet.example.id]
}

resource "aws_vpc_dhcp_options" "custom" {
  domain_name          = "windomain.local"
  domain_name_servers  = ["8.8.8.8", "8.8.4.4", "192.168.56.102"]
  netbios_name_servers = ["192.168.56.102"]

  tags = {
    Name = "custom_dhcp_options"
  }
}

resource "aws_vpc_dhcp_options_association" "default" {
  vpc_id          = aws_vpc.main.id
  dhcp_options_id = aws_vpc_dhcp_options.custom.id
}