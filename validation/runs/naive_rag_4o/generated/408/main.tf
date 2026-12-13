provider "aws" {
  region = "us-east-1"
}

resource "aws_db_instance" "postgresql_instance" {
  allocated_storage           = 20
  engine                      = "postgres"
  engine_version              = "13.4" # Specify a valid PostgreSQL engine version
  instance_class              = "db.t4g.large"
  identifier                  = "postgresql-db-instance"
  username                    = "admin"
  password                    = "securepassword123" # Avoid plaintext passwords in production
  db_name                     = "mydatabase"
  backup_retention_period     = 7
  apply_immediately           = true
  auto_minor_version_upgrade  = true
  storage_encrypted           = true
  multi_az                    = false
  publicly_accessible         = false
  skip_final_snapshot         = true
  maintenance_window          = "Mon:00:00-Mon:03:00"
  max_allocated_storage       = 100

  # Optional: Use default KMS key for encryption
  kms_key_id = null

  # Subnet group for the database
  db_subnet_group_name = aws_db_subnet_group.db_subnet_group.name

  tags = {
    Name        = "PostgreSQLInstance"
    Environment = "Production"
  }
}

resource "aws_db_subnet_group" "db_subnet_group" {
  name       = "db-subnet-group"
  description = "Subnet group for PostgreSQL RDS instance"
  subnet_ids = [
    aws_subnet.public_subnet_1.id,
    aws_subnet.public_subnet_2.id
  ]

  tags = {
    Name = "DBSubnetGroup"
  }
}

resource "aws_subnet" "public_subnet_1" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "us-east-1a"
  map_public_ip_on_launch = true

  tags = {
    Name = "PublicSubnet1"
  }
}

resource "aws_subnet" "public_subnet_2" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = "us-east-1b"
  map_public_ip_on_launch = true

  tags = {
    Name = "PublicSubnet2"
  }
}

resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "MainVPC"
  }
}