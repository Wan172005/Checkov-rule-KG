provider "aws" {
  region = "us-west-2"
}

resource "aws_db_instance" "default" {
  allocated_storage    = 20
  storage_type       = "gp2"
  engine             = "mysql"
  engine_version     = "8.0"
  instance_class     = "db.t2.micro"
  name               = "mydatabase"
  username           = "admin"
  password           = "Password123!"
  db_subnet_group_name = aws_db_subnet_group.default.name
  vpc_security_group_ids = [aws_security_group.default.id]
  multi_az           = false
  backup_retention_period = 7
  skip_final_snapshot = true
}

resource "aws_db_subnet_group" "default" {
  name       = "my-db-subnet-group"
  subnet_ids = aws_subnet.default[*].id
  family     = "mysql8.0"
}

resource "aws_security_group" "default" {
  name        = "rds-sg"
  description = "Allow access to RDS instance"

  ingress {
    from_port   = 3306
    to_port     = 3306
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]  # Change this to restrict access
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_subnet" "default" {
  count                   = 2
  vpc_id                  = aws_vpc.default.id
  cidr_block              = "10.0.${count.index}.0/24"
  availability_zone       = element(data.aws_availability_zones.available.names, count.index)
}

resource "aws_vpc" "default" {
  cidr_block = "10.0.0.0/16"
}

data "aws_availability_zones" "available" {}