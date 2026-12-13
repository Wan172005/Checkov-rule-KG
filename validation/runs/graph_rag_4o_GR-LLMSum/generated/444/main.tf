provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# Create a DHCP options set named "pike" with Google's DNS servers
resource "aws_vpc_dhcp_options" "pike" {
  domain_name_servers = ["8.8.8.8", "8.8.4.4"]

  tags = {
    Name = "pike"
  }
}

# Associate the DHCP options set with the specified VPC
resource "aws_vpc_dhcp_options_association" "pike_association" {
  vpc_id          = var.vpc_id
  dhcp_options_id = aws_vpc_dhcp_options.pike.id
}

# Variable for VPC ID
variable "vpc_id" {
  description = "The ID of the VPC to associate with the DHCP options set"
  type        = string
  default     = "vpc-12345678" # Replace with your VPC ID
}