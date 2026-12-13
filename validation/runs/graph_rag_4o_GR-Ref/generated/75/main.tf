provider "aws" {
  region = "us-east-1"
}

# IAM Role for Kendra Index
resource "aws_iam_role" "kendra_index_role" {
  name = "kendra-index-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "kendra.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

# IAM Role Policy for Kendra Index
resource "aws_iam_role_policy" "kendra_index_policy" {
  name   = "kendra-index-policy"
  role   = aws_iam_role.kendra_index_role.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = [
          "cloudwatch:PutMetricData",
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "s3:GetObject",
          "s3:ListBucket"
        ]
        Resource = "*"
      }
    ]
  })
}

# Kendra Index
resource "aws_kendra_index" "example" {
  name        = "example-index"
  description = "An example Kendra index"
  edition     = "DEVELOPER_EDITION"
  role_arn    = aws_iam_role.kendra_index_role.arn

  tags = {
    Environment = "Test"
  }
}

# IAM Role for Kendra Data Source
resource "aws_iam_role" "kendra_data_source_role" {
  name = "kendra-data-source-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "kendra.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

# IAM Role Policy for Kendra Data Source
resource "aws_iam_role_policy" "kendra_data_source_policy" {
  name   = "kendra-data-source-policy"
  role   = aws_iam_role.kendra_data_source_role.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = [
          "s3:GetObject",
          "s3:ListBucket"
        ]
        Resource = "*"
      }
    ]
  })
}

# Kendra Data Source with URL Exclusion and Inclusion Patterns
resource "aws_kendra_data_source" "example" {
  index_id   = aws_kendra_index.example.id
  name       = "example-data-source"
  type       = "WEB_CRAWLER"
  role_arn   = aws_iam_role.kendra_data_source_role.arn
  description = "A Kendra data source with URL patterns"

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

  tags = {
    Environment = "Test"
  }
}