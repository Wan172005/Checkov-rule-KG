provider "aws" {
  region = "us-west-2"
}

# VPC
resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"
}

# Subnets
resource "aws_subnet" "main_subnet" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "us-west-2a"
}

resource "aws_subnet" "secondary_subnet" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = "us-west-2b"
}

# Security Group
resource "aws_security_group" "db_sg" {
  vpc_id = aws_vpc.main.id
  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/16"]
  }
}

# KMS Key
resource "aws_kms_key" "db_kms" {
  description = "KMS key for PostgreSQL RDS encryption"
}

# Parameter Group
resource "aws_db_parameter_group" "pg_parameter_group" {
  name   = "my_pg_parameter_group"
  family = "postgres13"

  parameter {
    name  = "max_connections"
    value = "100"
  }
}

# RDS Instance
resource "aws_db_instance" "postgres_db" {
  identifier              = "my-postgres-db"
  allocated_storage        = 20
  storage_type            = "gp2"
  engine                 = "postgres"
  engine_version          = "13.4"
  instance_class          = "db.t3.micro"
  multi_az                = true
  username                = "admin"
  password                = "P@ssw0rd1234"
  db_parameter_group_name = aws_db_parameter_group.pg_parameter_group.name
  vpc_security_group_ids  = [aws_security_group.db_sg.id]
  db_subnet_group_name    = aws_db_subnet_group.main_subnet_group.name
  backup_retention_period  = 7
  final_snapshot_identifier = "pgsnapshot"
  skip_final_snapshot      = false
  kms_key_id               = aws_kms_key.db_kms.id
}

# DB Subnet Group
resource "aws_db_subnet_group" "main_subnet_group" {
  name       = "my-main-db-subnet-group"
  subnet_ids = [aws_subnet.main_subnet.id, aws_subnet.secondary_subnet.id]
}