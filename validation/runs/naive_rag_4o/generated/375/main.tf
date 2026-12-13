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

# Lightsail Bucket
resource "aws_lightsail_bucket" "example_bucket" {
  name      = "example-lightsail-bucket"
  bundle_id = "small_1_0" # Adjust based on your requirements
  tags = {
    Environment = "Production"
    Purpose     = "LightsailBucketAccess"
  }
}

# Lightsail Instance
resource "aws_lightsail_instance" "example_instance" {
  name              = "example-lightsail-instance"
  availability_zone = "us-east-1a" # Adjust based on your region
  blueprint_id      = "amazon_linux_2" # Replace with a valid blueprint ID
  bundle_id         = "nano_2_0"       # Replace with a valid bundle ID
  key_pair_name     = "example-key-pair" # Replace with your Lightsail key pair name
  user_data         = <<-EOF
                      #!/bin/bash
                      echo "Accessing Lightsail Bucket"
                      EOF
  tags = {
    Environment = "Production"
    Purpose     = "LightsailInstanceAccess"
  }
}

# Lightsail Static IP
resource "aws_lightsail_static_ip" "example_static_ip" {
  name = "example-static-ip"
  tags = {
    Environment = "Production"
    Purpose     = "StaticIPForInstance"
  }
}

# Attach Static IP to Lightsail Instance
resource "aws_lightsail_static_ip_attachment" "example_static_ip_attachment" {
  static_ip_name = aws_lightsail_static_ip.example_static_ip.name
  instance_name  = aws_lightsail_instance.example_instance.name
}

# Lightsail Distribution (Optional, for accessing bucket via CDN)
resource "aws_lightsail_distribution" "example_distribution" {
  name = "example-distribution"
  origin {
    name            = aws_lightsail_bucket.example_bucket.name
    region_name     = "us-east-1"
    protocol_policy = "https-only"
  }
  default_cache_behavior {
    behavior = "cache"
  }
  tags = {
    Environment = "Production"
    Purpose     = "LightsailBucketDistribution"
  }
}