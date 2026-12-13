provider "aws" {
  region = "us-west-2"
}

resource "aws_vpc" "airbyte_vpc" {
  cidr_block = "10.0.0.0/16"
}

resource "aws_subnet" "public_subnet_1" {
  vpc_id     = aws_vpc.airbyte_vpc.id
  cidr_block = "10.0.1.0/24"
  map_public_ip_on_launch = true
  availability_zone = "us-west-2a"
}

resource "aws_subnet" "public_subnet_2" {
  vpc_id     = aws_vpc.airbyte_vpc.id
  cidr_block = "10.0.2.0/24"
  map_public_ip_on_launch = true
  availability_zone = "us-west-2b"
}

resource "aws_db_subnet_group" "airbyte_subnet_group" {
  name       = "airbyte-subnet-group"
  subnet_ids = [aws_subnet.public_subnet_1.id, aws_subnet.public_subnet_2.id]
  description = "Subnet group for Airbyte PostgreSQL instance"
}

resource "aws_db_instance" "airbyte_postgres" {
  identifier             = "airbyte-postgres-instance"
  engine                = "postgres"
  engine_version         = "15"
  instance_class         = "db.t3.micro"
  allocated_storage       = 20
  db_subnet_group_name    = aws_db_subnet_group.airbyte_subnet_group.name
  publicly_accessible     = true
  storage_encrypted       = true
  username              = "airbyte_user"
  password              = "SecurePassword123!"
  db_name                = "airbyte_db"
  maintenance_window      = "Mon:00:00-Mon:00:30" 
  backup_retention_period = 7
  final_snapshot_identifier = "airbyte-postgres-final-snapshot"
  skip_final_snapshot    = false

  tags = {
    Name = "Airbyte PostgreSQL Instance"
  }
}

resource "aws_security_group" "airbyte_sg" {
  name        = "airbyte_security_group"
  description = "Allow access to Airbyte PostgreSQL"
  vpc_id      = aws_vpc.airbyte_vpc.id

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

resource "aws_db_instance" "airbyte_postgres" {
  # additional arguments as necessary including the security group
  vpc_security_group_ids = [aws_security_group.airbyte_sg.id]
}