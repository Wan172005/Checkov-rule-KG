terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  required_version = ">= 1.5.0"
}

provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# Retrieve available availability zones
data "aws_availability_zones" "available" {
  state = "available"

  filter {
    name   = "opt-in-status"
    values = ["opt-in-not-required"]
  }
}

# Create a Lightsail instance
resource "aws_lightsail_instance" "example_instance" {
  name              = "example-instance"
  availability_zone = data.aws_availability_zones.available.names[0]
  blueprint_id      = "amazon_linux_2" # Specify the blueprint ID
  bundle_id         = "nano_3_0"       # Specify the bundle ID
}

# Create a Lightsail disk
resource "aws_lightsail_disk" "example_disk" {
  name              = "example-disk"
  size_in_gb        = 20 # Specify the size of the disk in GB
  availability_zone = data.aws_availability_zones.available.names[0]
}

# Attach the Lightsail disk to the Lightsail instance
resource "aws_lightsail_disk_attachment" "example_attachment" {
  disk_name     = aws_lightsail_disk.example_disk.name
  instance_name = aws_lightsail_instance.example_instance.name
  disk_path     = "/dev/xvdf" # Specify the disk path
}