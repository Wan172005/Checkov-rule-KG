provider "aws" {
  region = "us-west-2"
}

# Create a Secrets Manager secret to store the master password
resource "aws_secretsmanager_secret" "db_master_password" {
  name        = "rds-master-password"
  description = "Master password for the RDS instance"
}

# Create an RDS instance with managed master password via Secrets Manager
resource "aws_db_instance" "example" {
  allocated_storage                 = 20
  db_name                           = "exampledb"
  engine                            = "mysql"
  engine_version                    = "8.0"
  instance_class                    = "db.t3.micro"
  master_user_secret_kms_key_id     = "alias/aws/secretsmanager" # Default KMS key for Secrets Manager
  manage_master_user_password       = true
  master_user_secret_arn            = aws_secretsmanager_secret.db_master_password.arn
  parameter_group_name              = "default.mysql8.0"
  skip_final_snapshot               = true
  publicly_accessible               = false
  storage_encrypted                 = true
  deletion_protection               = false
  tags = {
    Name = "example-rds-instance"
  }
}

# Output the ARN of the Secrets Manager secret
output "db_master_password_secret_arn" {
  value = aws_secretsmanager_secret.db_master_password.arn
  description = "ARN of the Secrets Manager secret storing the RDS master password"
}