provider "aws" {
  region = "us-east-1"
}

resource "aws_lightsail_instance" "example_instance" {
  name              = "example-instance"
  availability_zone = "us-east-1a"
  blueprint_id      = "amazon_linux_2" # Example blueprint ID for Amazon Linux 2
  bundle_id         = "nano_2_0"       # Example bundle ID for a small instance
  key_pair_name     = "example-key-pair" # Replace with your Lightsail key pair name

  tags = {
    Environment = "Development"
    Project     = "LightsailExample"
  }
}

resource "aws_lightsail_database" "example_database" {
  relational_database_name = "example-database"
  availability_zone        = "us-east-1a"
  master_database_name     = "exampledb"
  master_password          = "securepassword123!" # Replace with a secure password
  master_username          = "admin"
  blueprint_id             = "mysql_8_0"          # Example blueprint ID for MySQL 8.0
  bundle_id                = "micro_1_0"         # Example bundle ID for a small database
  publicly_accessible      = true                # Make the database publicly accessible

  tags = {
    Environment = "Development"
    Project     = "LightsailExample"
  }
}