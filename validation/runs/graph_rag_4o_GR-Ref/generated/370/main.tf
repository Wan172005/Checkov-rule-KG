provider "aws" {
  region = "us-east-1"
}

resource "aws_lightsail_database" "postgres_db" {
  relational_database_name = "my-postgres-db"
  availability_zone        = "us-east-1a"
  master_database_name     = "masterdb"
  master_password          = "SecurePassword123!"
  master_username          = "admin"
  blueprint_id             = "postgres_12"
  bundle_id                = "micro_1_0"
  apply_immediately        = true

  backup_retention_enabled = true
  preferred_maintenance_window = "Mon:00:00-Mon:00:30"

  tags = {
    Environment = "Production"
    Project     = "LightsailDatabase"
  }
}