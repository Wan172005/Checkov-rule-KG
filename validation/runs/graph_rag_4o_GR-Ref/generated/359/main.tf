provider "aws" {
  region = "us-east-1"
}

resource "aws_lightsail_instance" "web_server" {
  name              = "web-server"
  availability_zone = "us-east-1a"
  blueprint_id      = "amazon_linux_2"
  bundle_id         = "nano_3_0"
  user_data         = <<-EOT
    #!/bin/bash
    sudo yum install -y httpd
    sudo systemctl start httpd
    sudo systemctl enable httpd
    echo '<h1>Deployed via Terraform</h1>' | sudo tee /var/www/html/index.html
  EOT
  tags = {
    Environment = "Production"
    Project     = "LightsailSetup"
  }
}

resource "aws_lightsail_bucket" "storage_bucket" {
  name      = "my-storage-bucket"
  bundle_id = "small_1_0"
  tags = {
    Environment = "Production"
    Project     = "LightsailSetup"
  }
}

resource "aws_lightsail_distribution" "content_distribution" {
  name      = "my-distribution"
  bundle_id = "small_1_0"
  origin {
    name        = aws_lightsail_bucket.storage_bucket.name
    region_name = "us-east-1"
  }
  default_cache_behavior {
    behavior = "cache"
  }
  cache_behavior_settings {
    allowed_http_methods = "GET,HEAD,OPTIONS"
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
    Project     = "LightsailSetup"
  }
}