provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

resource "aws_dynamodb_table" "example" {
  name           = "example-dynamodb-table"
  read_capacity  = 10
  write_capacity = 10
  hash_key       = "exampleHashKey"

  attribute {
    name = "exampleHashKey"
    type = "S" # String type for the hash key
  }

  tags = {
    Environment = "Production"
    Name        = "ExampleDynamoDBTable"
  }
}