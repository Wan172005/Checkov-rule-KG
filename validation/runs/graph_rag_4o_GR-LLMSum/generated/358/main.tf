provider "aws" {
  region = "us-east-1"
}

# Lightsail Instance
resource "aws_lightsail_instance" "example_instance" {
  name              = "example-instance"
  availability_zone = "us-east-1a"
  blueprint_id      = "amazon_linux_2" # Basic Amazon Linux 2 blueprint
  bundle_id         = "nano_2_0"       # Smallest instance bundle
  tags = {
    Environment = "Development"
  }
}

# Lightsail Database
resource "aws_lightsail_database" "example_database" {
  relational_database_name = "example-database"
  availability_zone        = "us-east-1a"
  master_database_name     = "exampledb"
  master_password          = "examplepassword123" # Replace with a secure password
  master_username          = "admin"
  blueprint_id             = "postgres_12"       # PostgreSQL 12 blueprint
  bundle_id                = "micro_1_0"         # Smallest database bundle
  publicly_accessible      = false               # Database is private
  tags = {
    Environment = "Development"
  }
}

# Lightsail Distribution
resource "aws_lightsail_distribution" "example_distribution" {
  name      = "example-distribution"
  bundle_id = "small_1_0" # Smallest distribution bundle

  origin {
    name        = aws_lightsail_instance.example_instance.name
    region_name = "us-east-1"
  }

  default_cache_behavior {
    behavior = "cache"
  }

  cache_behavior_settings {
    allowed_http_methods = "GET,HEAD,OPTIONS"
    cached_http_methods  = "GET,HEAD"
    default_ttl          = 3600
    maximum_ttl          = 86400
    minimum_ttl          = 0

    forwarded_cookies {
      option = "none"
    }

    forwarded_headers {
      option = "none"
    }

    forwarded_query_strings {
      option = false
    }
  }

  tags = {
    Environment = "Development"
  }
}