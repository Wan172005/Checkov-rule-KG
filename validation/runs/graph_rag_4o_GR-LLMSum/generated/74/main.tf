provider "aws" {
  region = "us-east-1"
}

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

resource "aws_iam_policy" "kendra_data_source_policy" {
  name = "kendra-data-source-policy"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "s3:GetObject",
          "s3:ListBucket",
          "s3:GetBucketLocation"
        ]
        Effect = "Allow"
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "kendra_data_source_attachment" {
  role       = aws_iam_role.kendra_data_source_role.name
  policy_arn = aws_iam_policy.kendra_data_source_policy.arn
}

resource "aws_kendra_index" "example" {
  name        = "example-index"
  role_arn    = aws_iam_role.kendra_data_source_role.arn
  description = "Example Kendra index"
}

resource "aws_kendra_data_source" "example" {
  index_id      = aws_kendra_index.example.id
  name          = "example-data-source"
  type          = "WEB_CRAWLER"
  role_arn      = aws_iam_role.kendra_data_source_role.arn
  description   = "Kendra data source with web crawler configuration"
  language_code = "en"

  web_crawler_configuration {
    crawl_depth                          = 3
    max_content_size_per_page_in_mega_bytes = 50
    max_links_per_page                   = 100
    max_urls_per_minute_crawl_rate       = 10

    url_inclusion_patterns = [
      "https://example.com/*"
    ]

    url_exclusion_patterns = [
      "https://example.com/private/*"
    ]
  }

  tags = {
    Environment = "Production"
    Project     = "Kendra"
  }
}