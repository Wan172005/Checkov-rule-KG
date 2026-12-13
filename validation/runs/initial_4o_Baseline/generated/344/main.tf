provider "aws" {
  region = "us-east-1"
}

resource "random_password" "db_password" {
  length  = 16
  special = true
}

resource "aws_security_group" "public_access" {
  name        = "public_access_sg"
  description = "Allow public access to MySQL"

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

resource "aws_db_instance" "mysql_db" {
  identifier             = "my-database"
  engine                 = "mysql"
  engine_version         = "5.7"
  instance_class         = "db.t3.micro"
  allocated_storage       = 200
  storage_type           = "gp2"
  username               = "admin"
  password               = random_password.db_password.result
  db_name                = "mydatabase"
  publicly_accessible     = true
  vpc_security_group_ids = [aws_security_group.public_access.id]

  tags = {
    Name = "MySQLDatabase"
  }
}