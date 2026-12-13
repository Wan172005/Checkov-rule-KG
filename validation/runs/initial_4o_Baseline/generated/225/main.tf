provider "aws" {
  region = "us-east-1"
}

resource "aws_dynamodb_table" "example" {
  name             = "example_table"
  billing_mode     = "PROVISIONED"
  read_capacity    = 10
  write_capacity   = 10

  attribute {
    name = "id"
    type = "S"
  }

  hash_key = "id"
}