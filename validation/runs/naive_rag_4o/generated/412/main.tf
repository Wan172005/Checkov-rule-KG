provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "rds_custom_sql_role" {
  name               = "AWSRDSCustomSQLServerInstanceProfile"
  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Action": "sts:AssumeRole",
      "Effect": "Allow",
      "Principal": {
        "Service": "rds.amazonaws.com"
      }
    }
  ]
}
EOF
}

resource "aws_kms_key" "rds_encryption_key" {
  description = "KMS key for RDS encryption"
}

resource "aws_db_subnet_group" "default" {
  name       = "default-db-subnet-group"
  subnet_ids = ["subnet-12345678", "subnet-87654321"] # Replace with actual subnet IDs

  tags = {
    Name = "Default DB Subnet Group"
  }
}

resource "aws_db_instance" "primary_sql_instance" {
  allocated_storage           = 100
  auto_minor_version_upgrade  = true
  custom_iam_instance_profile = aws_iam_role.rds_custom_sql_role.name
  backup_retention_period     = 7
  db_subnet_group_name        = aws_db_subnet_group.default.name
  engine                      = "sqlserver-se"
  engine_version              = "15.00.4236.7.v1" # Replace with the desired SQL Server version
  identifier                  = "primary-sql-instance"
  instance_class              = "db.m5.large"
  kms_key_id                  = aws_kms_key.rds_encryption_key.arn
  multi_az                    = false
  password                    = "securepassword123"
  storage_encrypted           = true
  username                    = "admin"

  timeouts {
    create = "3h"
    delete = "3h"
    update = "3h"
  }
}

resource "aws_db_instance" "replica_sql_instance" {
  replicate_source_db         = aws_db_instance.primary_sql_instance.identifier
  allocated_storage           = 100
  auto_minor_version_upgrade  = true
  custom_iam_instance_profile = aws_iam_role.rds_custom_sql_role.name
  db_subnet_group_name        = aws_db_subnet_group.default.name
  engine                      = "sqlserver-se"
  engine_version              = "15.00.4236.7.v1" # Replace with the desired SQL Server version
  identifier                  = "replica-sql-instance"
  instance_class              = "db.m5.large"
  kms_key_id                  = aws_kms_key.rds_encryption_key.arn
  multi_az                    = false
  storage_encrypted           = true

  timeouts {
    create = "3h"
    delete = "3h"
    update = "3h"
  }
}