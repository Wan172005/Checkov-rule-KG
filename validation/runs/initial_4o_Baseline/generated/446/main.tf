provider "aws" {
  region = "us-west-2"
}

resource "aws_vpc" "my_vpc" {
  cidr_block = "10.0.0.0/16"
  enable_dns_support = true
  enable_dns_hostnames = true
  
  tags = {
    Name = "MyVPC"
  }
}

resource "aws_vpc_dhcp_options" "my_dhcp_options" {
  domain_name              = "windomain.local"
  domain_name_servers      = ["192.168.56.102", "8.8.8.8"]
  netbios_name_servers      = ["192.168.56.102"]

  tags = {
    Name = "MyDHCPOptions"
  }
}

resource "aws_vpc_dhcp_options_association" "my_dhcp_association" {
  vpc_id          = aws_vpc.my_vpc.id
  dhcp_options_id = aws_vpc_dhcp_options.my_dhcp_options.id
}