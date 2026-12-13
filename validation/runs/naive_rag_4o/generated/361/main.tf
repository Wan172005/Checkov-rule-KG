terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

resource "aws_lightsail_instance" "default_instance" {
  name              = "default-lightsail-instance"
  availability_zone = "us-east-1a" # Specify the availability zone
  blueprint_id      = "amazon_linux_2" # Default blueprint ID for Amazon Linux 2
  bundle_id         = "nano_2_0" # Default bundle ID for a small instance
  tags = {
    Environment = "Development"
    Project     = "LightsailDemo"
  }
}

output "lightsail_instance_name" {
  value = aws_lightsail_instance.default_instance.name
}

output "lightsail_instance_availability_zone" {
  value = aws_lightsail_instance.default_instance.availability_zone
}

output "lightsail_instance_blueprint_id" {
  value = aws_lightsail_instance.default_instance.blueprint_id
}

output "lightsail_instance_bundle_id" {
  value = aws_lightsail_instance.default_instance.bundle_id
}