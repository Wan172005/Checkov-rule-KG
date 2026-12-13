provider "aws" {
  region = "us-east-1"
}

resource "aws_dynamodb_table" "example" {
  name           = "example-table"
  billing_mode   = "PAY_PER_REQUEST" # On-demand capacity mode
  hash_key       = "id"

  attribute {
    name = "id"
    type = "S" # String type
  }

  point_in_time_recovery {
    enabled = true
  }

  tags = {
    Environment = "Production"
    Project     = "ExampleProject"
  }
}