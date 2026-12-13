provider "aws" {
  region = "us-west-2"
}

resource "aws_dynamodb_table" "example_table" {
  name         = "ExampleTableName"
  billing_mode = "PAY_PER_REQUEST"
  attribute {
    name = "id"
    type = "S"
  }
}

resource "aws_dynamodb_table_contributor_insights" "example_insights" {
  table_name = aws_dynamodb_table.example_table.name
  enabled    = true
}