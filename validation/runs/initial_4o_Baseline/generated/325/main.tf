provider "aws" {
  region = "us-west-2"
}

resource "random_string" "db_identifier" {
  length  = 8
  special = false
}

resource "random_string" "db_password" {
  length  = 16
  special = true
}

resource "aws_db_instance" "mysql_db" {
  identifier              = random_string.db_identifier.result
  allocated_storage       = 20
  engine                 = "mysql"
  engine_version         = "8.0"
  instance_class         = "db.t2.micro"
  master_username         = "admin"
  master_password         = random_string.db_password.result
  db_name                = "mydatabase"
  parameter_group_name   = "default.mysql8.0"
  skip_final_snapshot    = true
}

output "db_identifier" {
  value = aws_db_instance.mysql_db.identifier
}

output "db_password" {
  value = random_string.db_password.result
  sensitive = true
}