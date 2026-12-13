provider "aws" {
  region = "us-east-1"
}

# Create a KMS key for encryption
resource "aws_kms_key" "postgresql_encryption" {
  description             = "KMS key for PostgreSQL database encryption"
  enable_key_rotation     = true
  deletion_window_in_days = 30

  tags = {
    Name = "PostgreSQL-KMS-Key"
  }
}

# Create a VPC (if not already existing)
resource "aws_vpc" "example_vpc" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "Example-VPC"
  }
}

# Create subnets within the VPC
resource "aws_subnet" "example_subnet_1" {
  vpc_id     = aws_vpc.example_vpc.id
  cidr_block = "10.0.1.0/24"
  availability_zone = "us-east-1a"

  tags = {
    Name = "Example-Subnet-1"
  }
}

resource "aws_subnet" "example_subnet_2" {
  vpc_id     = aws_vpc.example_vpc.id
  cidr_block = "10.0.2.0/24"
  availability_zone = "us-east-1b"

  tags = {
    Name = "Example-Subnet-2"
  }
}

# Create a security group for the database
resource "aws_security_group" "db_security_group" {
  name        = "db-security-group"
  description = "Security group for PostgreSQL database"
  vpc_id      = aws_vpc.example_vpc.id

  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # Adjust as needed for specific access control
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "DB-Security-Group"
  }
}

# Create a custom parameter group for PostgreSQL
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

  tags = {
    Name = "PostgreSQL-Custom-Parameter-Group"
  }
}

# Create an RDS subnet group
resource "aws_db_subnet_group" "example" {
  name       = "example-db-subnet-group"
  subnet_ids = [aws_subnet.example_subnet_1.id, aws_subnet.example_subnet_2.id]

  tags = {
    Name = "Example-DB-Subnet-Group"
  }
}

# Create the PostgreSQL database instance
resource "aws_db_instance" "postgresql_instance" {
  identifier                  = "example-postgresql-db"
  allocated_storage           = 100
  engine                      = "postgres"
  engine_version              = "13.4"
  instance_class              = "db.m5.large"
  multi_az                    = true
  storage_encrypted           = true
  kms_key_id                  = aws_kms_key.postgresql_encryption.arn
  db_subnet_group_name        = aws_db_subnet_group.example.name
  vpc_security_group_ids      = [aws_security_group.db_security_group.id]
  parameter_group_name        = aws_db_parameter_group.postgresql_custom.name
  username                    = "admin"
  password                    = "securepassword123"
  skip_final_snapshot         = false
  final_snapshot_identifier   = "pgsnapshot"

  tags = {
    Name = "Example-PostgreSQL-DB"
  }
}