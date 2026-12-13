provider "aws" {
  region = "us-east-1"
}

# Create a KMS key for encryption
resource "aws_kms_key" "db_encryption" {
  description             = "KMS key for RDS PostgreSQL encryption"
  deletion_window_in_days = 30
  enable_key_rotation     = true
}

# Create a custom parameter group for PostgreSQL
resource "aws_db_parameter_group" "postgresql_custom" {
  name        = "custom-postgresql-parameter-group"
  family      = "postgresql13"
  description = "Custom parameter group for PostgreSQL"

  parameter {
    name  = "log_statement"
    value = "all"
  }

  parameter {
    name  = "log_min_duration_statement"
    value = "500"
  }
}

# Create a security group for the database
resource "aws_security_group" "db_access" {
  name        = "db-security-group"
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

# Create a subnet group for the database
resource "aws_db_subnet_group" "db_subnet" {
  name       = "db-subnet-group"
  description = "Subnet group for RDS PostgreSQL"
  subnet_ids = var.subnet_ids
}

# Create the PostgreSQL database instance
resource "aws_db_instance" "postgresql_instance" {
  identifier                  = "secure-postgresql-db"
  engine                      = "postgres"
  engine_version              = "13.4"
  instance_class              = "db.m5.large"
  allocated_storage           = 100
  multi_az                    = true
  storage_encrypted           = true
  kms_key_id                  = aws_kms_key.db_encryption.arn
  db_subnet_group_name        = aws_db_subnet_group.db_subnet.name
  vpc_security_group_ids      = [aws_security_group.db_access.id]
  parameter_group_name        = aws_db_parameter_group.postgresql_custom.name
  username                    = "admin"
  password                    = "securepassword123" # Replace with a secure method for managing secrets
  skip_final_snapshot         = false
  final_snapshot_identifier   = "pgsnapshot"
  backup_retention_period     = 7
  apply_immediately           = true
  deletion_protection         = true
}

# Variables for VPC and Subnets
variable "vpc_id" {
  description = "The ID of the VPC where the database will be deployed"
  type        = string
  default     = "vpc-12345678" # Replace with your VPC ID
}

variable "subnet_ids" {
  description = "List of subnet IDs for the database subnet group"
  type        = list(string)
  default     = ["subnet-12345678", "subnet-87654321"] # Replace with your subnet IDs
}