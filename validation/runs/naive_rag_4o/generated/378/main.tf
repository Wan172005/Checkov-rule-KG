terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1" # Lightsail is supported in limited regions; ensure this is valid.
}

resource "aws_lightsail_instance" "example_instance" {
  name              = "example-instance"
  availability_zone = "us-east-1a" # Replace with a valid availability zone for Lightsail.
  blueprint_id      = "amazon_linux_2" # Replace with a valid blueprint ID.
  bundle_id         = "nano_2_0"       # Replace with a valid bundle ID.
  key_pair_name     = "example-key-pair" # Ensure this key pair exists in Lightsail.
  tags = {
    Environment = "Production"
    Project     = "LightsailDemo"
  }
}

resource "aws_lightsail_distribution" "example_distribution" {
  name = "example-distribution"

  origin {
    name            = aws_lightsail_instance.example_instance.name
    region_name     = "us-east-1"
    protocol_policy = "https-only" # Enforces HTTPS connections.
  }

  default_cache_behavior {
    behavior = "cache" # Enables caching for the distribution.
  }

  tags = {
    Environment = "Production"
    Project     = "LightsailDemo"
  }
}