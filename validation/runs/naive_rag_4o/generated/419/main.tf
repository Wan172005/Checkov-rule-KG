provider "aws" {
  region = "us-east-1"
}

# Create a KMS Key for encrypting the Secrets Manager secret
resource "aws_kms_key" "example" {
  description = "KMS Key for encrypting RDS master password in Secrets Manager"
}

# Create an IAM role for RDS to access Secrets Manager
resource "aws_iam_role" "rds_secrets_manager_role" {
  name = "rds-secrets-manager-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = {
          Service = "rds.amazonaws.com"
        }
      }
    ]
  })
}

# Attach a policy to the IAM role to allow access to Secrets Manager
resource "aws_iam_role_policy" "rds_secrets_manager_policy" {
  name   = "rds-secrets-manager-policy"
  role   = aws_iam_role.rds_secrets_manager_role.name
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action   = [
          "secretsmanager:GetSecretValue",
          "secretsmanager:DescribeSecret",
          "kms:Decrypt"
        ]
        Effect   = "Allow"
        Resource = "*"
      }
    ]
  })
}

# Create the RDS database instance with Secrets Manager integration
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

  # Associate the IAM role with the RDS instance
  iam_database_authentication_enabled = true
  depends_on = [aws_iam_role.rds_secrets_manager_role]
}

# Output the RDS instance endpoint
output "rds_endpoint" {
  value = aws_db_instance.example.address
}