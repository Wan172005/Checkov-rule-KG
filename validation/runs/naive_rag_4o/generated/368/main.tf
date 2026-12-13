provider "aws" {
  region = "us-east-1"
}

resource "aws_lightsail_database" "mysql_database" {
  relational_database_name     = "mysql-database"
  availability_zone            = "us-east-1a"
  master_database_name         = "masterdb"
  master_password              = "StrongPassword123!"
  master_username              = "admin"
  blueprint_id                 = "mysql_8_0" # MySQL version 8.0
  bundle_id                    = "micro_1_0" # Micro instance type
  preferred_backup_window      = "16:00-16:30"
  preferred_maintenance_window = "Tue:17:00-Tue:17:30"
  publicly_accessible          = true
  backup_retention_enabled     = true
  apply_immediately            = true
}

output "database_endpoint" {
  value = aws_lightsail_database.mysql_database.endpoint
}

output "database_port" {
  value = aws_lightsail_database.mysql_database.port
}