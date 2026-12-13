terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1" # Lightsail is supported in this region
}

# Create a Lightsail instance
resource "aws_lightsail_instance" "example" {
  name              = "example-instance"
  availability_zone = "us-east-1b" # Specify the availability zone
  blueprint_id      = "amazon_linux_2" # Use Amazon Linux 2 as the blueprint
  bundle_id         = "nano_2_0" # Use a small instance type
  key_pair_name     = "example-key-pair" # Replace with your key pair name

  tags = {
    Environment = "Development"
  }
}

# Allocate a static IPv4 address
resource "aws_lightsail_static_ip" "example" {
  name = "example-static-ip"
}

# Attach the static IP to the Lightsail instance
resource "aws_lightsail_static_ip_attachment" "example" {
  static_ip_name = aws_lightsail_static_ip.example.name
  instance_name  = aws_lightsail_instance.example.name
}