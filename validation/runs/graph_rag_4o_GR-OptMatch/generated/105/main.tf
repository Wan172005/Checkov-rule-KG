provider "aws" {
  region = "us-east-1"
}

# Create the S3 bucket
resource "aws_s3_bucket" "my_bucket" {
  bucket        = "my_bucket"
  force_destroy = true

  tags = {
    Name        = "My Bucket"
    Environment = "Production"
  }
}

# Create an S3 bucket metric
resource "aws_s3_bucket_metric" "my_bucket_metric" {
  bucket = aws_s3_bucket.my_bucket.id
  name   = "my_bucket_metric"

  filter {
    prefix = ""
  }
}

# Create an S3 bucket object
resource "aws_s3_object" "my_object" {
  bucket = aws_s3_bucket.my_bucket.id
  key    = "my_object_key"
  content = "This is the content of my object."

  tags = {
    Name = "My Object"
  }
}