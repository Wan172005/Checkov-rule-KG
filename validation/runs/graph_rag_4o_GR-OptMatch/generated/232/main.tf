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
  }

  tags = {
    Name        = "EncryptedTable"
    Environment = "production"
  }
}