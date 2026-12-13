provider "aws" {
  region = "us-east-1"
}

resource "aws_db_instance" "postgres_db" {
  identifier        = "my-postgres-db"
  engine           = "postgres"
  engine_version   = "14.2"
  instance_class   = "db.t4g.large"
  allocated_storage = 20
  username         = "admin"
  password         = "SuperSecretPassword123"
  db_name          = "mydatabase"
  publicly_accessible = true
  skip_final_snapshot = true

  tags = {
    Name = "PostgresDB"
  }
}

resource "aws_security_group" "db_sg" {
  name        = "db_security_group"
  description = "Allow access to PostgreSQL DB"

  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]  # Change this to a specific IP range in a real-world scenario
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_db_instance" "postgres_db" {
  identifier             = "my-postgres-db"
  engine                = "postgres"
  engine_version        = "14.2"
  instance_class        = "db.t4g.large"
  allocated_storage      = 20
  username              = "admin"
  password              = "SuperSecretPassword123"
  db_name               = "mydatabase"
  subnet_group_name     = aws_db_subnet_group.pg_subnet_group.name
  vpc_security_group_ids = [aws_security_group.db_sg.id]
  skip_final_snapshot   = true
}

resource "aws_db_subnet_group" "pg_subnet_group" {
  name       = "pg-subnet-group"
  subnet_ids = aws_subnet.my_subnet[*].id

  tags = {
    Name = "Postgres Subnet Group"
  }
}

resource "aws_vpc" "my_vpc" {
  cidr_block = "10.0.0.0/16"
}

resource "aws_subnet" "my_subnet" {
  count             = 2
  vpc_id            = aws_vpc.my_vpc.id
  cidr_block        = "10.0.${count.index}.0/24"
  availability_zone = element(data.aws_availability_zones.available.names, count.index)

  tags = {
    Name = "Subnet ${count.index + 1}"
  }
}

data "aws_availability_zones" "available" {}