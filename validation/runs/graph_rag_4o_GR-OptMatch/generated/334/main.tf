provider "aws" {
  region = "us-east-1"
}

# Create a VPC
resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"
  tags = {
    Name = "airbyte-test-vpc"
  }
}

# Create public subnets
resource "aws_subnet" "public_1" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = true
  availability_zone       = "us-east-1a"
  tags = {
    Name = "airbyte-test-public-subnet-1"
  }
}

resource "aws_subnet" "public_2" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.2.0/24"
  map_public_ip_on_launch = true
  availability_zone       = "us-east-1b"
  tags = {
    Name = "airbyte-test-public-subnet-2"
  }
}

# Create a security group for the RDS instance
resource "aws_security_group" "rds_sg" {
  name        = "airbyte-test-rds-sg"
  description = "Allow access to RDS instance for Airbyte testing"
  vpc_id      = aws_vpc.main.id

  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # Allow public access for testing purposes
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "airbyte-test-rds-sg"
  }
}

# Create the RDS instance
resource "aws_db_instance" "postgresql" {
  allocated_storage             = 20
  engine                        = "postgres"
  engine_version                = "15.2"
  instance_class                = "db.t3.micro"
  username                      = "airbyte_user"
  password                      = "securepassword123"
  db_name                       = "airbyte_test_db"
  publicly_accessible           = true
  vpc_security_group_ids        = [aws_security_group.rds_sg.id]
  db_subnet_group_name          = aws_db_subnet_group.public_subnets.name
  auto_minor_version_upgrade    = true
  backup_retention_period       = 7
  monitoring_interval           = 60
  multi_az                      = false
  storage_encrypted             = true
  deletion_protection           = false
  apply_immediately             = true

  tags = {
    Name = "airbyte-test-postgresql"
  }
}

# Create a DB subnet group
resource "aws_db_subnet_group" "public_subnets" {
  name       = "airbyte-test-db-subnet-group"
  subnet_ids = [aws_subnet.public_1.id, aws_subnet.public_2.id]

  tags = {
    Name = "airbyte-test-db-subnet-group"
  }
}