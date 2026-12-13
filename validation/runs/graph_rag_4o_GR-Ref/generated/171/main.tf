provider "aws" {
  region = "us-east-1"
}

resource "aws_dynamodb_table" "on_demand_table" {
  name           = "OnDemandTable"
  billing_mode   = "PAY_PER_REQUEST" # Enables on-demand capacity mode
  hash_key       = "PrimaryKey"

  attribute {
    name = "PrimaryKey"
    type = "S" # String type for the primary key
  }

  ttl {
    attribute_name = "TimeToLive"
    enabled        = true
  }

  tags = {
    Name        = "on-demand-dynamodb-table"
    Environment = "production"
  }
}