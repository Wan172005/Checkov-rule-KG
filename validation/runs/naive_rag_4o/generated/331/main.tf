provider "aws" {
  region = "us-east-1"
}

resource "aws_kms_key" "db_encryption_key" {
  description             = "KMS key for encrypting PostgreSQL database"
  deletion_window_in_days = 30
  enable_key_rotation     = true
}

resource "aws_vpc" "main_vpc" {
  cidr_block = "10.0.0.0/16"
  tags = {
    Name = "main-vpc"
  }
}

resource "aws_subnet" "subnet_a" {
  vpc_id                  = aws_vpc.main_vpc.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "us-east-1a"
  map_public_ip_on_launch = false
  tags = {
    Name = "subnet-a"
  }
}

resource "aws_subnet" "subnet_b" {
  vpc_id                  = aws_vpc.main_vpc.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = "us-east-1b"
  map_public_ip_on_launch = false
  tags = {
    Name = "subnet-b"
  }
}

resource "aws_security_group" "db_security_group" {
  vpc_id = aws_vpc.main_vpc.id

  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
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

resource "aws_db_parameter_group" "postgresql_custom" {
  name        = "custom-postgresql-parameter-group"
  family      = "postgresql15"
  description = "Custom parameter group for PostgreSQL 15"

  parameter {
    name  = "log_statement"
    value = "all"
  }

  parameter {
    name  = "log_min_duration_statement"
    value = "1000"
  }
}

resource "aws_db_instance" "postgresql_db" {
  identifier              = "secure-postgresql-db"
  engine                  = "postgres"
  engine_version          = "15.0"
  instance_class          = "db.m5.large"
  allocated_storage       = 50
  max_allocated_storage   = 100
  multi_az                = true
  storage_encrypted       = true
  kms_key_id              = aws_kms_key.db_encryption_key.arn
  vpc_security_group_ids  = [aws_security_group.db_security_group.id]
  db_subnet_group_name    = aws_db_subnet_group.db_subnet_group.name
  parameter_group_name    = aws_db_parameter_group.postgresql_custom.name
  username                = "admin"
  password                = "securepassword123"
  skip_final_snapshot     = true

  tags = {
    Name = "secure-postgresql-db"
  }
}

resource "aws_db_subnet_group" "db_subnet_group" {
  name       = "db-subnet-group"
  subnet_ids = [aws_subnet.subnet_a.id, aws_subnet.subnet_b.id]

  tags = {
    Name = "db-subnet-group"
  }
}