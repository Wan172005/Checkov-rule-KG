# Provider Configuration
provider "aws" {
  region = "us-east-1"
}

# Generate a random password for the RDS instance
resource "random_password" "rds_password" {
  length           = 16
  special          = true
  override_special = "_%@"
}

# Generate a random identifier for the RDS instance
resource "random_pet" "rds_identifier" {
  length = 2
}

# Create a KMS key for encryption
resource "aws_kms_key" "rds_encryption_key" {
  description             = "KMS key for RDS instance encryption"
  enable_key_rotation     = true
  deletion_window_in_days = 30
}

# Create an RDS instance
resource "aws_db_instance" "example" {
  identifier              = random_pet.rds_identifier.id
  allocated_storage       = 20
  instance_class          = "db.t3.micro"
  engine                  = "mysql"
  engine_version          = "8.0.28"
  username                = "admin"
  password                = random_password.rds_password.result
  storage_encrypted       = true
  kms_key_id              = aws_kms_key.rds_encryption_key.arn
  publicly_accessible     = false
  skip_final_snapshot     = true
  apply_immediately       = true

  tags = {
    Name = "RDSInstance"
  }
}