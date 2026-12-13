provider "aws" {
  region = "us-east-1"
}

resource "aws_dynamodb_table" "example_table" {
  name           = "ExampleTable"
  billing_mode   = "PAY_PER_REQUEST" # On-demand billing mode
  hash_key       = "PrimaryKey"
  range_key      = "SortKey"
  stream_enabled = true
  stream_view_type = "NEW_AND_OLD_IMAGES"

  attribute {
    name = "PrimaryKey"
    type = "S" # String type
  }

  attribute {
    name = "SortKey"
    type = "N" # Number type
  }

  tags = {
    Environment = "Development"
    Project     = "DynamoDBExample"
  }
}

resource "aws_dynamodb_contributor_insights" "example_insights" {
  table_name = aws_dynamodb_table.example_table.name
}