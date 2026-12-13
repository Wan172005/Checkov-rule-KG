provider "aws" {
  region = "us-west-2"
}

resource "aws_dynamodb_table" "example" {
  name             = "PointInTimeRecoveryTable"
  billing_mode     = "PAY_PER_REQUEST"
  hash_key         = "UserId"
  range_key        = "OrderId"
  stream_enabled   = true
  stream_view_type = "NEW_AND_OLD_IMAGES"

  attribute {
    name = "UserId"
    type = "S"
  }

  attribute {
    name = "OrderId"
    type = "S"
  }

  attribute {
    name = "OrderDate"
    type = "S"
  }

  ttl {
    attribute_name = "TimeToExist"
    enabled        = true
  }

  global_secondary_index {
    name               = "OrderDateIndex"
    hash_key           = "OrderDate"
    range_key          = "OrderId"
    projection_type    = "ALL"
  }

  point_in_time_recovery {
    enabled = true
  }

  tags = {
    Name        = "PointInTimeRecoveryTable"
    Environment = "production"
  }
}