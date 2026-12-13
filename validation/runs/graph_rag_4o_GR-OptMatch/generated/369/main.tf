terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

resource "aws_lightsail_database" "postgres_db" {
  relational_database_name     = "my-postgres-db"
  availability_zone            = "us-east-1a"
  master_database_name         = "masterdb"
  master_password              = "securepassword123"
  master_username              = "admin"
  blueprint_id                 = "postgres_12"
  bundle_id                    = "micro_1_0"
  preferred_backup_window      = "16:00-16:30"
  preferred_maintenance_window = "Tue:17:00-Tue:17:30"
  final_snapshot_name          = "final-snapshot-postgres"
  skip_final_snapshot          = false

  tags = {
    Environment = "Production"
    Project     = "LightsailPostgres"
  }
}