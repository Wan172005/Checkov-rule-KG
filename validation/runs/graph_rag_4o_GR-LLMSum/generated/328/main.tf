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

# Create a public subnet
resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = true
  availability_zone       = "us-east-1a"
  tags = {
    Name = "public-subnet"
  }
}

# Create a security group for database access
resource "aws_security_group" "db_access" {
  name        = "db-access-sg"
  description = "Allow PostgreSQL access"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "PostgreSQL access"
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # Open to all for demonstration purposes; restrict in production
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

# Create a PostgreSQL database in Lightsail
resource "aws_lightsail_database" "postgres" {
  relational_database_name = "dolphinscheduler"
  availability_zone        = "us-east-1a"
  master_database_name     = "dolphinschedulerdb"
  master_password          = "securepassword123!" # Replace with a secure password
  master_username          = "admin"
  blueprint_id             = "postgres_17_1" # PostgreSQL version 17.1
  bundle_id                = "micro_1_0"    # 5GB capacity
  publicly_accessible      = true
  skip_final_snapshot      = true

  tags = {
    Environment = "Production"
  }
}