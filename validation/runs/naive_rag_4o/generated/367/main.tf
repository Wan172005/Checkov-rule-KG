terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-2" # Lightsail is supported in this region
}

resource "aws_lightsail_instance" "example" {
  name              = "lightsail-instance"
  availability_zone = "us-east-2a"
  blueprint_id      = "amazon_linux_2" # Replace with a valid blueprint ID
  bundle_id         = "nano_2_0"       # Replace with a valid bundle ID
  tags = {
    Environment = "Production"
    Project     = "LightsailMySQL"
  }
}

resource "aws_lightsail_database" "example" {
  relational_database_name = "lightsail-mysql-db"
  availability_zone        = "us-east-2a"
  master_database_name     = "masterdb"
  master_username          = "admin"
  master_password          = "SecurePassword123!" # Replace with a secure password
  blueprint_id             = "mysql_5_7"          # Replace with a valid MySQL blueprint ID
  bundle_id                = "small_2_0"         # Replace with a valid bundle ID
  preferred_backup_window  = "16:00-16:30"
  tags = {
    Environment = "Production"
    Project     = "LightsailMySQL"
  }
}