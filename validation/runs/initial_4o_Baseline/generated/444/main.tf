provider "aws" {
  region = "us-west-2"
}

resource "aws_vpc" "example_vpc" {
  cidr_block = "10.0.0.0/16"
}

resource "aws_vpc_dhcp_options" "pike" {
  domain_name_servers = ["8.8.8.8", "8.8.4.4"]
  domain_name        = "example.com"
}

resource "aws_vpc_dhcp_options_association" "pike_association" {
  vpc_id          = aws_vpc.example_vpc.id
  dhcp_options_id = aws_vpc_dhcp_options.pike.id
}