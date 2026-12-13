provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

resource "aws_s3_bucket" "mybucket" {
  bucket = "mybucket"
}

resource "aws_s3_bucket_metric" "mybucket_metrics" {
  bucket = aws_s3_bucket.mybucket.id
  name   = "EntireBucketMetrics"
}