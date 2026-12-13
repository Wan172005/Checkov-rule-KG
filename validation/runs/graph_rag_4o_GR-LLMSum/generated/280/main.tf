provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

resource "aws_s3_bucket" "mybucket" {
  bucket = "mybucket" # Name of the S3 bucket
}

resource "aws_s3_bucket_ownership_controls" "mybucket_ownership_controls" {
  bucket = aws_s3_bucket.mybucket.id # Reference the S3 bucket created above

  rule {
    object_ownership = "BucketOwnerPreferred" # Set object ownership to BucketOwnerPreferred
  }
}