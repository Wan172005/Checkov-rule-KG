provider "aws" {
  region = "us-west-2"
}

resource "aws_dynamodb_table" "example" {
  name             = "ExampleTable"
  hash_key         = "PrimaryKey"
  billing_mode     = "PAY_PER_REQUEST"
  stream_enabled   = false

  attribute {
    name = "PrimaryKey"
    type = "S"
  }

  tags = {
    Environment = "Development"
    Project     = "DynamoDBExample"
  }
}

resource "aws_dynamodb_table_item" "example_item" {
  table_name = aws_dynamodb_table.example.name
  hash_key   = "PrimaryKey"

  item = jsonencode({
    PrimaryKey = "Item1"
    Attribute1 = "Value1"
    Attribute2 = "Value2"
  })
}