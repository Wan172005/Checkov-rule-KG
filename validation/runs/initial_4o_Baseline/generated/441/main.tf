provider "aws" {
  region = "us-east-1"
}

variable "vpc_id" {
  description = "The ID of the VPC to which the egress-only internet gateway will be associated."
  type        = string
  default     = "vpc-0abcd1234ef56789g"
}

resource "aws_egress_only_internet_gateway" "example" {
  vpc_id = var.vpc_id
}