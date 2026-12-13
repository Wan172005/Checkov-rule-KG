provider "aws" {
  region = "us-east-1"
}

resource "aws_dynamodb_table" "example_table" {
  name           = "ExampleTableName"
  billing_mode   = "PROVISIONED"
  read_capacity  = 5
  write_capacity = 5
  hash_key       = "PrimaryKey"

  attribute {
    name = "PrimaryKey"
    type = "S"
  }

  tags = {
    Name        = "example-table"
    Environment = "development"
  }
}

resource "aws_dynamodb_contributor_insights" "example_insights" {
  table_name = aws_dynamodb_table.example_table.name
}