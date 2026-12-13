# Provider Configuration
provider "aws" {
  region = "us-east-1" # Lightsail is supported in limited regions; us-east-1 is one of them.
}

# Lightsail Instance
resource "aws_lightsail_instance" "example_instance" {
  name              = "example-instance"
  availability_zone = "us-east-1a" # Specify the availability zone
  blueprint_id      = "amazon_linux_2" # Default blueprint for Lightsail instance
  bundle_id         = "nano_2_0" # Smallest bundle for cost efficiency
  key_pair_name     = "example-key-pair" # Replace with your Lightsail key pair name

  tags = {
    Environment = "Development"
    Project     = "LightsailSetup"
  }
}

# Lightsail Distribution
resource "aws_lightsail_distribution" "example_distribution" {
  name      = "example-distribution"
  bundle_id = "small_1_0" # Default bundle for Lightsail distribution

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
      option = "default"
    }
    forwarded_query_strings {
      option = false
    }
  }

  tags = {
    Environment = "Development"
    Project     = "LightsailSetup"
  }
}

# Lightsail Database
resource "aws_lightsail_database" "example_database" {
  relational_database_name = "example-database"
  availability_zone        = "us-east-1a"
  master_database_name     = "exampledb"
  master_password          = "examplepassword123!" # Replace with a secure password
  master_username          = "admin"
  blueprint_id             = "mysql_8_0" # Default blueprint for MySQL database
  bundle_id                = "micro_1_0" # Smallest bundle for cost efficiency

  publicly_accessible = false # Restrict access to within Lightsail resources

  tags = {
    Environment = "Development"
    Project     = "LightsailSetup"
  }
}