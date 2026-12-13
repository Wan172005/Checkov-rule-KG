provider "aws" {
  region = "us-west-2"
}

resource "aws_kendra_data_source" "example" {
  name         = "example-kendra-data-source"
  index_id     = "your-index-id"

  type         = "S3"

  configuration {
    s3_configuration {
      bucket_arn = "arn:aws:s3:::your-bucket-name"

      inclusion_prefixes = ["prefix/"]

      data_source_sync_role_arn = aws_iam_role.kendra_role.arn
    }
  }

  schedule = "AT_ONCE"

  tags = {
    Name = "example-kendra-data-source"
  }

  depends_on = [aws_iam_role.kendra_role]
}

resource "aws_iam_role" "kendra_role" {
  name = "kendra-data-source-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Principal = {
          Service = "kendra.amazonaws.com"
        }
        Effect    = "Allow"
        Sid       = "
      },
    ]
  })
}

resource "aws_iam_policy" "kendra_policy" {
  name        = "kendra-data-source-policy"
  description = "Policy for Kendra Data Source"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action   = [
          "s3:GetObject",
          "s3:ListBucket",
        ]
        Resource = [
          "arn:aws:s3:::your-bucket-name",
          "arn:aws:s3:::your-bucket-name/prefix/*"
        ]
        Effect   = "Allow"
      },
      {
        Action   = "kendra:BatchPutDocument"
        Resource = "*"
        Effect   = "Allow"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "kendra_attachment" {
  policy_arn = aws_iam_policy.kendra_policy.arn
  role       = aws_iam_role.kendra_role.name
}