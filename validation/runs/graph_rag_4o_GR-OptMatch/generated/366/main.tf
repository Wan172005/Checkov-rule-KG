provider "aws" {
  region = "us-east-1"
}

resource "aws_lightsail_database" "managed_db" {
  relational_database_name = "my-managed-database"
  availability_zone        = "us-east-1a"
  master_database_name     = "masterdb"
  master_password          = "SecurePassword123!"
  master_username          = "admin"
  blueprint_id             = "mysql_8_0"
  bundle_id                = "micro_1_0"

  publicly_accessible      = true
  backup_retention_enabled = true
  preferred_maintenance_window = "Tue:17:00-Tue:17:30"
  skip_final_snapshot      = false
  final_snapshot_name      = "final-snapshot-mydb"
}