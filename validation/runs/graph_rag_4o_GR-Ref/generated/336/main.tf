# Provider Configuration
provider "aws" {
  region = "us-east-1" # Specify the desired AWS region
}

# Public Subnets (Replace with actual subnet IDs in your AWS account)
resource "aws_db_subnet_group" "public_subnets" {
  name       = "public-subnet-group"
  subnet_ids = ["subnet-0123456789abcdef0", "subnet-abcdef0123456789"] # Replace with actual subnet IDs
  description = "Subnet group for public RDS instance"
}

# Security Group for Public Access (Optional, adjust rules as needed)
resource "aws_security_group" "rds_public_access" {
  name        = "rds-public-access"
  description = "Allow public access to RDS instance"
  vpc_id      = "vpc-0123456789abcdef0" # Replace with your VPC ID

  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # Allow access from anywhere (adjust for security)
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# RDS Instance Configuration
resource "aws_db_instance" "postgresql_airbyte" {
  allocated_storage           = 20
  engine                      = "postgres"
  engine_version              = "15.2" # Specify the exact PostgreSQL version
  instance_class              = "db.t3.micro" # Use a cost-effective instance type
  username                    = "airbyte_user"
  password                    = "securepassword123" # Replace with a secure password
  db_name                     = "airbyte_test_db"
  publicly_accessible         = true
  db_subnet_group_name        = aws_db_subnet_group.public_subnets.name
  vpc_security_group_ids      = [aws_security_group.rds_public_access.id]
  apply_immediately           = true
  skip_final_snapshot         = true
  auto_minor_version_upgrade  = true
  backup_retention_period     = 7
  storage_encrypted           = true
  deletion_protection         = false

  tags = {
    Name        = "AirbyteTestDB"
    Environment = "Test"
  }
}