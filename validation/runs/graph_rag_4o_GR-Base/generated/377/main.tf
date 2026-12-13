provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

resource "aws_lightsail_bucket" "example" {
  name      = "example-bucket"
  bundle_id = "small_1_0" # Specify the bundle ID for the bucket
}

resource "aws_lightsail_distribution" "example" {
  name      = "example-distribution"
  bundle_id = "small_1_0" # Specify the bundle ID for the distribution

  origin {
    name        = aws_lightsail_bucket.example.name
    region_name = "us-east-1" # Match the region of the bucket
  }

  default_cache_behavior {
    behavior = "cache" # Cache content by default
  }

  # Optional: Additional cache behavior settings
  cache_behavior_settings {
    allowed_http_methods = "GET,HEAD,OPTIONS,PUT,PATCH,POST,DELETE"
    cached_http_methods  = "GET,HEAD"
    default_ttl          = 86400 # Default time-to-live (TTL) in seconds
    maximum_ttl          = 31536000 # Maximum TTL in seconds
    minimum_ttl          = 0 # Minimum TTL in seconds

    forwarded_cookies {
      option = "none" # Do not forward cookies
    }

    forwarded_headers {
      option = "default" # Forward default headers
    }

    forwarded_query_strings {
      option = false # Do not forward query strings
    }
  }
}