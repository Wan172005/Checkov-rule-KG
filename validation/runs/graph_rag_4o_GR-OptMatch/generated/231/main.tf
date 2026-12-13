provider "aws" {
  region = "us-west-2"
}

resource "aws_dynamodb_table" "encrypted_table" {
  name         = "EncryptedDynamoDBTable"
  hash_key     = "PrimaryKey"
  billing_mode = "PAY_PER_REQUEST"

  attribute {
    name = "PrimaryKey"
    type = "S"
  }

  server_side_encryption {
    enabled = true
  }

  tags = {
    Name        = "EncryptedDynamoDBTable"
    Environment = "production"
  }
}