provider "aws" {
  region = "us-east-2" # Ensure Lightsail is supported in this region
}

resource "aws_lightsail_database" "example" {
  relational_database_name = "example-database"
  availability_zone        = "us-east-2a"
  master_database_name     = "exampledb"
  master_username          = "admin"
  master_password          = "SecurePassword123!" # Replace with a secure password
  blueprint_id             = "mysql_8_0"          # MySQL 8.0 blueprint
  bundle_id                = "small_1_0"         # Small bundle for performance
  preferred_backup_window  = "02:00-02:30"       # Backup window in UTC

  tags = {
    Environment = "Production"
    Project     = "LightsailDatabase"
  }
}