# Provider Configuration
provider "aws" {
  region = "us-west-2"
}

# DynamoDB Table Resource
resource "aws_dynamodb_table" "example_table" {
  name           = "ExampleTable"
  billing_mode   = "PAY_PER_REQUEST" # On-demand billing mode
  hash_key       = "PrimaryKey"      # Partition key
  range_key      = "SortKey"         # Sort key (optional)

  # Define attributes for the table
  attribute {
    name = "PrimaryKey"
    type = "S" # String type
  }

  attribute {
    name = "SortKey"
    type = "N" # Number type
  }

  # Enable TTL (Time to Live) for the table
  ttl {
    attribute_name = "TimeToLive"
    enabled        = true
  }

  # Tags for the table
  tags = {
    Environment = "Development"
    Project     = "DynamoDBExample"
  }
}