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

resource "random_id" "db_identifier" {
  byte_length = 8
}

resource "random_password" "db_password" {
  length           = 16
  special          = true
  override_special = "_%@"
}

resource "aws_secretsmanager_secret" "db_master_password" {
  name        = "db-master-password-${random_id.db_identifier.hex}"
  description = "Master password for the MySQL database instance"
}

resource "aws_secretsmanager_secret_version" "db_master_password_version" {
  secret_id     = aws_secretsmanager_secret.db_master_password.id
  secret_string = random_password.db_password.result
}

resource "aws_db_instance" "mysql_instance" {
  identifier                  = "mysql-${random_id.db_identifier.hex}"
  allocated_storage           = 20
  max_allocated_storage       = 100
  engine                      = "mysql"
  engine_version              = "8.0"
  instance_class              = "db.t3.micro"
  manage_master_user_password = true
  username                    = "admin"
  storage_encrypted           = true
  backup_retention_period     = 7
  skip_final_snapshot         = true
  deletion_protection         = false

  master_user_secret {
    kms_key_id = null # Use the default KMS key
  }

  tags = {
    Name        = "MySQL-Database"
    Environment = "Production"
  }
}