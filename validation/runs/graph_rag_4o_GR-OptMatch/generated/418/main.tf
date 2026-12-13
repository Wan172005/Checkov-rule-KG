provider "aws" {
  region = "us-east-1"
}

resource "aws_db_instance" "managed_password_db" {
  allocated_storage           = 20
  db_name                     = "exampledb"
  engine                      = "mysql"
  engine_version              = "8.0"
  instance_class              = "db.t3.micro"
  manage_master_user_password = true
  username                    = "admin"
  parameter_group_name        = "default.mysql8.0"

  # Optional configurations for better security and management
  storage_encrypted           = true
  publicly_accessible         = false
  skip_final_snapshot         = true

  tags = {
    Name        = "ManagedPasswordDB"
    Environment = "Production"
  }
}