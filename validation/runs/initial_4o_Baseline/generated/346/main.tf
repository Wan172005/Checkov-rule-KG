provider "aws" {
  region = "us-east-1"
}

resource "aws_vpc" "db_vpc" {
  cidr_block = "10.0.0.0/16"
}

resource "aws_subnet" "db_subnet" {
  vpc_id            = aws_vpc.db_vpc.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "us-east-1a"
}

resource "aws_security_group" "db_sg" {
  vpc_id = aws_vpc.db_vpc.id
  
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

resource "aws_db_subnet_group" "db_subnet_group" {
  name       = "my-db-subnet-group"
  subnet_ids = [aws_subnet.db_subnet.id]

  tags = {
    Name = "My DB Subnet Group"
  }
}

resource "aws_db_instance" "my_postgresql_db" {
  identifier         = "my-postgresql-db"
  engine             = "postgres"
  engine_version     = "13.4"
  instance_class     = "db.t3.micro"
  allocated_storage   = 20
  storage_type       = "gp2"
  db_subnet_group_name = aws_db_subnet_group.db_subnet_group.name
  vpc_security_group_ids = [aws_security_group.db_sg.id]
  username           = "masteruser"
  password           = "P@ssword123"
  skip_final_snapshot = true

  tags = {
    Name = "My PostgreSQL DB"
  }
}