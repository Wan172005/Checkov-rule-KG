provider "aws" {
  region = "us-west-2"
}

resource "random_password" "db_password" {
  length  = 16
  special = true
}

resource "aws_security_group" "mysql_sg" {
  name        = "mysql-sg"
  description = "Allow public access to MySQL database"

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
  identifier              = "my-mysql-db"
  engine                 = "mysql"
  instance_class         = "db.t3.micro"
  allocated_storage       = 20
  username               = "admin"
  password               = random_password.db_password.result
  db_name                = "mydatabase"
  publicly_accessible     = true
  vpc_security_group_ids  = [aws_security_group.mysql_sg.id]

  tags = {
    Name = "MySQL Database"
  }
}