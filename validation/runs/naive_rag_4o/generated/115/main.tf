provider "aws" {
  region = "us-east-1"
}

variable "bucket_suffix" {
  default = "test"
}

# CloudGoat Data Storage Bucket
resource "aws_s3_bucket" "cloudgoat_data" {
  bucket = "cloudgoat-data-${var.bucket_suffix}"
}

resource "aws_s3_bucket_ownership_controls" "cloudgoat_data" {
  bucket = aws_s3_bucket.cloudgoat_data.id

  rule {
    object_ownership = "ObjectWriter"
  }
}

resource "aws_s3_bucket_acl" "cloudgoat_data" {
  depends_on = [aws_s3_bucket_ownership_controls.cloudgoat_data]

  bucket = aws_s3_bucket.cloudgoat_data.id
  acl    = "private"
}

# Web Data Storage Bucket
resource "aws_s3_bucket" "web_data" {
  bucket = "web-data-${var.bucket_suffix}"
}

resource "aws_s3_bucket_public_access_block" "web_data" {
  bucket = aws_s3_bucket.web_data.id

  block_public_acls       = true
  block_public_policy     = false
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_acl" "web_data" {
  depends_on = [aws_s3_bucket_public_access_block.web_data]

  bucket = aws_s3_bucket.web_data.id
  acl    = "private"
}

# Upload an object to the Web Data Bucket
resource "aws_s3_object" "web_data_object" {
  bucket = aws_s3_bucket.web_data.id
  key    = "order_data2.csv"
  source = "path/to/local/order_data2.csv"
  acl    = "private"
}

# Bucket Policy for Web Data Bucket
resource "aws_s3_bucket_policy" "web_data_policy" {
  bucket = aws_s3_bucket.web_data.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect    = "Allow"
        Principal = "*"
        Action    = "s3:PutObject"
        Resource  = "${aws_s3_bucket.web_data.arn}/*"
      }
    ]
  })
}