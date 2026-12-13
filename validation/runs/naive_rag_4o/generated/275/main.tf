# Configure the AWS provider
provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket
resource "aws_s3_bucket" "mybucket" {
  bucket = "mybucket"
}

# Add metrics configuration for the entire S3 bucket
resource "aws_s3_bucket_metric" "mybucket_metrics" {
  bucket = aws_s3_bucket.mybucket.id
  name   = "EntireBucket"
}