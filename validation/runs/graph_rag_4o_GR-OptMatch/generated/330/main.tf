provider "aws" {
  region = "us-east-1"
}

# Create a KMS key for encryption
resource "aws_kms_key" "db_encryption" {
  description             = "KMS key for RDS PostgreSQL encryption"
  deletion_window_in_days = 30
}

# Create a security group for the RDS instance
resource "aws_security_group" "db_security_group" {
  name        = "rds-postgresql-sg"
  description = "Security group for RDS PostgreSQL instance"
  vpc_id      = "vpc-12345678" # Replace with your VPC ID

  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # Replace with a more restrictive CIDR block
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# Create a custom parameter group for PostgreSQL
resource "aws_db_parameter_group" "postgresql_params" {
  name        = "custom-postgresql-params"
  family      = "postgres13" # Adjust based on the PostgreSQL version
  description = "Custom parameter group for PostgreSQL"

  parameter {
    name  = "log_min_duration_statement"
    value = "1000" # Log queries taking longer than 1 second
  }

  parameter {
    name  = "max_connections"
    value = "200"
  }
}

# Create a subnet group for the RDS instance
resource "aws_db_subnet_group" "db_subnet_group" {
  name       = "rds-subnet-group"
  subnet_ids = ["subnet-12345678", "subnet-87654321"] # Replace with your subnet IDs

  tags = {
    Name = "rds-subnet-group"
  }
}

# Create the RDS PostgreSQL instance
resource "aws_db_instance" "postgresql_instance" {
  allocated_storage           = 20
  max_allocated_storage       = 100
  engine                      = "postgres"
  engine_version              = "13.7" # Adjust based on your requirements
  instance_class              = "db.t3.medium"
  name                        = "mydatabase"
  username                    = "admin"
  password                    = "securepassword" # Replace with a secure password
  parameter_group_name        = aws_db_parameter_group.postgresql_params.name
  db_subnet_group_name        = aws_db_subnet_group.db_subnet_group.name
  vpc_security_group_ids      = [aws_security_group.db_security_group.id]
  multi_az                    = true
  storage_encrypted           = true
  kms_key_id                  = aws_kms_key.db_encryption.arn
  backup_retention_period     = 7
  backup_window               = "03:00-04:00"
  maintenance_window          = "Mon:04:00-Mon:05:00"
  apply_immediately           = true
  skip_final_snapshot         = true

  tags = {
    Name = "postgresql-instance"
  }
}