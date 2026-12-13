# Provider configuration
provider "aws" {
  region = "us-east-1" # Specify the desired AWS region
}

# DynamoDB Table
resource "aws_dynamodb_table" "example_table" {
  name         = "ExampleTableName"
  hash_key     = "id"
  billing_mode = "PAY_PER_REQUEST" # On-demand billing mode

  attribute {
    name = "id"
    type = "S" # String type for the hash key
  }

  tags = {
    Environment = "Production"
    Name        = "ExampleTableName"
  }
}

# Enable Contributor Insights
resource "aws_dynamodb_contributor_insights" "example" {
  table_name = aws_dynamodb_table.example_table.name
}