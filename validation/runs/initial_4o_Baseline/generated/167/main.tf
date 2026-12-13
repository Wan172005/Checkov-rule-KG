provider "aws" {
  region = "us-west-2"
}

resource "aws_dynamodb_table" "main_table" {
  name         = "global-table"
  billing_mode = "PAY_PER_REQUEST"

  attribute {
    name = "id"
    type = "S"
  }

  hash_key = "id"

  replica {
    region_name = "us-east-1"
  }

  replica {
    region_name = "eu-west-1"
  }
}

output "table_name" {
  value = aws_dynamodb_table.main_table.name
}