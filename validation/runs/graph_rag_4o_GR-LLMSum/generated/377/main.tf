provider "aws" {
  region = "us-east-1" # Specify a valid AWS region for Lightsail
}

# Create a Lightsail Bucket
resource "aws_lightsail_bucket" "example_bucket" {
  name        = "example-lightsail-bucket"
  bundle_id   = "small_1_0" # Specify a valid bundle ID for the bucket
  force_delete = true       # Allow deletion of non-empty buckets during destroy

  tags = {
    Environment = "Production"
    Project     = "LightsailExample"
  }
}

# Create a Lightsail Distribution
resource "aws_lightsail_distribution" "example_distribution" {
  name      = "example-lightsail-distribution"
  bundle_id = "small_1_0" # Specify a valid bundle ID for the distribution

  # Origin configuration using the Lightsail Bucket
  origin {
    name        = aws_lightsail_bucket.example_bucket.name
    region_name = "us-east-1" # Match the region of the Lightsail Bucket
  }

  # Default cache behavior
  default_cache_behavior {
    behavior = "cache" # Cache all content by default
  }

  # Cache behavior settings
  cache_behavior_settings {
    allowed_http_methods = "GET,HEAD,OPTIONS,PUT,PATCH,POST,DELETE"
    cached_http_methods  = "GET,HEAD"
    default_ttl          = 86400       # Default time-to-live (1 day)
    maximum_ttl          = 31536000    # Maximum time-to-live (1 year)
    minimum_ttl          = 0           # Minimum time-to-live (no caching)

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

  # Optional: Enable the distribution and set IP address type
  is_enabled      = true
  ip_address_type = "dualstack" # Support both IPv4 and IPv6

  tags = {
    Environment = "Production"
    Project     = "LightsailExample"
  }
}