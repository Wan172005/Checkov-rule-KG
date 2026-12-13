provider "aws" {
  region = "us-east-1"
}

resource "aws_db_instance" "default" {
  identifier              = "mydbinstance"
  engine                 = "mysql"
  engine_version         = "8.0"
  instance_class         = "db.t3.micro"
  allocated_storage       = 20
  storage_type           = "io1"
  iops                   = 1000
  username               = "admin"
  password               = "password123"
  db_name                = "mydatabase"
  publicly_accessible    = true
  skip_final_snapshot    = true

  tags = {
    Name = "MyRDSInstance"
  }
}