provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

resource "aws_vpc" "example" {
  cidr_block = "10.0.0.0/16"
}

resource "aws_subnet" "public_subnet_1" {
  vpc_id            = aws_vpc.example.id
  cidr_block        = "10.0.1.0/24"
  map_public_ip_on_launch = true
  availability_zone = "us-east-1a"
}

resource "aws_subnet" "public_subnet_2" {
  vpc_id            = aws_vpc.example.id
  cidr_block        = "10.0.2.0/24"
  map_public_ip_on_launch = true
  availability_zone = "us-east-1b"
}

resource "aws_db_subnet_group" "example" {
  name       = "public-db-subnet-group"
  subnet_ids = [aws_subnet.public_subnet_1.id, aws_subnet.public_subnet_2.id]

  tags = {
    Name = "Public DB Subnet Group"
  }
}

resource "aws_security_group" "db_access" {
  name        = "db-access"
  description = "Allow access to the RDS instance"
  vpc_id      = aws_vpc.example.id

  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # Open to all for testing purposes
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "DB Access Security Group"
  }
}

resource "aws_db_instance" "postgresql" {
  identifier              = "airbyte-test-db"
  allocated_storage       = 20
  engine                  = "postgres"
  engine_version          = "15.2"
  instance_class          = "db.t3.micro" # Cost-effective instance type for testing
  username                = "airbyte_user"
  password                = "securepassword123"
  db_subnet_group_name    = aws_db_subnet_group.example.name
  vpc_security_group_ids  = [aws_security_group.db_access.id]
  publicly_accessible     = true
  auto_minor_version_upgrade = true
  backup_retention_period = 7
  monitoring_interval     = 60
  multi_az                = false
  storage_encrypted       = true
  apply_immediately       = true

  tags = {
    Name = "Airbyte Test PostgreSQL"
  }
}