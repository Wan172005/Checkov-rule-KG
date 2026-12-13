provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "kendra_data_source_role" {
  name = "kendra-data-source-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action    = "sts:AssumeRole",
        Effect    = "Allow",
        Principal = {
          Service = "kendra.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_kendra_index" "example" {
  name        = "example-kendra-index"
  description = "An example Kendra index"
  role_arn    = aws_iam_role.kendra_data_source_role.arn
}

resource "aws_kendra_data_source" "example" {
  name        = "example-kendra-data-source"
  index_id    = aws_kendra_index.example.id
  type        = "WEB_CRAWLER"
  role_arn    = aws_iam_role.kendra_data_source_role.arn

  configuration {
    web_crawler_configuration {
      urls {
        seed_url_configuration {
          seed_urls = [
            "https://example.com",
            "https://subdomain.example.com"
          ]
          web_crawl_mode = "SUBDOMAINS"
        }
      }

      url_exclusion_patterns = [
        ".*\\.pdf$",  # Exclude all PDF files
        ".*private.*" # Exclude URLs containing 'private'
      ]

      url_inclusion_patterns = [
        ".*\\.html$", # Include all HTML files
        ".*public.*"  # Include URLs containing 'public'
      ]
    }
  }
}