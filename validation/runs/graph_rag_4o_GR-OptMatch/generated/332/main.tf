provider "aws" {
  region = "us-east-1"
}

resource "aws_vpc" "example" {
  cidr_block = "10.0.0.0/16"
}

resource "aws_subnet" "example" {
  count             = 2
  vpc_id            = aws_vpc.example.id
  cidr_block        = cidrsubnet(aws_vpc.example.cidr_block, 8, count.index)
  availability_zone = element(data.aws_availability_zones.available.names, count.index)
}

data "aws_availability_zones" "available" {}

resource "aws_security_group" "db_access" {
  name        = "db-access"
  description = "Security group for PostgreSQL database access"
  vpc_id      = aws_vpc.example.id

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
}

resource "aws_kms_key" "db_encryption" {
  description             = "KMS key for RDS encryption"
  deletion_window_in_days = 30
}

resource "aws_db_parameter_group" "postgresql_custom" {
  name        = "custom-postgresql-parameters"
  family      = "postgresql13"
  description = "Custom parameter group for PostgreSQL"

  parameter {
    name  = "log_statement"
    value = "all"
  }

  parameter {
    name  = "log_min_duration_statement"
    value = "500"
  }
}

resource "aws_db_instance" "postgresql" {
  allocated_storage      = 20
  engine                 = "postgres"
  engine_version         = "13.4"
  instance_class         = "db.t3.micro"
  username               = "admin"
  password               = "securepassword123"
  db_name                = "exampledb"
  multi_az               = true
  storage_encrypted      = true
  kms_key_id             = aws_kms_key.db_encryption.arn
  vpc_security_group_ids = [aws_security_group.db_access.id]
  db_subnet_group_name   = aws_db_subnet_group.example.name
  backup_retention_period = 7
  parameter_group_name   = aws_db_parameter_group.postgresql_custom.name
  skip_final_snapshot    = true
}

resource "aws_db_subnet_group" "example" {
  name       = "example-db-subnet-group"
  subnet_ids = aws_subnet.example[*].id

  tags = {
    Name = "example-db-subnet-group"
  }
}