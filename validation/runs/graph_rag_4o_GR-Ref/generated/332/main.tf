provider "aws" {
  region = "us-east-1"
}

# Create a KMS key for encryption
resource "aws_kms_key" "db_encryption" {
  description             = "KMS key for encrypting RDS PostgreSQL instance"
  enable_key_rotation     = true
  deletion_window_in_days = 10

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "Enable IAM User Permissions"
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"
        }
        Action   = "kms:*"
        Resource = "*"
      }
    ]
  })
}

# Create a security group for the RDS instance
resource "aws_security_group" "db_security_group" {
  name        = "rds-postgresql-sg"
  description = "Allow PostgreSQL traffic"
  vpc_id      = aws_vpc.main.id

  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # Replace with a more restrictive CIDR block for production
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "rds-postgresql-sg"
  }
}

# Create subnets for the RDS instance
resource "aws_subnet" "subnet_a" {
  vpc_id     = aws_vpc.main.id
  cidr_block = "10.0.1.0/24"
  availability_zone = "us-east-1a"

  tags = {
    Name = "Subnet-A"
  }
}

resource "aws_subnet" "subnet_b" {
  vpc_id     = aws_vpc.main.id
  cidr_block = "10.0.2.0/24"
  availability_zone = "us-east-1b"

  tags = {
    Name = "Subnet-B"
  }
}

# Create a custom parameter group for PostgreSQL
resource "aws_db_parameter_group" "postgresql_custom" {
  name        = "custom-postgresql-parameters"
  family      = "postgres13"
  description = "Custom parameter group for PostgreSQL"

  parameter {
    name  = "log_statement"
    value = "all"
  }

  parameter {
    name  = "work_mem"
    value = "4MB"
  }
}

# Create the RDS PostgreSQL instance
resource "aws_db_instance" "postgresql" {
  identifier              = "postgresql-db-instance"
  instance_class          = "db.t3.micro"
  allocated_storage       = 20
  engine                  = "postgres"
  engine_version          = "13.7"
  username                = "admin"
  password                = "securepassword123"
  db_name                 = "mydatabase"
  multi_az                = true
  backup_retention_period = 7
  storage_encrypted       = true
  kms_key_id              = aws_kms_key.db_encryption.arn
  vpc_security_group_ids  = [aws_security_group.db_security_group.id]
  db_subnet_group_name    = aws_db_subnet_group.db_subnet_group.name
  parameter_group_name    = aws_db_parameter_group.postgresql_custom.name
  skip_final_snapshot     = true

  tags = {
    Name = "PostgreSQL-DB"
  }
}

# Create a DB subnet group
resource "aws_db_subnet_group" "db_subnet_group" {
  name       = "rds-subnet-group"
  subnet_ids = [aws_subnet.subnet_a.id, aws_subnet.subnet_b.id]

  tags = {
    Name = "RDS Subnet Group"
  }
}

# Create a VPC (for demonstration purposes)
resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "Main-VPC"
  }
}

# Data source to get the current AWS account ID
data "aws_caller_identity" "current" {}