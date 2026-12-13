provider "aws" {
  region = "us-west-2"
}

variable "vpc_id" {
  description = "The ID of the VPC to associate the egress-only internet gateway with."
  type        = string
}

resource "aws_egress_only_internet_gateway" "pike" {
  vpc_id = var.vpc_id

  tags = {
    Name        = "pike"
    Permissions = "true"
  }
}