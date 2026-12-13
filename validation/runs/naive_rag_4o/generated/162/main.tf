provider "aws" {
  region = "us-east-1"
}

# Create a DynamoDB table with custom settings
resource "aws_dynamodb_table" "example_table" {
  name           = "CustomTable"
  billing_mode   = "PROVISIONED"
  read_capacity  = 5
  write_capacity = 5
  hash_key       = "PrimaryKey"

  attribute {
    name = "PrimaryKey"
    type = "S"
  }

  ttl {
    attribute_name = "TimeToLive"
    enabled        = true
  }

  tags = {
    Environment = "production"
    Name        = "CustomTable"
  }
}

# Enable Contributor Insights for the DynamoDB table
resource "aws_dynamodb_contributor_insights" "example_contributor_insights" {
  table_name = aws_dynamodb_table.example_table.name
}