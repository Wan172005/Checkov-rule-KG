provider "aws" {
  region = "us-east-1"
}

# Create a KMS Key for encrypting the master password
resource "aws_kms_key" "db_master_password" {
  description = "KMS key for encrypting RDS master password"
}

# Create an RDS database instance with managed master password
resource "aws_db_instance" "managed_password_db" {
  allocated_storage             = 20
  db_name                       = "exampledb"
  engine                        = "mysql"
  engine_version                = "8.0"
  instance_class                = "db.t3.micro"
  manage_master_user_password   = true
  master_user_secret_kms_key_id = aws_kms_key.db_master_password.key_id
  username                      = "admin"
  parameter_group_name          = "default.mysql8.0"

  # Optional configurations
  storage_encrypted             = true
  skip_final_snapshot           = true
  publicly_accessible           = false
  deletion_protection           = false

  tags = {
    Name        = "ManagedPasswordDB"
    Environment = "Production"
  }
}