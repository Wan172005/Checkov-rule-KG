provider "aws" {
  region = "us-east-1"
}

resource "aws_vpc" "main" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags = {
    Name = "airbyte-test-vpc"
  }
}

resource "aws_subnet" "public_subnet_a" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "us-east-1a"
  map_public_ip_on_launch = true
  tags = {
    Name = "airbyte-test-public-subnet-a"
  }
}

resource "aws_subnet" "public_subnet_b" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = "us-east-1b"
  map_public_ip_on_launch = true
  tags = {
    Name = "airbyte-test-public-subnet-b"
  }
}

resource "aws_db_subnet_group" "rds_subnet_group" {
  name       = "airbyte-test-rds-subnet-group"
  subnet_ids = [aws_subnet.public_subnet_a.id, aws_subnet.public_subnet_b.id]
  tags = {
    Name = "airbyte-test-rds-subnet-group"
  }
}

resource "aws_db_instance" "postgresql_instance" {
  allocated_storage    = 20
  db_name              = "airbyte_test_db"
  engine               = "postgres"
  engine_version       = "15.2"
  instance_class       = "db.t3.micro"
  username             = "airbyte_user"
  password             = "securepassword123"
  publicly_accessible  = true
  apply_immediately    = true
  skip_final_snapshot  = true
  db_subnet_group_name = aws_db_subnet_group.rds_subnet_group.name
  tags = {
    Name = "airbyte-test-postgresql-instance"
  }
}