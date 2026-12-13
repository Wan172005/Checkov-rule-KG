provider "aws" {
  region = "us-east-1"
}

resource "aws_vpc" "airbyte_vpc" {
  cidr_block = "10.0.0.0/16"
  tags = {
    Name = "airbyte-vpc"
  }
}

resource "aws_subnet" "public_subnet_1" {
  vpc_id                  = aws_vpc.airbyte_vpc.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = true
  availability_zone       = "us-east-1a"
  tags = {
    Name = "public-subnet-1"
  }
}

resource "aws_subnet" "public_subnet_2" {
  vpc_id                  = aws_vpc.airbyte_vpc.id
  cidr_block              = "10.0.2.0/24"
  map_public_ip_on_launch = true
  availability_zone       = "us-east-1b"
  tags = {
    Name = "public-subnet-2"
  }
}

resource "aws_security_group" "airbyte_sg" {
  vpc_id = aws_vpc.airbyte_vpc.id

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
    Name = "airbyte-sg"
  }
}

resource "aws_db_subnet_group" "airbyte_db_subnet_group" {
  name       = "airbyte-db-subnet-group"
  subnet_ids = [aws_subnet.public_subnet_1.id, aws_subnet.public_subnet_2.id]

  tags = {
    Name = "airbyte-db-subnet-group"
  }
}

resource "aws_db_instance" "airbyte_postgres" {
  identifier              = "airbyte-postgres"
  engine                  = "postgres"
  engine_version          = "15.2"
  instance_class          = "db.t3.micro"
  allocated_storage       = 5
  db_subnet_group_name    = aws_db_subnet_group.airbyte_db_subnet_group.name
  vpc_security_group_ids  = [aws_security_group.airbyte_sg.id]
  username                = "airbyte_admin"
  manage_master_user_password = true
  master_user_secret_kms_key_id = null
  backup_retention_period = 7
  auto_minor_version_upgrade = true
  apply_immediately       = true
  publicly_accessible     = true

  tags = {
    Name = "airbyte-postgres-db"
  }
}

output "db_endpoint" {
  value = aws_db_instance.airbyte_postgres.endpoint
}

output "db_username" {
  value = aws_db_instance.airbyte_postgres.username
}