# Provider Configuration
provider "aws" {
  region = "us-east-1"
}

# Lightsail Bucket
resource "aws_lightsail_bucket" "example" {
  name        = "example-bucket"
  bundle_id   = "small_1_0" # Adjust the bundle ID as needed
  force_delete = true       # Allows deletion of non-empty buckets during destroy

  tags = {
    Environment = "Production"
    Project     = "LightsailExample"
  }
}

# Lightsail Distribution
resource "aws_lightsail_distribution" "example" {
  name      = "example-distribution"
  bundle_id = "small_1_0" # Adjust the bundle ID as needed

  # Origin configuration using the Lightsail bucket
  origin {
    name        = aws_lightsail_bucket.example.name
    region_name = "us-east-1" # Region of the bucket
  }

  # Default cache behavior
  default_cache_behavior {
    behavior = "cache"
  }

  # Advanced cache behavior settings
  cache_behavior_settings {
    allowed_http_methods = "GET,HEAD,OPTIONS,PUT,PATCH,POST,DELETE"
    cached_http_methods  = "GET,HEAD"
    default_ttl          = 86400          # 1 day
    maximum_ttl          = 31536000       # 1 year
    minimum_ttl          = 0              # No minimum TTL

    # Forwarded cookies configuration
    forwarded_cookies {
      option = "none" # Do not forward cookies
    }

    # Forwarded headers configuration
    forwarded_headers {
      option = "default" # Forward default headers
    }

    # Forwarded query strings configuration
    forwarded_query_strings {
      option = false # Do not forward query strings
    }
  }

  tags = {
    Environment = "Production"
    Project     = "LightsailExample"
  }
}