provider "aws" {
  region = "us-east-1"
}

resource "aws_dynamodb_table" "example_table" {
  name           = "ExampleTableName"
  billing_mode   = "PROVISIONED"
  read_capacity  = 5
  write_capacity = 5
  hash_key       = "PartitionKey"

  attribute {
    name = "PartitionKey"
    type = "S"
  }

  tags = {
    Name        = "ExampleTableName"
    Environment = "production"
  }
}

resource "aws_dynamodb_contributor_insights" "example_table_insights" {
  table_name = aws_dynamodb_table.example_table.name
}