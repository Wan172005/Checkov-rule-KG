provider "aws" {
  region = "us-east-1"
}

resource "aws_dynamodb_table" "on_demand_table" {
  name         = "OnDemandTable"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "PartitionKey"

  attribute {
    name = "PartitionKey"
    type = "S"
  }

  tags = {
    Name        = "on-demand-dynamodb-table"
    Environment = "production"
  }
}