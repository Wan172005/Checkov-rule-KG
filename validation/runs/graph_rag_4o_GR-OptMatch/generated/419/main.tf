provider "aws" {
  region = "us-east-1"
}

# Create a KMS Key for encryption
resource "aws_kms_key" "example" {
  description = "KMS Key for encrypting Secrets Manager master password"
}

# Create a Secrets Manager secret (metadata only, value managed by RDS)
resource "aws_secretsmanager_secret" "example" {
  name        = "db-master-password"
  kms_key_id  = aws_kms_key.example.arn
  description = "Secrets Manager secret for RDS master password"
}

# Create an RDS instance with managed master password via Secrets Manager
resource "aws_db_instance" "example" {
  allocated_storage             = 20
  db_name                       = "exampledb"
  engine                        = "mysql"
  engine_version                = "8.0"
  instance_class                = "db.t3.micro"
  manage_master_user_password   = true
  master_user_secret_kms_key_id = aws_kms_key.example.key_id
  username                      = "admin"
  parameter_group_name          = "default.mysql8.0"

  # Optional configurations
  storage_encrypted = true
  tags = {
    Name = "example-db"
  }
}