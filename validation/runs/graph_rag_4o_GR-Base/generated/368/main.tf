provider "aws" {
  region = "us-east-1"
}

resource "aws_lightsail_database" "mysql_database" {
  relational_database_name = "mysql-database"
  availability_zone        = "us-east-1a"
  master_database_name     = "masterdb"
  master_password          = "SecurePassword123!"
  master_username          = "admin"
  blueprint_id             = "mysql_8_0"
  bundle_id                = "micro_1_0"

  backup_retention_enabled     = true
  preferred_backup_window      = "16:00-16:30"
  preferred_maintenance_window = "Tue:17:00-17:30"

  tags = {
    Environment = "Production"
    Application = "MySQLDatabase"
  }
}

resource "aws_backup_vault" "lightsail_backup_vault" {
  name = "lightsail-backup-vault"

  tags = {
    Environment = "Production"
    Application = "MySQLDatabase"
  }
}

resource "aws_backup_plan" "lightsail_backup_plan" {
  name = "lightsail-backup-plan"

  rule {
    rule_name         = "daily-backup-rule"
    target_vault_name = aws_backup_vault.lightsail_backup_vault.name
    schedule          = "cron(0 16 * * ? *)" # Daily at 16:00 UTC

    lifecycle {
      delete_after = 30 # Retain backups for 30 days
    }
  }

  tags = {
    Environment = "Production"
    Application = "MySQLDatabase"
  }
}