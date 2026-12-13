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

# Create a subnet within the custom VPC
resource "aws_subnet" "custom_subnet" {
  vpc_id            = aws_vpc.custom_vpc.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "us-east-1a"

  tags = {
    Name = "custom-subnet"
  }
}

# Create a security group for the RDS instance
resource "aws_security_group" "rds_sg" {
  name        = "rds-security-group"
  description = "Allow PostgreSQL traffic"
  vpc_id      = aws_vpc.custom_vpc.id

  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # Replace with a restricted IP range in production
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "rds-security-group"
  }
}

# Create a PostgreSQL RDS instance
resource "aws_db_instance" "postgres_instance" {
  allocated_storage    = 20
  db_name              = "mydatabase"
  engine               = "postgres"
  engine_version       = "13.4"
  instance_class       = "db.t3.micro"
  username             = "admin"
  password             = "securepassword123"
  vpc_security_group_ids = [aws_security_group.rds_sg.id]
  db_subnet_group_name = aws_db_subnet_group.custom_subnet_group.name
  skip_final_snapshot  = true

  tags = {
    Name = "postgres-instance"
  }
}

# Create a DB subnet group for the RDS instance
resource "aws_db_subnet_group" "custom_subnet_group" {
  name       = "custom-subnet-group"
  subnet_ids = [aws_subnet.custom_subnet.id]

  tags = {
    Name = "custom-subnet-group"
  }
}