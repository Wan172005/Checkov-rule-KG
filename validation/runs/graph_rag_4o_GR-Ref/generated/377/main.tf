# Provider Configuration
provider "aws" {
  region = "us-east-1" # Lightsail is supported in limited regions; ensure this is valid.
}

# Lightsail Bucket Configuration
resource "aws_lightsail_bucket" "example_bucket" {
  name      = "example-lightsail-bucket"
  bundle_id = "small_1_0" # Choose an appropriate bundle ID for the bucket.
  force_delete = true     # Optional: Force delete non-empty buckets during destroy.
  tags = {
    Environment = "Production"
    Project     = "LightsailDistribution"
  }
}

# Lightsail Distribution Configuration
resource "aws_lightsail_distribution" "example_distribution" {
  name      = "example-lightsail-distribution"
  bundle_id = "small_1_0" # Choose an appropriate bundle ID for the distribution.

  # Origin block referencing the Lightsail bucket
  origin {
    name        = aws_lightsail_bucket.example_bucket.name
    region_name = "us-east-1" # Region of the bucket
  }

  # Default cache behavior
  default_cache_behavior {
    behavior = "cache" # Cache behavior for the distribution
  }

  # Cache behavior settings (optional)
  cache_behavior_settings {
    allowed_http_methods = "GET,HEAD,OPTIONS,PUT,PATCH,POST,DELETE"
    cached_http_methods  = "GET,HEAD"
    default_ttl          = 86400       # Default time-to-live for cached objects
    maximum_ttl          = 31536000    # Maximum time-to-live for cached objects
    minimum_ttl          = 0           # Minimum time-to-live for cached objects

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

  tags = {
    Environment = "Production"
    Project     = "LightsailDistribution"
  }
}