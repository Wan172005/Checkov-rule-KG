provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

resource "aws_dynamodb_table" "custom_dynamodb_table" {
  name           = "CustomTable"
  billing_mode   = "PROVISIONED"
  read_capacity  = 20
  write_capacity = 20
  hash_key       = "PrimaryKey"

  attribute {
    name = "PrimaryKey"
    type = "S" # String type for the hash key
  }

  tags = {
    Name        = "CustomDynamoDBTable"
    Environment = "production"
  }
}