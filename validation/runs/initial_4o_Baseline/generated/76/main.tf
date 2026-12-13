provider "aws" {
  region = "us-west-2"
}

resource "aws_kendra_index" "example" {
  name     = "example-kendra-index"
  role_arn = aws_iam_role.kendra_role.arn
  description = "An example Kendra Index"

  document_metadata_configuration {
    name     = "example-metadata"
    type     = "STRING_ARRAY"
    key      = "exampleKey"
  }
}

resource "aws_iam_role" "kendra_role" {
  name               = "kendra-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = {
          Service = "kendra.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy" "kendra_policy" {
  name   = "kendra-policy"
  role   = aws_iam_role.kendra_role.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action   = [
          "s3:GetObject",
          "s3:ListBucket"
        ]
        Effect   = "Allow"
        Resource = "*"
      }
    ]
  })
}