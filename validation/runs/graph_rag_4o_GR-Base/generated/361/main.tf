provider "aws" {
  region = "us-east-1"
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
  blueprint_id             = "mysql_8_0"
  bundle_id                = "micro_1_0"
}

# Lightsail Distribution
resource "aws_lightsail_distribution" "example_distribution" {
  name      = "example-distribution"
  bundle_id = "small_1_0"

  origin {
    name        = aws_lightsail_instance.example_instance.name
    region_name = "us-east-1"
  }

  default_cache_behavior {
    behavior = "cache"
  }
}