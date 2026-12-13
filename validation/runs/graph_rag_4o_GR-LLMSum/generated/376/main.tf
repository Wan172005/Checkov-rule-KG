provider "aws" {
  region = "us-east-1" # Lightsail is supported in limited regions; ensure this is valid.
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

  certificate_name = "example-certificate" # Name of the SSL/TLS certificate attached to the distribution.
  is_enabled       = true

  tags = {
    Environment = "Production"
    Project     = "LightsailCertificateExample"
  }
}