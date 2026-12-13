provider "aws" {
  region = "us-east-1"
}

resource "aws_lightsail_database" "postgres_db" {
  relational_database_name = "my-postgres-db"
  availability_zone        = "us-east-1a"
  master_database_name     = "masterdb"
  master_password          = "securepassword123"
  master_username          = "admin"
  blueprint_id             = "postgresql_13_3" # Example blueprint ID for PostgreSQL
  bundle_id                = "micro_1_0"      # Example bundle ID for performance specifications

  skip_final_snapshot      = false            # Ensures a final snapshot is created on deletion
}