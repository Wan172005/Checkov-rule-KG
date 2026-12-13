provider "aws" {
  region = "us-east-1"
}

# Create a Lightsail Bucket
resource "aws_lightsail_bucket" "example_bucket" {
  name      = "example-bucket"
  bundle_id = "small_1_0"
}

# Create a Lightsail Instance
resource "aws_lightsail_instance" "example_instance" {
  name              = "example-instance"
  availability_zone = "us-east-1b"
  blueprint_id      = "amazon_linux_2"
  bundle_id         = "nano_3_0"
  ip_address_type   = "dualstack" # Dualstack IP configuration
  key_pair_name     = "example-key-pair"

  tags = {
    Environment = "Production"
  }
}

# Allocate a Static IP
resource "aws_lightsail_static_ip" "example_static_ip" {
  name = "example-static-ip"
}

# Attach the Static IP to the Instance
resource "aws_lightsail_static_ip_attachment" "example_static_ip_attachment" {
  static_ip_name = aws_lightsail_static_ip.example_static_ip.name
  instance_name  = aws_lightsail_instance.example_instance.name
}

# Create a Lightsail Distribution
resource "aws_lightsail_distribution" "example_distribution" {
  name      = "example-distribution"
  bundle_id = "small_1_0"
  ip_address_type = "dualstack" # Dualstack IP configuration

  origin {
    name        = aws_lightsail_bucket.example_bucket.name
    region_name = "us-east-1"
  }

  default_cache_behavior {
    behavior = "cache"
  }

  cache_behavior_settings {
    allowed_http_methods = "GET,HEAD,OPTIONS,PUT,PATCH,POST,DELETE"
    cached_http_methods  = "GET,HEAD"
    default_ttl          = 86400
    maximum_ttl          = 31536000
    minimum_ttl          = 0

    forwarded_cookies {
      option = "none"
    }

    forwarded_headers {
      option = "default"
    }

    forwarded_query_strings {
      option = false
    }
  }

  tags = {
    Environment = "Production"
  }
}