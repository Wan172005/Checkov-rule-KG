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
  publicly_accessible  = true
  skip_final_snapshot  = true

  tags = {
    Name        = "BasicSQLDatabase"
    Environment = "Development"
  }
}