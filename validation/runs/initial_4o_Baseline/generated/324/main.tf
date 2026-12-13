provider "aws" {
  region = "us-east-1"
}

resource "random_string" "db_id" {
  length  = 8
  special = false
}

resource "random_string" "db_password" {
  length  = 16
  special = true
}

resource "aws_db_instance" "default" {
  identifier          = random_string.db_id.result
  allocated_storage    = 20
  engine              = "mysql"
  engine_version      = "8.0"
  instance_class      = "db.t2.micro"
  username            = "admin"
  password            = random_string.db_password.result
  db_name             = "mydb"
  skip_final_snapshot = true

  tag {
    key   = "Name"
    value = "MyDatabaseInstance"
  }
}

output "db_id" {
  value = aws_db_instance.default.id
}

output "db_password" {
  value     = random_string.db_password.result
  sensitive = true
}