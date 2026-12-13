provider "aws" {
  region = "us-east-1"
}

# Generate a random identifier for the RDS instance
resource "random_pet" "rds_identifier" {
  length    = 2
  separator = "-"
}

# Generate a secure random password for the RDS instance
resource "random_password" "rds_password" {
  length           = 16
  special          = true
  override_special = "!@#$%^&*()-_=+[]{}<>?"
}

# Create a KMS key for RDS encryption
resource "aws_kms_key" "rds_encryption" {
  description = "KMS key for RDS encryption"
}

# Create an RDS instance
resource "aws_db_instance" "rds_instance" {
  allocated_storage       = 20
  backup_retention_period = 7
  db_name                 = "exampledb"
  engine                  = "mysql"
  engine_version          = "8.0"
  identifier              = random_pet.rds_identifier.id
  instance_class          = "db.t3.micro"
  password                = random_password.rds_password.result
  username                = "admin"
  storage_encrypted       = true
  kms_key_id              = aws_kms_key.rds_encryption.arn
  skip_final_snapshot     = true
}