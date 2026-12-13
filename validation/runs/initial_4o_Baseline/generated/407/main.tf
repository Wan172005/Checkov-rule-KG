provider "aws" {
  region = "us-west-2"
}

resource "aws_db_instance" "default" {
  identifier             = "my-sql-instance"
  engine                = "mysql"
  engine_version        = "8.0"
  instance_class        = "db.t3.micro"
  allocated_storage      = 20
  storage_type          = "gp2"
  db_name               = "mydatabase"
  username              = "admin"
  password              = "admin1234"
  skip_final_snapshot   = true

  tags = {
    Name = "MySQLInstance"
  }
}

resource "aws_security_group" "db_sg" {
  name        = "db_security_group"
  description = "Allow MySQL access"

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
  identifier         = "my-sql-instance"
  engine            = "mysql"
  instance_class    = "db.t3.micro"
  allocated_storage  = 20
  username          = "root"
  password          = "examplepassword"
  db_name           = "mydatabase"
  skip_final_snapshot = true
  vpc_security_group_ids = [aws_security_group.db_sg.id]
}