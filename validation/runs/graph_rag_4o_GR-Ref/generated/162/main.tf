provider "aws" {
  region = "us-east-1"
}

# Create a DynamoDB table
resource "aws_dynamodb_table" "example_table" {
  name           = "example_table"
  billing_mode   = "PAY_PER_REQUEST"
  hash_key       = "id"
  stream_enabled = true
  stream_view_type = "NEW_AND_OLD_IMAGES"

  attribute {
    name = "id"
    type = "S"
  }

  tags = {
    Environment = "production"
    Name        = "example_table"
  }
}

# Enable Contributor Insights for the DynamoDB table
resource "aws_dynamodb_contributor_insights" "example_insights" {
  table_name = aws_dynamodb_table.example_table.name

  timeouts {
    create = "10m"
    delete = "10m"
  }
}