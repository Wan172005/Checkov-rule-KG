provider "aws" {
  region = "us-east-1"
}

resource "aws_dynamodb_contributor_insights" "example_table_insights" {
  table_name = "ExampleTableName"
}