provider "aws" {
  region = "us-east-1"
}

resource "aws_dynamodb_table" "example_table" {
  name           = "ExampleTable"
  billing_mode   = "PAY_PER_REQUEST" # On-demand billing mode
  hash_key       = "PrimaryKey"      # Define the primary key attribute
  range_key      = "SortKey"         # Define the sort key attribute (optional)

  attribute {
    name = "PrimaryKey"
    type = "S" # String type
  }

  attribute {
    name = "SortKey"
    type = "N" # Number type
  }

  ttl {
    attribute_name = "TimeToLive"
    enabled        = true
  }

  global_secondary_index {
    name               = "SecondaryIndex"
    hash_key           = "SortKey"
    projection_type    = "ALL"
  }

  tags = {
    Environment = "production"
    Name        = "example-dynamodb-table"
  }
}