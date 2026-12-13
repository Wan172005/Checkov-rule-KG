provider "aws" {
  region = "us-east-1"
}

variable "bucket_suffix" {
  default = "test"
}

# CloudGoat Data Storage Bucket
resource "aws_s3_bucket" "cloudgoat_data" {
  bucket = "cloudgoat-data-${var.bucket_suffix}"

  tags = {
    Name        = "CloudGoat Data Storage"
    Environment = "Test"
  }
}

resource "aws_s3_bucket_acl" "cloudgoat_data_acl" {
  bucket = aws_s3_bucket.cloudgoat_data.id
  acl    = "private"
}

resource "aws_s3_bucket_ownership_controls" "cloudgoat_data_ownership" {
  bucket = aws_s3_bucket.cloudgoat_data.id

  rule {
    object_ownership = "ObjectWriter"
  }
}

# Web Data Storage Bucket
resource "aws_s3_bucket" "web_data" {
  bucket = "web-data-${var.bucket_suffix}"

  tags = {
    Name        = "Web Data Storage"
    Environment = "Test"
  }
}

resource "aws_s3_bucket_public_access_block" "web_data_public_access" {
  bucket = aws_s3_bucket.web_data.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_object" "web_data_object" {
  bucket = aws_s3_bucket.web_data.id
  key    = "order_data2.csv"
  source = "path/to/order_data2.csv"
}

resource "aws_s3_bucket_policy" "web_data_policy" {
  bucket = aws_s3_bucket.web_data.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect    = "Allow"
        Action    = "s3:PutObject"
        Resource  = "${aws_s3_bucket.web_data.arn}/*"
        Principal = "*"
      }
    ]
  })
}