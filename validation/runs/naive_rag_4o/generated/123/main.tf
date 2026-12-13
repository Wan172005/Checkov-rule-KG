# Configure the AWS provider
provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# Create an S3 bucket
resource "aws_s3_bucket" "example" {
  bucket = "my-example-bucket" # Replace with your desired bucket name
  acl    = "private"           # Set the bucket ACL to private

  tags = {
    Name        = "MyExampleBucket"
    Environment = "Production"
  }
}

# Configure ownership controls for the S3 bucket
resource "aws_s3_bucket_ownership_controls" "example" {
  bucket = aws_s3_bucket.example.id # Reference the S3 bucket ID

  rule {
    object_ownership = "BucketOwnerPreferred" # Set object ownership to BucketOwnerPreferred
  }
}