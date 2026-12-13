provider "aws" {
  region = "us-east-1" # Specify your desired AWS region
}

# KMS Key for RDS Encryption
resource "aws_kms_key" "rds_encryption" {
  description             = "KMS key for RDS encryption"
  deletion_window_in_days = 7
}

resource "aws_kms_alias" "rds_encryption_alias" {
  name          = "alias/rds-encryption-key"
  target_key_id = aws_kms_key.rds_encryption.key_id
}

# Security Group for RDS
resource "aws_security_group" "rds_sg" {
  name        = "rds-security-group"
  description = "Security group for RDS instance"
  vpc_id      = "vpc-12345678" # Replace with your VPC ID

  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # Replace with a more restrictive CIDR block for security
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# Custom Parameter Group for PostgreSQL
resource "aws_db_parameter_group" "postgresql_custom" {
  name        = "custom-postgresql-15"
  family      = "postgres15"
  description = "Custom parameter group for PostgreSQL 15"

  parameter {
    name  = "log_min_duration_statement"
    value = "1000" # Example: Log queries taking longer than 1 second
  }
}

# RDS PostgreSQL Instance
resource "aws_db_instance" "postgresql" {
  allocated_storage      = 50
  storage_type           = "gp2"
  engine                 = "postgres"
  engine_version         = "15.0"
  instance_class         = "db.t3.medium"
  name                   = "mydatabase"
  username               = "admin"
  password               = "securepassword123" # Replace with a secure password
  parameter_group_name   = aws_db_parameter_group.postgresql_custom.name
  multi_az               = true
  publicly_accessible    = false
  vpc_security_group_ids = [aws_security_group.rds_sg.id]
  kms_key_id             = aws_kms_key.rds_encryption.key_id
  skip_final_snapshot    = true
  apply_immediately      = true
  db_subnet_group_name   = "my-db-subnet-group" # Replace with your DB subnet group name
  tags = {
    Name = "PostgreSQL-Database"
  }
}