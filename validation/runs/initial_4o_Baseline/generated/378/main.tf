provider "aws" {
  region = "us-east-1"
}

resource "aws_lightsail_instance" "example" {
  name              = "example-instance"
  availability_zone = "us-east-1a"
  blueprint_id     = "amazon_linux_2"
  bundle_id        = "nano_2_0"
}

resource "aws_lightsail_distribution" "example" {
  name                              = "example-distribution"
  origin                           = aws_lightsail_instance.example.name
  bundle_id                        = "lite_1"
  certificate_name                 = "example-certificate"
  distribution_policy {
    cache_behavior {
      behavior = "cache"
      min_ttl  = 3600
      max_ttl  = 86400
    }
  }
}

resource "aws_lightsail_certificate" "example" {
  name                = "example-certificate"
  domain_name        = "example.com"
  subject_alternative_names = ["www.example.com"]
}