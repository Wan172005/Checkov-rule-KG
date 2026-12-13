# Provider Configuration
provider "aws" {
  region = "us-east-1" # Lightsail is supported in limited regions; us-east-1 is a valid region.
}

# Lightsail Instance
resource "aws_lightsail_instance" "basic_instance" {
  name              = "basic-instance"
  availability_zone = "us-east-1a" # Valid availability zone
  blueprint_id      = "amazon_linux_2" # Example blueprint ID
  bundle_id         = "nano_3_0" # Example bundle ID for basic specifications
  tags = {
    environment = "basic"
  }
}

# Lightsail Database
resource "aws_lightsail_database" "basic_database" {
  relational_database_name = "basic-database"
  availability_zone        = "us-east-1a" # Valid availability zone
  master_database_name     = "masterdb"
  master_password          = "securepassword123" # Example password
  master_username          = "admin" # Example username
  blueprint_id             = "postgres_12" # Example blueprint ID for PostgreSQL
  bundle_id                = "micro_1_0" # Example bundle ID for basic specifications
  tags = {
    environment = "basic"
  }
}

# Lightsail Distribution
resource "aws_lightsail_distribution" "basic_distribution" {
  name      = "basic-distribution"
  bundle_id = "small_1_0" # Example bundle ID for basic specifications

  origin {
    name        = aws_lightsail_instance.basic_instance.name
    region_name = "us-east-1"
  }

  default_cache_behavior {
    behavior = "cache"
  }

  cache_behavior_settings {
    allowed_http_methods = "GET,HEAD,OPTIONS"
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
    environment = "basic"
  }
}