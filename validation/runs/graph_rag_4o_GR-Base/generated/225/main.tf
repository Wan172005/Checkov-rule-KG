provider "aws" {
  region = "us-east-1"
}

resource "aws_dynamodb_table" "example_dynamodb_table" {
  name           = "example-dynamodb-table"
  billing_mode   = "PROVISIONED"
  read_capacity  = 10
  write_capacity = 10
  hash_key       = "PrimaryKey"

  attribute {
    name = "PrimaryKey"
    type = "S"
  }

  tags = {
    Name        = "example-dynamodb-table"
    Environment = "development"
  }
}