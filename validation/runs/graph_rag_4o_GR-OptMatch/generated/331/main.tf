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
    name  = "log_min_duration_statement"
    value = "500"
  }
}

# Create a security group for the database
resource "aws_security_group" "db_access" {
  name        = "db-access-sg"
  description = "Security group for RDS PostgreSQL access"
  vpc_id      = var.vpc_id

  ingress {
    description = "Allow PostgreSQL access"
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # Replace with specific CIDR blocks for better security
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

# Create the RDS PostgreSQL instance
resource "aws_db_instance" "postgresql" {
  allocated_storage      = 50
  engine                 = "postgres"
  engine_version         = "15"
  instance_class         = "db.t3.medium"
  username               = "admin"
  password               = "securepassword123" # Replace with a secure password
  db_name                = "mydatabase"
  multi_az               = true
  storage_encrypted      = true
  kms_key_id             = aws_kms_key.db_encryption.arn
  vpc_security_group_ids = [aws_security_group.db_access.id]
  db_subnet_group_name   = aws_db_subnet_group.db_subnet.name
  parameter_group_name   = aws_db_parameter_group.postgresql_custom.name
  skip_final_snapshot    = true
}

# Variables for VPC and Subnets
variable "vpc_id" {
  description = "The ID of the VPC where the RDS instance will be deployed"
  type        = string
  default     = "vpc-12345678" # Replace with your VPC ID
}

variable "subnet_ids" {
  description = "List of subnet IDs for the RDS instance"
  type        = list(string)
  default     = ["subnet-12345678", "subnet-87654321"] # Replace with your subnet IDs
}