provider "aws" {
  region = "us-east-1"
}

# Lightsail Bucket
resource "aws_lightsail_bucket" "example_bucket" {
  name      = "example-bucket"
  bundle_id = "small_1_0"
}

# Lightsail Instance
resource "aws_lightsail_instance" "example_instance" {
  name              = "example-instance"
  availability_zone = "us-east-1a"
  blueprint_id      = "amazon_linux_2"
  bundle_id         = "nano_3_0"
}

# Lightsail Database
resource "aws_lightsail_database" "example_database" {
  relational_database_name = "example-database"
  availability_zone        = "us-east-1a"
  master_database_name     = "exampledb"
  master_password          = "examplepassword123"
  master_username          = "admin"
  blueprint_id             = "postgres_12"
  bundle_id                = "micro_1_0"
}

# Lightsail Distribution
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