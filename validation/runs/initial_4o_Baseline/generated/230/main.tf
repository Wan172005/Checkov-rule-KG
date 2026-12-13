provider "aws" {
  region = "us-east-1"
}

resource "aws_dynamodb_table" "example" {
  name         = "example_table"
  billing_mode = "PAY_PER_REQUEST"

  attribute {
    name = "id"
    type = "S"
  }

  attribute {
    name = "ttl"
    type = "N"
  }

  hash_key = "id"

  ttl {
    attribute_name = "ttl"
    enabled        = true
  }

  tags = {
    Name = "example_table"
  }
}