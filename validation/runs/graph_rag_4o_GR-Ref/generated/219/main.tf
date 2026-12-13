provider "aws" {
  region = "us-east-1"
}

resource "aws_db_instance" "mysql_instance" {
  allocated_storage    = 20
  db_name              = "mydatabase"
  engine               = "mysql"
  engine_version       = "8.0"
  instance_class       = "db.t3.micro"
  username             = "admin"
  password             = "securepassword123"
  publicly_accessible  = false
  skip_final_snapshot  = true
  parameter_group_name = "default.mysql8.0"

  tags = {
    Name = "MySQLInstance"
  }
}