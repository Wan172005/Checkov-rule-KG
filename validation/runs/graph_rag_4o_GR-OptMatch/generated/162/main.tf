# AWS Provider Configuration
provider "aws" {
  region = "us-west-2"
}

# DynamoDB Table Resource
resource "aws_dynamodb_table" "example_table" {
  name             = "ExampleTableName"
  billing_mode     = "PAY_PER_REQUEST"
  hash_key         = "PrimaryKey"
  stream_enabled   = true
  stream_view_type = "NEW_AND_OLD_IMAGES"

  attribute {
    name = "PrimaryKey"
    type = "S"
  }

  tags = {
    Name        = "example-dynamodb-table"
    Environment = "production"
  }
}

# DynamoDB Contributor Insights Resource
resource "aws_dynamodb_contributor_insights" "example_insights" {
  table_name = aws_dynamodb_table.example_table.name

  # Optional: Enable Contributor Insights for a specific index (if needed)
  # index_name = "ExampleIndexName"

  # Optional: Timeouts block for custom create/delete settings
  timeouts {
    create = "10m"
    delete = "10m"
  }
}