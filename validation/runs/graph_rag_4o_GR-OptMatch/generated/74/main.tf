provider "aws" {
  region = "us-east-1"
}

# IAM Role for Kendra Data Source
resource "aws_iam_role" "kendra_data_source_role" {
  name = "kendra_data_source_role"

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
  name        = "kendra_data_source_policy"
  description = "Policy for Kendra Data Source to access required resources"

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

resource "aws_iam_role_policy_attachment" "kendra_data_source_attachment" {
  role       = aws_iam_role.kendra_data_source_role.name
  policy_arn = aws_iam_policy.kendra_data_source_policy.arn
}

# Kendra Data Source
resource "aws_kendra_data_source" "web_crawler" {
  index_id      = var.kendra_index_id
  name          = "web-crawler-data-source"
  type          = "WEB_CRAWLER"
  description   = "A Kendra data source for web crawling with proxy configuration"
  language_code = "en"
  role_arn      = aws_iam_role.kendra_data_source_role.arn

  web_crawler_configuration {
    crawl_depth                     = 3
    max_urls_per_minute_crawl_rate  = 100
    max_content_size_per_page_in_mega_bytes = 50

    # Example inclusion and exclusion patterns
    url_inclusion_patterns = ["https://example.com/*"]
    url_exclusion_patterns = ["https://example.com/private/*"]
  }

  tags = {
    Environment = "Production"
    Project     = "Kendra"
  }
}

# Variables
variable "kendra_index_id" {
  description = "The ID of the Kendra index"
  type        = string
  default     = "example-index-id" # Replace with your actual index ID
}