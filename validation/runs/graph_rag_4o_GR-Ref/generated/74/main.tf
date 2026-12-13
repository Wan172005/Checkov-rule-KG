provider "aws" {
  region = "us-east-1"
}

# IAM Role for Kendra Index
resource "aws_iam_role" "kendra_index_role" {
  name = "kendra_index_role"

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

  # Attach necessary policies for CloudWatch logs and metrics
  managed_policy_arns = [
    "arn:aws:iam::aws:policy/service-role/AmazonKendraFullAccess",
    "arn:aws:iam::aws:policy/CloudWatchLogsFullAccess"
  ]
}

# Kendra Index
resource "aws_kendra_index" "example" {
  name     = "example-index"
  role_arn = aws_iam_role.kendra_index_role.arn

  tags = {
    Environment = "Production"
  }
}

# Kendra Data Source with Proxy Configuration
resource "aws_kendra_data_source" "example" {
  index_id      = aws_kendra_index.example.id
  name          = "example-data-source"
  type          = "WEBCRAWLER"
  description   = "Kendra data source with proxy configuration"
  language_code = "en"

  configuration {
    web_crawler_configuration {
      crawl_depth = 3

      # Proxy-related settings (example placeholders)
      url_exclusion_patterns = ["https://example.com/exclude/*"]
      url_inclusion_patterns = ["https://example.com/include/*"]
    }
  }

  tags = {
    Environment = "Production"
  }
}