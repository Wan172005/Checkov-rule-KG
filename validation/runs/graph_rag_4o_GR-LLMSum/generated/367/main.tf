# Provider Configuration
provider "aws" {
  region = "us-east-1" # Ensure this region supports Lightsail
}

# Lightsail Instance
resource "aws_lightsail_instance" "example_instance" {
  name              = "example-lightsail-instance"
  availability_zone = "us-east-1a" # Specify the availability zone
  blueprint_id      = "amazon_linux_2" # Example blueprint ID
  bundle_id         = "nano_2_0" # Example bundle ID
  key_pair_name     = "example-key-pair" # Replace with your Lightsail key pair name

  tags = {
    Environment = "Development"
    Purpose     = "WebServer"
  }
}

# Lightsail MySQL Database
resource "aws_lightsail_database" "example_database" {
  relational_database_name = "example-mysql-db"
  availability_zone        = "us-east-1a" # Specify the availability zone
  master_database_name     = "exampledb"
  master_password          = "examplepassword123!" # Replace with a secure password
  master_username          = "admin"
  blueprint_id             = "mysql_8_0" # MySQL 8.0 blueprint
  bundle_id                = "micro_1_0" # Example bundle ID

  publicly_accessible = true # Make the database accessible outside Lightsail

  tags = {
    Environment = "Development"
    Purpose     = "Database"
  }
}