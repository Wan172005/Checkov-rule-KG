provider "aws" {
  region = "us-east-1"
}

resource "aws_lightsail_database" "mysql_database" {
  relational_database_name     = "my-mysql-database"
  availability_zone            = "us-east-1a"
  master_database_name         = "mydb"
  master_password              = "securepassword123"
  master_username              = "admin"
  blueprint_id                 = "mysql_8_0"
  bundle_id                    = "micro_1_0"
  preferred_backup_window      = "16:00-16:30"
  preferred_maintenance_window = "Tue:17:00-Tue:17:30"

  backup_retention_enabled = true
  apply_immediately        = true

  tags = {
    Environment = "Production"
    Project     = "Lightsail MySQL Database"
  }
}