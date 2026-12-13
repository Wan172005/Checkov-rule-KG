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
  description = "Allow database access"
  vpc_id      = aws_vpc.custom_vpc.id

  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/16"]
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

resource "aws_db_instance" "postgresql_db" {
  allocated_storage      = 5
  max_allocated_storage  = 50
  engine                 = "postgres"
  engine_version         = "13.4"
  instance_class         = "db.t3.micro"
  username               = "admin"
  password               = "securepassword123"
  db_name                = "mydatabase"
  vpc_security_group_ids = [aws_security_group.db_security_group.id]
  subnet_group_name      = aws_db_subnet_group.db_subnet_group.name
  publicly_accessible    = false
  backup_retention_period = 7
  maintenance_window     = "Mon:00:00-Mon:03:00"
  apply_immediately      = true
  auto_minor_version_upgrade = true

  tags = {
    Name = "postgresql-db"
  }
}

resource "aws_db_subnet_group" "db_subnet_group" {
  name       = "db-subnet-group"
  subnet_ids = [aws_subnet.custom_subnet.id]

  tags = {
    Name = "db-subnet-group"
  }
}