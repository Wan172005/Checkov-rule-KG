provider "aws" {
  region = "us-east-1"
}

resource "aws_db_instance" "basic" {
  allocated_storage    = 20
  db_name              = "exampledb"
  engine               = "mysql"
  engine_version       = "8.0"
  instance_class       = "db.t3.micro"
  username             = "admin"
  password             = "securepassword123"
  storage_type         = "gp3"
  skip_final_snapshot  = true
}