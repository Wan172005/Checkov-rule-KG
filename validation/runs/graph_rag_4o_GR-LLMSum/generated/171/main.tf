provider "aws" {
  region = "us-east-1"
}

resource "aws_dynamodb_table" "on_demand_table" {
  name         = "OnDemandTable"
  billing_mode = "PAY_PER_REQUEST" # Enables on-demand capacity mode
  hash_key     = "PrimaryKey"
  range_key    = "SortKey"

  attribute {
    name = "PrimaryKey"
    type = "S" # String type
  }

  attribute {
    name = "SortKey"
    type = "N" # Number type
  }

  tags = {
    Name        = "OnDemandDynamoDBTable"
    Environment = "production"
  }
}