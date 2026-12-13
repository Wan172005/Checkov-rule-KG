provider "aws" {
  region = "us-east-1"
}

# Create a VPC
resource "aws_vpc" "main" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags = {
    Name = "main-vpc"
  }
}

# Create public subnets
resource "aws_subnet" "public_subnet_1" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = true
  availability_zone       = "us-east-1a"
  tags = {
    Name = "public-subnet-1"
  }
}

resource "aws_subnet" "public_subnet_2" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.2.0/24"
  map_public_ip_on_launch = true
  availability_zone       = "us-east-1b"
  tags = {
    Name = "public-subnet-2"
  }
}

# Create a security group for database access
resource "aws_security_group" "db_access" {
  name        = "db-access-sg"
  description = "Allow access to PostgreSQL database"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "Allow PostgreSQL access"
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # Replace with a more restrictive range if needed
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "db-access-sg"
  }
}

# Create a Lightsail PostgreSQL database
resource "aws_lightsail_database" "postgres_db" {
  relational_database_name = "dolphinscheduler"
  availability_zone        = "us-east-1a"
  master_database_name     = "dolphinschedulerdb"
  master_password          = "securepassword123!" # Replace with a secure password
  master_username          = "admin"
  blueprint_id             = "postgres_17_1" # Replace with the correct blueprint ID for PostgreSQL 17.1
  bundle_id                = "small_5_0"    # Replace with the correct bundle ID for 5GB capacity
  publicly_accessible      = true
  skip_final_snapshot      = true

  tags = {
    Name = "dolphinscheduler-db"
  }
}