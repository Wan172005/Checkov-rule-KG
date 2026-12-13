provider "aws" {
  region = "us-east-1"
}

resource "random_password" "db_password" {
  length = 16
  special = true
}

resource "aws_security_group" "db_sg" {
  name        = "db_public_access"
  description = "Allow public access to MySQL RDS"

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

resource "aws_db_instance" "default" {
  allocated_storage    = 20
  storage_type        = "gp2"
  engine             = "mysql"
  engine_version      = "8.0"
  instance_class      = "db.t3.micro"
  db_subnet_group_name = aws_db_subnet_group.default.name
  vpc_security_group_ids = [aws_security_group.db_sg.id]
  username           = "admin"
  password           = random_password.db_password.result
  db_name            = "mydatabase"
  skip_final_snapshot = false

  tags = {
    Name = "MySQL-DB"
  }
}

resource "aws_db_subnet_group" "default" {
  name       = "my-subnet-group"
  subnet_ids = aws_subnet.default.*.id

  tags = {
    Name = "MySQL Subnet Group"
  }
}

resource "aws_vpc" "default" {
  cidr_block = "10.0.0.0/16"
}

resource "aws_subnet" "default" {
  count             = 2
  vpc_id            = aws_vpc.default.id
  cidr_block        = "10.0.${count.index}.0/24"
  availability_zone = element(data.aws_availability_zones.available.names, count.index)

  tags = {
    Name = "Subnet ${count.index + 1}"
  }
}

data "aws_availability_zones" "available" {}