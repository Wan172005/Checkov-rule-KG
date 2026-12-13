terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1" # Specify a valid AWS region that supports Lightsail
}

resource "aws_lightsail_instance" "wordpress_instance" {
  name              = "wordpress-lightsail-instance"
  availability_zone = "us-east-1a" # Specify a valid availability zone
  blueprint_id      = "wordpress" # WordPress blueprint ID
  bundle_id         = "nano_2_0"  # Specify a valid bundle ID (e.g., nano_2_0 for small instance)
  key_pair_name     = "lightsail-key-pair" # Replace with your Lightsail key pair name

  tags = {
    Environment = "Production"
    Application = "WordPress"
  }
}

output "lightsail_instance_details" {
  value = {
    name              = aws_lightsail_instance.wordpress_instance.name
    availability_zone = aws_lightsail_instance.wordpress_instance.availability_zone
    blueprint_id      = aws_lightsail_instance.wordpress_instance.blueprint_id
    bundle_id         = aws_lightsail_instance.wordpress_instance.bundle_id
    tags              = aws_lightsail_instance.wordpress_instance.tags
  }
}