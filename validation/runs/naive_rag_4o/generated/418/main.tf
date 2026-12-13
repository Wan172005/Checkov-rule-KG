provider "aws" {
  region = "us-east-1"
}

resource "aws_db_instance" "default" {
  allocated_storage             = 20
  db_name                       = "mydatabase"
  engine                        = "mysql"
  engine_version                = "8.0"
  instance_class                = "db.t3.micro"
  manage_master_user_password   = true
  username                      = "admin"
  parameter_group_name          = "default.mysql8.0"

  # Optional settings for enhanced security and functionality
  publicly_accessible           = false
  skip_final_snapshot           = true
  deletion_protection           = false
  backup_retention_period       = 7
  storage_encrypted             = true
}

output "db_instance_endpoint" {
  value = aws_db_instance.default.address
}

output "db_instance_port" {
  value = aws_db_instance.default.port
}