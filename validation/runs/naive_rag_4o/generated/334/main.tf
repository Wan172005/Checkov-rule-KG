provider "aws" {
  region = "us-east-1"
}

resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"
  enable_dns_support = true
  enable_dns_hostnames = true
  tags = {
    Name = "airbyte-test-vpc"
  }
}

resource "aws_subnet" "public_subnet_1" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = true
  availability_zone       = "us-east-1a"
  tags = {
    Name = "airbyte-public-subnet-1"
  }
}

resource "aws_subnet" "public_subnet_2" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.2.0/24"
  map_public_ip_on_launch = true
  availability_zone       = "us-east-1b"
  tags = {
    Name = "airbyte-public-subnet-2"
  }
}

resource "aws_security_group" "rds_sg" {
  vpc_id = aws_vpc.main.id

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
    Name = "airbyte-rds-sg"
  }
}

resource "aws_db_subnet_group" "rds_subnet_group" {
  name       = "airbyte-rds-subnet-group"
  subnet_ids = [aws_subnet.public_subnet_1.id, aws_subnet.public_subnet_2.id]

  tags = {
    Name = "airbyte-rds-subnet-group"
  }
}

resource "aws_secretsmanager_secret" "db_credentials" {
  name = "airbyte-db-credentials"

  tags = {
    Name = "airbyte-db-credentials"
  }
}

resource "aws_secretsmanager_secret_version" "db_credentials_version" {
  secret_id = aws_secretsmanager_secret.db_credentials.id
  secret_string = jsonencode({
    username = "airbyte_user"
    password = "securepassword123"
  })
}

resource "aws_db_instance" "postgresql" {
  identifier              = "airbyte-postgresql-instance"
  engine                  = "postgres"
  engine_version          = "15.2"
  instance_class          = "db.t3.micro"
  allocated_storage       = 20
  storage_type            = "gp2"
  username                = jsondecode(aws_secretsmanager_secret_version.db_credentials_version.secret_string)["username"]
  password                = jsondecode(aws_secretsmanager_secret_version.db_credentials_version.secret_string)["password"]
  db_name                 = "airbyte_test_db"
  vpc_security_group_ids  = [aws_security_group.rds_sg.id]
  db_subnet_group_name    = aws_db_subnet_group.rds_subnet_group.name
  publicly_accessible     = true
  skip_final_snapshot     = true

  tags = {
    Name = "airbyte-postgresql-instance"
  }
}