provider "aws" {
  region = "us-west-2"
}

resource "aws_dynamodb_table" "encrypted_table" {
  name           = "EncryptedTable"
  billing_mode   = "PAY_PER_REQUEST"
  hash_key       = "PrimaryKey"

  attribute {
    name = "PrimaryKey"
    type = "S"
  }

  server_side_encryption {
    enabled = true
    # Uncomment the line below and specify a KMS key ARN if you want to use a custom KMS key
    # kms_key_arn = "arn:aws:kms:us-west-2:123456789012:key/your-kms-key-id"
  }

  tags = {
    Environment = "production"
    Name        = "encrypted-dynamodb-table"
  }
}