provider "aws" {
  region = "us-east-1"
}

resource "aws_dynamodb_table" "example" {
  name           = "example-dynamodb-table"
  billing_mode   = "PROVISIONED"
  read_capacity  = 5
  write_capacity = 5
  hash_key       = "UserId"
  range_key      = "OrderId"

  attribute {
    name = "UserId"
    type = "S" # String type
  }

  attribute {
    name = "OrderId"
    type = "S" # String type
  }

  tags = {
    Environment = "development"
    Project     = "example-project"
  }
}