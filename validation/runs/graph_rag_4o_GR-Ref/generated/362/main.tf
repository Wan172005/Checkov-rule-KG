provider "aws" {
  region = "us-east-1"
}

# Lightsail Instance for WordPress
resource "aws_lightsail_instance" "wordpress" {
  name              = "wordpress-instance"
  availability_zone = "us-east-1a"
  blueprint_id      = "wordpress_5_8" # WordPress blueprint ID
  bundle_id         = "nano_3_0"     # Small instance specification
  key_pair_name     = "my-key-pair"  # Replace with your key pair name

  tags = {
    Environment = "Production"
    Application = "WordPress"
  }
}

# Lightsail Bucket for Media Storage
resource "aws_lightsail_bucket" "wordpress_media" {
  name      = "wordpress-media-bucket"
  bundle_id = "small_1_0" # Small bucket specification

  tags = {
    Environment = "Production"
    Application = "WordPress"
  }
}

# Lightsail Distribution for WordPress Site
resource "aws_lightsail_distribution" "wordpress_distribution" {
  name      = "wordpress-distribution"
  bundle_id = "small_1_0" # Small distribution specification

  origin {
    name        = aws_lightsail_instance.wordpress.name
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
    Application = "WordPress"
  }
}