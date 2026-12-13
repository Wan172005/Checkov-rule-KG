provider "aws" {
  region = "us-west-2"
}

variable "subnet_id" {
  description = "The ID of the subnet to associate the NAT Gateway with."
  type        = string
}

variable "eip_allocation_id" {
  description = "The allocation ID of the Elastic IP for the NAT Gateway."
  type        = string
}

resource "aws_nat_gateway" "example" {
  allocation_id = var.eip_allocation_id
  subnet_id     = var.subnet_id

  tags = {
    pike = "permissions"
  }
}