provider "aws" {
  region = "us-east-1"
}

# Create a Lightsail MySQL database
resource "aws_lightsail_database" "mysql_db" {
  relational_database_name     = "example-mysql-db"
  availability_zone            = "us-east-1a"
  master_database_name         = "exampledb"
  master_password              = "examplepassword123"
  master_username              = "admin"
  blueprint_id                 = "mysql_5_7"
  bundle_id                    = "micro_1_0"
  preferred_backup_window      = "16:00-16:30"
  preferred_maintenance_window = "Tue:17:00-Tue:17:30"
}

# Create a backup vault
resource "aws_backup_vault" "example_vault" {
  name = "example_backup_vault"
}

# Create a backup plan for the Lightsail database
resource "aws_backup_plan" "example_plan" {
  name = "example_backup_plan"

  rule {
    rule_name         = "daily_backup_rule"
    target_vault_name = aws_backup_vault.example_vault.name
    schedule          = "cron(0 16 * * ? *)" # Daily at 16:00 UTC

    lifecycle {
      delete_after = 30 # Retain backups for 30 days
    }
  }
}