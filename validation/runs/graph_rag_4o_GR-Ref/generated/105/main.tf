provider "aws" {
  region = "us-east-1"
}

# Create the S3 bucket with forced destruction enabled
resource "aws_s3_bucket" "my_bucket" {
  bucket        = "my_bucket"
  force_destroy = true

  tags = {
    Name        = "my_bucket"
    Environment = "Production"
  }
}

# Add a bucket metric to monitor the entire bucket's activity
resource "aws_s3_bucket_metric" "my_bucket_metric" {
  bucket = aws_s3_bucket.my_bucket.id
  name   = "my_bucket_metric"

  filter {
    # No filter specified, so the metric applies to the entire bucket
  }
}

# Add an object to the bucket with a specific key and content
resource "aws_s3_object" "my_object" {
  bucket = aws_s3_bucket.my_bucket.id
  key    = "my_object_key"
  content = "This is the content of my object."

  tags = {
    Name = "my_object"
  }
}