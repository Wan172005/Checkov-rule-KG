provider "aws" {
  region = "us-east-1"
}

# Create a custom VPC
resource "aws_vpc" "custom_vpc" {
  cidr_block = "10.0.0.0/16"
  tags = {
    Name = "custom-vpc"
  }
}

# Create a subnet within the VPC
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
  description = "Allow database access"
  vpc_id      = aws_vpc.custom_vpc.id

  # Allow inbound traffic for PostgreSQL (port 5432)
  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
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

# Create the PostgreSQL RDS instance
resource "aws_db_instance" "postgres_instance" {
  allocated_storage      = 20
  db_name                = "mydatabase"
  engine                 = "postgres"
  engine_version         = "13.7"
  instance_class         = "db.t3.micro"
  username               = "admin"
  password               = "securepassword123"
  parameter_group_name   = "default.postgres13"
  skip_final_snapshot    = true
  backup_retention_period = 5
  backup_window          = "03:00-06:00"
  vpc_security_group_ids = [aws_security_group.db_security_group.id]
  db_subnet_group_name   = aws_db_subnet_group.db_subnet_group.name

  tags = {
    Name = "postgres-instance"
  }
}

# Create a DB subnet group
resource "aws_db_subnet_group" "db_subnet_group" {
  name       = "custom-db-subnet-group"
  subnet_ids = [aws_subnet.custom_subnet.id]

  tags = {
    Name = "custom-db-subnet-group"
  }
}