provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

resource "aws_s3_bucket" "mybucket" {
  bucket = "mybucket"

  tags = {
    Name        = "My S3 Bucket"
    Environment = "Production"
  }
}

resource "aws_s3_bucket_accelerate_configuration" "mybucket_accelerate" {
  bucket = aws_s3_bucket.mybucket.id
  status = "Enabled"
}