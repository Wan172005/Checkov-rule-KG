provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "kendra_data_source_role" {
  name = "kendra-data-source-role"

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

resource "aws_iam_policy" "kendra_data_source_policy" {
  name        = "kendra-data-source-policy"
  description = "Policy for Kendra Data Source to access repository"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "s3:GetObject",
          "s3:ListBucket"
        ]
        Effect   = "Allow"
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "kendra_data_source_policy_attachment" {
  role       = aws_iam_role.kendra_data_source_role.name
  policy_arn = aws_iam_policy.kendra_data_source_policy.arn
}

resource "aws_kendra_index" "example" {
  name        = "example-kendra-index"
  description = "Example Kendra index for data source"
  role_arn    = aws_iam_role.kendra_data_source_role.arn
}

resource "aws_kendra_data_source" "example" {
  index_id      = aws_kendra_index.example.id
  name          = "example-data-source"
  description   = "Data source with URL inclusion and exclusion patterns"
  language_code = "en"
  type          = "CUSTOM"
  role_arn      = aws_iam_role.kendra_data_source_role.arn

  configuration {
    s3_configuration {
      bucket_name = "example-bucket"

      inclusion_patterns = [
        "documents/*",
        "reports/*"
      ]

      exclusion_patterns = [
        "documents/private/*",
        "reports/drafts/*"
      ]
    }
  }

  tags = {
    "Environment" = "Production"
    "Project"     = "KendraDataSource"
  }
}