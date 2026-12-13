provider "aws" {
  region = "us-east-1"
}

# Create a KMS key for encryption
resource "aws_kms_key" "postgresql_key" {
  description             = "KMS key for encrypting PostgreSQL RDS instance"
  deletion_window_in_days = 7
  enable_key_rotation     = true
}

# Create a security group for the RDS instance
resource "aws_security_group" "postgresql_sg" {
  name        = "postgresql-sg"
  description = "Security group for PostgreSQL RDS instance"

  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # Replace with specific CIDR for better security
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# Create subnets for the RDS instance
resource "aws_subnet" "subnet_a" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "us-east-1a"
  map_public_ip_on_launch = false
}

resource "aws_subnet" "subnet_b" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = "us-east-1b"
  map_public_ip_on_launch = false
}

# Create a DB subnet group
resource "aws_db_subnet_group" "postgresql_subnet_group" {
  name       = "postgresql-subnet-group"
  subnet_ids = [aws_subnet.subnet_a.id, aws_subnet.subnet_b.id]

  tags = {
    Name = "PostgreSQL Subnet Group"
  }
}

# Create a custom parameter group for PostgreSQL
resource "aws_db_parameter_group" "postgresql_params" {
  name        = "custom-postgresql-params"
  family      = "postgres13" # Adjust based on the engine version
  description = "Custom parameter group for PostgreSQL"

  parameter {
    name  = "log_statement"
    value = "all"
  }

  parameter {
    name  = "max_connections"
    value = "200"
  }
}

# Create the PostgreSQL RDS instance
resource "aws_db_instance" "postgresql_instance" {
  identifier              = "secure-postgresql-db"
  instance_class          = "db.t3.medium"
  allocated_storage       = 20
  engine                  = "postgres"
  engine_version          = "13.7" # Adjust based on requirements
  username                = "admin"
  password                = "securepassword123" # Replace with a secure method for managing secrets
  db_subnet_group_name    = aws_db_subnet_group.postgresql_subnet_group.name
  vpc_security_group_ids  = [aws_security_group.postgresql_sg.id]
  multi_az                = true
  storage_encrypted       = true
  kms_key_id              = aws_kms_key.postgresql_key.arn
  backup_retention_period = 7
  parameter_group_name    = aws_db_parameter_group.postgresql_params.name
  skip_final_snapshot     = false
  final_snapshot_identifier = "pgsnapshot"

  tags = {
    Environment = "Production"
    Name        = "PostgreSQL RDS Instance"
  }
}

# Create a VPC for the RDS instance
resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "Main VPC"
  }
}