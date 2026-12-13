provider "aws" {
  region = "us-east-1"
}

resource "aws_dynamodb_table" "user_data_table" {
  name           = "UserData"
  billing_mode   = "PROVISIONED"
  read_capacity  = 5
  write_capacity = 5
  hash_key       = "UserId"

  attribute {
    name = "UserId"
    type = "S"
  }

  ttl {
    attribute_name = "TimeToExist"
    enabled        = true
  }

  tags = {
    Name        = "UserDataTable"
    Environment = "production"
  }
}