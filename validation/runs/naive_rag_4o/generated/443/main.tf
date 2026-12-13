provider "aws" {
  region = "us-east-1" # Specify the desired AWS region
}

# Create DHCP Options with Google's DNS servers
resource "aws_vpc_dhcp_options" "pike" {
  domain_name_servers = ["8.8.8.8", "8.8.4.4"]

  tags = {
    Name        = "pike"
    permissions = "true"
  }
}

# Specify the VPC ID to associate with the DHCP options
variable "vpc_id" {
  description = "The ID of the VPC to associate with the DHCP options"
  type        = string
  default     = "vpc-12345678" # Replace with your VPC ID
}

# Associate the DHCP Options with the specified VPC
resource "aws_vpc_dhcp_options_association" "pike_association" {
  vpc_id          = var.vpc_id
  dhcp_options_id = aws_vpc_dhcp_options.pike.id

  tags = {
    permissions = "true"
  }
}