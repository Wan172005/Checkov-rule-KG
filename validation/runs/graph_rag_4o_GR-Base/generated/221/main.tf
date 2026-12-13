provider "aws" {
  region = "us-east-1"
}

resource "aws_dynamodb_table" "user_activity" {
  name           = "UserActivity"
  billing_mode   = "PROVISIONED"
  read_capacity  = 5
  write_capacity = 5
  hash_key       = "UserId"
  range_key      = "ActivityDate"

  attribute {
    name = "UserId"
    type = "S"
  }

  attribute {
    name = "ActivityDate"
    type = "S"
  }

  ttl {
    attribute_name = "ExpirationTime"
    enabled        = true
  }

  tags = {
    Name        = "user-activity-table"
    Environment = "production"
  }
}