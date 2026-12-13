provider "aws" {
  region = "us-east-1"
}

resource "aws_vpc" "custom_vpc" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags = {
    Name = "custom-vpc"
  }
}

resource "aws_subnet" "custom_subnet" {
  vpc_id                  = aws_vpc.custom_vpc.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = false
  availability_zone       = "us-east-1a"
  tags = {
    Name = "custom-subnet"
  }
}

resource "aws_security_group" "db_security_group" {
  name        = "db-security-group"
  description = "Allow access to the PostgreSQL database"
  vpc_id      = aws_vpc.custom_vpc.id

  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # Adjust this to restrict access as needed
  }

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

resource "aws_db_subnet_group" "db_subnet_group" {
  name       = "custom-db-subnet-group"
  subnet_ids = [aws_subnet.custom_subnet.id]

  tags = {
    Name = "custom-db-subnet-group"
  }
}

resource "aws_db_instance" "postgresql_instance" {
  identifier              = "custom-postgresql-db"
  engine                  = "postgres"
  engine_version          = "13.4" # Specify the desired PostgreSQL version
  instance_class          = "db.t3.micro" # Adjust instance size as needed
  allocated_storage       = 20 # Storage size in GB
  storage_type            = "gp2"
  username                = "admin"
  password                = "securepassword123" # Replace with a secure password
  db_name                 = "mydatabase"
  vpc_security_group_ids  = [aws_security_group.db_security_group.id]
  db_subnet_group_name    = aws_db_subnet_group.db_subnet_group.name
  skip_final_snapshot     = true

  tags = {
    Name = "custom-postgresql-db"
  }
}