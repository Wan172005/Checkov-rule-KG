provider "aws" {
  region = "us-east-1"
}

resource "aws_kms_key" "default" {
  description = "Default KMS Key for RDS"
}

resource "aws_db_subnet_group" "default" {
  name       = "my-db-subnet-group"
  subnet_ids = ["subnet-12345678", "subnet-87654321"]  # Replace with your subnet IDs

  tags = {
    Name = "My DB Subnet Group"
  }
}

resource "aws_secretsmanager_secret" "db_master_password" {
  name        = "my_db_master_password"
  description = "Managed master password for the RDS database instance"
}

resource "aws_rds_cluster" "example" {
  cluster_identifier         = "my-db-cluster"
  engine                    = "aurora-mysql"
  master_password_secret_id  = aws_secretsmanager_secret.db_master_password.id
  master_username            = "admin"
  database_name              = "mydatabase"
  skip_final_snapshot        = true
  db_subnet_group_name       = aws_db_subnet_group.default.name
  vpc_security_group_ids     = ["sg-12345678"]  # Replace with your security group ID
}

resource "aws_secretsmanager_secret_version" "db_master_password_version" {
  secret_id     = aws_secretsmanager_secret.db_master_password.id
  secret_string = jsonencode({
    password = "MySuperSecretPassword123!"  # Replace with your password
  })
}