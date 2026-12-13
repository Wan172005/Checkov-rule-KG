provider "aws" {
  region = "us-east-1"
}

# Create an IAM role for Kendra Data Source
resource "aws_iam_role" "kendra_data_source_role" {
  name = "kendra_data_source_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "kendra.amazonaws.com"
        }
      }
    ]
  })
}

# Attach a policy to the IAM role
resource "aws_iam_role_policy" "kendra_data_source_policy" {
  name   = "kendra_data_source_policy"
  role   = aws_iam_role.kendra_data_source_role.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "s3:GetObject",
          "s3:ListBucket",
          "s3:GetBucketLocation"
        ]
        Effect   = "Allow"
        Resource = "*"
      }
    ]
  })
}

# Create a Kendra Index (placeholder for index_id)
resource "aws_kendra_index" "example" {
  name        = "example-index"
  role_arn    = aws_iam_role.kendra_data_source_role.arn
  description = "Example Kendra Index"
  edition     = "DEVELOPER_EDITION"
}

# Create the Kendra Data Source with URL Exclusion and Inclusion Patterns
resource "aws_kendra_data_source" "web_crawler" {
  index_id      = aws_kendra_index.example.id
  name          = "web-crawler-data-source"
  type          = "WEB_CRAWLER"
  description   = "A web crawler data source with URL patterns"
  language_code = "en"
  role_arn      = aws_iam_role.kendra_data_source_role.arn

  configuration {
    web_crawler_configuration {
      url_exclusion_patterns = [
        "https://example.com/exclude/*",
        "https://example.com/private/*"
      ]
      url_inclusion_patterns = [
        "https://example.com/include/*",
        "https://example.com/public/*"
      ]
    }
  }

  tags = {
    Environment = "Development"
    Project     = "Kendra"
  }
}