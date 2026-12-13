provider "aws" {
  region = "us-east-2"
}

resource "aws_dynamodb_table" "example" {
  name         = "example-table"
  billing_mode = "PAY_PER_REQUEST"

  attribute {
    name = "id"
    type = "S"
  }

  global_secondary_index {
    name               = "example-index"
    hash_key           = "id"
    projection_type    = "ALL"
    provisioned_throughput {
      read_capacity  = 5
      write_capacity = 5
    }
  }

  depends_on = [aws_iam_role.dynamodb_role]
}

resource "aws_iam_role" "dynamodb_role" {
  name               = "dynamodb_role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Principal = {
        Service = "dynamodb.amazonaws.com"
      }
      Effect    = "Allow"
      Sid       = "
    }]
  })
}

resource "aws_dynamodb_table_replica" "example_replica" {
  table_id = aws_dynamodb_table.example.id
  region   = "us-west-2"
}

output "table_name" {
  value = aws_dynamodb_table.example.name
}