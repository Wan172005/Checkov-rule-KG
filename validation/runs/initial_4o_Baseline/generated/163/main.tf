provider "aws" {
  region = "us-east-1"
}

resource "aws_dynamodb_table" "example_table_east" {
  name         = "example-table-east"
  billing_mode = "PAY_PER_REQUEST"
  
  attribute {
    name = "id"
    type = "S"
  }
  
  hash_key = "id"
}

provider "aws" {
  region = "us-west-1"
}

resource "aws_dynamodb_table" "example_table_west_1" {
  name         = "example-table-west-1"
  billing_mode = "PAY_PER_REQUEST"
  
  attribute {
    name = "id"
    type = "S"
  }
  
  hash_key = "id"
}

provider "aws" {
  region = "us-west-2"
}

resource "aws_dynamodb_table" "example_table_west_2" {
  name         = "example-table-west-2"
  billing_mode = "PAY_PER_REQUEST"
  
  attribute {
    name = "id"
    type = "S"
  }
  
  hash_key = "id"
}