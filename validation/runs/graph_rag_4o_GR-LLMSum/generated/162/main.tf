provider "aws" {
  region = "us-east-1"
}

resource "aws_dynamodb_table" "example_table" {
  name           = "ExampleTableName"
  billing_mode   = "PAY_PER_REQUEST"
  hash_key       = "PartitionKey"

  attribute {
    name = "PartitionKey"
    type = "S"
  }

  tags = {
    Name        = "ExampleTable"
    Environment = "production"
  }
}

resource "aws_dynamodb_contributor_insights" "example_insights" {
  table_name = aws_dynamodb_table.example_table.name

  # Optional: Enable Contributor Insights for a specific index
  index_name = "ExampleIndex"

  timeouts {
    create = "10m"
    delete = "10m"
  }
}