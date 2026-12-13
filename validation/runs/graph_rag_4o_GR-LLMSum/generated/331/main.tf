provider "aws" {
  region = "us-east-1"
}

# Create a KMS key for encryption
resource "aws_kms_key" "db_encryption" {
  description             = "KMS key for RDS encryption"
  deletion_window_in_days = 30
  enable_key_rotation     = true
}

# Create a custom parameter group for PostgreSQL
resource "aws_db_parameter_group" "postgresql_custom" {
  name        = "custom-postgresql-15"
  family      = "postgresql15"
  description = "Custom parameter group for PostgreSQL 15"

  parameter {
    name  = "log_statement"
    value = "all"
  }

  parameter {
    name  = "work_mem"
    value = "64MB"
  }
}

# Create a security group for database access
resource "aws_security_group" "db_access" {
  name        = "db-access-sg"
  description = "Security group for RDS PostgreSQL access"
  vpc_id      = var.vpc_id

  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # Replace with specific IP ranges for better security
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# Create a DB subnet group
resource "aws_db_subnet_group" "db_subnet_group" {
  name       = "db-subnet-group"
  description = "Subnet group for RDS PostgreSQL"
  subnet_ids = var.subnet_ids
}

# Create the PostgreSQL database instance
resource "aws_db_instance" "postgresql_instance" {
  allocated_storage      = 50
  engine                 = "postgres"
  engine_version         = "15.0"
  instance_class         = "db.t3.medium"
  username               = "admin"
  password               = "securepassword123" # Replace with a secure password
  db_name                = "mydatabase"
  multi_az               = true
  storage_encrypted      = true
  kms_key_id             = aws_kms_key.db_encryption.arn
  vpc_security_group_ids = [aws_security_group.db_access.id]
  db_subnet_group_name   = aws_db_subnet_group.db_subnet_group.name
  parameter_group_name   = aws_db_parameter_group.postgresql_custom.name
  skip_final_snapshot    = true
}

# Define input variables
variable "vpc_id" {
  description = "The ID of the VPC where the resources will be created"
  type        = string
}

variable "subnet_ids" {
  description = "List of subnet IDs within the VPC"
  type        = list(string)
}