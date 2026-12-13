provider "aws" {
  region = "us-east-1"
}

resource "aws_db_instance" "optimized_db" {
  allocated_storage    = 20
  db_name              = "optimizeddb"
  engine               = "mysql"
  engine_version       = "8.0"
  instance_class       = "db.t3.micro"
  username             = "admin"
  password             = "securepassword123"
  parameter_group_name = "default.mysql8.0"
  multi_az             = true
  skip_final_snapshot  = true

  tags = {
    Environment = "Production"
    Purpose     = "Reduce database calls"
  }
}