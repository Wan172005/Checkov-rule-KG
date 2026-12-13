provider "aws" {
  region = "us-east-1" # Lightsail is supported in limited regions; us-east-1 is one of them.
}

resource "aws_lightsail_database" "mysql_database" {
  relational_database_name     = "mysql-database-example"
  availability_zone            = "us-east-1a" # Specify the availability zone.
  master_database_name         = "exampledb"
  master_password              = "StrongPassword123!" # Ensure this meets AWS password requirements.
  master_username              = "admin"
  blueprint_id                 = "mysql_8_0" # MySQL version 8.0 blueprint ID.
  bundle_id                    = "micro_1_0" # Micro bundle for performance specifications.
  preferred_backup_window      = "16:00-16:30" # Daily backup window.
  preferred_maintenance_window = "Tue:17:00-Tue:17:30" # Weekly maintenance window.
  backup_retention_enabled     = true # Enable automated backup retention.
  publicly_accessible          = false # Restrict access to Lightsail resources only.
}