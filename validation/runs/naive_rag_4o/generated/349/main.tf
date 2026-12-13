provider "aws" {
  region = "us-east-1"
}

# Create a custom VPC
resource "aws_vpc" "custom_vpc" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "custom-vpc"
  }
}

# Create a subnet within the custom VPC
resource "aws_subnet" "custom_subnet" {
  vpc_id                  = aws_vpc.custom_vpc.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = false
  availability_zone       = "us-east-1a"

  tags = {
    Name = "custom-subnet"
  }
}

# Create a security group for the database
resource "aws_security_group" "db_security_group" {
  name        = "db-security-group"
  description = "Security group for PostgreSQL database"
  vpc_id      = aws_vpc.custom_vpc.id

  # Allow inbound traffic for PostgreSQL (port 5432) from within the VPC
  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = [aws_vpc.custom_vpc.cidr_block]
  }

  # Allow all outbound traffic
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "db-security-group"
  }
}

# Create a PostgreSQL RDS instance
resource "aws_db_instance" "postgresql_db" {
  identifier              = "postgresql-db-instance"
  engine                  = "postgres"
  engine_version          = "13.7" # Specify the desired PostgreSQL version
  instance_class          = "db.t3.micro" # Instance size
  allocated_storage       = 20 # Storage in GiB
  max_allocated_storage   = 100 # Enable storage autoscaling up to 100 GiB
  storage_type            = "gp2" # General Purpose SSD
  db_subnet_group_name    = aws_db_subnet_group.db_subnet_group.name
  vpc_security_group_ids  = [aws_security_group.db_security_group.id]
  publicly_accessible     = false # Ensure the database is not publicly accessible
  allow_major_version_upgrade = true # Allow major version upgrades
  auto_minor_version_upgrade  = true # Enable automatic minor version upgrades
  backup_retention_period = 7 # Retain backups for 7 days
  apply_immediately       = true # Apply changes immediately
  username                = "admin" # Master username
  password                = "securepassword123" # Master password
  skip_final_snapshot     = true # Skip final snapshot on deletion

  tags = {
    Name = "postgresql-db-instance"
  }
}

# Create a DB subnet group
resource "aws_db_subnet_group" "db_subnet_group" {
  name       = "db-subnet-group"
  subnet_ids = [aws_subnet.custom_subnet.id]

  tags = {
    Name = "db-subnet-group"
  }
}