provider "aws" {
  region = "us-east-1"
}

resource "aws_dynamodb_table" "example_table" {
  name           = "ExampleTable"
  billing_mode   = "PAY_PER_REQUEST"
  hash_key       = "PrimaryKey"
  range_key      = "SortKey"

  attribute {
    name = "PrimaryKey"
    type = "S"
  }

  attribute {
    name = "SortKey"
    type = "N"
  }

  ttl {
    attribute_name = "TimeToLive"
    enabled        = true
  }

  tags = {
    Environment = "production"
    Name        = "example-dynamodb-table"
  }
}