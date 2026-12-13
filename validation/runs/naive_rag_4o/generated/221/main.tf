provider "aws" {
  region = "us-east-1"
}

resource "aws_dynamodb_table" "example_table" {
  name           = "example-dynamodb-table"
  billing_mode   = "PROVISIONED"
  read_capacity  = 5
  write_capacity = 5
  hash_key       = "exampleHashKey"
  deletion_protection_enabled = true

  attribute {
    name = "exampleHashKey"
    type = "S"
  }

  tags = {
    Environment = "Production"
    Project     = "DynamoDBExample"
  }
}