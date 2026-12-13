provider "aws" {
  region = "us-west-2"
}

resource "aws_dynamodb_table" "encrypted_table" {
  name           = "EncryptedTable"
  billing_mode   = "PROVISIONED"
  read_capacity  = 10
  write_capacity = 10
  hash_key       = "PartitionKey"
  range_key      = "SortKey"

  attribute {
    name = "PartitionKey"
    type = "S"
  }

  attribute {
    name = "SortKey"
    type = "S"
  }

  # Data encryption at rest is enabled by default for DynamoDB tables
  # No additional configuration is required for AWS-managed encryption keys

  tags = {
    Name        = "EncryptedTable"
    Environment = "production"
  }
}