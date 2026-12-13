provider "aws" {
  region = "us-east-1"
}

resource "aws_lightsail_bucket" "example_bucket" {
  name      = "example-bucket"
  bundle_id = "small_1_0"
}

resource "aws_lightsail_distribution" "example_distribution" {
  name      = "example-distribution"
  bundle_id = "small_1_0"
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
}

output "distribution_domain_name" {
  value = aws_lightsail_distribution.example_distribution.domain_name
  description = "The domain name of the Lightsail distribution."
}