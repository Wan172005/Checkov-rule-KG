provider "aws" {
  region = "us-west-1"
}

resource "aws_dynamodb_table" "my_table" {
  name           = "my_table"
  billing_mode   = "PAY_PER_REQUEST"
  hash_key       = "id"

  attribute {
    name = "id"
    type = "S"
  }

  replicas {
    region_name = "us-west-2"
  }

  tags = {
    Environment = "Production"
  }
}