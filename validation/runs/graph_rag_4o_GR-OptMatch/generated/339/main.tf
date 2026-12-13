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

# Create two subnets in different availability zones
resource "aws_subnet" "subnet_a" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "us-east-1a"
  map_public_ip_on_launch = true
  tags = {
    Name = "subnet-a"
  }
}

resource "aws_subnet" "subnet_b" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = "us-east-1b"
  map_public_ip_on_launch = true
  tags = {
    Name = "subnet-b"
  }
}

# Create a security group to allow database access
resource "aws_security_group" "db_access" {
  vpc_id = aws_vpc.main.id
  name   = "db-access-sg"

  ingress {
    from_port   = 3306
    to_port     = 3306
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # Allow access from anywhere (use cautiously in production)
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

# Create a MySQL 5.7 RDS instance
resource "aws_db_instance" "mysql" {
  allocated_storage       = 500
  engine                  = "mysql"
  engine_version          = "5.7"
  instance_class          = "db.t3.medium"
  username                = "admin"
  password                = "securepassword123"
  db_name                 = "mydatabase"
  publicly_accessible     = true
  vpc_security_group_ids  = [aws_security_group.db_access.id]
  db_subnet_group_name    = aws_db_subnet_group.main.name
  skip_final_snapshot     = true
  tags = {
    Name = "mysql-instance"
  }
}

# Create a DB subnet group for the RDS instance
resource "aws_db_subnet_group" "main" {
  name       = "main-db-subnet-group"
  subnet_ids = [aws_subnet.subnet_a.id, aws_subnet.subnet_b.id]
  tags = {
    Name = "main-db-subnet-group"
  }
}

# Output the database endpoint
output "db_endpoint" {
  value = aws_db_instance.mysql.endpoint
}