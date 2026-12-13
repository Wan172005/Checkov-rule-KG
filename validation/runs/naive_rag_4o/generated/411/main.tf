provider "aws" {
  region = "us-east-1"
}

resource "aws_db_instance" "mysql_instance" {
  allocated_storage    = 20
  engine               = "mysql"
  engine_version       = "8.0.28"
  instance_class       = "db.t3.micro"
  db_name              = "mydatabase"
  username             = "admin"
  password             = "securepassword123"
  skip_final_snapshot  = true
  storage_encrypted    = true
  backup_retention_period = 7
  publicly_accessible  = false
  multi_az             = false
  storage_type         = "gp2"

  tags = {
    Name = "MySQLInstance"
  }
}