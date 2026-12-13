provider "aws" {
  region = "us-east-1"
}

resource "aws_vpc" "example" {
  cidr_block = "10.0.0.0/16"
}

resource "aws_subnet" "example" {
  vpc_id            = aws_vpc.example.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "us-east-1a"
}

resource "aws_security_group" "rds_sg" {
  name        = "rds-security-group"
  description = "Allow database access"
  vpc_id      = aws_vpc.example.id

  ingress {
    from_port   = 3306
    to_port     = 3306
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

resource "aws_db_subnet_group" "example" {
  name       = "example-db-subnet-group"
  subnet_ids = [aws_subnet.example.id]

  tags = {
    Name = "example-db-subnet-group"
  }
}

resource "aws_db_instance" "example" {
  identifier              = "example-rds-instance"
  instance_class          = "db.m5.large"
  allocated_storage       = 100
  storage_type            = "io1"
  iops                    = 1000
  engine                  = "mysql"
  engine_version          = "8.0.28"
  username                = "admin"
  password                = "password123"
  db_name                 = "exampledb"
  vpc_security_group_ids  = [aws_security_group.rds_sg.id]
  db_subnet_group_name    = aws_db_subnet_group.example.name
  skip_final_snapshot     = true

  tags = {
    Name = "example-rds-instance"
  }
}