provider "aws" {
  region = "us-east-1"
}

# IAM Role for Kendra Data Source
resource "aws_iam_role" "kendra_data_source_role" {
  name = "kendra-data-source-role"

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

# IAM Policy for Kendra Data Source Role
resource "aws_iam_policy" "kendra_data_source_policy" {
  name        = "kendra-data-source-policy"
  description = "Policy for Kendra data source to access web crawler resources"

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

# Attach Policy to Role
resource "aws_iam_role_policy_attachment" "kendra_data_source_role_attachment" {
  role       = aws_iam_role.kendra_data_source_role.name
  policy_arn = aws_iam_policy.kendra_data_source_policy.arn
}

# Kendra Data Source
resource "aws_kendra_data_source" "web_crawler" {
  index_id      = "example-index-id" # Replace with your Kendra index ID
  name          = "web-crawler-data-source"
  type          = "WEB_CRAWLER"
  description   = "A web crawler data source for Kendra"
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
    Environment = "Production"
    Project     = "Kendra"
  }
}