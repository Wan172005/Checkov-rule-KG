terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

# Fetch available availability zones
data "aws_availability_zones" "available" {
  state = "available"

  filter {
    name   = "opt-in-status"
    values = ["opt-in-not-required"]
  }
}

# Create a Lightsail Disk
resource "aws_lightsail_disk" "example" {
  name              = "example-disk"
  size_in_gb        = 20
  availability_zone = data.aws_availability_zones.available.names[0]

  tags = {
    Environment = "Development"
    Project     = "LightsailDiskProject"
  }
}