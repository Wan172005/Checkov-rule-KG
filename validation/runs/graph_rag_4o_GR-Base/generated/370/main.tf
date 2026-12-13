provider "aws" {
  region = "us-east-1"
}

resource "aws_lightsail_database" "postgres_db" {
  relational_database_name = "my-postgres-db"
  availability_zone        = "us-east-1a"
  master_database_name     = "masterdb"
  master_password          = "SecurePassword123!"
  master_username          = "admin"
  blueprint_id             = "postgresql_13_3" # Replace with the correct blueprint ID for PostgreSQL
  bundle_id                = "micro_1_0"      # Replace with the desired bundle ID for performance specs
  apply_immediately        = true             # Enables applying changes immediately
}