provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "my_website_bucket" {
  bucket = "my-website-bucket"

  tags = {
    Name        = "My Website Bucket"
    Environment = "Production"
  }
}

resource "aws_s3_bucket_website_configuration" "my_website_config" {
  bucket = aws_s3_bucket.my_website_bucket.id

  index_document {
    suffix = "index.html"
  }

  error_document {
    key = "error.html"
  }

  routing_rule {
    condition {
      key_prefix_equals = "docs/"
    }
    redirect {
      replace_key_prefix_with = "documents/"
    }
  }
}