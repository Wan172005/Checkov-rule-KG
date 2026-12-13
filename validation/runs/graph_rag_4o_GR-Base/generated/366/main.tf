provider "aws" {
  region = "us-east-1"
}

resource "aws_lightsail_database" "managed_db" {
  relational_database_name = "my-managed-database"
  availability_zone        = "us-east-1a"
  master_database_name     = "masterdb"
  master_password          = "SecurePassword123!"
  master_username          = "admin"
  blueprint_id             = "mysql_8_0" # Example blueprint ID for MySQL 8.0
  bundle_id                = "micro_1_0" # Example bundle ID for a micro instance

  tags = {
    Environment = "Production"
    Project     = "LightsailDatabase"
  }
}