provider "aws" {
  region = "us-east-1"
}

resource "aws_dynamodb_table" "custom_table" {
  name           = "custom-dynamodb-table"
  read_capacity  = 20
  write_capacity = 20
  hash_key       = "exampleHashKey"
  billing_mode   = "PROVISIONED"

  attribute {
    name = "exampleHashKey"
    type = "S"
  }

  tags = {
    Environment = "Production"
    Name        = "CustomDynamoDBTable"
  }
}