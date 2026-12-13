provider "aws" {
  region = "us-east-1"
}

resource "aws_db_instance" "basic_sql_db" {
  allocated_storage    = 20
  db_name              = "basicdb"
  engine               = "mysql"
  engine_version       = "8.0"
  instance_class       = "db.t3.micro"
  username             = "admin"
  password             = "securepassword123"
  parameter_group_name = "default.mysql8.0"
  skip_final_snapshot  = true
  publicly_accessible  = false
  tags = {
    Name        = "BasicSQLDatabase"
    Environment = "Development"
  }
}