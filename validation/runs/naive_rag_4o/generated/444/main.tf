# Provider Configuration
provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# Variable for VPC ID
variable "vpc_id" {
  description = "The ID of the VPC to associate with the DHCP Options Set"
  type        = string
  default     = "vpc-0f001273ec18911b1" # Replace with your VPC ID
}

# Create DHCP Options Set
resource "aws_vpc_dhcp_options" "pike" {
  domain_name_servers = ["8.8.8.8", "8.8.4.4"]

  tags = {
    Name = "pike"
  }
}

# Associate DHCP Options Set with the VPC
resource "aws_vpc_dhcp_options_association" "pike_association" {
  vpc_id          = var.vpc_id
  dhcp_options_id = aws_vpc_dhcp_options.pike.id
}