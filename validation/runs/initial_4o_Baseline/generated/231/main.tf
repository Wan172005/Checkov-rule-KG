provider "aws" {
  region = "us-west-2"
}

resource "aws_dynamodb_table" "example" {
  name         = "example-table"
  billing_mode = "PAY_PER_REQUEST"

  attribute {
    name = "id"
    type = "S"
  }

  hash_key = "id"

  server_side_encryption {
    enabled     = true
    kms_key_arn = aws_kms_key.dynamodb_kms_key.arn
  }
}

resource "aws_kms_key" "dynamodb_kms_key" {
  description = "KMS key for DynamoDB server-side encryption"
}