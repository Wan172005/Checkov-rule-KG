# Provider Configuration
provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# Variable for VPC ID
variable "vpc_id" {
  description = "The ID of the VPC to associate with the DHCP options set"
  type        = string
  default     = "vpc-12345678" # Replace with your VPC ID
}

# Create DHCP Options Set
resource "aws_vpc_dhcp_options" "pike" {
  domain_name_servers = ["8.8.8.8", "8.8.4.4"] # Google's DNS servers

  tags = {
    Name = "pike" # Tag the DHCP options set with the name "pike"
  }
}

# Associate DHCP Options Set with the VPC
resource "aws_vpc_dhcp_options_association" "pike_association" {
  vpc_id          = var.vpc_id
  dhcp_options_id = aws_vpc_dhcp_options.pike.id
}