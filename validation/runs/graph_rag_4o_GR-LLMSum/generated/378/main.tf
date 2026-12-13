provider "aws" {
  region = "us-east-1"
}

# Create a Lightsail Instance
resource "aws_lightsail_instance" "web_server" {
  name              = "web-server-instance"
  availability_zone = "us-east-1a"
  blueprint_id      = "amazon_linux_2" # Example blueprint ID
  bundle_id         = "nano_2_0"       # Example bundle ID
  user_data         = <<-EOT
    #!/bin/bash
    sudo yum install -y httpd
    sudo systemctl start httpd
    sudo systemctl enable httpd
    echo '<h1>Welcome to Lightsail Instance</h1>' | sudo tee /var/www/html/index.html
  EOT
}

# Create a Lightsail Distribution
resource "aws_lightsail_distribution" "web_distribution" {
  name      = "web-distribution"
  bundle_id = "small_1_0"

  # Origin configuration referencing the Lightsail instance
  origin {
    name        = aws_lightsail_instance.web_server.name
    region_name = "us-east-1"
  }

  # Default cache behavior
  default_cache_behavior {
    behavior = "cache"
  }

  # Cache behavior settings
  cache_behavior_settings {
    allowed_http_methods = "GET,HEAD,OPTIONS"
    cached_http_methods  = "GET,HEAD"
    default_ttl          = 3600
    maximum_ttl          = 86400
    minimum_ttl          = 0

    forwarded_cookies {
      option = "none"
    }

    forwarded_headers {
      option = "none"
    }

    forwarded_query_strings {
      option = false
    }
  }
}