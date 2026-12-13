provider "aws" {
  region = "us-east-1" # Lightsail is supported in this region
}

resource "aws_lightsail_instance" "origin_instance" {
  name              = "lightsail-origin-instance"
  availability_zone = "us-east-1a" # Specify an availability zone in the region
  blueprint_id      = "amazon_linux_2" # Use Amazon Linux 2 as the instance image
  bundle_id         = "nano_3_0" # Specify the instance size
  user_data         = <<EOF
#!/bin/bash
sudo yum install -y httpd
sudo systemctl start httpd
sudo systemctl enable httpd
echo '<h1>Lightsail Instance Origin</h1>' | sudo tee /var/www/html/index.html
EOF
}

resource "aws_lightsail_distribution" "lightsail_distribution" {
  name      = "lightsail-distribution"
  bundle_id = "small_1_0" # Specify the distribution size

  origin {
    name        = aws_lightsail_instance.origin_instance.name
    region_name = "us-east-1" # Region of the Lightsail instance
  }

  default_cache_behavior {
    behavior = "cache" # Enable caching for the distribution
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
}