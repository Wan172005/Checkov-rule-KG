terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "example_bucket" {
  bucket = "example-website-bucket-12345"
  acl    = "public-read"

  tags = {
    Name        = "ExampleWebsiteBucket"
    Environment = "Production"
  }
}

resource "aws_s3_bucket_website_configuration" "example_website" {
  bucket = aws_s3_bucket.example_bucket.id

  index_document {
    suffix = "index.html"
  }

  error_document {
    key = "error.html"
  }
}

output "website_endpoint" {
  value = aws_s3_bucket_website_configuration.example_website.website_endpoint
}

output "website_domain" {
  value = aws_s3_bucket_website_configuration.example_website.website_domain
}