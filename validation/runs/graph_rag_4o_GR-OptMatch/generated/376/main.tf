provider "aws" {
  region = "us-east-1"
}

resource "aws_lightsail_distribution" "example_distribution" {
  name      = "example-distribution"
  bundle_id = "small_1_0"

  origin {
    name        = "example-origin-resource"
    region_name = "us-east-1"
  }

  default_cache_behavior {
    behavior = "cache"
  }

  certificate_name = "example-certificate-name" # Replace with the actual certificate name in Lightsail
}