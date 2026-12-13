provider "aws" {
  region = "us-west-2"
}

resource "aws_dynamodb_table" "example" {
  name             = "example-table"
  hash_key         = "id"
  billing_mode     = "PAY_PER_REQUEST"
  stream_enabled   = true
  stream_view_type = "NEW_AND_OLD_IMAGES"

  attribute {
    name = "id"
    type = "S"
  }

  point_in_time_recovery {
    enabled = true
  }

  tags = {
    Environment = "Production"
    Project     = "DynamoDB-PointInTimeRecovery"
  }
}