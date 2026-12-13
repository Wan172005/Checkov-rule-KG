provider "aws" {
  region = "us-east-1" # Lightsail is supported in limited regions; ensure this is valid.
}

resource "aws_lightsail_instance" "example_instance" {
  name              = "example-instance"
  availability_zone = "us-east-1b"
  blueprint_id      = "amazon_linux_2" # Replace with a valid blueprint ID
  bundle_id         = "nano_3_0"       # Replace with a valid bundle ID
  key_pair_name     = "example-key-pair" # Replace with your key pair name
  tags = {
    Environment = "Production"
  }
}

resource "aws_lightsail_static_ip" "example_static_ip" {
  name = "example-static-ip"
}

resource "aws_lightsail_static_ip_attachment" "example_attachment" {
  static_ip_name = aws_lightsail_static_ip.example_static_ip.name
  instance_name  = aws_lightsail_instance.example_instance.name
}

resource "aws_lightsail_distribution" "example_distribution" {
  name      = "example-distribution"
  bundle_id = "small_1_0" # Replace with a valid bundle ID

  origin {
    name        = aws_lightsail_static_ip.example_static_ip.name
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