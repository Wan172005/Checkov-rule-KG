provider "aws" {
  region = "us-east-1"
}

resource "aws_vpc" "custom_vpc" {
  cidr_block = "10.0.0.0/16"
}

resource "aws_subnet" "custom_subnet" {
  vpc_id            = aws_vpc.custom_vpc.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "us-east-1a"
}

resource "aws_db_subnet_group" "db_subnet_group" {
  name       = "custom-db-subnet-group"
  subnet_ids = [aws_subnet.custom_subnet.id]
  description = "Database subnet group"
}

resource "aws_db_instance" "postgresql_db" {
  identifier              = "my-postgres-db"
  allocated_storage        = 20
  storage_type            = "gp2"
  engine                 = "postgres"
  engine_version          = "13.3"
  instance_class          = "db.t3.micro"
  username                = "postgres"
  password                = "mySecurePassword123"
  db_subnet_group_name    = aws_db_subnet_group.db_subnet_group.name
  vpc_security_group_ids  = [aws_security_group.db_sg.id]
  skip_final_snapshot     = true
  backup_retention_period  = 5
  backup_window           = "03:00-06:00"
}

resource "aws_security_group" "db_sg" {
  vpc_id = aws_vpc.custom_vpc.id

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
}