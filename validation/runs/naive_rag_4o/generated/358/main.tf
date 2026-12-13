terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  required_version = ">= 1.3.0"
}

provider "aws" {
  region = "us-east-1" # Specify the AWS region where the Lightsail instance will be created
}

resource "aws_lightsail_instance" "basic_instance" {
  name              = "basic-lightsail-instance" # Unique name for the Lightsail instance
  availability_zone = "us-east-1a"              # Specify the availability zone
  blueprint_id      = "amazon_linux_2"          # Specify the blueprint ID (e.g., Amazon Linux 2)
  bundle_id         = "nano_2_0"                # Specify the bundle ID (e.g., nano_2_0 for small instance specs)

  tags = {
    Environment = "Development"
    Project     = "BasicLightsail"
  }
}

output "lightsail_instance_id" {
  value = aws_lightsail_instance.basic_instance.id
  description = "The ID of the Lightsail instance."
}

output "lightsail_instance_public_ip" {
  value = aws_lightsail_instance.basic_instance.public_ip_address
  description = "The public IP address of the Lightsail instance."
}