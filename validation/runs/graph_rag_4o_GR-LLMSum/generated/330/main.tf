provider "aws" {
  region = "us-east-1"
}

# KMS Key for Encryption
resource "aws_kms_key" "db_encryption" {
  description             = "KMS key for encrypting RDS PostgreSQL database"
  deletion_window_in_days = 7
  enable_key_rotation     = true
}

# Security Group for RDS
resource "aws_security_group" "db_security_group" {
  name        = "rds-postgresql-sg"
  description = "Security group for RDS PostgreSQL instance"
  vpc_id      = var.vpc_id

  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = var.allowed_cidr_blocks
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "rds-postgresql-sg"
  }
}

# Subnet Group for RDS
resource "aws_db_subnet_group" "db_subnet_group" {
  name       = "rds-postgresql-subnet-group"
  subnet_ids = var.subnet_ids

  tags = {
    Name = "rds-postgresql-subnet-group"
  }
}

# Custom Parameter Group for PostgreSQL
resource "aws_db_parameter_group" "postgresql_params" {
  name        = "custom-postgresql-params"
  family      = "postgres13"
  description = "Custom parameter group for PostgreSQL"

  parameter {
    name  = "log_statement"
    value = "all"
  }

  parameter {
    name  = "max_connections"
    value = "200"
  }
}

# RDS PostgreSQL Instance
resource "aws_db_instance" "postgresql_instance" {
  allocated_storage      = 20
  storage_type           = "gp2"
  engine                 = "postgres"
  engine_version         = "13.7"
  instance_class         = "db.t3.medium"
  name                   = "mydatabase"
  username               = "admin"
  password               = "securepassword123"
  parameter_group_name   = aws_db_parameter_group.postgresql_params.name
  db_subnet_group_name   = aws_db_subnet_group.db_subnet_group.name
  vpc_security_group_ids = [aws_security_group.db_security_group.id]
  multi_az               = true
  storage_encrypted      = true
  kms_key_id             = aws_kms_key.db_encryption.arn
  publicly_accessible    = false
  skip_final_snapshot    = true

  tags = {
    Name = "rds-postgresql-instance"
  }
}

# Variables
variable "vpc_id" {
  description = "The ID of the VPC where the RDS instance will be deployed"
  default     = "vpc-12345678"
}

variable "subnet_ids" {
  description = "List of subnet IDs for the RDS subnet group"
  default     = ["subnet-12345678", "subnet-87654321"]
}

variable "allowed_cidr_blocks" {
  description = "List of CIDR blocks allowed to access the RDS instance"
  default     = ["0.0.0.0/0"]
}