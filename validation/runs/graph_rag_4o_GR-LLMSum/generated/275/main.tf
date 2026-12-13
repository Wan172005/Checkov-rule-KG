# Provider configuration
provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# Create the S3 bucket
resource "aws_s3_bucket" "mybucket" {
  bucket = "mybucket"
}

# Add metrics configuration for the entire S3 bucket
resource "aws_s3_bucket_metric" "mybucket_metrics" {
  bucket = aws_s3_bucket.mybucket.id
  name   = "EntireBucketMetrics"
}