# Provider Configuration
provider "aws" {
  region = "us-east-1" # Specify the desired AWS region
}

# Data Source: Fetch the default VPC
data "aws_vpc" "default" {
  default = true
}

# Data Source: Fetch public subnets in the default VPC
data "aws_subnets" "public" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }

  filter {
    name   = "tag:Name"
    values = ["*public*"] # Assumes public subnets are tagged with "public"
  }
}

# Security Group for RDS
resource "aws_security_group" "rds_sg" {
  name        = "rds-postgresql-sg"
  description = "Allow access to PostgreSQL RDS instance"
  vpc_id      = data.aws_vpc.default.id

  # Allow inbound access on PostgreSQL default port (5432)
  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # Open to all for testing purposes
  }

  # Allow all outbound traffic
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# RDS Instance
resource "aws_db_instance" "postgresql" {
  identifier                  = "airbyte-postgresql"
  instance_class              = "db.t3.micro" # Cost-effective instance type for testing
  allocated_storage           = 20           # Minimum storage size
  engine                      = "postgres"
  engine_version              = "15"
  username                    = "airbyte_user"
  password                    = "securepassword123" # Replace with a secure password
  db_name                     = "airbyte_db"
  publicly_accessible         = true
  vpc_security_group_ids      = [aws_security_group.rds_sg.id]
  db_subnet_group_name        = aws_db_subnet_group.public_subnets.name
  apply_immediately           = true
  skip_final_snapshot         = true
  deletion_protection         = false
  backup_retention_period     = 0 # No backups for low-maintenance setup
}

# Subnet Group for RDS
resource "aws_db_subnet_group" "public_subnets" {
  name       = "rds-public-subnet-group"
  subnet_ids = data.aws_subnets.public.ids

  tags = {
    Name = "RDS Public Subnet Group"
  }
}