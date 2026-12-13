provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# Create the S3 bucket
resource "aws_s3_bucket" "example" {
  bucket = "mybucket"
}

# Set ownership control to BucketOwnerPreferred
resource "aws_s3_bucket_ownership_controls" "example" {
  bucket = aws_s3_bucket.example.id

  rule {
    object_ownership = "BucketOwnerPreferred"
  }
}

# Set the ACL to private, depending on ownership controls
resource "aws_s3_bucket_acl" "example" {
  depends_on = [aws_s3_bucket_ownership_controls.example]

  bucket = aws_s3_bucket.example.id
  acl    = "private"
}