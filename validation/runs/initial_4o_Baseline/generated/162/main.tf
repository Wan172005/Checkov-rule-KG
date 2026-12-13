provider "aws" {
  region = "us-west-2"
}

resource "aws_dynamodb_table" "example_table" {
  name         = "example_table"
  billing_mode = "PAY_PER_REQUEST"

  attribute {
    name = "id"
    type = "S"
  }

  global_secondary_index {
    name            = "example_index"
    hash_key        = "id"
    projection_type = "ALL"
  }
}

resource "aws_iam_role" "dynamodb_contributor_insights_role" {
  name = "dynamodb_contributor_insights_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Principal = {
          Service = "dynamodb.amazonaws.com"
        }
        Effect    = "Allow"
        Sid       = "
      },
    ]
  })
}

resource "aws_dynamodb_contributor_insights" "example_insights" {
  table_name          = aws_dynamodb_table.example_table.name
  contributor_insights_action = "ENABLE"

  role_arn = aws_iam_role.dynamodb_contributor_insights_role.arn
}