provider "aws" {
  region = "us-east-1"
}

resource "aws_dynamodb_table" "custom_table" {
  name           = "CustomTable"
  billing_mode   = "PROVISIONED"
  read_capacity  = 20
  write_capacity = 20
  hash_key       = "PrimaryKey"
  range_key      = "SortKey"

  attribute {
    name = "PrimaryKey"
    type = "S"
  }

  attribute {
    name = "SortKey"
    type = "S"
  }

  tags = {
    Name        = "CustomTable"
    Environment = "production"
  }
}