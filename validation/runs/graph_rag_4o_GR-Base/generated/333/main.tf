provider "aws" {
  region = "us-east-1"
}

# Create a KMS key for encryption
resource "aws_kms_key" "db_encryption" {
  description             = "KMS key for RDS PostgreSQL encryption"
  deletion_window_in_days = 7
}

# Create a security group for the RDS instance
resource "aws_security_group" "db_security_group" {
  name        = "rds-postgresql-sg"
  description = "Security group for RDS PostgreSQL instance"
  vpc_id      = aws_vpc.main.id

  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # Replace with specific CIDR for better security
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
  family      = "postgres13"
  description = "Custom parameter group for PostgreSQL"

  parameter {
    name  = "log_min_duration_statement"
    value = "1000"
  }

  parameter {
    name  = "max_connections"
    value = "200"
  }
}

# Create a subnet group for the RDS instance
resource "aws_db_subnet_group" "db_subnet_group" {
  name       = "rds-subnet-group"
  subnet_ids = aws_subnet.main.*.id

  tags = {
    Name = "rds-subnet-group"
  }
}

# Create a VPC
resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "main-vpc"
  }
}

# Create subnets for the VPC
resource "aws_subnet" "main" {
  count = 2

  vpc_id                  = aws_vpc.main.id
  cidr_block              = cidrsubnet(aws_vpc.main.cidr_block, 8, count.index)
  availability_zone       = data.aws_availability_zones.available.names[count.index]
  map_public_ip_on_launch = false

  tags = {
    Name = "subnet-${count.index}"
  }
}

# Get availability zones
data "aws_availability_zones" "available" {}

# Create the RDS PostgreSQL instance
resource "aws_db_instance" "postgresql" {
  allocated_storage      = 20
  max_allocated_storage  = 100
  engine                 = "postgres"
  engine_version         = "13.4"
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
  skip_final_snapshot    = false
  final_snapshot_identifier = "pgsnapshot"

  tags = {
    Name = "postgresql-instance"
  }
}