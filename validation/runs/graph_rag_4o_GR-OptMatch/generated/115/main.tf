provider "aws" {
  region = "us-east-1"
}

variable "bucket_suffix" {
  default = "test"
}

resource "aws_s3_bucket" "cloudgoat_bucket" {
  bucket = "cloudgoat-${var.bucket_suffix}"
}

resource "aws_s3_bucket_acl" "cloudgoat_acl" {
  bucket = aws_s3_bucket.cloudgoat_bucket.id
  acl    = "private"
}

resource "aws_s3_bucket_ownership_controls" "cloudgoat_ownership_controls" {
  bucket = aws_s3_bucket.cloudgoat_bucket.id

  rule {
    object_ownership = "ObjectWriter"
  }
}

resource "aws_s3_bucket" "web_data_bucket" {
  bucket = "web-data-${var.bucket_suffix}"
}

resource "aws_s3_bucket_public_access_block" "web_data_public_access_block" {
  bucket = aws_s3_bucket.web_data_bucket.id

  block_public_acls       = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_acl" "web_data_acl" {
  bucket = aws_s3_bucket.web_data_bucket.id
  acl    = "private"
}

resource "aws_s3_bucket_policy" "web_data_bucket_policy" {
  bucket = aws_s3_bucket.web_data_bucket.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect    = "Allow"
        Action    = "s3:PutObject"
        Resource  = "${aws_s3_bucket.web_data_bucket.arn}/*"
        Principal = "*"
      }
    ]
  })
}

resource "aws_s3_bucket_object" "web_data_object" {
  bucket       = aws_s3_bucket.web_data_bucket.id
  key          = "order_data2.csv"
  source       = "path/to/local/order_data2.csv"
  content_type = "text/csv"
}