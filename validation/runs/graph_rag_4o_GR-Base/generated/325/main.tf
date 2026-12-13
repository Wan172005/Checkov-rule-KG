provider "aws" {
  region = "us-east-1"
}

resource "random_string" "db_identifier" {
  length  = 8
  special = false
  upper   = false
}

resource "random_string" "db_password" {
  length  = 16
  special = true
  upper   = true
}

resource "aws_db_instance" "mysql_instance" {
  allocated_storage    = 20
  db_name              = "mydb"
  engine               = "mysql"
  engine_version       = "8.0"
  instance_class       = "db.t3.micro"
  username             = "admin"
  password             = random_string.db_password.result
  identifier           = random_string.db_identifier.result
  parameter_group_name = "default.mysql8.0"
  skip_final_snapshot  = true
}

output "db_identifier" {
  value = aws_db_instance.mysql_instance.identifier
}

output "db_password" {
  value       = random_string.db_password.result
  sensitive   = true
}