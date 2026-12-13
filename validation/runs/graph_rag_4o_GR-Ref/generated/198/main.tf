provider "aws" {
  region = "us-east-1"
}

resource "aws_dynamodb_table" "example_table" {
  name             = "ExampleTableName"
  hash_key         = "TestTableHashKey"
  billing_mode     = "PAY_PER_REQUEST"
  stream_enabled   = true
  stream_view_type = "NEW_AND_OLD_IMAGES"

  attribute {
    name = "TestTableHashKey"
    type = "S"
  }

  tags = {
    Environment = "Production"
    Owner       = "TerraformUser"
  }
}

resource "aws_dynamodb_contributor_insights" "example_insights" {
  table_name = aws_dynamodb_table.example_table.name
}