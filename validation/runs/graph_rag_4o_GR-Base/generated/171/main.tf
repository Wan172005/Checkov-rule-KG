provider "aws" {
  region = "us-east-1"
}

resource "aws_dynamodb_table" "on_demand_dynamodb_table" {
  name         = "OnDemandTable"
  billing_mode = "PAY_PER_REQUEST" # On-demand capacity mode
  hash_key     = "PartitionKey"

  attribute {
    name = "PartitionKey"
    type = "S" # String type
  }

  tags = {
    Name        = "on-demand-dynamodb-table"
    Environment = "production"
  }
}