provider "aws" {
  region = "us-east-1"
}

# Create a security group for the database
resource "aws_security_group" "db_sg" {
  name        = "sql-db-security-group"
  description = "Allow access to the SQL database"

  ingress {
    from_port   = 1433
    to_port     = 1433
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # Allow access from anywhere (adjust as needed for security)
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# Create an IAM role for RDS Custom SQL Server
resource "aws_iam_role" "rds_custom_role" {
  name               = "RDSCustomSQLServerRole"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = {
          Service = "rds.amazonaws.com"
        }
      }
    ]
  })
}

# Attach the required policy to the IAM role
resource "aws_iam_role_policy_attachment" "rds_custom_policy" {
  role       = aws_iam_role.rds_custom_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonRDSCustomServiceRolePolicy"
}

# Create a KMS key for encryption
resource "aws_kms_key" "rds_key" {
  description = "KMS key for RDS encryption"
}

# Create the SQL database instance
resource "aws_db_instance" "sql_db" {
  allocated_storage           = 20
  engine                      = "sqlserver-se" # Standard Edition of SQL Server
  engine_version              = "15.00.4236.7.v1" # Example version, adjust as needed
  instance_class              = "db.m5.large"
  username                    = "admin"
  password                    = "SecurePassword123!" # Replace with a secure password
  db_subnet_group_name        = "default" # Use the default subnet group
  vpc_security_group_ids      = [aws_security_group.db_sg.id]
  storage_encrypted           = true
  kms_key_id                  = aws_kms_key.rds_key.arn
  custom_iam_instance_profile = aws_iam_role.rds_custom_role.name
  backup_retention_period     = 7
  multi_az                    = false
  identifier                  = "basic-sql-db"

  timeouts {
    create = "3h"
    delete = "3h"
    update = "3h"
  }

  tags = {
    Name        = "BasicSQLDatabase"
    Environment = "Development"
  }
}