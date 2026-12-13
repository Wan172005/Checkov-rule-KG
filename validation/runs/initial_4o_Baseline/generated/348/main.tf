provider "aws" {
  region = "us-east-1"
}

resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"
}

resource "aws_subnet" "main" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "us-east-1a"
}

resource "aws_db_subnet_group" "main" {
  name       = "main-subnet-group"
  subnet_ids = [aws_subnet.main.id]

  tags = {
    Name = "Main DB Subnet Group"
  }
}

resource "aws_db_instance" "postgresql_db" {
  identifier          = "my-postgresql-db"
  allocated_storage    = 5
  storage_type        = "gp2"
  engine              = "postgres"
  engine_version      = "13.6"
  instance_class      = "db.t3.micro"
  db_subnet_group_name = aws_db_subnet_group.main.name
  vpc_security_group_ids = [aws_security_group.db_sg.id]
  maintenance_window   = "Mon:00:00-Mon:03:00"
  max_allocated_storage = 50
  username             = "dbadmin"
  password             = "SuperSecurePassword123!"
  skip_final_snapshot  = true

  tags = {
    Name = "PostgreSQL DB Instance"
  }
}

resource "aws_security_group" "db_sg" {
  vpc_id = aws_vpc.main.id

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
    Name = "DB Security Group"
  }
}