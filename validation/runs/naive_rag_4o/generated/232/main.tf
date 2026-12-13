provider "aws" {
  region = "us-east-1"
}

resource "aws_dynamodb_table" "example" {
  name           = "encrypted-dynamodb-table"
  read_capacity  = 5
  write_capacity = 5
  hash_key       = "exampleHashKey"

  attribute {
    name = "exampleHashKey"
    type = "S"
  }

  server_side_encryption {
    enabled = true
  }

  tags = {
    Environment = "Production"
    Project     = "DynamoDBEncryption"
  }
}