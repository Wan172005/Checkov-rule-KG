provider "aws" {
  region = "us-west-2"
}

# Create a KMS Key for encryption
resource "aws_kms_key" "dynamodb_encryption_key" {
  description             = "KMS key for DynamoDB table encryption"
  enable_key_rotation     = true
  deletion_window_in_days = 30

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "Enable IAM User Permissions"
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"
        }
        Action   = "kms:*"
        Resource = "*"
      }
    ]
  })
}

# Create a DynamoDB Table with encryption at rest enabled
resource "aws_dynamodb_table" "encrypted_table" {
  name           = "EncryptedDynamoDBTable"
  billing_mode   = "PAY_PER_REQUEST"
  hash_key       = "PartitionKey"

  attribute {
    name = "PartitionKey"
    type = "S"
  }

  server_side_encryption {
    enabled     = true
    kms_key_arn = aws_kms_key.dynamodb_encryption_key.arn
  }

  tags = {
    Name        = "EncryptedDynamoDBTable"
    Environment = "production"
  }
}

# Data source to retrieve AWS account information
data "aws_caller_identity" "current" {}